extends Node2D
## Reusable physical scene for the two distinct new regions. Both are assembled
## from independent 32px materials and authored props; no flattened backdrop.
signal request_travel(map_id:String)
signal request_npc(npc_id:String)
const ROUTINE:=preload("res://scripts/npc_routine.gd")
const LIGHTING:=preload("res://scripts/world_lighting.gd")
const ART:="res://assets/v13_world/"
const OLD:="res://assets/world/"
const FOREST:="res://assets/v04_world/"
const VILLAGE:="res://assets/v03_world/"
const ACTORS:="res://assets/actors/"
const TILE:=32
const SIZE:=Vector2i(30,21)
const BOUNDS:=Rect2(0,0,960,672)
const START:=Vector2(320,480)
const EXIT_POS:=Vector2(320,530)
const SPEED:=98.0
const REACH:=45.0
const STREAM_LEFT:Array[int]=[12,13,13,14,14,15,15,14,14,14,14,15,15,14,13,13,12,12,13,13,14]
const BRIDGE_TOP:=298.0
const BRIDGE_BOTTOM:=342.0
const TEA_NODES:={
	"tea_shoot":{"pos":Vector2(205,237),"name":"野茶嫩芽","sprite":"resource_wild_tea","dir":ART},
	"tea_bamboo":{"pos":Vector2(720,217),"name":"山竹纤维","sprite":"bamboo","dir":OLD},
	"tea_stone":{"pos":Vector2(754,471),"name":"山石","sprite":"tea_rock","dir":ART}
}
const CREEK_NODES:={
	"creek_reed":{"pos":Vector2(166,475),"name":"溪边芦苇","sprite":"resource_river_reed","dir":ART},
	"creek_fish":{"pos":Vector2(612,399),"name":"溪谷垂钓","sprite":"fishing","dir":"res://assets/v02_world/"},
	"creek_medicine":{"pos":Vector2(191,152),"name":"山野药草","sprite":"resource_mountain_medicine","dir":ART}
}
const TEA_DISCOVERIES:={"tea_view":{"pos":Vector2(125,111),"name":"茶山眺望台"},"tea_pavilion":{"pos":Vector2(485,166),"name":"听风茶亭"}}
const CREEK_DISCOVERIES:={"creek_bridge":{"pos":Vector2(482,311),"name":"溪谷曲桥"},"creek_ferry":{"pos":Vector2(763,205),"name":"古溪渡口"}}
var map_name:="tea_hills"
var map_id:="tea_hills"
var tiles:TileMapLayer
var sorted:Node2D
var ground_props:Node2D
var player:CharacterBody2D
var player_sprite:AnimatedSprite2D
var camera:Camera2D
var night:CanvasModulate
var hint:Label
var direction:="down"
var target_id:=""
var obstacles:Array[Rect2]=[]
var routine:Node2D
var npc_nodes:Dictionary={}
var npc_sprites:Dictionary={}
var resource_sprites:Dictionary={}
var discovery_sprites:Dictionary={}
var bridge_sprite:Sprite2D
var boat_sprite:Sprite2D
var pavilion_sprite:Sprite2D
var terrace_cells:Array[Vector2i]=[]
var water_cells:Array[Vector2i]=[]
var wind_sprites:Array[Sprite2D]=[]
var _targets:Array[Dictionary]=[]
var _textures:Dictionary={}
var _paths:Array=[]
var _clock:=0.0
var _water_frame:=-1

func _ready()->void:
	name="TeaHills" if map_id=="tea_hills" else "CreekValley"
	map_name=map_id
	_setup_paths()
	_build_ground()
	_build_scenery()
	_build_player()
	_build_routine()
	_build_hint()
	night=CanvasModulate.new()
	add_child(night)
	Game.changed.connect(_refresh)
	Game.loaded.connect(_on_loaded)
	Game.day_started.connect(_on_day)
	_on_loaded()

