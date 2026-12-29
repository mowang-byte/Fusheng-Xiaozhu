extends Node2D
## V0.5 open rear courtyard with a protected central route. Game validates the
## stable cell-based building state; this world handles input and independent art,
## deferred physical colliders, construction previews and live coop animals.
signal request_trade
signal request_sleep
signal request_craft(station:String)
signal request_travel(map_id:String)
signal request_npc(npc_id:String)
signal request_coop(id:String)
signal request_garden
signal request_garden_visitor

const TILE:=32
const SIZE:=Vector2i(20,12)
const EXPANDED_SIZE:=Vector2i(36,20)
const GARDEN_BOARD_POS:=Vector2(110,165)
const VISITOR_POS:=Vector2(610,190)
const START:=Vector2(80,289)
const EXIT_POS:=Vector2(80,315)
const REACH:=45.0
const SPEED:=98.0
const V14_ART:="res://assets/v14_world/"
const V13_ACTORS:="res://assets/v13_actors/"
const V12_ART:="res://assets/v12_world/"
const ART:="res://assets/v05_world/"
const OLD:="res://assets/world/"
const VILLAGE:="res://assets/v03_world/"
const DECOR:="res://assets/decor/"
const ACTORS:="res://assets/actors/"
const CHICK_ART:="res://assets/v05_actors/"
var expanded:=false
var map_size:Vector2i=SIZE
var camera:Camera2D
var tiles:TileMapLayer
var water_cells:Array[Vector2i]=[]
var visitor_node:Node2D
var visitor_sprite:AnimatedSprite2D
var visitor_label:Label
var visitor_status:Dictionary={}
var visitor_present:=false
var _visitor_id:=""
var _water_frame:=-1
var _ambient_clock:=0.0
var _cursor_view:=Vector2.ZERO
var _cursor_from_view:=false
var _building_signatures:Dictionary={}
var seasonal_buildings:Dictionary={}
var wind_buildings:Dictionary={}
var basin_ripples:Dictionary={}
var _tile_cache:Dictionary={}
var floor_objects:Node2D
var sorted:Node2D
var player:CharacterBody2D
var player_sprite:AnimatedSprite2D
var direction:="down"
var hint:Label
var night:CanvasModulate
var target_id:=""
var build_active:bool=false
var build_kind:=""
var build_rotation:int=0
var ghost_cell:Vector2i=Vector2i.ZERO
var ghost_reason:=""
var grid_overlay:Node2D
var ghost:Node2D
var ghost_fill:Polygon2D
var ghost_border:Line2D
var ghost_sprite:Sprite2D
var ghost_label:Label
var building_nodes:Dictionary={}
var building_bodies:Dictionary={}
var animal_sprites:Dictionary={}
var building_glows:Dictionary={}
var _textures:Dictionary={}
var _scenery_colliders:Array[Rect2]=[]
var _built_signature:=""
var _refresh_queued:=false
var _cursor:=Vector2.ZERO

func _ready()->void:
	name="Yard"
	expanded=Game.garden_expanded() if Game.has_method("garden_expanded") else false
	map_size=EXPANDED_SIZE if expanded else SIZE
	_build_ground()
	_build_scenery()
	_build_player()
	_build_overlays()
	_build_visitor()
	night=CanvasModulate.new()
	add_child(night)
	Game.changed.connect(_on_changed)
	Game.loaded.connect(_on_loaded)
	Game.day_started.connect(_on_day)
	_on_loaded()

func _texture(name:String,dir:String=ART)->Texture2D:
	var path:=dir+name+".png"
	if _textures.has(path):return _textures[path]
	if ResourceLoader.exists(path):
		var t:=load(path) as Texture2D
		_textures[path]=t
		return t
	# Import-time only placeholder. Release checks require all authored assets.
	var image:=Image.create(32,32,false,Image.FORMAT_RGBA8)
	image.fill(Color("#7a9b51") if name=="yard_ground" else Color("#ad824e"))
	var t:=ImageTexture.create_from_image(image)
	_textures[path]=t
	return t

func _tile_image(name:String,dir:String=ART)->Image:
	var image:=_texture(name,dir).get_image().duplicate() as Image
	image.convert(Image.FORMAT_RGBA8)
	if image.get_size()!=Vector2i(TILE,TILE):image.resize(TILE,TILE,Image.INTERPOLATE_NEAREST)
	return image

func _pond_cell(cell:Vector2i)->bool:
	if not expanded:return false
	# A stepped ornamental pond is real non-buildable water in the southern
	# western margin, never inside either authoritative construction grid.
	return (cell.y==13 or cell.y==17) and cell.x>=7 and cell.x<=12 or cell.y>=14 and cell.y<=16 and cell.x>=6 and cell.x<=13

