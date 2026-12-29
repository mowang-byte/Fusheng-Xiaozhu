extends Node2D
## V0.8 estate: fixed, staged hall and facilities on an independent tile map.
## Game alone owns construction, payroll and production. This view mirrors its
## state with independent sprites, deferred colliders and actual E interactions.
signal request_trade
signal request_sleep
signal request_craft(station:String)
signal request_travel(map_id:String)
signal request_npc(npc_id:String)
signal request_coop(id:String)
signal request_business(tab:String)
signal request_festival
signal request_estate

const TILE:=32
const SIZE:=Vector2i(20,12)
const START:=Vector2(80,289)
const EXIT_POS:=Vector2(80,315)
const SHRINE_POS:=Vector2(555,315)
const DEED_POS:=Vector2(320,177)
const STEWARD_POS:=Vector2(365,185)
const HALL_FOOT:=Vector2(320,138)
const REACH:=45.0
const SPEED:=98.0
const ART:="res://assets/v08_world/"
const OLD:="res://assets/world/"
const FOREST:="res://assets/v04_world/"
const ACTORS:="res://assets/actors/"
const ESTATE_ACTORS:="res://assets/v08_actors/"
const FACILITY_IDS:Array[String]=["farm","lumber","coop","mill"]
const FACILITY_NAMES:={"farm":"菜圃","lumber":"木料场","coop":"山庄鸡舍","mill":"木作坊"}
const FACILITY_FOOTS:={"farm":Vector2(140,164),"lumber":Vector2(505,164),"coop":Vector2(183,277),"mill":Vector2(463,277)}
const FACILITY_POS:={"farm":Vector2(140,177),"lumber":Vector2(505,177),"coop":Vector2(183,291),"mill":Vector2(463,291)}
const FACILITY_RECTS:={
	"farm":Rect2(94,126,92,37),
	"lumber":Rect2(462,125,86,38),
	"coop":Rect2(145,241,76,35),
	"mill":Rect2(417,239,92,37)
}
const HALL_RECT:=Rect2(230,99,180,38)
const WATER_START:=[18,18,17,17,18,18,18,18,18,18,18,18]

var map_name:="estate"
var tiles:TileMapLayer
var sorted:Node2D
var underfoot:Node2D
var player:CharacterBody2D
var player_sprite:AnimatedSprite2D
var direction:="down"
var hint:Label
var level_label:Label
var hall_sprite:Sprite2D
var hall_body:StaticBody2D
var facility_sprites:Dictionary={}
var facility_bodies:Dictionary={}
var facility_labels:Dictionary={}
var wall_sprites:Array[Sprite2D]=[]
var wall_bodies:Array[StaticBody2D]=[]
var farm_sprouts:Array[Sprite2D]=[]
var steward_node:Node2D
var steward_sprite:AnimatedSprite2D
var steward_label:Label
var target_id:=""
var night:CanvasModulate
var _textures:Dictionary={}
var _static_obstacles:Array[Rect2]=[]
var _dynamic_obstacles:Array[Rect2]=[]
var _dynamic_nodes:Array[Node]=[]
var _dynamic_bodies:Array[StaticBody2D]=[]
var _refresh_queued:=false
var _built_signature:=""
var _targets:Array[Dictionary]=[]

func _ready()->void:
	name="Estate"
	_build_ground()
	_build_scenery()
	_build_player()
	_build_steward()
	_build_feedback()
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
	# During import only; production resource tests assert the real paths.
	var im:=Image.create(32,32,false,Image.FORMAT_RGBA8)
	im.fill(Color("#8ba15b"))
	var t:=ImageTexture.create_from_image(im)
	_textures[path]=t
	return t

func _tile_image(name:String)->Image:
	var im:=_texture(name).get_image()
	im.convert(Image.FORMAT_RGBA8)
	if im.get_size()!=Vector2i(TILE,TILE):im.resize(TILE,TILE,Image.INTERPOLATE_NEAREST)
	return im