func _texture(file:String,dir:String=ART)->Texture2D:
	var path:=dir+file+".png"
	if _textures.has(path):return _textures[path]
	if ResourceLoader.exists(path):
		var t:=load(path) as Texture2D
		_textures[path]=t
		return t
	var image:=Image.create(32,32,false,Image.FORMAT_RGBA8)
	image.fill(Color("#76915d"))
	var fallback:=ImageTexture.create_from_image(image)
	_textures[path]=fallback
	return fallback

func _image(file:String)->Image:
	var image:=_texture(file).get_image().duplicate() as Image
	image.convert(Image.FORMAT_RGBA8)
	return image

func _setup_paths()->void:
	if map_id=="tea_hills":
		_paths=[
			[Vector2(320,672),Vector2(320,480),26.0],[Vector2(320,480),Vector2(328,344),26.0],
			[Vector2(328,344),Vector2(438,333),31.0],[Vector2(438,333),Vector2(540,288),31.0],
			[Vector2(540,288),Vector2(468,223),26.0],[Vector2(468,223),Vector2(485,166),21.0],
			[Vector2(468,223),Vector2(345,223),24.0],[Vector2(345,223),Vector2(205,237),24.0],
			[Vector2(205,237),Vector2(125,111),22.0],[Vector2(125,111),Vector2(120,48),18.0],
			[Vector2(540,288),Vector2(720,217),23.0],[Vector2(720,217),Vector2(790,119),19.0],
			[Vector2(540,288),Vector2(657,385),22.0],[Vector2(657,385),Vector2(754,471),25.0],
			[Vector2(754,471),Vector2(320,480),26.0],[Vector2(328,344),Vector2(192,389),23.0],
			[Vector2(192,389),Vector2(125,480),22.0],[Vector2(125,480),Vector2(320,480),19.0]
		]
	else:
		_paths=[
			[Vector2(320,672),Vector2(320,480),26.0],[Vector2(320,480),Vector2(252,315),26.0],
			[Vector2(252,315),Vector2(190,235),24.0],[Vector2(190,235),Vector2(191,152),21.0],
			[Vector2(252,315),Vector2(380,320),24.0],[Vector2(380,320),Vector2(610,320),24.0],
			[Vector2(610,320),Vector2(720,314),26.0],[Vector2(720,314),Vector2(763,205),22.0],
			[Vector2(720,314),Vector2(721,383),25.0],[Vector2(721,383),Vector2(612,399),20.0],
			[Vector2(721,383),Vector2(680,450),22.0],[Vector2(680,450),Vector2(803,510),22.0],
			[Vector2(320,480),Vector2(166,475),25.0],[Vector2(166,475),Vector2(177,405),20.0],
			[Vector2(177,405),Vector2(252,315),23.0],[Vector2(166,475),Vector2(116,572),19.0]
		]

func _distance(p:Vector2)->float:
	var d:=1000.0
	for line in _paths:
		d=minf(d,p.distance_to(Geometry2D.get_closest_point_to_segment(p,line[0],line[1]))-float(line[2]))
	return d

func _water(cell:Vector2i)->bool:
	if map_id!="creek_valley":return false
	var left:int=STREAM_LEFT[clampi(cell.y,0,20)]
	return (cell.x>=left and cell.x<left+3) or (cell.y>=3 and cell.y<=7 and cell.x>=(25 if cell.y in [4,5,6] else 26))

func _terrace(cell:Vector2i)->bool:
	if map_id!="tea_hills":return false
	return cell.y in [3,6,9,12] and ((cell.x>=2 and cell.x<=10) or (cell.x>=18 and cell.x<=27))