func _build_ground()->void:
	var atlas:=Image.create(map_size.x*TILE,(map_size.y+(1 if expanded else 0))*TILE,false,Image.FORMAT_RGBA8)
	var ground:Array[Image]=[_tile_image("yard_ground")]
	for suffix in ["yard_ground_1","yard_ground_2","yard_ground_3"]:
		if ResourceLoader.exists(ART+suffix+".png"):ground.append(_tile_image(suffix))
	var boards:Array[Image]=[_tile_image("yard_board")]
	for suffix in ["yard_board_1","yard_board_2"]:
		if ResourceLoader.exists(ART+suffix+".png"):boards.append(_tile_image(suffix))
	var paving:Array[Image]=[_tile_image("ground_stone",VILLAGE),_tile_image("ground_stone_1",VILLAGE),_tile_image("ground_stone_2",VILLAGE)]
	var water:Array[Image]=[]
	if expanded:
		for i in 4:water.append(_tile_image("water_%d"%i,OLD))
	for y in map_size.y:
		for x in map_size.x:
			var cell:=Vector2i(x,y)
			var variant:=posmod(x*13+y*7+x*y*3,8)
			var im:=ground[variant%ground.size()]
			if _pond_cell(cell):
				im=water[variant%water.size()]
				water_cells.append(cell)
			elif x>=4 and x<=8 and y>=2 and y<=4:
				im=boards[variant%boards.size()]
			elif (y==6 and x>=2 and x<=19) or (x==2 and y>=6):
				im=paving[variant%paving.size()]
			elif expanded:
				# New east garden has a tea deck, two protected stone promenades and
				# a vertical connector; every other buildable cell remains free.
				if x>=22 and x<=27 and y>=2 and y<=4:im=boards[variant%boards.size()]
				elif (y in [6,12] and x>=18 and x<=34) or (x in [19,34] and y>=6 and y<=18) or (y==18 and x>=14 and x<=34):
					im=paving[variant%paving.size()]
				elif x>=29 and x<=33 and y>=7 and y<=10:
					# Pale intermittent gravel under the eastern rock garden zone.
					im=paving[variant%paving.size()] if variant%3==0 else ground[variant%ground.size()]
			atlas.blit_rect(im,Rect2i(0,0,TILE,TILE),cell*TILE)
	if expanded:
		for i in 4:atlas.blit_rect(water[i],Rect2i(0,0,TILE,TILE),Vector2i(i,map_size.y)*TILE)
	var source:=TileSetAtlasSource.new()
	source.texture=ImageTexture.create_from_image(atlas)
	source.texture_region_size=Vector2i(TILE,TILE)
	for y in map_size.y:
		for x in map_size.x:source.create_tile(Vector2i(x,y))
	if expanded:
		for i in 4:source.create_tile(Vector2i(i,map_size.y))
	var set:=TileSet.new()
	set.tile_size=Vector2i(TILE,TILE)
	set.add_source(source,0)
	tiles=TileMapLayer.new()
	tiles.name="YardGround"
	tiles.tile_set=set
	add_child(tiles)
	for y in map_size.y:
		for x in map_size.x:
			var cell:=Vector2i(x,y)
			tiles.set_cell(cell,0,cell)

func _sprite(name:String,foot:Vector2,parent:Node2D,scale_factor:Vector2=Vector2.ONE,dir:String=ART)->Sprite2D:
	var sprite:=Sprite2D.new()
	sprite.texture=_texture(name,dir)
	sprite.centered=false
	sprite.offset=Vector2(-sprite.texture.get_width()/2.0,-sprite.texture.get_height())
	sprite.position=foot
	sprite.scale=scale_factor
	parent.add_child(sprite)
	return sprite

func _body(rect:Rect2)->StaticBody2D:
	var body:=StaticBody2D.new()
	body.position=rect.get_center()
	var col:=CollisionShape2D.new()
	var shape:=RectangleShape2D.new()
	shape.size=rect.size
	col.shape=shape
	body.add_child(col)
	add_child(body)
	return body

func _block(rect:Rect2,save_check:bool=true)->void:
	_body(rect)
	if save_check:_scenery_colliders.append(rect)

