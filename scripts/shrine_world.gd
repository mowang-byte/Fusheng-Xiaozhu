extends Node2D
## Seventh independent map: floral valley, shrine, well, crossing and letter pavilion.
## Story and encounters are entirely Game-owned; this scene only routes nearby inputs.
signal request_travel(map_id:String)
signal request_story
signal request_encounter(id:String)

const TILE:=32
const SIZE:=Vector2i(20,12)
const START:=Vector2(80,289)
const EXIT_POS:=Vector2(80,315)
const STORY_POS:=Vector2(320,177)
const WELL_POS:=Vector2(145,179)
const LETTER_POS:=Vector2(478,179)
const TRAVELER_POS:=Vector2(490,276)
const REACH:=45.0
const SPEED:=98.0
const ART:="res://assets/v09_world/"
const OLD:="res://assets/world/"
const FOREST:="res://assets/v04_world/"
const ACTORS:="res://assets/actors/"
const SHRINE_ACTORS:="res://assets/v09_actors/"
const STREAM_LEFT:=384
const STREAM_RIGHT:=448
const BRIDGE_Y:=236
const BRIDGE_TOP:=208
const BRIDGE_BOTTOM:=256
var map_name:="shrine"
var tiles:TileMapLayer
var sorted:Node2D
var underfoot:Node2D
var player:CharacterBody2D
var player_sprite:AnimatedSprite2D
var direction:="down"
var hint:Label
var hall_sprite:Sprite2D
var stone_sprite:Sprite2D
var well_sprite:Sprite2D
var pavilion_sprite:Sprite2D
var bridge_sprite:Sprite2D
var letter_sprite:Sprite2D
var traveler_sprite:AnimatedSprite2D
var traveler_post:Sprite2D
var traveler_node:Node2D
var traveler_label:Label
var target_id:=""
var night:CanvasModulate
var _textures:Dictionary={}
var _static_obstacles:Array[Rect2]=[]
var _targets:Array[Dictionary]=[]

func _ready()->void:
	name="Shrine"
	_build_ground()
	_build_scenery()
	_build_player()
	_build_traveler()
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
		[Vector2(80,365),Vector2(80,260),23.0],
		[Vector2(80,260),Vector2(145,230),26.0],
		[Vector2(145,230),Vector2(320,236),26.0],
		[Vector2(320,236),Vector2(550,236),24.0],
		[Vector2(145,230),Vector2(145,164),19.0],
		[Vector2(320,236),Vector2(320,131),24.0],
		[Vector2(478,236),Vector2(478,177),19.0],
		[Vector2(490,236),Vector2(490,280),18.0]
	]
	var d:=1000.0
	for seg in segments:
		d=minf(d,p.distance_to(Geometry2D.get_closest_point_to_segment(p,seg[0],seg[1]))-float(seg[2]))
	return d