func _build_ground()->void:
	var prefix:="tea" if map_id=="tea_hills" else "valley"
	var greens:Array[Image]=[]
	var paths:Array[Image]=[]
	var features:Array[Image]=[]
	for n in 4:
		greens.append(_image(prefix+"_ground_%d"%n))
		paths.append(_image(prefix+"_path_%d"%n))
		features.append(_image("tea_terrace_%d"%n if map_id=="tea_hills" else "valley_water_%d"%n))
	var atlas:=Image.create(SIZE.x*TILE,(SIZE.y+1)*TILE,false,Image.FORMAT_RGBA8)
	for y in SIZE.y:
		for x in SIZE.x:
			var cell:=Vector2i(x,y)
			var variant:=posmod(x*17+y*7+x*y*3,4)
			var image:Image
			var center:=Vector2(cell*TILE)+Vector2(16,16)
			if _water(cell):
				image=features[variant]
				water_cells.append(cell)
			else:
				var distance:=_distance(center)
				var is_terrace:=_terrace(cell) and distance>22
				if is_terrace:
					image=features[variant]
					terrace_cells.append(cell)
				elif distance>24:image=greens[variant]
				elif distance< -24:image=paths[variant]
				else:
					image=greens[variant].duplicate() as Image
					for v in TILE:
						for u in TILE:
							var p:=Vector2(cell*TILE+Vector2i(u,v))
							if _distance(p)+2.5*sin(p.x*.21)+1.8*cos(p.y*.17)<0:image.set_pixel(u,v,paths[variant].get_pixel(u,v))
			atlas.blit_rect(image,Rect2i(0,0,TILE,TILE),cell*TILE)
	for n in 4:atlas.blit_rect(features[n],Rect2i(0,0,TILE,TILE),Vector2i(n,SIZE.y)*TILE)
	var source:=TileSetAtlasSource.new()
	source.texture=ImageTexture.create_from_image(atlas)
	source.texture_region_size=Vector2i(TILE,TILE)
	for y in SIZE.y:
		for x in SIZE.x:source.create_tile(Vector2i(x,y))
	for n in 4:source.create_tile(Vector2i(n,SIZE.y))
	var set:=TileSet.new()
	set.tile_size=Vector2i(TILE,TILE)
	set.add_source(source,0)
	tiles=TileMapLayer.new()
	tiles.name="RegionGround"
	tiles.tile_set=set
	add_child(tiles)
	for y in SIZE.y:
		for x in SIZE.x:
			var p:=Vector2i(x,y)
			tiles.set_cell(p,0,p)

func _sprite(file:String,foot:Vector2,dir:String=ART,factor:float=1.0,under:bool=false)->Sprite2D:
	var s:=Sprite2D.new()
	s.texture=_texture(file,dir)
	s.centered=false
	s.offset=Vector2(-s.texture.get_width()*.5,-s.texture.get_height())
	s.position=foot
	s.scale=Vector2.ONE*factor
	(ground_props if under else sorted).add_child(s)
	return s

func _block(rect:Rect2,save_check:bool=true)->void:
	if rect.size.x<=0 or rect.size.y<=0:return
	var body:=StaticBody2D.new()
	body.position=rect.get_center()
	var shape:=RectangleShape2D.new()
	shape.size=rect.size
	var col:=CollisionShape2D.new()
	col.shape=shape
	body.add_child(col)
	add_child(body)
	if save_check:obstacles.append(rect)

func _tree(file:String,pos:Vector2,dir:String,factor:float=.85)->void:
	var sprite:=_sprite(file,pos,dir,factor)
	wind_sprites.append(sprite)
	_block(Rect2(pos-Vector2(9,12),Vector2(18,11)))

func _build_scenery()->void:
	ground_props=Node2D.new()
	ground_props.name="RegionUnderfoot"
	add_child(ground_props)
	sorted=Node2D.new()
	sorted.name="RegionFootSorted"
	sorted.y_sort_enabled=true
	add_child(sorted)
	_block(Rect2(-16,0,16,672),false)
	_block(Rect2(960,0,16,672),false)
	_block(Rect2(0,-16,960,16),false)
	_block(Rect2(0,672,960,16),false)
	_sprite("village_gate",Vector2(250,548),VILLAGE,1.0)
	_block(Rect2(217,532,11,16))
	_block(Rect2(271,532,11,16))
	_sprite("village_notice",Vector2(350,530),VILLAGE,.95)
	_targets.append({"id":"exit","pos":EXIT_POS,"name":"返回村庄" if map_id=="tea_hills" else "返回林地","kind":"travel"})
	if map_id=="tea_hills":_tea_scenery()
	else:_creek_scenery()
	var resource_data:Dictionary=TEA_NODES if map_id=="tea_hills" else CREEK_NODES
	for id:String in resource_data:
		var row:Dictionary=resource_data[id]
		var foot:Vector2=row.pos
		var s:=_sprite(row.sprite,foot-Vector2(0,5),row.dir,.68 if id in ["tea_bamboo","tea_stone"] else .95)
		resource_sprites[id]=s
		_targets.append({"id":id,"pos":foot,"name":row.name,"kind":"resource"})
	var discoveries:Dictionary=TEA_DISCOVERIES if map_id=="tea_hills" else CREEK_DISCOVERIES
	for id:String in discoveries:
		var row:Dictionary=discoveries[id]
		_targets.append({"id":id,"pos":row.pos,"name":row.name,"kind":"discover"})