func _build_scenery()->void:
	# Independent underfoot tiles never prevent player traversal.
	floor_objects=Node2D.new()
	floor_objects.name="UnderfootDecor"
	add_child(floor_objects)
	sorted=Node2D.new()
	sorted.name="YardFootSorted"
	sorted.y_sort_enabled=true
	add_child(sorted)
	if expanded:
		_block(Rect2(-14,0,14,640),false)
		_block(Rect2(1152,0,14,640),false)
		_block(Rect2(0,-14,1152,14),false)
		_block(Rect2(0,640,1152,14),false)
	else:
		_block(Rect2(-14,0,14,384),false)
		_block(Rect2(640,0,14,384),false)
		_block(Rect2(0,-14,640,14),false)
		_block(Rect2(0,338,640,22),false)
	_sprite("yard_gate",Vector2(20,324),sorted,Vector2(.96,.96))
	_block(Rect2(46,311,9,12))
	_sprite("village_notice",Vector2(120,315),sorted,Vector2(.85,.85),VILLAGE)
	# All solid tree/bamboo roots stay outside legal construction grid.
	for p in [Vector2(30,131),Vector2(92,82),Vector2(177,55),Vector2(318,51),Vector2(457,53),Vector2(605,143),Vector2(610,317)]:
		_sprite("peach_tree",p,sorted,Vector2(.77,.77),OLD)
		_block(Rect2(p-Vector2(6,10),Vector2(12,9)))
	for p in [Vector2(24,234),Vector2(600,91),Vector2(614,266)]:
		_sprite("bamboo",p,sorted,Vector2(.67,.67),OLD)
		_block(Rect2(p-Vector2(13,10),Vector2(26,9)))
	# Small non-solid vegetation, purely in margins. Keep open canvas for player.
	for p in [Vector2(29,174),Vector2(102,146),Vector2(113,283),Vector2(598,199),Vector2(604,291),Vector2(20,294),Vector2(258,48),Vector2(402,46)]:
		_sprite("shrub",p,sorted,Vector2(.72,.72),DECOR)
	for p in [Vector2(24,271),Vector2(46,182),Vector2(114,181),Vector2(109,305),Vector2(597,231),Vector2(619,333),Vector2(369,48),Vector2(538,47),Vector2(192,331),Vector2(472,330)]:
		_sprite("yellow_flowers",p,sorted,Vector2(.76,.76),DECOR)
	for p in [Vector2(180,340),Vector2(244,340),Vector2(308,340),Vector2(372,340),Vector2(436,340),Vector2(500,340)]:
		_sprite("fence_h",p,sorted,Vector2(.78,.68),OLD)
	# Decorative low marker on the patio edge, not occupying a valid buildable cell.
	_sprite("barrel",Vector2(110,119),sorted,Vector2(.68,.68),OLD)
	_sprite("jar",Vector2(99,167),sorted,Vector2(.65,.65),OLD)
	_sprite("village_notice",GARDEN_BOARD_POS-Vector2(0,5),sorted,Vector2(.92,.92),VILLAGE)
	if expanded:_build_east_scenery()

func _build_east_scenery()->void:
	# Actual pond colliders match the precise stepped water cells.
	for cell in water_cells:_block(Rect2(Vector2(cell*TILE),Vector2(32,32)))
	for y in range(13,18):
		var left:=7 if y in [13,17] else 6
		var right:=12 if y in [13,17] else 13
		_sprite("bank_left",Vector2((left-1)*32+16,(y+1)*32),floor_objects,Vector2.ONE,OLD)
		_sprite("bank_right",Vector2((right+1)*32+16,(y+1)*32),floor_objects,Vector2.ONE,OLD)
	# Scenery never steals a legal build cell: only boundary margins and the
	# scenic pond district of the old western south extension.
	for p in [Vector2(692,52),Vector2(856,53),Vector2(1054,51),Vector2(1128,164),Vector2(1129,337),Vector2(1127,544),Vector2(964,624),Vector2(698,618),Vector2(78,585),Vector2(512,597),Vector2(78,410)]:
		_sprite("peach_tree",p,sorted,Vector2(.82,.82),OLD)
		_block(Rect2(p-Vector2(7,10),Vector2(14,9)))
	for p in [Vector2(768,43),Vector2(978,48),Vector2(1128,94),Vector2(1129,262),Vector2(1129,455),Vector2(830,626),Vector2(582,611),Vector2(121,488)]:
		_sprite("bamboo",p,sorted,Vector2(.72,.72),OLD)
		_block(Rect2(p-Vector2(12,10),Vector2(24,9)))
	for p in [Vector2(161,418),Vector2(169,540),Vector2(449,420),Vector2(470,544),Vector2(213,584),Vector2(413,585),Vector2(512,446),Vector2(576,393),Vector2(1107,583)]:
		if ResourceLoader.exists(V14_ART+"yard_boulder_cluster.png"):
			_sprite("yard_boulder_cluster",p,sorted,Vector2(.78,.78),V14_ART)
		else:_sprite("rock",p,sorted,Vector2(.75,.75),OLD)
		_block(Rect2(p-Vector2(11,9),Vector2(22,8)))
	for p in [Vector2(250,457),Vector2(330,490),Vector2(390,535)]:
		_sprite("shrine_lotus",p,floor_objects,Vector2(.85,.85),"res://assets/v09_world/")
	for p in [Vector2(144,391),Vector2(170,571),Vector2(475,409),Vector2(538,557),Vector2(634,584),Vector2(578,373),Vector2(721,48),Vector2(947,53),Vector2(1101,77),Vector2(1110,395),Vector2(1131,610),Vector2(1068,616),Vector2(939,618),Vector2(569,626)]:
		if ResourceLoader.exists(V14_ART+"yard_flower_cluster.png"):
			_sprite("yard_flower_cluster",p,sorted,Vector2(.78,.78),V14_ART)
		else:_sprite("yellow_flowers",p,sorted,Vector2(.76,.76),DECOR)
	for p in [Vector2(104,538),Vector2(502,517),Vector2(548,399),Vector2(616,613),Vector2(1115,500),Vector2(1078,617)]:
		if ResourceLoader.exists(V14_ART+"yard_fern.png"):_sprite("yard_fern",p,sorted,Vector2(.8,.8),V14_ART)
		else:_sprite("shrub",p,sorted,Vector2(.72,.72),DECOR)
	# Real access path from original central lane into purchased eastern land.
	_sprite("village_notice",Vector2(619,218),sorted,Vector2(.75,.75),VILLAGE)