func _build_ground()->void:
	var atlas:=Image.create(SIZE.x*TILE,SIZE.y*TILE,false,Image.FORMAT_RGBA8)
	var grounds:Array[Image]=[_tile_image("shrine_ground")]
	for id in ["shrine_ground_1","shrine_ground_2","shrine_ground_3"]:
		if ResourceLoader.exists(ART+id+".png"):grounds.append(_tile_image(id))
	var paths:Array[Image]=[_tile_image("shrine_path")]
	for id in ["shrine_path_1","shrine_path_2","shrine_path_3"]:
		if ResourceLoader.exists(ART+id+".png"):paths.append(_tile_image(id))
	var waters:Array[Image]=[_tile_image("shrine_water")]
	for id in ["shrine_water_1","shrine_water_2","shrine_water_3"]:
		if ResourceLoader.exists(ART+id+".png"):waters.append(_tile_image(id))
	for y in SIZE.y:
		for x in SIZE.x:
			var variant:=posmod(x*17+y*7+x*y*3,8)
			var im:=grounds[variant%grounds.size()].duplicate() as Image
			if x>=STREAM_LEFT/TILE and x<STREAM_RIGHT/TILE:im=waters[variant%waters.size()]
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
	tiles.name="ShrineGround"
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
	underfoot.name="ShrineUnderfoot"
	add_child(underfoot)
	sorted=Node2D.new()
	sorted.name="ShrineFootSorted"
	sorted.y_sort_enabled=true
	add_child(sorted)
	_block(Rect2(-14,0,14,384),false)
	_block(Rect2(640,0,14,384),false)
	_block(Rect2(0,-14,640,14),false)
	_block(Rect2(0,338,640,22),false)
	# Continuous physical water barring the entire stream except the true bridge deck.
	_block(Rect2(STREAM_LEFT,0,STREAM_RIGHT-STREAM_LEFT,BRIDGE_TOP))
	_block(Rect2(STREAM_LEFT,BRIDGE_BOTTOM,STREAM_RIGHT-STREAM_LEFT,384-BRIDGE_BOTTOM))
	for y in 12:
		if y*TILE>=BRIDGE_TOP-16 and y*TILE<BRIDGE_BOTTOM:continue
		_sprite("shrine_bank_left",Vector2(STREAM_LEFT,y*TILE+32),underfoot)
		_sprite("shrine_bank_right",Vector2(STREAM_RIGHT,y*TILE+32),underfoot)
	bridge_sprite=_sprite("shrine_bridge",Vector2(416,264),underfoot)
	_sprite("shrine_gate",Vector2(22,326),sorted,Vector2(.94,.94))
	_block(Rect2(48,310,10,12))
	_sprite("shrine_post",Vector2(118,315),sorted,Vector2(.81,.81))
	# Shrines, actual stone foundations and interactable feet below their silhouettes.
	hall_sprite=_sprite("shrine_hall",Vector2(320,134),sorted)
	_block(Rect2(246,96,148,38))
	_sprite("shrine_steps",Vector2(320,158),underfoot)
	stone_sprite=_sprite("shrine_stone",STORY_POS-Vector2(0,5),sorted)
	_block(Rect2(306,155,28,16))
	well_sprite=_sprite("shrine_well",WELL_POS-Vector2(0,8),sorted)
	_block(Rect2(116,145,58,25))
	pavilion_sprite=_sprite("shrine_pavilion",Vector2(509,167),sorted)
	_block(Rect2(463,127,92,38))
	letter_sprite=_sprite("shrine_letter",Vector2(491,169),sorted,Vector2(.85,.85))
	_sprite("shrine_incense",Vector2(357,151),sorted,Vector2(.8,.8))
	_sprite("shrine_stone_lamp",Vector2(268,156),sorted,Vector2(.80,.80))
	_sprite("shrine_stone_lamp",Vector2(369,156),sorted,Vector2(.80,.80))
	_sprite("shrine_stone_lamp",Vector2(464,207),sorted,Vector2(.72,.72))
	_sprite("shrine_stone_lamp",Vector2(368,212),sorted,Vector2(.72,.72))
	# Pine and bamboo frame the outer banks, peach trees mark the footpath.
	for p in [Vector2(35,145),Vector2(102,88),Vector2(206,69),Vector2(587,101),Vector2(610,222),Vector2(28,256),Vector2(279,330),Vector2(599,321)]:
		_sprite("forest_pine",p,sorted,Vector2(.73,.73),FOREST)
		_block(Rect2(p-Vector2(7,10),Vector2(14,9)))
	for p in [Vector2(67,203),Vector2(222,137),Vector2(561,169),Vector2(352,305),Vector2(573,283)]:
		_sprite("forest_bamboo",p,sorted,Vector2(.66,.66),FOREST)
		_block(Rect2(p-Vector2(13,11),Vector2(26,9)))
	for p in [Vector2(185,295),Vector2(247,199),Vector2(552,314)]:
		_sprite("peach_tree",p,sorted,Vector2(.71,.71),OLD)
		_block(Rect2(p-Vector2(7,10),Vector2(14,9)))
	for p in [Vector2(38,180),Vector2(123,104),Vector2(213,183),Vector2(228,312),Vector2(350,191),Vector2(455,92),Vector2(575,202),Vector2(515,319),Vector2(119,330),Vector2(29,287)]:
		_sprite("shrine_fern",p,sorted,Vector2(.8,.8))
	for p in [Vector2(84,155),Vector2(202,106),Vector2(223,279),Vector2(341,279),Vector2(607,277),Vector2(551,209)]:
		_sprite("flowers",p,sorted,Vector2(.69,.69),OLD)
	for p in [Vector2(399,89),Vector2(430,177),Vector2(406,293)]:
		_sprite("shrine_lotus",p,underfoot,Vector2(.77,.77))
	_targets=[
		{"id":"exit","pos":EXIT_POS,"label":"E  返回山庄"},
		{"id":"story","pos":STORY_POS,"label":"E  祠堂石碑"},
		{"id":"spring_water","pos":WELL_POS,"label":"E  山泉赠饮"},
		{"id":"forgotten_letter","pos":LETTER_POS,"label":"E  故人旧信"},
		{"id":"traveler","pos":TRAVELER_POS,"label":"E  落日行旅"}
	]