func _path_distance(p:Vector2)->float:
	var segments:=[
		[Vector2(80,365),Vector2(80,267),23.0],
		[Vector2(80,267),Vector2(119,212),24.0],
		[Vector2(119,212),Vector2(320,205),27.0],
		[Vector2(320,205),Vector2(528,212),25.0],
		[Vector2(140,211),Vector2(140,161),19.0],
		[Vector2(320,205),Vector2(320,130),23.0],
		[Vector2(505,212),Vector2(505,163),19.0],
		[Vector2(183,208),Vector2(183,287),19.0],
		[Vector2(463,212),Vector2(463,288),21.0],
		[Vector2(320,205),Vector2(320,331),17.0],
	]
	var d:=1000.0
	for seg in segments:
		d=minf(d,p.distance_to(Geometry2D.get_closest_point_to_segment(p,seg[0],seg[1]))-float(seg[2]))
	return d

func _build_ground()->void:
	var atlas:=Image.create(SIZE.x*TILE,SIZE.y*TILE,false,Image.FORMAT_RGBA8)
	var grounds:Array[Image]=[_tile_image("estate_ground")]
	for id in ["estate_ground_1","estate_ground_2","estate_ground_3"]:
		if ResourceLoader.exists(ART+id+".png"):grounds.append(_tile_image(id))
	var paths:Array[Image]=[_tile_image("estate_path")]
	for id in ["estate_path_1","estate_path_2"]:
		if ResourceLoader.exists(ART+id+".png"):paths.append(_tile_image(id))
	var water:=_tile_image("estate_water")
	for y in SIZE.y:
		for x in SIZE.x:
			var variant:=posmod(x*17+y*7+x*y*3,8)
			var im:=grounds[variant%grounds.size()].duplicate() as Image
			if x>=int(WATER_START[y]):im=water
			else:
				var path:=paths[variant%paths.size()]
				for v in TILE:
					for u in TILE:
						var p:=Vector2(x*TILE+u,y*TILE+v)
						var noise:=2.2*sin(p.x*.19)+1.7*cos(p.y*.17)+1.1*sin((p.x+p.y)*.43)
						if _path_distance(p)+noise<0:im.set_pixel(u,v,path.get_pixel(u,v))
			atlas.blit_rect(im,Rect2i(0,0,TILE,TILE),Vector2i(x*TILE,y*TILE))
	var source:=TileSetAtlasSource.new()
	source.texture=ImageTexture.create_from_image(atlas)
	source.texture_region_size=Vector2i(TILE,TILE)
	for y in SIZE.y:
		for x in SIZE.x:source.create_tile(Vector2i(x,y))
	var tile_set:=TileSet.new()
	tile_set.tile_size=Vector2i(TILE,TILE)
	tile_set.add_source(source,0)
	tiles=TileMapLayer.new()
	tiles.name="EstateGround"
	tiles.tile_set=tile_set
	add_child(tiles)
	for y in SIZE.y:
		for x in SIZE.x:
			var cell:=Vector2i(x,y)
			tiles.set_cell(cell,0,cell)

func _sprite(name:String,foot:Vector2,parent:Node2D,scale_factor:Vector2=Vector2.ONE,dir:String=ART)->Sprite2D:
	var s:=Sprite2D.new()
	s.texture=_texture(name,dir)
	s.centered=false
	s.offset=Vector2(-s.texture.get_width()/2.0,-s.texture.get_height())
	s.position=foot
	s.scale=scale_factor
	parent.add_child(s)
	return s

func _body(rect:Rect2)->StaticBody2D:
	var b:=StaticBody2D.new()
	b.position=rect.get_center()
	var shape:=RectangleShape2D.new()
	shape.size=rect.size
	var col:=CollisionShape2D.new()
	col.shape=shape
	b.add_child(col)
	add_child(b)
	return b

func _block(rect:Rect2,save_check:bool=true)->void:
	_body(rect)
	if save_check:_static_obstacles.append(rect)

func _dyn_block(rect:Rect2)->StaticBody2D:
	var b:=_body(rect)
	_dynamic_bodies.append(b)
	_dynamic_obstacles.append(rect)
	return b

func _label(font_size:int=11)->Label:
	var label:=Label.new()
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_color",Color("#fff2d0"))
	label.add_theme_color_override("font_outline_color",Color("#463421"))
	label.add_theme_constant_override("outline_size",4)
	return label