func _build_player()->void:
	player=CharacterBody2D.new()
	player.name="Player"
	player.position=START
	player.motion_mode=CharacterBody2D.MOTION_MODE_FLOATING
	var col:=CollisionShape2D.new()
	var shape:=CapsuleShape2D.new()
	shape.radius=6
	shape.height=13
	col.shape=shape
	col.position=Vector2(0,-4)
	player.add_child(col)
	player_sprite=AnimatedSprite2D.new()
	var frames:=SpriteFrames.new()
	frames.remove_animation("default")
	var sheet:=_texture("player",ACTORS)
	var rows:Array[String]=["down","left","right","up"]
	for y in rows.size():
		for action:String in ["idle","walk"]:
			var anim:=action+"_"+rows[y]
			frames.add_animation(anim)
			frames.set_animation_speed(anim,9.0 if action=="walk" else 3.0)
			var columns:Array=[0,1] if action=="idle" else [2,3,4,5]
			for x in columns:
				var tex:=AtlasTexture.new()
				tex.atlas=sheet
				tex.region=Rect2(x*64,y*64,64,64)
				frames.add_frame(anim,tex)
	player_sprite.sprite_frames=frames
	player_sprite.centered=false
	player_sprite.offset=Vector2(-32,-59)
	player_sprite.play("idle_down")
	player.add_child(player_sprite)
	sorted.add_child(player)
	camera=Camera2D.new()
	camera.limit_left=0
	camera.limit_top=0
	camera.limit_right=1152 if expanded else 640
	camera.limit_bottom=640 if expanded else 360
	camera.position_smoothing_enabled=false
	camera.enabled=true
	player.add_child(camera)

func _clamp_label(pos:Vector2,label:Label,top:float,bottom:float)->Vector2:
	var inv:=get_global_transform_with_canvas().affine_inverse()
	var lo:=inv*Vector2(4,top)
	var hi:=inv*Vector2(636,bottom)
	return Vector2(clampf(pos.x,lo.x,maxf(lo.x,hi.x-label.size.x)),clampf(pos.y,lo.y,hi.y))

func _build_visitor()->void:
	visitor_node=Node2D.new()
	visitor_node.name="InvitedGardenVisitor"
	visitor_node.position=VISITOR_POS
	visitor_sprite=AnimatedSprite2D.new()
	visitor_sprite.centered=false
	visitor_sprite.offset=Vector2(-32,-59)
	visitor_node.add_child(visitor_sprite)
	visitor_label=_label(10)
	visitor_label.position=Vector2(-55,4)
	visitor_label.size=Vector2(110,16)
	visitor_label.z_index=2
	visitor_node.add_child(visitor_label)
	sorted.add_child(visitor_node)
	visitor_node.hide()

func _refresh_visitor()->void:
	if not is_instance_valid(visitor_node) or not Game.has_method("garden_visitor_status"):return
	visitor_status=Game.garden_visitor_status()
	visitor_present=bool(visitor_status.get("present",false))
	visitor_node.visible=visitor_present
	if not visitor_present:
		visitor_sprite.pause()
		return
	var id:String=str(visitor_status.get("npc_id",""))
	if id!=_visitor_id or visitor_sprite.sprite_frames==null:
		_visitor_id=id
		var path:=V13_ACTORS+id+".png"
		var sheet:Texture2D
		if ResourceLoader.exists(path):sheet=load(path) as Texture2D
		else:sheet=_texture("garden_visitor","res://assets/v14_actors/")
		var frames:=SpriteFrames.new()
		frames.add_animation("idle")
		frames.set_animation_speed("idle",2.4)
		for i in 2:
			var atlas:=AtlasTexture.new()
			atlas.atlas=sheet
			atlas.region=Rect2(i*64,0,64,64)
			frames.add_frame("idle",atlas)
		visitor_sprite.sprite_frames=frames
	visitor_label.text=str(visitor_status.get("name","赏园客"))+" · 赏园"
	if not Game.world_frozen:visitor_sprite.play("idle")

func _label(size_px:int=11)->Label:
	var label:=Label.new()
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size",size_px)
	label.add_theme_color_override("font_color",Color("#fff3ce"))
	label.add_theme_color_override("font_outline_color",Color("#4a3625"))
	label.add_theme_constant_override("outline_size",4)
	return label

func _gridline(parent:Node2D,a:Vector2,b:Vector2,color:Color,width:float=1.0)->void:
	var line:=Line2D.new()
	line.points=PackedVector2Array([a,b])
	line.width=width
	line.default_color=color
	parent.add_child(line)

