extends Node2D
## V0.3 independent village. All structures, pavement and NPCs are authored
## sprites/tiles, not a flattened backdrop. Foot sorting and physics use world coordinates.
signal request_trade
signal request_sleep
signal request_craft(station: String)
signal request_travel(map_id: String)
signal request_npc(npc_id: String)
signal request_festival
signal request_story
signal request_market
signal request_village_shop

const ROUTINE:=preload("res://scripts/npc_routine.gd")
const EXPANSION:=preload("res://scripts/world_expansion.gd")
const TILE := 32
const SIZE := Vector2i(20,12)
const REACH := 45.0
const SPEED := 98.0
const START := Vector2(80,289)
const EXIT_POS := Vector2(80,315)
const FOREST_SIGN_POS := Vector2(625,237)
const SHOP_SIGN_POS := Vector2(318,121)
const FESTIVAL_POS := Vector2(334,167)
const TEA_SIGN_POS:=Vector2(610,-85)
const SHOP_COUNTER_POS:=Vector2(110,180)
const MARKET_POS:=Vector2(741,382)
const STORY_POS:=Vector2(450,265)
const STORY_ART:="res://assets/v09_actors/"
const FESTIVAL_REACH := 20.0
const FESTIVAL_ART := "res://assets/v07_world/"
const ART := "res://assets/v03_world/"
const OLD := "res://assets/world/"
const DECOR := "res://assets/decor/"
const ACTORS := "res://assets/actors/"
const NPC_ART := "res://assets/v03_npcs/"
const NPC_POS := {
	"lin": Vector2(144,194),
	"lu": Vector2(474,196),
	"yue": Vector2(315,262)
}
const NPC_NAMES := {"lin":"林婶","lu":"陆木匠","yue":"阿月"}

var expansion:Node2D
var camera:Camera2D
var tiles: TileMapLayer
var sorted: Node2D
var player: CharacterBody2D
var player_sprite: AnimatedSprite2D
var npc_sprites: Dictionary = {}
var npc_nodes:Dictionary={}
var routine:Node2D
var direction := "down"
var hint: Label
var target_id := ""
var night: CanvasModulate
var lamp_glows: Array[Sprite2D] = []
var festival_decor: Array[Sprite2D] = []
var obstacles: Array[Rect2] = []
var _textures: Dictionary = {}
var _interactables: Array[Dictionary] = []
var _frozen_before := false

func _ready() -> void:
	name="Village"
	_build_ground()
	_build_town()
	_build_expansion()
	_build_player()
	_build_npcs()
	_build_hint()
	night=CanvasModulate.new()
	add_child(night)
	Game.changed.connect(_refresh_lighting)
	Game.loaded.connect(_on_loaded)
	Game.day_started.connect(_on_day)
	_on_loaded()

func _texture(name: String, directory: String=ART) -> Texture2D:
	var path:=directory+name+".png"
	if _textures.has(path):
		return _textures[path]
	if ResourceLoader.exists(path):
		var t:=load(path) as Texture2D
		_textures[path]=t
		return t
	# Interim editor fallback only; all required textures are validated in asset tests.
	var img:=Image.create(32,32,false,Image.FORMAT_RGBA8)
	img.fill(Color("#7f9854") if name=="village_ground" else Color("#b69a73"))
	var t:=ImageTexture.create_from_image(img)
	_textures[path]=t
	return t

func _ground_distance(p: Vector2) -> float:
	# Broad stone-paved town square, curved entrance and narrow side lanes.
	var segments := [
		[Vector2(80,367),Vector2(80,265),24.0],
		[Vector2(80,265),Vector2(127,224),26.0],
		[Vector2(127,224),Vector2(286,221),31.0],
		[Vector2(286,221),Vector2(458,218),34.0],
		[Vector2(458,218),Vector2(640,242),28.0],
		[Vector2(144,224),Vector2(144,162),22.0],
		[Vector2(474,218),Vector2(474,166),22.0],
		[Vector2(312,221),Vector2(312,112),21.0],
		[Vector2(312,221),Vector2(315,281),20.0],
		[Vector2(585,235),Vector2(590,164),16.0]
	]
	var d:=1000.0
	for seg in segments:
		d=minf(d,p.distance_to(Geometry2D.get_closest_point_to_segment(p,seg[0],seg[1]))-float(seg[2]))
	return d