func _tea_scenery()->void:
	# Real slopes: each green retaining lip is solid, except the paths which
	# cut through the bands. Independent tea bushes form orchard rows.
	for cell in terrace_cells:
		var p:=Vector2(cell*TILE)
		_block(Rect2(p+Vector2(0,23),Vector2(32,9)))
		if (cell.x+cell.y)%2==0:
			var foot:=p+Vector2(16,19)
			var s:=_sprite("tea_bush_%d"%posmod(cell.x+cell.y,3),foot,ART,.78)
			wind_sprites.append(s)
	for y in [70,166,262,358,422]:
		for x in [70,118,166,214,262,310,622,670,718,766,814,862]:
			var p:=Vector2(x,y)+Vector2(posmod(x+y,8),0)
			if _distance(p)<35 or p.distance_to(Vector2(125,111))<55 or p.distance_to(Vector2(205,237))<42 or p.distance_to(Vector2(720,217))<42:continue
			var s:=_sprite("tea_bush_%d"%posmod(x+y,3),p,ART,.85)
			wind_sprites.append(s)
			_block(Rect2(p-Vector2(13,9),Vector2(26,8)))
	# Distinct central drying court, tea kiln, hillside pavilion and scenic platform.
	pavilion_sprite=_sprite("tea_pavilion",Vector2(485,146),ART)
	_block(Rect2(438,111,94,34))
	discovery_sprites["tea_pavilion"]=pavilion_sprite
	_sprite("tea_steps",Vector2(485,163),ART,1.0,true)
	_sprite("tea_drying",Vector2(554,258),ART,1.0)
	_block(Rect2(526,230,55,26))
	_sprite("tea_kiln",Vector2(438,305),ART)
	_block(Rect2(410,274,56,29))
	var view:=_sprite("rustic_viewpoint",Vector2(125,90),"res://assets/v11_world/",1.15)
	discovery_sprites["tea_view"]=view
	_block(Rect2(86,56,78,32))
	_sprite("tea_steps",Vector2(125,114),ART,.82,true)
	for p in [Vector2(54,144),Vector2(380,94),Vector2(595,90),Vector2(902,173),Vector2(61,379),Vector2(903,439),Vector2(55,550),Vector2(455,588),Vector2(828,599)]:
		_tree("forest_pine",p,FOREST,.86)
	for p in [Vector2(360,162),Vector2(599,205),Vector2(89,335),Vector2(917,316),Vector2(211,527),Vector2(605,572)]:
		_tree("bamboo",p,OLD,.80)
	for p in [Vector2(391,388),Vector2(577,391),Vector2(870,482),Vector2(399,78),Vector2(67,598),Vector2(942,574)]:
		_sprite("tea_rock",p,ART,.68)
		_block(Rect2(p-Vector2(15,12),Vector2(30,11)))
	for p in [Vector2(298,548),Vector2(385,514),Vector2(541,476),Vector2(594,131),Vector2(866,421),Vector2(104,194),Vector2(250,330),Vector2(111,529),Vector2(188,608),Vector2(705,594)]:
		_sprite("flowers",p,OLD,.80)
	for p in [Vector2(432,204),Vector2(575,318),Vector2(414,364)]:
		_sprite("market_tea_drying",p,"res://assets/v12_world/",.84)