func _build_overlays()->void:
	hint=_label()
	hint.z_index=6
	add_child(hint)
	grid_overlay=Node2D.new()
	grid_overlay.z_index=4
	add_child(grid_overlay)
	var green:=Color(.95,1,.68,.26)
	for x in range(4,19):_gridline(grid_overlay,Vector2(x*TILE,2*TILE),Vector2(x*TILE,10*TILE),green)
	for y in range(2,11):_gridline(grid_overlay,Vector2(4*TILE,y*TILE),Vector2(18*TILE,y*TILE),green)
	# Amber lines make the protected central lane visible even under a red ghost.
	for y in [6,7]:_gridline(grid_overlay,Vector2(4*TILE,y*TILE),Vector2(18*TILE,y*TILE),Color(1,.71,.24,.85),2)
	if expanded:
		for x in range(20,35):_gridline(grid_overlay,Vector2(x*TILE,2*TILE),Vector2(x*TILE,18*TILE),green)
		for y in range(2,19):_gridline(grid_overlay,Vector2(20*TILE,y*TILE),Vector2(34*TILE,y*TILE),green)
		for y in [6,7,12,13]:_gridline(grid_overlay,Vector2(20*TILE,y*TILE),Vector2(34*TILE,y*TILE),Color(1,.71,.24,.85),2)
	grid_overlay.hide()
	ghost=Node2D.new()
	ghost.name="BuildGhost"
	ghost.z_index=5
	add_child(ghost)
	ghost_fill=Polygon2D.new()
	ghost.add_child(ghost_fill)
	ghost_sprite=Sprite2D.new()
	ghost_sprite.centered=false
	ghost.add_child(ghost_sprite)
	ghost_border=Line2D.new()
	ghost_border.closed=true
	ghost_border.width=2
	ghost.add_child(ghost_border)
	ghost.hide()
	ghost_label=_label(11)
	ghost_label.z_index=7
	add_child(ghost_label)
	ghost_label.hide()

func _config(kind:String)->Dictionary:
	# Catalog state is authoritative; avoid constructing paginated UI rows on
	# every physics frame of a construction preview.
	return Game.building_catalog.get(kind,{})

func _size(config:Dictionary,rotation:int)->Vector2i:
	var pair:Array=config.get("size",[1,1])
	var d:=Vector2i(int(pair[0]),int(pair[1]))
	return Vector2i(d.y,d.x) if rotation==1 and bool(config.get("rotate",false)) else d

func _sprite_name(config:Dictionary,rotation:int)->String:
	if rotation==1 and bool(config.get("rotate",false)):
		return str(config.get("sprite_rotated",config.get("sprite","")))
	return str(config.get("sprite",""))

func _building_art_dir(cfg:Dictionary,rotation:int)->String:
	var name:=_sprite_name(cfg,rotation)
	if ResourceLoader.exists(V14_ART+name+".png"):return V14_ART
	return V12_ART if ResourceLoader.exists(V12_ART+name+".png") else ART


func _footprint(building:Dictionary)->Rect2:
	var config:=_config(str(building.kind))
	var d:=_size(config,int(building.rotation))
	return Rect2(Vector2(int(building.x),int(building.y))*TILE,Vector2(d*TILE))

func _state_signature()->String:
	return JSON.stringify(Game.buildings)

func _queue_rebuild()->void:
	if _refresh_queued or not is_inside_tree() or Game.current_map!="yard":return
	if _state_signature()==_built_signature:return
	_refresh_queued=true
	call_deferred("_rebuild_buildings")

func _remove_build_node(id:String)->void:
	if building_nodes.has(id):
		var node:Node=building_nodes[id]
		if is_instance_valid(node):
			node.get_parent().remove_child(node)
			node.queue_free()
		building_nodes.erase(id)
	if building_bodies.has(id):
		var body:Node=building_bodies[id]
		if is_instance_valid(body):
			body.get_parent().remove_child(body)
			body.queue_free()
		building_bodies.erase(id)
	animal_sprites.erase(id)
	building_glows.erase(id)
	seasonal_buildings.erase(id)
	wind_buildings.erase(id)
	basin_ripples.erase(id)
	_building_signatures.erase(id)

func _clear_buildings()->void:
	for id in building_nodes.keys():_remove_build_node(id)

func _animal(is_adult:bool,offset:Vector2,parent:Node2D,index:int,fed:bool)->AnimatedSprite2D:
	var frames:=SpriteFrames.new()
	frames.remove_animation("default")
	frames.add_animation("idle")
	frames.set_animation_speed("idle",3.0)
	var sheet:=_texture("chicken",ACTORS) if is_adult else _texture("chick",CHICK_ART)
	var columns:Array=[0,3] if is_adult else [0,1]
	for x in columns:
		var region:=AtlasTexture.new()
		region.atlas=sheet
		region.region=Rect2(x*32,0,32,32)
		frames.add_frame("idle",region)
	var sprite:=AnimatedSprite2D.new()
	sprite.sprite_frames=frames
	sprite.centered=true
	sprite.position=offset+Vector2(0,-13)
	sprite.flip_h=index%2==1
	sprite.play("idle")
	parent.add_child(sprite)
	if fed:
		var dot:=_label(8)
		dot.text="✓"
		dot.position=offset+Vector2(-6,-34)
		dot.size=Vector2(12,12)
		dot.add_theme_color_override("font_color",Color("#ccf8ac"))
		parent.add_child(dot)
	return sprite