func _build_ground() -> void:
	# TileMapLayer assembled from the separately authored 32px ground tiles.
	var atlas:=Image.create(SIZE.x*TILE,SIZE.y*TILE,false,Image.FORMAT_RGBA8)
	var village_ground:=_texture("village_ground").get_image()
	var stone_ground:=_texture("ground_stone").get_image()
	var stone_variants:Array[Image]=[stone_ground]
	village_ground.convert(Image.FORMAT_RGBA8)
	stone_ground.convert(Image.FORMAT_RGBA8)
	if village_ground.get_size()!=Vector2i(TILE,TILE): village_ground.resize(TILE,TILE,Image.INTERPOLATE_NEAREST)
	if stone_ground.get_size()!=Vector2i(TILE,TILE): stone_ground.resize(TILE,TILE,Image.INTERPOLATE_NEAREST)
	for id in ["ground_stone_1","ground_stone_2"]:
		if ResourceLoader.exists(ART+id+".png"):
			var paver:=_texture(id).get_image()
			paver.convert(Image.FORMAT_RGBA8)
			if paver.get_size()==Vector2i(TILE,TILE): stone_variants.append(paver)
	var alternate: Array[Image] = []
	for i in 4:
		var im:=_texture("grass_%d"%i,OLD).get_image()
		im.convert(Image.FORMAT_RGBA8)
		alternate.append(im)
	for y in SIZE.y:
		for x in SIZE.x:
			var variation:=posmod(x*19+y*7+x*y*3,4)
			var patch:=village_ground.duplicate() as Image
			if variation==0:
				patch=alternate[variation].duplicate() as Image
			for v in TILE:
				for u in TILE:
					var p:=Vector2(x*TILE+u,y*TILE+v)
					var noise:=2.2*sin(p.x*.20)+1.9*cos(p.y*.18)+0.8*sin((p.x+p.y)*.5)
					if _ground_distance(p)+noise<0.0:
						patch.set_pixel(u,v,stone_variants[variation%stone_variants.size()].get_pixel(u,v))
			atlas.blit_rect(patch,Rect2i(0,0,TILE,TILE),Vector2i(x*TILE,y*TILE))
	var source:=TileSetAtlasSource.new()
	source.texture=ImageTexture.create_from_image(atlas)
	source.texture_region_size=Vector2i(TILE,TILE)
	for y in SIZE.y:
		for x in SIZE.x:
			source.create_tile(Vector2i(x,y))
	var set:=TileSet.new()
	set.tile_size=Vector2i(TILE,TILE)
	set.add_source(source,0)
	tiles=TileMapLayer.new()
	tiles.name="VillageGround"
	tiles.tile_set=set
	add_child(tiles)
	for y in SIZE.y:
		for x in SIZE.x:
			var cell:=Vector2i(x,y)
			tiles.set_cell(cell,0,cell)

func _sprite(name: String,position: Vector2,parent:Node2D,scale_factor: Vector2=Vector2.ONE,directory: String=ART) -> Sprite2D:
	var s:=Sprite2D.new()
	s.texture=_texture(name,directory)
	s.centered=false
	s.offset=Vector2(-s.texture.get_width()/2.0,-s.texture.get_height())
	s.position=position
	s.scale=scale_factor
	parent.add_child(s)
	return s

func _block(rect: Rect2, save_check: bool=true) -> void:
	var body:=StaticBody2D.new()
	body.position=rect.get_center()
	var col:=CollisionShape2D.new()
	var shape:=RectangleShape2D.new()
	shape.size=rect.size
	col.shape=shape
	body.add_child(col)
	add_child(body)
	if save_check:
		obstacles.append(rect)

func _building(sprite_name: String,foot:Vector2,scale_factor:Vector2,base:Rect2) -> void:
	_sprite(sprite_name,foot,sorted,scale_factor)
	_block(base)

func _glow_texture() -> Texture2D:
	var im:=Image.create(48,48,false,Image.FORMAT_RGBA8)
	for y in 48:
		for x in 48:
			var a:=maxf(0.0,1.0-Vector2(x-24,y-24).length()/23.0)
			im.set_pixel(x,y,Color(1.0,.65,.30,a*a*.65))
	return ImageTexture.create_from_image(im)