func _creek_scenery()->void:
	# Winding main stream and east ferry inlet; physical banks keep all water
	# impassable except the bridge deck. Water is never a fake painted backdrop.
	for y in SIZE.y:
		var left:=float(STREAM_LEFT[y]*TILE)
		var top:=float(y*TILE)
		var bottom:=top+TILE
		if bottom<=BRIDGE_TOP or top>=BRIDGE_BOTTOM:
			_block(Rect2(left,top,96,TILE))
		else:
			if top<BRIDGE_TOP:_block(Rect2(left,top,96,BRIDGE_TOP-top))
			if bottom>BRIDGE_BOTTOM:_block(Rect2(left,BRIDGE_BOTTOM,96,bottom-BRIDGE_BOTTOM))
		if y>=3 and y<=7:
			var inlet:=float((25 if y in [4,5,6] else 26)*TILE)
			_block(Rect2(inlet,top,960-inlet,TILE))
		if y not in [9,10]:
			_sprite("valley_bank_left",Vector2(left-16,bottom),ART,1.0,true)
			_sprite("valley_bank_right",Vector2(left+112,bottom),ART,1.0,true)
	# Genuine walkable 128px bridge spans the three river cells.
	bridge_sprite=_sprite("valley_bridge",Vector2(496,354),ART,1.0,true)
	discovery_sprites["creek_bridge"]=bridge_sprite
	_block(Rect2(432,296,128,5))
	_block(Rect2(432,341,128,5))
	_sprite("valley_pier",Vector2(818,224),ART,1.0,true)
	boat_sprite=_sprite("valley_boat",Vector2(888,197),ART)
	discovery_sprites["creek_ferry"]=boat_sprite
	_sprite("village_notice",Vector2(771,198),VILLAGE,.80)
	_sprite("tea_steps",Vector2(760,229),ART,.72,true)
	_sprite("village_house",Vector2(733,132),VILLAGE,.88)
	_block(Rect2(686,96,94,34))
	_sprite("well",Vector2(215,205),OLD,.75)
	_block(Rect2(193,179,45,24))
	for p in [Vector2(52,133),Vector2(111,260),Vector2(323,90),Vector2(360,406),Vector2(410,570),Vector2(595,121),Vector2(684,265),Vector2(859,412),Vector2(905,589),Vector2(184,596),Vector2(56,491)]:
		_tree("valley_willow",p,ART,.84)
	for p in [Vector2(84,352),Vector2(287,181),Vector2(74,596),Vector2(651,570),Vector2(881,332),Vector2(838,533)]:
		_tree("forest_bamboo",p,FOREST,.72)
	for p in [Vector2(97,207),Vector2(337,270),Vector2(75,437),Vector2(351,520),Vector2(580,254),Vector2(617,459),Vector2(829,484),Vector2(900,266)]:
		_sprite("valley_rock",p,ART,.70)
		_block(Rect2(p-Vector2(17,13),Vector2(34,12)))
	for y in [47,113,205,269,385,451,528,625]:
		var left:=float(STREAM_LEFT[clampi(int(y/32),0,20)]*32)
		var s:=_sprite("valley_reed",Vector2(left-9,y),ART,.76)
		wind_sprites.append(s)
		_sprite("valley_lily",Vector2(left+45,y+12),ART,.76,true)
	for p in [Vector2(810,266),Vector2(874,261),Vector2(690,514),Vector2(145,511),Vector2(302,615),Vector2(102,146),Vector2(264,269),Vector2(630,168)]:
		_sprite("flowers",p,OLD,.82)
	for p in [Vector2(737,237),Vector2(685,287),Vector2(788,340)]:
		_sprite("market_basket",p,"res://assets/v12_world/",.80)