func _rebuild_buildings()->void:
	_refresh_queued=false
	if not is_inside_tree() or Game.current_map!="yard":return
	var signature:=_state_signature()
	if signature==_built_signature:return
	for old_id in building_nodes.keys():
		if not Game.buildings.has(old_id):_remove_build_node(old_id)
	for id:String in Game.buildings:
		var b:Dictionary=Game.buildings[id]
		var entry_signature:=JSON.stringify(b)
		if building_nodes.has(id) and _building_signatures.get(id,"")==entry_signature:continue
		if building_nodes.has(id):_remove_build_node(id)
		var cfg:=_config(str(b.kind))
		if cfg.is_empty():continue
		var rect:=_footprint(b)
		var foot:=Vector2(rect.get_center().x,rect.end.y)
		var holder:=Node2D.new()
		holder.name="Build_"+id
		holder.position=foot
		var solid:=bool(cfg.get("solid",false))
		var kind:String=str(b.kind)
		# The arch is truly walkable but tall: sort it with foot-anchored
		# scenery rather than flattening its opening into the ground layer.
		(sorted if solid or kind=="garden_arch" else floor_objects).add_child(holder)
		var decor:=_sprite(_sprite_name(cfg,int(b.rotation)),Vector2.ZERO,holder,Vector2.ONE,_building_art_dir(cfg,int(b.rotation)))
		building_nodes[id]=holder
		_building_signatures[id]=entry_signature
		if kind in ["flower_bed","willow_planter","hanging_lantern"]:seasonal_buildings[id]=decor
		if kind in ["willow_planter","hanging_lantern"]:wind_buildings[id]=decor
		if kind=="lotus_basin":
			# Independent tiny reflection line cannot affect placement/collision.
			var ripple:=Line2D.new()
			ripple.name="BasinWaterSheen"
			ripple.width=1.0
			ripple.default_color=Color(.67,.92,.90,.0)
			ripple.points=PackedVector2Array([Vector2(-11,-32),Vector2(-4,-32),Vector2(2,-31)])
			ripple.z_index=1
			holder.add_child(ripple)
			basin_ripples[id]=ripple
		if solid:
			building_bodies[id]=_body(rect)
		if str(b.kind) in ["lamp","stone_lantern","hanging_lantern"]:
			var glow:=Sprite2D.new()
			glow.name="ActualLanternGlow"
			glow.texture=_texture("lantern_glow",OLD)
			glow.position=Vector2(0,-23 if kind=="stone_lantern" else -30 if kind=="hanging_lantern" else -34)
			glow.scale=Vector2(.95,.95) if kind=="hanging_lantern" else Vector2(.78,.78)
			glow.z_index=2
			var additive:=CanvasItemMaterial.new()
			additive.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD
			additive.light_mode=CanvasItemMaterial.LIGHT_MODE_UNSHADED
			glow.material=additive
			glow.modulate=Color(1.0,.77,.40,0)
			holder.add_child(glow)
			building_glows[id]=glow
		if str(b.kind)=="coop":
			var animals:Array[AnimatedSprite2D]=[]
			for i in b.animals.size():
				var chicken:Dictionary=b.animals[i]
				# Sit at the front edge of the coop so small chicks remain visible.
				var sprite:=_animal(int(chicken.get("age",0))>=1,Vector2(-16+32*i,-1),holder,i,bool(chicken.get("fed",false)))
				animals.append(sprite)
			animal_sprites[id]=animals
			var label:=_label(10)
			label.text="鸡 %d · 蛋 %d"%[b.animals.size(),int(b.eggs)]
			label.position=Vector2(-50,-84)
			label.size=Vector2(100,14)
			label.z_index=3
			holder.add_child(label)
	_built_signature=signature
	_update_night()
	_update_seasonal_decor()

func _update_night()->void:
	if not night:return
	night.color=preload("res://scripts/world_lighting.gd").ambient(Game.minute)
	for glow:Sprite2D in building_glows.values():
		glow.modulate.a=preload("res://scripts/world_lighting.gd").lantern_strength(Game.minute)*.80

func _update_seasonal_decor()->void:
	var season:String=Game.current_season()
	var nighttime:bool=preload("res://scripts/world_lighting.gd").lantern_strength(Game.minute)>.35
	for id in seasonal_buildings:
		if not Game.buildings.has(id):continue
		var kind:String=str(Game.buildings[id].kind)
		var sprite:Sprite2D=seasonal_buildings[id]
		var base:String="build_"+kind
		var variant:String=base
		if kind=="flower_bed" and season!="spring":variant=base+"_"+season
		elif kind=="willow_planter" and season=="winter":variant=base+"_winter"
		elif kind=="hanging_lantern" and nighttime:variant=base+"_night"
		var tex:Texture2D=_texture(variant,V14_ART) if ResourceLoader.exists(V14_ART+variant+".png") else _texture(base,V14_ART)
		if tex.get_size()==sprite.texture.get_size():sprite.texture=tex

func _on_changed()->void:
	if Game.current_map!="yard":return
	_queue_rebuild()
	_update_night()
	_update_seasonal_decor()
	_refresh_visitor()

func _on_day(_day:int)->void:
	_on_changed()

func clamp_position(pos:Vector2)->Vector2:
	if pos.x<8 or pos.x>(1144 if expanded else 632) or pos.y<8 or pos.y>(632 if expanded else 332):return START
	for rect in _scenery_colliders:
		if rect.has_point(pos):return START
	for b:Dictionary in Game.buildings.values():
		if bool(_config(str(b.kind)).get("solid",false)) and _footprint(b).has_point(pos):
			return START
	return pos