func _lantern(pos:Vector2)->void:
	_sprite("village_lantern",pos,sorted,Vector2(.82,.82))
	var s:=Sprite2D.new()
	s.texture=_glow_texture()
	s.position=pos-Vector2(0,14)
	s.modulate=Color(1,.65,.30,0.0)
	s.z_index=3
	var material_add:=CanvasItemMaterial.new()
	material_add.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD
	s.material=material_add
	add_child(s)
	lamp_glows.append(s)

func _build_town()->void:
	sorted=Node2D.new()
	sorted.name="VillageFootSorted"
	sorted.y_sort_enabled=true
	add_child(sorted)

	# Houses: solid lower walls/foundations, open street and doorway approaches.
	_building("village_shop",Vector2(145,170),Vector2(1.12,1.05),Rect2(60,110,172,53))
	_building("village_carpenter",Vector2(471,171),Vector2(1.10,1.05),Rect2(390,111,163,55))
	_building("village_house",Vector2(303,104),Vector2(.90,.90),Rect2(255,56,96,41))
	_building("village_house",Vector2(593,151),Vector2(.86,.87),Rect2(544,108,95,38))
	# Separate lane furniture and entrance sign. Gate column bases only, never a full wall.
	_sprite("village_gate",Vector2(20,324),sorted,Vector2(.96,.96))
	_block(Rect2(46,311,9,12))
	_sprite("village_notice",Vector2(120,315),sorted,Vector2(.88,.88))
	_interactables.append({"id":"exit","pos":EXIT_POS,"label":"E  返回家园"})
	_sprite("village_notice",FESTIVAL_POS,sorted,Vector2(.90,.90))
	_interactables.append({"id":"festival","pos":FESTIVAL_POS,"label":"E  村节公告","reach":FESTIVAL_REACH})
	_build_festival_decor()
	_sprite("shop_sign",Vector2(340,132),sorted,Vector2(.85,.85),"res://assets/v06_world/")
	_interactables.append({"id":"shop","pos":SHOP_SIGN_POS,"label":"E  前往小筑商铺"})
	_sprite("village_notice",Vector2(582,211),sorted,Vector2(.68,.68))
	_sprite("village_notice",Vector2(616,237),sorted,Vector2(.84,.84))
	_interactables.append({"id":"forest","pos":FOREST_SIGN_POS,"label":"E  前往林地"})
	# Warm red lanterns at the shop and workshop; their glow appears after dusk.
	_lantern(Vector2(95,145))
	_lantern(Vector2(193,145))
	_lantern(Vector2(425,145))
	_lantern(Vector2(510,145))
	# Individual vegetation/props from the previous courtyard asset library.
	for p in [Vector2(23,145),Vector2(240,89),Vector2(369,94),Vector2(615,295),Vector2(194,310)]:
		_sprite("peach_tree",p,sorted,Vector2(.70,.70),OLD)
		_block(Rect2(p-Vector2(6,10),Vector2(12,9)))
	for p in [Vector2(27,231),Vector2(403,294),Vector2(547,307)]:
		_sprite("bamboo",p,sorted,Vector2(.66,.66),OLD)
		_block(Rect2(p-Vector2(15,12),Vector2(30,9)))
	for p in [Vector2(233,187),Vector2(551,187),Vector2(251,297),Vector2(340,294),Vector2(392,305),Vector2(13,272),Vector2(611,205),Vector2(380,63),Vector2(218,132)]:
		_sprite("shrub",p,sorted,Vector2(.76,.76),DECOR)
	for p in [Vector2(44,188),Vector2(245,225),Vector2(587,282),Vector2(430,278),Vector2(196,300),Vector2(255,321),Vector2(354,325),Vector2(506,274),Vector2(31,275),Vector2(606,315)]:
		_sprite("yellow_flowers",p,sorted,Vector2(.75,.75),DECOR)
	for p in [Vector2(63,169),Vector2(220,171),Vector2(391,178),Vector2(554,174)]:
		_sprite("barrel",p,sorted,Vector2(.70,.70),OLD)
	_sprite("drying_rack",Vector2(550,198),sorted,Vector2(.70,.70),DECOR)
	_sprite("clay_pot",Vector2(225,173),sorted,Vector2(.72,.72),DECOR)
	for p in [Vector2(210,332),Vector2(274,332),Vector2(338,332),Vector2(418,332),Vector2(482,332)]:
		_sprite("fence_h",p,sorted,Vector2(.75,.65),OLD)
	for p in [Vector2(254,258),Vector2(274,278),Vector2(365,320)]:
		_sprite("flowers",p,sorted,Vector2(.85,.85),OLD)
	# Public herb garden, decorative in this version (daily collection remains at home).
	for p in [Vector2(286,286),Vector2(310,312),Vector2(352,303)]:
		_sprite("herb",p,sorted,Vector2(.66,.66),"res://assets/v02_world/")