func _build_player()->void:
	player=CharacterBody2D.new()
	player.name="Player"
	player.position=START
	player.motion_mode=CharacterBody2D.MOTION_MODE_FLOATING
	var shape:=CapsuleShape2D.new()
	shape.radius=6
	shape.height=13
	var col:=CollisionShape2D.new()
	col.shape=shape
	col.position=Vector2(0,-4)
	player.add_child(col)
	player_sprite=AnimatedSprite2D.new()
	player_sprite.centered=false
	player_sprite.offset=Vector2(-32,-59)
	var frames:=SpriteFrames.new()
	frames.remove_animation("default")
	var sheet:=_texture("player",ACTORS)
	var rows:Array[String]=["down","left","right","up"]
	for r in 4:
		for action in ["idle","walk"]:
			var key:String=action+"_"+rows[r]
			frames.add_animation(key)
			frames.set_animation_speed(key,9.0 if action=="walk" else 3.0)
			var cols:Array=[2,3,4,5] if action=="walk" else [0,1]
			for c in cols:
				var tex:=AtlasTexture.new()
				tex.atlas=sheet
				tex.region=Rect2(c*64,r*64,64,64)
				frames.add_frame(key,tex)
	player_sprite.sprite_frames=frames
	player_sprite.play("idle_down")
	player.add_child(player_sprite)
	sorted.add_child(player)
	camera=Camera2D.new()
	camera.limit_left=0
	camera.limit_top=0
	camera.limit_right=960
	camera.limit_bottom=672
	camera.position_smoothing_enabled=false
	camera.enabled=true
	player.add_child(camera)

func _build_routine()->void:
	routine=ROUTINE.new()
	add_child(routine)
	var ids:Array[String]=[]
	ids.assign(["tea_master"] if map_id=="tea_hills" else ["boatman","herbalist"])
	var fallback:Dictionary={"tea_master":Vector2(468,223),"boatman":Vector2(720,314),"herbalist":Vector2(190,235)}
	routine.configure(self,map_id,ids,fallback,obstacles,BOUNDS)
	npc_sprites=routine.sprites
	for id in routine.actors:npc_nodes[id]=routine.actors[id].body
	for entry in routine.entries:
		entry.kind="npc"
		_targets.append(entry)

func _build_hint()->void:
	hint=Label.new()
	hint.name="RegionHint"
	hint.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size",11)
	hint.add_theme_color_override("font_color",Color("#fff2cd"))
	hint.add_theme_color_override("font_outline_color",Color("#493721"))
	hint.add_theme_constant_override("outline_size",4)
	hint.z_index=6
	hint.hide()
	add_child(hint)

func _refresh()->void:
	if Game.current_map!=map_id or not is_inside_tree():return
	if night:night.color=LIGHTING.ambient(Game.minute)
	if Game.has_method("region_nodes"):
		for row:Dictionary in Game.region_nodes(map_id):
			var id:String=str(row.get("id",""))
			if not resource_sprites.has(id):continue
			var used:bool=bool(row.get("gathered",not bool(row.get("available",true))))
			resource_sprites[id].modulate=Color(1,1,1,.45) if used else Color.WHITE
			for entry in _targets:
				if entry.id==id:
					entry.used=used
					entry.name=str(row.get("name",entry.name))
					entry.error=str(row.get("error",""))
	if Game.has_method("region_discoveries"):
		for row:Dictionary in Game.region_discoveries(map_id):
			for entry in _targets:
				if entry.id==str(row.get("id","")):
					entry.discovered=bool(row.get("discovered",false))
					entry.name=str(row.get("name",entry.name))

func _on_day(_day:int)->void:_refresh()

func clamp_position(pos:Vector2)->Vector2:
	if not BOUNDS.grow(-8).has_point(pos):return START
	for rect in obstacles:
		if rect.grow(4).has_point(pos-Vector2(0,4)):return START
	return pos

func _on_loaded()->void:
	if Game.current_map!=map_id:return
	player.position=clamp_position(Game.player_position)
	player.velocity=Vector2.ZERO
	_refresh()

func _active()->bool:
	return Game.active_game and Game.current_map==map_id and not Game.world_frozen

func _nearest()->Dictionary:
	var nearest:Dictionary={}
	var distance:=REACH+.001
	for entry in _targets:
		if not bool(entry.get("available",true)):continue
		var d:=player.position.distance_to(entry.pos)
		if d<=float(entry.get("reach",REACH)) and d<distance:
			nearest=entry
			distance=d
	return nearest