func _build_scenery()->void:
	underfoot=Node2D.new()
	underfoot.name="EstateUnderfoot"
	add_child(underfoot)
	sorted=Node2D.new()
	sorted.name="EstateFootSorted"
	sorted.y_sort_enabled=true
	add_child(sorted)
	_block(Rect2(-14,0,14,384),false)
	_block(Rect2(640,0,14,384),false)
	_block(Rect2(0,-14,640,14),false)
	_block(Rect2(0,338,640,22),false)
	for y in SIZE.y:
		_block(Rect2(int(WATER_START[y])*TILE,y*TILE,(SIZE.x-int(WATER_START[y]))*TILE,TILE))
	# Return gate, route post and deed board do not obstruct the grand central lane.
	_sprite("estate_gate",Vector2(20,324),sorted,Vector2(.90,.90))
	_block(Rect2(52,308,10,13))
	_sprite("estate_post",Vector2(120,315),sorted,Vector2(.80,.80))
	_sprite("estate_post",Vector2(320,174),sorted)
	_targets.append({"id":"exit","pos":EXIT_POS,"label":"E  返回林地"})
	_sprite("shrine_post",SHRINE_POS,sorted,Vector2(.82,.82),"res://assets/v09_world/")
	_targets.append({"id":"shrine","pos":SHRINE_POS,"label":"E  前往古渡祠"})
	_targets.append({"id":"deed","pos":DEED_POS,"label":"E  山庄地契"})
	for id:String in FACILITY_IDS:
		_targets.append({"id":id,"pos":FACILITY_POS[id],"label":"E  管理"+str(FACILITY_NAMES[id])})
	# Seasonal trees are the existing independent old art, never baked ground.
	for p in [Vector2(28,145),Vector2(85,67),Vector2(205,63),Vector2(425,69),Vector2(543,97),Vector2(42,251),Vector2(255,322),Vector2(385,327),Vector2(537,281)]:
		_sprite("forest_pine",p,sorted,Vector2(.73,.73),FOREST)
		_block(Rect2(p-Vector2(7,10),Vector2(14,9)))
	for p in [Vector2(54,211),Vector2(224,102),Vector2(449,103),Vector2(556,270)]:
		_sprite("forest_bamboo",p,sorted,Vector2(.62,.62),FOREST)
		_block(Rect2(p-Vector2(13,11),Vector2(26,9)))
	for p in [Vector2(104,98),Vector2(198,188),Vector2(251,249),Vector2(369,252),Vector2(441,191),Vector2(544,222),Vector2(29,287),Vector2(119,329)]:
		_sprite("forest_shrub",p,sorted,Vector2(.70,.70),FOREST)
	for p in [Vector2(34,176),Vector2(213,310),Vector2(407,311),Vector2(556,182),Vector2(554,316)]:
		_sprite("estate_stone",p,sorted,Vector2(.64,.64))
	for p in [Vector2(60,108),Vector2(195,98),Vector2(241,313),Vector2(397,310),Vector2(537,239),Vector2(606,79),Vector2(97,251)]:
		_sprite("flowers",p,sorted,Vector2(.74,.74),OLD)
	# A few humble supplies make the unclaimed estate feel like a real place.
	_sprite("barrel",Vector2(79,180),sorted,Vector2(.67,.67),OLD)
	_sprite("jar",Vector2(557,183),sorted,Vector2(.68,.68),OLD)

func _build_player()->void:
	player=CharacterBody2D.new()
	player.name="Player"
	player.motion_mode=CharacterBody2D.MOTION_MODE_FLOATING
	player.position=START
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
			var key:=action+"_"+rows[y]
			frames.add_animation(key)
			frames.set_animation_speed(key,9.0 if action=="walk" else 3.0)
			var columns:Array=[0,1] if action=="idle" else [2,3,4,5]
			for x in columns:
				var tex:=AtlasTexture.new()
				tex.atlas=sheet
				tex.region=Rect2(x*64,y*64,64,64)
				frames.add_frame(key,tex)
	player_sprite.sprite_frames=frames
	player_sprite.centered=false
	player_sprite.offset=Vector2(-32,-59)
	player_sprite.play("idle_down")
	player.add_child(player_sprite)
	sorted.add_child(player)
	var camera:=Camera2D.new()
	camera.limit_left=0
	camera.limit_top=0
	camera.limit_right=640
	camera.limit_bottom=360
	camera.enabled=true
	player.add_child(camera)