func _build_festival_decor()->void:
	for p in [Vector2(245,173),Vector2(380,176)]:
		var banner:=_sprite("festival_banner",p,sorted,Vector2(.85,.85),FESTIVAL_ART)
		banner.hide()
		festival_decor.append(banner)
	for p in [Vector2(240,200),Vector2(385,201),Vector2(340,186)]:
		var lantern:=_sprite("festival_lantern",p,sorted,Vector2(.84,.84),FESTIVAL_ART)
		lantern.hide()
		festival_decor.append(lantern)

func _refresh_festival()->void:
	if Game.current_map!="village":return
	var status:Dictionary=Game.festival_status()
	var active:bool=status.get("active",false)
	for decor in festival_decor:
		decor.visible=active
	for target in _interactables:
		if target.id=="festival":
			target.label="E  "+str(status.get("name","村节")) if active else "E  村节公告"

func _build_npcs()->void:
	routine=ROUTINE.new()
	add_child(routine)
	var all_blocks:Array[Rect2]=obstacles.duplicate()
	all_blocks.append_array(expansion.obstacles)
	var fallback:Dictionary=NPC_POS.duplicate()
	fallback["storyteller"]=STORY_POS
	var ids:Array[String]=["lin","lu","yue","storyteller"]
	routine.configure(self,"village",ids,fallback,all_blocks,expansion.BOUNDS)
	npc_sprites=routine.sprites
	for id in routine.actors:npc_nodes[id]=routine.actors[id].body
	_interactables.append_array(routine.entries)

func _build_expansion()->void:
	expansion=EXPANSION.new()
	add_child(expansion)
	move_child(expansion,tiles.get_index()+1)
	expansion.configure(self,"village")
	_interactables.append(EXPANSION.DISCOVERIES.village.duplicate())
	_interactables.append({"id":"market_board","pos":MARKET_POS,"label":"E  市集行商 · 价格与供货契约","reach":40.0})
	_sprite("village_notice",TEA_SIGN_POS,sorted,Vector2(.93,.93))
	_interactables.append({"id":"tea_hills","pos":TEA_SIGN_POS,"label":"E  前往茶山"})
	_sprite("village_goods",SHOP_COUNTER_POS-Vector2(0,5),sorted,Vector2(.70,.70))
	_interactables.append({"id":"village_shop","pos":SHOP_COUNTER_POS,"label":"E  林婶杂货铺","reach":24.0})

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
	var sheet:=_texture("player",ACTORS)
	frames.remove_animation("default")
	var rows: Array[String]=["down","left","right","up"]
	for row in rows.size():
		for action: String in ["idle","walk"]:
			var animation:=action+"_"+rows[row]
			frames.add_animation(animation)
			frames.set_animation_speed(animation,9.0 if action=="walk" else 3.0)
			var cols: Array = [0,1] if action=="idle" else [2,3,4,5]
			for i in cols:
				var t:=AtlasTexture.new()
				t.atlas=sheet
				t.region=Rect2(i*64,row*64,64,64)
				frames.add_frame(animation,t)
	player_sprite.sprite_frames=frames
	player_sprite.centered=false
	player_sprite.offset=Vector2(-32,-59)
	player_sprite.play("idle_down")
	player.add_child(player_sprite)
	sorted.add_child(player)
	camera=Camera2D.new()
	expansion.camera_limits(camera)
	camera.enabled=true
	player.add_child(camera)