func _on_loaded()->void:
	if Game.current_map!="yard":return
	if player:
		player.position=clamp_position(Game.player_position)
		player.velocity=Vector2.ZERO
	_on_changed()

func _active()->bool:
	return Game.active_game and Game.current_map=="yard" and not Game.world_frozen

func _cell(p:Vector2)->Vector2i:
	return Vector2i(floori(p.x/TILE),floori(p.y/TILE))

func begin_build(kind:String)->bool:
	if not Game.active_game or Game.current_map!="yard":return false
	var cfg:=_config(kind)
	if cfg.is_empty():
		Game.notice.emit("没有这样的设施。")
		return false
	build_active=true
	build_kind=kind
	build_rotation=0
	_cursor_view=get_viewport().get_mouse_position()
	_cursor_from_view=true
	_cursor=get_global_transform_with_canvas().affine_inverse()*_cursor_view
	_refresh_ghost()
	return true

func cancel_build()->bool:
	if not build_active:return false
	build_active=false
	build_kind=""
	build_rotation=0
	grid_overlay.hide()
	ghost.hide()
	ghost_label.hide()
	return true

func _refresh_ghost()->void:
	if not build_active or not _active():
		grid_overlay.hide()
		ghost.hide()
		ghost_label.hide()
		return
	var cfg:=_config(build_kind)
	if cfg.is_empty():
		cancel_build()
		return
	grid_overlay.show()
	if _cursor_from_view:_cursor=get_global_transform_with_canvas().affine_inverse()*_cursor_view
	ghost_cell=_cell(_cursor)
	# Ensure the authoritative validation sees the live player feet.
	Game.player_position=player.position
	ghost_reason=Game.build_error(build_kind,ghost_cell,build_rotation)
	var dimensions:=Vector2(_size(cfg,build_rotation)*TILE)
	ghost.position=Vector2(ghost_cell*TILE)
	var points:=PackedVector2Array([Vector2.ZERO,Vector2(dimensions.x,0),dimensions,Vector2(0,dimensions.y)])
	ghost_fill.polygon=points
	ghost_fill.color=Color(.39,.90,.36,.24) if ghost_reason.is_empty() else Color(.95,.24,.19,.30)
	ghost_border.points=points
	ghost_border.default_color=Color("#d6ffba") if ghost_reason.is_empty() else Color("#ff6860")
	ghost_sprite.texture=_texture(_sprite_name(cfg,build_rotation),_building_art_dir(cfg,build_rotation))
	ghost_sprite.offset=Vector2(-ghost_sprite.texture.get_width()/2.0,-ghost_sprite.texture.get_height())
	ghost_sprite.position=Vector2(dimensions.x*.5,dimensions.y)
	ghost_sprite.modulate=Color(.85,1,.8,.65) if ghost_reason.is_empty() else Color(1,.57,.54,.58)
	ghost.show()
	var direction_label:=""
	if bool(cfg.get("rotate",false)):
		direction_label=" · R "+("横向" if build_rotation==0 else "纵向")
	ghost_label.text=str(cfg.get("name",build_kind))+direction_label+" · "+("左键放置" if ghost_reason.is_empty() else ghost_reason)
	ghost_label.reset_size()
	var pos:=ghost.position+Vector2(dimensions.x*.5-ghost_label.size.x*.5,dimensions.y+3)
	ghost_label.position=_clamp_label(pos,ghost_label,62,307)
	ghost_label.show()

func _rotate()->void:
	if not build_active:return
	var cfg:=_config(build_kind)
	if bool(cfg.get("rotate",false)):
		build_rotation=1-build_rotation
		_refresh_ghost()
	else:
		Game.notice.emit("此设施方向固定。")

func _place_at(pos:Vector2)->void:
	if not _active() or not build_active:return
	_cursor=pos
	Game.player_position=player.position
	Game.place_build(build_kind,_cell(pos),build_rotation)
	_queue_rebuild()
	_refresh_ghost()

func _demolish()->void:
	if not _active():return
	var id:String=Game.find_building(_cell(_cursor))
	if id.is_empty():
		Game.notice.emit("请将鼠标指向要拆除的设施。")
		return
	Game.remove_build(id)
	_queue_rebuild()
	_refresh_ghost()

func _near_coop()->String:
	var result:=""
	var nearest:=REACH+.001
	for id:String in Game.buildings:
		var b:Dictionary=Game.buildings[id]
		if str(b.kind)!="coop":continue
		var rect:=_footprint(b)
		var at:=Vector2(clampf(player.position.x,rect.position.x,rect.end.x),clampf(player.position.y,rect.position.y,rect.end.y))
		var distance:=player.position.distance_to(at)
		if distance<=REACH and distance<nearest:
			result=id
			nearest=distance
	return result