func _build_traveler()->void:
	traveler_post=_sprite("shrine_post",TRAVELER_POS,sorted,Vector2(.80,.80))
	traveler_node=Node2D.new()
	traveler_node.name="Traveler"
	traveler_node.position=TRAVELER_POS
	traveler_sprite=AnimatedSprite2D.new()
	var frames:=SpriteFrames.new()
	frames.add_animation("idle")
	frames.set_animation_speed("idle",2.4)
	for i in 2:
		var t:=AtlasTexture.new()
		t.atlas=_texture("traveler",SHRINE_ACTORS)
		t.region=Rect2(i*64,0,64,64)
		frames.add_frame("idle",t)
	traveler_sprite.sprite_frames=frames
	traveler_sprite.centered=false
	traveler_sprite.offset=Vector2(-32,-59)
	traveler_node.add_child(traveler_sprite)
	traveler_label=_label(10)
	traveler_label.text="行旅客"
	traveler_label.position=Vector2(20,-15)
	traveler_node.add_child(traveler_label)
	sorted.add_child(traveler_node)
	traveler_sprite.play("idle")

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

func _build_feedback()->void:
	hint=_label()
	hint.z_index=6
	add_child(hint)

func _update_night()->void:
	if not night:return
	night.color=preload("res://scripts/world_lighting.gd").ambient(Game.minute)

func _on_changed()->void:
	if Game.current_map!="shrine" or not is_inside_tree():return
	var traveler_status:Dictionary=Game.encounter_status("traveler")
	var is_active:=bool(traveler_status.get("in_time_window",false))
	traveler_node.visible=is_active
	traveler_post.visible=not is_active
	for entry in _targets:
		var id:String=entry.id
		if not id in ["spring_water","forgotten_letter","traveler"]:continue
		var status:Dictionary=traveler_status if id=="traveler" else Game.encounter_status(id)
		var label_name:String=str(status.get("name",id))
		if id=="forgotten_letter":
			letter_sprite.visible=bool(status.get("in_time_window",false)) and not bool(status.get("claimed",false))
		if bool(status.get("claimed",false)):
			entry.label="E  "+label_name+"（已完成）"
		elif bool(status.get("in_time_window",false)):
			entry.label="E  "+label_name
		else:
			var waiting:Dictionary={"spring_water":"山泉","forgotten_letter":"石亭","traveler":"行旅路牌"}
			entry.label="E  "+str(waiting[id])+"（"+str(status.get("time_text",""))+"）"
	_update_night()

func _on_day(_day:int)->void:_on_changed()

func clamp_position(pos:Vector2)->Vector2:
	if pos.x<0 or pos.x>640 or pos.y<0 or pos.y>338:return START
	for rect in _static_obstacles:
		if rect.grow(5).has_point(pos-Vector2(0,4)):return START
	return pos

func _on_loaded()->void:
	if Game.current_map!="shrine":return
	player.position=clamp_position(Game.player_position)
	player.velocity=Vector2.ZERO
	_on_changed()

func _active()->bool:
	return Game.active_game and Game.current_map=="shrine" and not Game.world_frozen

func _nearest()->Dictionary:
	var closest:Dictionary={}
	var distance:=REACH+.001
	for entry in _targets:
		var d:=player.position.distance_to(entry.pos)
		if d<=REACH and d<distance:
			closest=entry
			distance=d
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
		Game.notice.emit("走近祠堂石碑、泉池、石亭或旅客后按 E。")
		return
	if player.position.distance_to(entry.pos)>REACH:return
	match String(entry.id):
		"exit":request_travel.emit("estate")
		"story":request_story.emit()
		_:request_encounter.emit(entry.id)

func _physics_process(_delta:float)->void:
	if not Game.active_game or Game.current_map!="shrine":return
	if Game.world_frozen:
		player.velocity=Vector2.ZERO
		player_sprite.pause()
		traveler_sprite.pause()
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
	traveler_sprite.play("idle")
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
				Game.notice.emit("山泉奇遇请靠近泉池按 E 查看。")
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