func _build_steward()->void:
	steward_node=Node2D.new()
	steward_node.name="StewardZhou"
	steward_node.position=STEWARD_POS
	steward_sprite=AnimatedSprite2D.new()
	var frames:=SpriteFrames.new()
	frames.remove_animation("default")
	var sheet:=_texture("zhou",ESTATE_ACTORS)
	var directions:Array[String]=["down","left","right","up"]
	for y in directions.size():
		var key:=directions[y]
		frames.add_animation(key)
		frames.set_animation_speed(key,2.7)
		for x in 2:
			var tex:=AtlasTexture.new()
			tex.atlas=sheet
			tex.region=Rect2(x*64,y*64,64,64)
			frames.add_frame(key,tex)
	steward_sprite.sprite_frames=frames
	steward_sprite.centered=false
	steward_sprite.offset=Vector2(-32,-59)
	steward_sprite.play("down")
	steward_node.add_child(steward_sprite)
	steward_label=_label(10)
	steward_label.text="管事老周"
	steward_label.position=Vector2(21,-21)
	steward_label.size=Vector2(80,14)
	steward_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
	steward_label.z_index=3
	steward_node.add_child(steward_label)
	sorted.add_child(steward_node)
	steward_node.hide()

func _build_feedback()->void:
	hint=_label()
	hint.z_index=6
	add_child(hint)
	level_label=_label(12)
	level_label.position=Vector2(225,97)
	level_label.size=Vector2(190,17)
	level_label.z_index=3
	add_child(level_label)

func _signature()->String:
	var state:Dictionary=Game.estate
	return JSON.stringify([state.get("level",0),state.get("facilities",{}),state.get("enabled",{}),state.get("farm_planted",false)])

func _clear_dynamic()->void:
	for node in _dynamic_nodes:
		if is_instance_valid(node):
			if node.get_parent()!=null:node.get_parent().remove_child(node)
			node.queue_free()
	for body in _dynamic_bodies:
		if is_instance_valid(body):
			if body.get_parent()!=null:body.get_parent().remove_child(body)
			body.queue_free()
	_dynamic_nodes.clear()
	_dynamic_bodies.clear()
	_dynamic_obstacles.clear()
	facility_sprites.clear()
	facility_bodies.clear()
	facility_labels.clear()
	wall_sprites.clear()
	wall_bodies.clear()
	farm_sprouts.clear()
	hall_sprite=null
	hall_body=null

func _dynamic_sprite(name:String,foot:Vector2,parent:Node2D,scale_factor:Vector2=Vector2.ONE,dir:String=ART)->Sprite2D:
	var s:=_sprite(name,foot,parent,scale_factor,dir)
	_dynamic_nodes.append(s)
	return s

func _facility_label(id:String,built:bool,enabled:bool)->void:
	var foot:Vector2=FACILITY_FOOTS[id]
	var l:=_label(10)
	l.position=foot+Vector2(-75,4)
	l.size=Vector2(150,14)
	l.z_index=3
	var desc:=""
	if not built:desc="待建"
	elif not enabled:desc="停工"
	elif id=="farm" and bool(Game.estate.get("farm_planted",false)):desc="已播种"
	else:desc="启用"
	l.text=str(FACILITY_NAMES[id])+" · "+desc
	add_child(l)
	facility_labels[id]=l
	_dynamic_nodes.append(l)

func _build_walls(level:int)->void:
	var points:Array[Vector2]=[]
	if level>=1:points.append_array([Vector2(35,85),Vector2(99,85),Vector2(514,85)])
	if level>=2:points.append_array([Vector2(163,85),Vector2(450,85)])
	if level>=3:points.append_array([Vector2(189,331),Vector2(453,331)])
	for p in points:
		var s:=_dynamic_sprite("estate_wall",p,sorted)
		wall_sprites.append(s)
		wall_bodies.append(_dyn_block(Rect2(p-Vector2(29,7),Vector2(58,7))))