func _update_hint()->void:
	var entry:=_nearest()
	if entry.is_empty():
		target_id=""
		hint.hide()
		return
	target_id=entry.id
	match entry.kind:
		"npc":hint.text=entry.label
		"travel":hint.text="E  "+str(entry.name)
		"discover":hint.text="E  探访 "+str(entry.name)+("（已发现）" if bool(entry.get("discovered",false)) else "")
		_:hint.text="E  "+str(entry.name)+("（今日已采）" if bool(entry.get("used",false)) else ("（"+str(entry.error)+"）" if not str(entry.get("error","")).is_empty() else " · 采集/垂钓"))
	hint.reset_size()
	var inv:=get_global_transform_with_canvas().affine_inverse()
	var lo:=inv*Vector2(5,55)
	var hi:=inv*Vector2(635,310)
	hint.position=Vector2(clampf(player.position.x-hint.size.x*.5,lo.x,hi.x-hint.size.x),clampf(player.position.y+8,lo.y,hi.y))
	hint.show()

func _interact(entry:Dictionary)->void:
	if not _active():return
	if entry.is_empty():
		Game.notice.emit("走近居民、物产或路牌后按 E。")
		return
	if player.position.distance_to(entry.pos)>float(entry.get("reach",REACH)):return
	match entry.kind:
		"travel":request_travel.emit("village" if map_id=="tea_hills" else "forest")
		"npc":request_npc.emit(entry.id)
		"discover":Game.discover(entry.id)
		"resource":Game.gather_region(entry.id)

func _physics_process(delta:float)->void:
	if not Game.active_game or Game.current_map!=map_id:return
	routine.advance(delta)
	if Game.world_frozen:
		player.velocity=Vector2.ZERO
		player_sprite.pause()
		hint.hide()
		return
	var axis:=Input.get_vector("move_left","move_right","move_up","move_down")
	if axis.length_squared()>0:
		axis=axis.normalized()
		direction=("right" if axis.x>0 else "left") if absf(axis.x)>absf(axis.y) else ("down" if axis.y>0 else "up")
	player.velocity=axis*SPEED
	player.move_and_slide()
	if Soundscape.has_method("report_player_motion"):Soundscape.report_player_motion(player.get_real_velocity().length()>5.0,"ground")
	player_sprite.position=player.position.round()-player.position
	camera.position=player.position.round()-player.position
	Game.player_position=player.position
	player_sprite.play(("walk_" if axis.length_squared()>0 else "idle_")+direction)
	_update_hint()

func _process(delta:float)->void:
	if not _active():return
	_clock+=delta
	var center:=camera.get_screen_center_position()
	var area:=Rect2(center-Vector2(420,280),Vector2(840,560))
	for i in wind_sprites.size():
		var sprite:=wind_sprites[i]
		if area.has_point(sprite.position):sprite.rotation=sin(_clock*1.2+i*1.3)*.016
	if map_id=="creek_valley":
		var frame:=int(_clock*2.5)%4
		if frame!=_water_frame:
			_water_frame=frame
			for cell in water_cells:
				if area.has_point(Vector2(cell*TILE)+Vector2(16,16)):
					tiles.set_cell(cell,0,Vector2i(posmod(frame+cell.x+cell.y,4),SIZE.y))
		if is_instance_valid(boat_sprite):boat_sprite.position.y=197+roundf(sin(_clock*1.1)*2.0)

func _unhandled_input(event:InputEvent)->void:
	if not _active():return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_E:
				get_viewport().set_input_as_handled()
				_interact(_nearest())
			KEY_F:
				get_viewport().set_input_as_handled()
				Game.notice.emit("回家井边补水；溪谷山泉仅作风景。")
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		get_viewport().set_input_as_handled()
		var p:Vector2=get_global_transform_with_canvas().affine_inverse()*event.position
		if player.position.distance_to(p)>REACH:Game.notice.emit("离得太远，走近一些。")
		elif Game.selected_item()=="bun":Game.eat_bun()
		else:
			var entry:=_nearest()
			if not entry.is_empty() and p.distance_to(entry.pos)<24:_interact(entry)