func _build_hint()->void:
	hint=Label.new()
	hint.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size",11)
	hint.add_theme_color_override("font_color",Color("#fff2cc"))
	hint.add_theme_color_override("font_outline_color",Color("#49382d"))
	hint.add_theme_constant_override("outline_size",4)
	hint.z_index=6
	add_child(hint)

func _refresh_lighting()->void:
	_refresh_festival()
	if not night: return
	night.color=preload("res://scripts/world_lighting.gd").ambient(Game.minute)
	for glow in lamp_glows:
		glow.modulate.a=preload("res://scripts/world_lighting.gd").lantern_strength(Game.minute)

func _on_day(_day:int)->void:
	_refresh_lighting()

func clamp_position(pos:Vector2)->Vector2:
	if expansion!=null and not expansion.valid_position(pos):
		return START
	for obstacle in obstacles:
		# Saved legal foot positions outside solids survive exactly.
		if obstacle.has_point(pos):
			return START
	return pos

func _on_loaded()->void:
	if player and Game.current_map=="village":
		player.position=clamp_position(Game.player_position)
		player.velocity=Vector2.ZERO
	_refresh_lighting()

func _nearest()->Dictionary:
	var closest:Dictionary={}
	var distance:=REACH+1.0
	for target in _interactables:
		if not bool(target.get("available",true)):continue
		var d:=player.position.distance_to(target.pos)
		if d<=float(target.get("reach",REACH)) and d<distance:
			closest=target
			distance=d
	return closest

func _update_hint()->void:
	var entry:=_nearest()
	if entry.is_empty():
		hint.hide()
		target_id=""
		return
	target_id=entry.id
	hint.text=entry.label
	hint.reset_size()
	var p:=player.position+Vector2(-hint.size.x/2.0,9)
	hint.position=expansion.hint_position(player,hint)
	hint.show()

func _physics_process(_delta:float)->void:
	if not Game.active_game or Game.current_map!="village":return
	if is_instance_valid(routine):routine.advance(_delta)
	if Game.world_frozen:
		player.velocity=Vector2.ZERO
		player_sprite.play("idle_"+direction)
		hint.hide()
		_frozen_before=true
		return
	if _frozen_before:
		_frozen_before=false
	var axis:=Input.get_vector("move_left","move_right","move_up","move_down")
	if axis.length_squared()>0:
		axis=axis.normalized()
		if absf(axis.x)>absf(axis.y): direction="right" if axis.x>0 else "left"
		else: direction="down" if axis.y>0 else "up"
	player.velocity=axis*SPEED
	player.move_and_slide()
	if Soundscape.has_method("report_player_motion"):Soundscape.report_player_motion(player.get_real_velocity().length()>5.0,"stone")
	player_sprite.position=player.position.round()-player.position
	expansion.update_camera(player,camera)
	if Game.current_map=="village":
		Game.player_position=player.position
	player_sprite.play(("walk_" if axis.length_squared()>0 else "idle_")+direction)
	_update_hint()

func _interact(entry:Dictionary)->void:
	if Game.world_frozen: return
	if entry.is_empty():
		Game.notice.emit("附近没有可以交谈的居民或路牌。")
		return
	if player.position.distance_to(entry.pos)>float(entry.get("reach",REACH)):
		Game.notice.emit("请走近一点。")
		return
	var id:String=entry.id
	if id=="exit":
		request_travel.emit("home")
	elif id=="forest":
		request_travel.emit("forest")
	elif id=="shop":
		request_travel.emit("shop")
	elif id=="festival":
		request_festival.emit()
	elif id=="village_market":
		Game.discover(id)
	elif id=="tea_hills":
		request_travel.emit("tea_hills")
	elif id=="village_shop":
		request_village_shop.emit()
	elif id=="market_board":
		request_market.emit()
	elif id=="storyteller":
		request_story.emit()
	elif NPC_POS.has(id):
		request_npc.emit(id)

func _unhandled_input(event:InputEvent)->void:
	if Game.world_frozen: return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_E:
		get_viewport().set_input_as_handled()
		_interact(_nearest())
	elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_F:
		get_viewport().set_input_as_handled()
		Game.notice.emit("村里没有公用水井，回家后可按 F 喝井水。")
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
			if not entry.is_empty() and p.distance_to(entry.pos)<24:
				_interact(entry)
			else:
				Game.notice.emit("村庄中请靠近居民按 E 交谈。")