func _rebuild_estate()->void:
	_refresh_queued=false
	if not is_inside_tree() or Game.current_map!="estate":return
	var signature:=_signature()
	if signature==_built_signature:return
	var previous_rects:Array[Rect2]=_dynamic_obstacles.duplicate()
	var initial_build:=_built_signature.is_empty()
	_clear_dynamic()
	var state:Dictionary=Game.estate
	var level:=int(state.get("level",0))
	if level==0:
		hall_sprite=_dynamic_sprite("estate_plot",HALL_FOOT,underfoot,Vector2(2.6,1.55))
	else:
		hall_sprite=_dynamic_sprite("estate_hall_%d"%level,HALL_FOOT,sorted)
		hall_body=_dyn_block(HALL_RECT)
	_build_walls(level)
	var built:Dictionary=state.get("facilities",{})
	var enabled:Dictionary=state.get("enabled",{})
	for id:String in FACILITY_IDS:
		var exists:bool=built.get(id,false)
		var is_enabled:bool=enabled.get(id,false)
		var foot:Vector2=FACILITY_FOOTS[id]
		var sprite:Sprite2D
		if exists:
			var planted_art:=id=="farm" and bool(state.get("farm_planted",false)) and ResourceLoader.exists(ART+"estate_farm_planted.png")
			sprite=_dynamic_sprite("estate_farm_planted" if planted_art else "estate_"+id,foot,sorted)
			facility_bodies[id]=_dyn_block(FACILITY_RECTS[id])
			if not is_enabled:sprite.modulate=Color(.76,.77,.74,1)
			if id=="farm" and bool(state.get("farm_planted",false)) and not planted_art:
				for offsets in [Vector2(-25,-14),Vector2(-6,-14),Vector2(15,-14),Vector2(28,-14)]:
					var sprout:=_dynamic_sprite("sapling",foot+offsets,sorted,Vector2(.54,.54),OLD)
					sprout.z_index=1
					farm_sprouts.append(sprout)
		else:
			sprite=_dynamic_sprite("estate_plot",foot,underfoot,Vector2(1.2,.86))
		facility_sprites[id]=sprite
		_facility_label(id,exists,is_enabled)
	_built_signature=signature
	# A newly built footprint can cover a fixture/player standing in its site while
	# the modal was opened. Move only an overlapping player to the nearest safe
	# foot position; legal saved positions and old map geometry remain unchanged.
	if not initial_build:
		var added:Array[Rect2]=[]
		for rect in _dynamic_obstacles:
			if rect not in previous_rects:added.append(rect)
		_resolve_new_overlap(added)
	_refresh_labels()

func _blocked_foot(pos:Vector2)->bool:
	var bounds:=Rect2(pos+Vector2(-7,-11),Vector2(14,14))
	for rect in _static_obstacles:
		if bounds.intersects(rect):return true
	for rect in _dynamic_obstacles:
		if bounds.intersects(rect):return true
	return false

func _resolve_new_overlap(added:Array[Rect2])->void:
	if not is_instance_valid(player) or added.is_empty():return
	var overlapped:=false
	var bounds:=Rect2(player.position+Vector2(-7,-11),Vector2(14,14))
	for rect in added:
		if bounds.intersects(rect):overlapped=true;break
	if not overlapped:return
	var previous:=player.position
	var best:=START
	var distance:=1000.0
	for radius in [16.0,32.0,48.0,64.0,80.0]:
		for j in 16:
			var p:Vector2=previous+Vector2.from_angle(float(j)*TAU/16.0)*float(radius)
			if p.x<8 or p.x>632 or p.y<8 or p.y>332 or _blocked_foot(p):continue
			var d:float=p.distance_to(previous)
			if d<distance:
				best=p
				distance=d
		if distance<1000:break
	player.position=best
	player.velocity=Vector2.ZERO
	Game.player_position=best

func _queue_rebuild()->void:
	if _refresh_queued or not is_inside_tree() or Game.current_map!="estate":return
	if _signature()==_built_signature:return
	_refresh_queued=true
	call_deferred("_rebuild_estate")

func _refresh_labels()->void:
	var state:Dictionary=Game.estate
	var level:=int(state.get("level",0))
	var hired:bool=state.get("steward",false)
	level_label.text="未置办山庄 · E 地契" if level==0 else "山庄 · %d 级"%level
	steward_node.visible=hired
	if hired:
		steward_label.text="管事老周"

func _update_night()->void:
	if not night:return
	night.color=preload("res://scripts/world_lighting.gd").ambient(Game.minute)