func _update_hint()->void:
	target_id=""
	if build_active:
		hint.hide()
		return
	if player.position.distance_to(EXIT_POS)<=REACH:
		target_id="exit"
		hint.text="E  返回家园"
	elif visitor_present and player.position.distance_to(VISITOR_POS)<=REACH:
		target_id="garden_visitor"
		hint.text="E  "+str(visitor_status.get("name","赏园客"))+" · 赏园评价"
	elif player.position.distance_to(GARDEN_BOARD_POS)<=32.0:
		target_id="garden_board"
		hint.text="E  一园一景 · 主题与扩地"
	else:
		var id:=_near_coop()
		if id.is_empty():
			hint.hide()
			return
		target_id=id
		hint.text="E  查看鸡舍"
	hint.reset_size()
	var p:=player.position+Vector2(-hint.size.x*.5,8)
	hint.position=_clamp_label(p,hint,56,309)
	hint.show()

func _interact()->void:
	if not _active():return
	if build_active:
		Game.notice.emit("请按 Esc 退出建造模式后互动。")
		return
	if player.position.distance_to(EXIT_POS)<=REACH:
		request_travel.emit("home")
		return
	if visitor_present and player.position.distance_to(VISITOR_POS)<=REACH:
		request_garden_visitor.emit()
		return
	if player.position.distance_to(GARDEN_BOARD_POS)<=32.0:
		request_garden.emit()
		return
	var id:=_near_coop()
	if not id.is_empty():
		request_coop.emit(id)
		return
	Game.notice.emit("附近没有鸡舍或返家路牌。")

func _physics_process(_delta:float)->void:
	if not Game.active_game or Game.current_map!="yard":return
	if Game.world_frozen:
		player.velocity=Vector2.ZERO
		player_sprite.pause()
		if visitor_present:visitor_sprite.pause()
		for sprites:Array in animal_sprites.values():
			for s:AnimatedSprite2D in sprites:s.pause()
		hint.hide()
		_refresh_ghost()
		return
	var axis:=Input.get_vector("move_left","move_right","move_up","move_down")
	if axis.length_squared()>0:
		axis=axis.normalized()
		if absf(axis.x)>absf(axis.y):direction="right" if axis.x>0 else "left"
		else:direction="down" if axis.y>0 else "up"
	player.velocity=axis*SPEED
	player.move_and_slide()
	if Soundscape.has_method("report_player_motion"):Soundscape.report_player_motion(player.get_real_velocity().length()>5.0,"ground")
	player_sprite.position=player.position.round()-player.position
	camera.position=player.position.round()-player.position
	Game.player_position=player.position
	player_sprite.play(("walk_" if axis.length_squared()>0 else "idle_")+direction)
	if visitor_present:visitor_sprite.play("idle")
	for sprites:Array in animal_sprites.values():
		for s:AnimatedSprite2D in sprites:s.play("idle")
	_refresh_ghost()
	_update_hint()

func _process(delta:float)->void:
	if not _active():return
	_ambient_clock+=delta
	var center:=camera.get_screen_center_position()
	var area:=Rect2(center-Vector2(420,280),Vector2(840,560))
	var frame:=int(_ambient_clock*2.5)%4
	if expanded and frame!=_water_frame:
		_water_frame=frame
		for cell in water_cells:
			if area.has_point(Vector2(cell*TILE)+Vector2(16,16)):
				tiles.set_cell(cell,0,Vector2i(posmod(frame+cell.x+cell.y,4),map_size.y))
	for id in wind_buildings:
		var sprite:Sprite2D=wind_buildings[id]
		if is_instance_valid(sprite) and area.has_point(sprite.global_position):
			sprite.rotation=sin(_ambient_clock*1.2+float(id.hash()%7))*.013
	for id in basin_ripples:
		var ripple:Line2D=basin_ripples[id]
		if is_instance_valid(ripple) and area.has_point(ripple.global_position):
			ripple.default_color.a=.28+.18*sin(_ambient_clock*2.1+float(id.hash()%5))

func _input(event:InputEvent)->void:
	# Track pointer even over a Control, but never mutate world here. The actual
	# unhandled input path below observes the modal freeze and GUI consumption.
	if event is InputEventMouseMotion:
		_cursor_view=event.position
		_cursor_from_view=true
		_cursor=get_global_transform_with_canvas().affine_inverse()*event.position

func _unhandled_input(event:InputEvent)->void:
	if not _active():return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_R:
				if build_active:
					get_viewport().set_input_as_handled()
					_rotate()
			KEY_X:
				get_viewport().set_input_as_handled()
				_demolish()
			KEY_E:
				get_viewport().set_input_as_handled()
				_interact()
			KEY_F:
				get_viewport().set_input_as_handled()
				Game.notice.emit("后院没有水井，返回家园补水。")
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		get_viewport().set_input_as_handled()
		var pos:Vector2=get_global_transform_with_canvas().affine_inverse()*event.position
		_cursor_view=event.position
		_cursor_from_view=true
		_cursor=pos
		if build_active:
			_place_at(pos)
		elif Game.selected_item()=="bun":
			Game.eat_bun()
		elif Game.selected_item()=="fish":
			Game.notice.emit("生鱼不能直接吃，回家去灶台烹饪。")
		else:
			Game.notice.emit("按 K 选择设施，或靠近鸡舍按 E。")