func _on_changed()->void:
	if Game.current_map!="estate" or not is_inside_tree():return
	_refresh_labels()
	_update_night()
	_queue_rebuild()

func _on_day(_day:int)->void:_on_changed()

func clamp_position(pos:Vector2)->Vector2:
	if pos.x<0 or pos.x>640 or pos.y<0 or pos.y>338:return START
	for rect in _static_obstacles:
		if rect.has_point(pos):return START
	# Dynamic footprint state is known before the visual rebuild.
	var state:Dictionary=Game.estate
	if int(state.get("level",0))>0 and HALL_RECT.has_point(pos):return START
	for id:String in FACILITY_IDS:
		if bool(state.get("facilities",{}).get(id,false)) and FACILITY_RECTS[id].has_point(pos):return START
	return pos

func _on_loaded()->void:
	if Game.current_map!="estate":return
	player.position=clamp_position(Game.player_position)
	player.velocity=Vector2.ZERO
	_on_changed()

func _active()->bool:
	return Game.active_game and Game.current_map=="estate" and not Game.world_frozen

func _nearest()->Dictionary:
	var closest:Dictionary={}
	var distance:=REACH+.001
	for entry in _targets:
		var d:=player.position.distance_to(entry.pos)
		if d<=REACH and d<distance:
			closest=entry
			distance=d
	if bool(Game.estate.get("steward",false)):
		var d:=player.position.distance_to(STEWARD_POS)
		if d<=REACH and d<distance:
			closest={"id":"steward","pos":STEWARD_POS,"label":"E  管事老周"}
	return closest

func _update_hint()->void:
	var entry:=_nearest()
	if entry.is_empty():
		target_id=""
		hint.hide()
	else:
		target_id=entry.id
		hint.text=entry.label
		hint.reset_size()
		var p:=player.position+Vector2(-hint.size.x*.5,8)
		hint.position=Vector2(clampf(p.x,4,636-hint.size.x),clampf(p.y,55,309))
		hint.show()

func _interact(entry:Dictionary)->void:
	if not _active():return
	if entry.is_empty():
		Game.notice.emit("靠近地契台、管事或设施后按 E。")
		return
	if player.position.distance_to(entry.pos)>REACH:
		Game.notice.emit("请走近一点。")
		return
	if entry.id=="exit":request_travel.emit("forest")
	elif entry.id=="shrine":request_travel.emit("shrine")
	else:request_estate.emit()

func _physics_process(_delta:float)->void:
	if not Game.active_game or Game.current_map!="estate":return
	if Game.world_frozen:
		player.velocity=Vector2.ZERO
		player_sprite.pause()
		steward_sprite.pause()
		hint.hide()
		return
	var axis:=Input.get_vector("move_left","move_right","move_up","move_down")
	if axis.length_squared()>0:
		axis=axis.normalized()
		if absf(axis.x)>absf(axis.y):direction="right" if axis.x>0 else "left"
		else:direction="down" if axis.y>0 else "up"
	player.velocity=axis*SPEED
	player.move_and_slide()
	if Soundscape.has_method("report_player_motion"):Soundscape.report_player_motion(player.get_real_velocity().length()>5.0,"stone")
	player_sprite.position=player.position.round()-player.position
	Game.player_position=player.position
	player_sprite.play(("walk_" if axis.length_squared()>0 else "idle_")+direction)
	steward_sprite.play("down")
	_update_hint()

func _unhandled_input(event:InputEvent)->void:
	if not _active():return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_E:
				get_viewport().set_input_as_handled()
				_interact(_nearest())
			KEY_F:
				get_viewport().set_input_as_handled()
				Game.notice.emit("山庄暂未设水井，回家补水。")
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		get_viewport().set_input_as_handled()
		var p:Vector2=get_global_transform_with_canvas().affine_inverse()*event.position
		if player.position.distance_to(p)>REACH:
			Game.notice.emit("离得太远，走近一些。")
		elif Game.selected_item()=="bun":
			Game.eat_bun()
		elif Game.selected_item()=="fish":
			Game.notice.emit("生鱼不能直接吃，回家去灶台烹饪。")
		else:
			var entry:=_nearest()
			if not entry.is_empty() and p.distance_to(entry.pos)<24:_interact(entry)
			else:Game.notice.emit("靠近山庄设施按 E。")
