extends Node2D
## V0.4 forest: independent 32px tiled terrain, physical natural obstacles and
## two persistent ID-based enemies. World enforces spatial/temporal combat;
## Game remains the sole writer of attributes, enemy HP, rewards and equipment.
signal request_trade
signal request_sleep
signal request_craft(station:String)
signal request_travel(map_id:String)
signal request_npc(npc_id:String)

const EXPANSION:=preload("res://scripts/world_expansion.gd")
const TILE:=32
const SIZE:=Vector2i(20,12)
const START:=Vector2(80,289)
const EXIT_POS:=Vector2(80,315)
const CREEK_SIGN_POS:=Vector2(805,469)
const ESTATE_SIGN_POS:=Vector2(514,253)
const ART:="res://assets/v04_world/"
const VILLAGE_ART:="res://assets/v03_world/"
const OLD:="res://assets/world/"
const ACTORS:="res://assets/actors/"
const ENEMY_ART:="res://assets/v04_actors/"
const WALK_SPEED:=98.0
const REACH:=45.0
const ATTACK_RANGE:=42.0
const ATTACK_COOLDOWN:=.45
const CONTACT_RANGE:=22.0
const CONTACT_COOLDOWN:=1.05
const ENEMY_HOMES:={"boar":Vector2(292,178),"spirit":Vector2(485,165)}
const CREEK_START:=[17,17,16,16,17,18,18,17,17,18,18,18]

var expansion:Node2D
var camera:Camera2D
var tiles:TileMapLayer
var sorted:Node2D
var player:CharacterBody2D
var player_sprite:AnimatedSprite2D
var enemy_bodies:Dictionary={}
var enemy_sprites:Dictionary={}
var enemy_bars:Dictionary={}
var loot_sprites:Dictionary={}
var _enemy_records:Dictionary={}
var _textures:Dictionary={}
var water_cells:Array[Vector2i]=[]
var obstacles:Array[Rect2]=[]
var hint:Label
var target_id:=""
var direction:="down"
var night:CanvasModulate
var slash:Line2D
var weapon_sprite:Sprite2D
var attack_cooldown:=0.0
var swing_timer:=0.0
var player_flash:=0.0
var anim_clock:=0.0
var _was_frozen:=false

func _ready()->void:
	name="Forest"
	_build_ground()
	_build_sceneries()
	_build_expansion()
	_build_player()
	_build_enemies()
	_build_hint()
	night=CanvasModulate.new()
	add_child(night)
	Game.changed.connect(_refresh_state)
	Game.loaded.connect(_on_loaded)
	Game.day_started.connect(_on_day)
	_on_loaded()

func _texture(name:String,directory:String=ART)->Texture2D:
	var path:=directory+name+".png"
	if _textures.has(path): return _textures[path]
	if ResourceLoader.exists(path):
		var t:=load(path) as Texture2D
		_textures[path]=t
		return t
	# Interim import-only fallback; final assets are checked by test harness.
	var im:=Image.create(32,32,false,Image.FORMAT_RGBA8)
	im.fill(Color("#476c48") if name=="forest_ground" else (Color("#588e9a") if name=="forest_water" else Color("#b09666")))
	var t:=ImageTexture.create_from_image(im)
	_textures[path]=t
	return t

func _path_distance(p:Vector2)->float:
	# The safe southwest entrance leads to two broad clearings, with an upper spur.
	var segments:=[
		[Vector2(80,365),Vector2(80,268),22.0],
		[Vector2(80,268),Vector2(140,235),24.0],
		[Vector2(140,235),Vector2(235,223),25.0],
		[Vector2(235,223),Vector2(292,178),34.0],
		[Vector2(292,178),Vector2(389,177),29.0],
		[Vector2(389,177),Vector2(485,165),34.0],
		[Vector2(485,165),Vector2(520,175),22.0],
		[Vector2(292,178),Vector2(285,91),16.0],
		[Vector2(292,178),Vector2(325,278),23.0],
		[Vector2(325,278),Vector2(419,299),19.0],
	]
	var d:=1000.0
	for seg in segments:
		d=minf(d,p.distance_to(Geometry2D.get_closest_point_to_segment(p,seg[0],seg[1]))-float(seg[2]))
	return d

func _tile_image(name:String)->Image:
	var image:=_texture(name).get_image()
	image.convert(Image.FORMAT_RGBA8)
	if image.get_size()!=Vector2i(TILE,TILE): image.resize(TILE,TILE,Image.INTERPOLATE_NEAREST)
	return image

func _build_ground()->void:
	var atlas:=Image.create(SIZE.x*TILE,SIZE.y*TILE,false,Image.FORMAT_RGBA8)
	var ground:=_tile_image("forest_ground")
	var path:=_tile_image("forest_path")
	var water:=_tile_image("forest_water")
	var greens:Array[Image]=[ground]
	var paths:Array[Image]=[path]
	var waters:Array[Image]=[water]
	for name in ["forest_ground_1","forest_ground_2"]:
		if ResourceLoader.exists(ART+name+".png"): greens.append(_tile_image(name))
	for name in ["forest_path_1","forest_path_2"]:
		if ResourceLoader.exists(ART+name+".png"): paths.append(_tile_image(name))
	for y in SIZE.y:
		for x in SIZE.x:
			var variant:=posmod(x*19+y*7+x*y*3,8)
			var tile:=greens[variant%greens.size()].duplicate() as Image
			if x>=int(CREEK_START[y]):
				tile=water
				water_cells.append(Vector2i(x,y))
			else:
				var dirt:=paths[variant%paths.size()]
				for v in TILE:
					for u in TILE:
						var p:=Vector2(x*TILE+u,y*TILE+v)
						var ragged:=2.9*sin(p.x*.24)+2.1*cos(p.y*.18)+1.2*sin((p.x+p.y)*.48)
						if _path_distance(p)+ragged<0:
							tile.set_pixel(u,v,dirt.get_pixel(u,v))
			atlas.blit_rect(tile,Rect2i(0,0,TILE,TILE),Vector2i(x*TILE,y*TILE))
	var source:=TileSetAtlasSource.new()
	source.texture=ImageTexture.create_from_image(atlas)
	source.texture_region_size=Vector2i(TILE,TILE)
	for y in SIZE.y:
		for x in SIZE.x: source.create_tile(Vector2i(x,y))
	var set:=TileSet.new()
	set.tile_size=Vector2i(TILE,TILE)
	set.add_source(source,0)
	tiles=TileMapLayer.new()
	tiles.name="ForestGround"
	tiles.tile_set=set
	add_child(tiles)
	for y in SIZE.y:
		for x in SIZE.x:
			var cell:=Vector2i(x,y)
			tiles.set_cell(cell,0,cell)

func _sprite(name:String,foot:Vector2,parent:Node2D,scale_factor:Vector2=Vector2.ONE,directory:String=ART)->Sprite2D:
	var s:=Sprite2D.new()
	s.texture=_texture(name,directory)
	s.centered=false
	s.offset=Vector2(-s.texture.get_width()/2.0,-s.texture.get_height())
	s.position=foot
	s.scale=scale_factor
	parent.add_child(s)
	return s

func _block(rect:Rect2,save_check:bool=true)->void:
	var body:=StaticBody2D.new()
	body.position=rect.get_center()
	var col:=CollisionShape2D.new()
	var shape:=RectangleShape2D.new()
	shape.size=rect.size
	col.shape=shape
	body.add_child(col)
	add_child(body)
	if save_check: obstacles.append(rect)

func _build_sceneries()->void:
	sorted=Node2D.new()
	sorted.name="ForestFootSorted"
	sorted.y_sort_enabled=true
	add_child(sorted)

	# Collision matches every visible water cell. Both enemy arenas are on this bank.
	for y in SIZE.y:
		_block(Rect2(int(CREEK_START[y])*TILE,y*TILE,(SIZE.x-int(CREEK_START[y]))*TILE,TILE))
	# Entrance gate and notice are safely away from the spawn silhouette.
	_sprite("forest_gate",Vector2(20,324),sorted,Vector2(.96,.96))
	_block(Rect2(46,311,9,12))
	_sprite("village_notice",Vector2(120,315),sorted,Vector2(.85,.85),VILLAGE_ART)
	var estate_sign:=_sprite("estate_post",ESTATE_SIGN_POS,sorted,Vector2(.80,.80),"res://assets/v08_world/")
	estate_sign.z_index=1
	# Tree collision at trunks, rocks only at bases. Clearings and the return lane remain open.
	for p in [Vector2(37,142),Vector2(133,95),Vector2(210,88),Vector2(367,89),Vector2(511,76),Vector2(115,205),Vector2(30,263),Vector2(207,329),Vector2(407,327),Vector2(507,287)]:
		_sprite("forest_pine",p,sorted,Vector2(.88,.88))
		_block(Rect2(p-Vector2(8,12),Vector2(16,11)))
	for p in [Vector2(56,186),Vector2(222,128),Vector2(447,84),Vector2(555,332)]:
		_sprite("forest_bamboo",p,sorted,Vector2(.70,.70))
		_block(Rect2(p-Vector2(15,11),Vector2(30,10)))
	for p in [Vector2(171,148),Vector2(355,124),Vector2(423,258),Vector2(509,224),Vector2(532,104),Vector2(540,267)]:
		_sprite("forest_rock",p,sorted,Vector2(.72,.72))
		_block(Rect2(p-Vector2(17,17),Vector2(34,16)))
	for p in [Vector2(193,282),Vector2(366,259),Vector2(33,77)]:
		_sprite("forest_log",p,sorted,Vector2(.76,.76))
		_block(Rect2(p-Vector2(19,10),Vector2(38,9)))
	for p in [Vector2(23,208),Vector2(159,317),Vector2(236,275),Vector2(254,100),Vector2(330,305),Vector2(396,232),Vector2(460,294),Vector2(412,112),Vector2(521,189),Vector2(530,315),Vector2(72,92),Vector2(169,213)]:
		_sprite("forest_shrub",p,sorted,Vector2(.73,.73))
	for p in [Vector2(43,286),Vector2(175,185),Vector2(196,222),Vector2(243,323),Vector2(377,307),Vector2(402,199),Vector2(462,249),Vector2(503,96),Vector2(104,126),Vector2(534,155)]:
		_sprite("flowers",p,sorted,Vector2(.66,.66),OLD)
	for p in [Vector2(531,62),Vector2(509,128),Vector2(541,169),Vector2(566,237),Vector2(562,314)]:
		_sprite("rock",p,sorted,Vector2(.45,.45),OLD)

func _build_expansion()->void:
	expansion=EXPANSION.new()
	add_child(expansion)
	move_child(expansion,tiles.get_index()+1)
	expansion.configure(self,"forest")
	_sprite("village_notice",CREEK_SIGN_POS,sorted,Vector2(.88,.88),"res://assets/v03_world/")

func _build_player()->void:
	player=CharacterBody2D.new()
	player.name="Player"
	player.position=START
	player.motion_mode=CharacterBody2D.MOTION_MODE_FLOATING
	player.collision_layer=1
	player.collision_mask=1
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
	var rows:Array[String]=["down","left","right","up"]
	for row in rows.size():
		for action:String in ["idle","walk","tool"]:
			var name:=action+"_"+rows[row]
			frames.add_animation(name)
			frames.set_animation_speed(name,9.0 if action=="walk" else (10.0 if action=="tool" else 3.0))
			frames.set_animation_loop(name,action!="tool")
			var cols:Array=[0,1] if action=="idle" else ([2,3,4,5] if action=="walk" else [6,7,8])
			for i in cols:
				var tex:=AtlasTexture.new()
				tex.atlas=sheet
				tex.region=Rect2(i*64,row*64,64,64)
				frames.add_frame(name,tex)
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
	slash=Line2D.new()
	slash.width=3
	slash.default_color=Color("#ffebac")
	slash.antialiased=false
	slash.z_index=3
	slash.visible=false
	player.add_child(slash)
	# Independent wooden-blade art, not the original farm-tool animation.
	weapon_sprite=Sprite2D.new()
	weapon_sprite.texture=_texture("wooden_blade","res://assets/ui/")
	weapon_sprite.scale=Vector2(.82,.82)
	weapon_sprite.z_index=3
	weapon_sprite.hide()
	player.add_child(weapon_sprite)

func _health_bar(node:Node2D,id:String)->ProgressBar:
	var bar:=ProgressBar.new()
	bar.name="HP_"+id
	bar.show_percentage=false
	bar.min_value=0
	bar.max_value=int(Game.enemies[id]["health"])
	bar.value=int(Game.enemy_hp[id])
	bar.position=Vector2(-19,-66)
	bar.size=Vector2(38,5)
	bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
	bar.z_index=4
	var back:=StyleBoxFlat.new()
	back.bg_color=Color("#382e25")
	back.border_color=Color("#c5ae7f")
	back.set_border_width_all(1)
	var fill:=StyleBoxFlat.new()
	fill.bg_color=Color("#e6b14b") if id=="boar" else Color("#76c2b0")
	bar.add_theme_stylebox_override("background",back)
	bar.add_theme_stylebox_override("fill",fill)
	node.add_child(bar)
	var label:=Label.new()
	label.text=str(Game.enemies[id]["name"])
	label.position=Vector2(-36,-79)
	label.size=Vector2(72,12)
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",10)
	label.add_theme_color_override("font_color",Color("#fff1d2"))
	label.add_theme_color_override("font_outline_color",Color("#322d28"))
	label.add_theme_constant_override("outline_size",3)
	label.z_index=4
	node.add_child(label)
	return bar

func _build_enemies()->void:
	for id:String in ENEMY_HOMES:
		var body:=CharacterBody2D.new()
		body.name="Enemy_"+id
		body.position=ENEMY_HOMES[id]
		body.motion_mode=CharacterBody2D.MOTION_MODE_FLOATING
		# Enemy bodies collide with walls and creek, never with the player, so escape
		# remains possible through narrow paths.
		body.collision_layer=2
		body.collision_mask=1
		var col:=CollisionShape2D.new()
		var shape:=CircleShape2D.new()
		shape.radius=8 if id=="boar" else 6
		col.shape=shape
		col.position=Vector2(0,-4)
		body.add_child(col)
		var sprite:=AnimatedSprite2D.new()
		var frames:=SpriteFrames.new()
		var sheet:=_texture(id,ENEMY_ART)
		frames.remove_animation("default")
		for action:String in ["idle","walk"]:
			frames.add_animation(action)
			frames.set_animation_speed(action,3.0 if action=="idle" else 6.0)
			var cols:Array=[0,1] if action=="idle" else [2,3]
			for i in cols:
				var tex:=AtlasTexture.new()
				tex.atlas=sheet
				tex.region=Rect2(i*64,0,64,64)
				frames.add_frame(action,tex)
		sprite.sprite_frames=frames
		sprite.centered=true
		sprite.position=Vector2(0,-27)
		sprite.play("idle")
		body.add_child(sprite)
		sorted.add_child(body)
		enemy_bodies[id]=body
		enemy_sprites[id]=sprite
		enemy_bars[id]=_health_bar(body,id)
		var bag:=_sprite("loot_bag",ENEMY_HOMES[id]+Vector2(-20,11),sorted)
		bag.name="Loot_"+id
		bag.hide()
		loot_sprites[id]=bag
		_enemy_records[id]={"body":body,"sprite":sprite,"bar":enemy_bars[id],"bag":bag,
			"home":ENEMY_HOMES[id],"state":"patrol","contact":0.0,"flash":0.0,
			"last_hp":int(Game.enemy_hp[id]),"phase":0.0 if id=="boar" else 2.0}
		_set_enemy_visible(body,int(Game.enemy_hp[id])>0)

func _set_enemy_visible(body:CharacterBody2D,alive:bool)->void:
	body.visible=alive
	body.collision_layer=2 if alive else 0
	body.collision_mask=1 if alive else 0
	if not alive: body.velocity=Vector2.ZERO

func _build_hint()->void:
	hint=Label.new()
	hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	hint.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hint.add_theme_font_size_override("font_size",11)
	hint.add_theme_color_override("font_color",Color("#fff3d0"))
	hint.add_theme_color_override("font_outline_color",Color("#3b3225"))
	hint.add_theme_constant_override("outline_size",4)
	hint.z_index=6
	add_child(hint)

func _refresh_state()->void:
	if Game.current_map!="forest": return
	for id:String in _enemy_records:
		var r:Dictionary=_enemy_records[id]
		var hp:=int(Game.enemy_hp[id])
		var previous:=int(r.last_hp)
		var body:CharacterBody2D=r.body
		var bag:Sprite2D=r.bag
		if hp<=0 and previous>0:
			# Same visit bag appears at defeat site. On re-entry pending loot
			# respawns at its enemy's home, avoiding nonpersistent coordinates.
			bag.position=body.position+Vector2(-14,8)
		if hp>0 and previous<=0:
			body.position=r.home
			r.state="patrol"
			r.contact=0.0
		r.last_hp=hp
		r.bar.value=hp
		_set_enemy_visible(body,hp>0)
		bag.visible=int(Game.pending_loot[id])>0
	if night:
		night.color=preload("res://scripts/world_lighting.gd").ambient(Game.minute)

func _on_day(_day:int)->void:
	if Game.current_map!="forest": return
	for id:String in _enemy_records:
		var r:Dictionary=_enemy_records[id]
		r.body.position=r.home
		r.state="patrol"
		r.contact=0.0
		r.flash=0.0
	_refresh_state()

func clamp_position(pos:Vector2)->Vector2:
	if expansion!=null and not expansion.valid_position(pos):return START
	for rect in obstacles:
		if rect.has_point(pos):return START
	return pos

func _on_loaded()->void:
	if Game.current_map!="forest": return
	if player:
		player.position=clamp_position(Game.player_position)
		player.velocity=Vector2.ZERO
	_refresh_state()

func _active()->bool:
	return Game.active_game and Game.current_map=="forest" and not Game.world_frozen

func _safe(pos:Vector2)->bool:
	# Enemies never chase into southwestern entry grounds.
	return pos.x<176 and pos.y>205

func _enemy_ai(delta:float)->void:
	for id:String in _enemy_records:
		if not _active(): return
		if int(Game.enemy_hp[id])<=0:continue
		var r:Dictionary=_enemy_records[id]
		var body:CharacterBody2D=r.body
		var sprite:AnimatedSprite2D=r.sprite
		var home:Vector2=r.home
		r.contact=maxf(0.0,float(r.contact)-delta)
		r.flash=maxf(0.0,float(r.flash)-delta)
		sprite.modulate=Color(1.25,.88,.57,1) if float(r.flash)>0 else Color.WHITE
		var player_distance:=body.position.distance_to(player.position)
		var home_distance:=body.position.distance_to(home)
		var wants_chase:bool=not _safe(player.position) and player.position.distance_to(home)<142.0 and home_distance<130.0 and (player_distance<108.0 or r.state=="chase")
		var goal:=home
		var speed:=float(Game.enemies[id]["speed"])
		if wants_chase:
			r.state="chase"
			goal=player.position
			if player_distance<=CONTACT_RANGE:
				body.velocity=Vector2.ZERO
				sprite.play("idle")
				if float(r.contact)<=0.0:
					r.contact=CONTACT_COOLDOWN
					if Game.receive_damage(int(Game.enemies[id]["damage"])):
						player_flash=.23
						if not _active(): return
				continue
		elif r.state=="chase" or r.state=="return" or home_distance>52.0:
			r.state="return"
			goal=home
			if home_distance<5.0:r.state="patrol"
		else:
			r.state="patrol"
			var phase:=anim_clock*.55+float(r.phase)
			goal=home+Vector2(sin(phase)*22.0,cos(phase)*16.0)
			speed*=.53
		var vector:=goal-body.position
		body.velocity=vector.normalized()*speed if vector.length()>4.0 else Vector2.ZERO
		body.move_and_slide()
		if absf(body.velocity.x)>1:
			sprite.flip_h=body.velocity.x<0
		sprite.play("walk" if body.velocity.length_squared()>4 else "idle")
		sprite.position=Vector2(0,-27)+(body.position.round()-body.position)

func _nearest_enemy(max_distance:float)->String:
	var result:=""
	var nearest:=max_distance+0.001
	for id:String in enemy_bodies:
		if int(Game.enemy_hp[id])<=0:continue
		var body:CharacterBody2D=enemy_bodies[id]
		var d:=player.position.distance_to(body.position)
		if d<=max_distance and d<nearest:
			result=id
			nearest=d
	return result

func _nearest_loot()->String:
	var result:=""
	var nearest:=REACH+0.001
	for id:String in loot_sprites:
		if int(Game.pending_loot[id])<=0: continue
		var bag:Sprite2D=loot_sprites[id]
		var d:=player.position.distance_to(bag.position)
		if d<=REACH and d<nearest:
			result=id
			nearest=d
	return result

func _face(vector:Vector2)->void:
	if absf(vector.x)>absf(vector.y): direction="right" if vector.x>0 else "left"
	elif absf(vector.y)>0.01: direction="down" if vector.y>0 else "up"

func _swing(vector:Vector2)->void:
	_face(vector)
	swing_timer=.32
	player_sprite.play("idle_"+direction)
	var angle:=vector.angle()
	var points:=PackedVector2Array()
	for i in 8:
		points.append(Vector2(0,-12)+Vector2.from_angle(angle-1.0+float(i)*2.0/7.0)*24.0)
	slash.points=points
	slash.visible=true
	weapon_sprite.position=Vector2(0,-15)+vector.normalized()*18.0
	weapon_sprite.rotation=angle+PI/4.0
	weapon_sprite.visible=Game.equipment.get("weapon","")=="wooden_blade"

func _attack()->void:
	if not _active(): return
	if attack_cooldown>0.0:
		Game.notice.emit("稍等片刻再挥击。")
		return
	var id:=_nearest_enemy(ATTACK_RANGE)
	if id.is_empty():
		Game.notice.emit("没有近身敌人，靠近后按空格攻击。")
		return
	var body:CharacterBody2D=enemy_bodies[id]
	var target:=body.position-player.position
	if Game.attack_enemy(id):
		attack_cooldown=ATTACK_COOLDOWN
		_enemy_records[id].flash=.20
		_swing(target)
		_refresh_state()

func _interact()->void:
	if not _active():return
	if player.position.distance_to(CREEK_SIGN_POS)<=REACH:
		request_travel.emit("creek_valley")
		return
	if player.position.distance_to(EXPANSION.DISCOVERIES.forest.pos)<=REACH:
		Game.discover("forest_falls")
		return
	if player.position.distance_to(EXIT_POS)<=REACH:
		request_travel.emit("village")
		return
	var id:=_nearest_loot()
	var sign_distance:=player.position.distance_to(ESTATE_SIGN_POS)
	if sign_distance<=REACH and (id.is_empty() or sign_distance<=player.position.distance_to(loot_sprites[id].position)):
		request_travel.emit("estate")
		return
	if not id.is_empty():
		Game.collect_loot(id)
		return
	Game.notice.emit("附近没有可拾取的战利品或旅行路牌。")

func _update_hint()->void:
	var text:=""
	target_id=""
	if player.position.distance_to(CREEK_SIGN_POS)<=REACH:
		text="E  前往溪谷"
		target_id="creek_valley"
	elif player.position.distance_to(EXPANSION.DISCOVERIES.forest.pos)<=REACH:
		text="E  探访飞泉遗迹"
		target_id="forest_falls"
	elif player.position.distance_to(EXIT_POS)<=REACH:
		text="E  返回村庄"
		target_id="exit"
	else:
		var loot:=_nearest_loot()
		var sign_distance:=player.position.distance_to(ESTATE_SIGN_POS)
		if sign_distance<=REACH and (loot.is_empty() or sign_distance<=player.position.distance_to(loot_sprites[loot].position)):
			text="E  前往山庄"
			target_id="estate"
		elif not loot.is_empty():
			text="E  拾取战利品"
			target_id="loot_"+loot
		else:
			var id:=_nearest_enemy(ATTACK_RANGE)
			if not id.is_empty():
				text="空格  攻击"+str(Game.enemies[id]["name"])
				target_id=id
	if text.is_empty():
		hint.hide()
	else:
		hint.text=text
		hint.reset_size()
		var p:=player.position+Vector2(-hint.size.x/2.0,8)
		hint.position=expansion.hint_position(player,hint)
		hint.show()

func _physics_process(delta:float)->void:
	# This guard is also essential after a synchronous faint/respawn: no old forest
	# frame may overwrite the home spawn committed by Game.
	if not Game.active_game or Game.current_map!="forest": return
	if Game.world_frozen:
		player.velocity=Vector2.ZERO
		player_sprite.pause()
		for sprite:AnimatedSprite2D in enemy_sprites.values():sprite.pause()
		hint.hide()
		_was_frozen=true
		return
	if _was_frozen:_was_frozen=false
	anim_clock+=delta
	attack_cooldown=maxf(0.0,attack_cooldown-delta)
	swing_timer=maxf(0.0,swing_timer-delta)
	player_flash=maxf(0.0,player_flash-delta)
	slash.visible=swing_timer>0.0
	weapon_sprite.visible=swing_timer>0.0 and Game.equipment.get("weapon","")=="wooden_blade"
	slash.modulate.a=clampf(swing_timer/.32,0,1)
	player_sprite.modulate=Color(1.22,.75,.65,1) if player_flash>0 else Color.WHITE
	var axis:=Input.get_vector("move_left","move_right","move_up","move_down")
	if axis.length_squared()>0:
		axis=axis.normalized()
		if swing_timer<=0:_face(axis)
	player.velocity=axis*WALK_SPEED
	player.move_and_slide()
	if Soundscape.has_method("report_player_motion"):Soundscape.report_player_motion(player.get_real_velocity().length()>5.0,"ground")
	player_sprite.position=player.position.round()-player.position
	expansion.update_camera(player,camera)
	Game.player_position=player.position
	if swing_timer<=0:
		player_sprite.play(("walk_" if axis.length_squared()>0 else "idle_")+direction)
	else:
		player_sprite.play("idle_"+direction)
	_enemy_ai(delta)
	if not _active():return
	_update_hint()

func _unhandled_input(event:InputEvent)->void:
	if not _active():return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_SPACE:
				get_viewport().set_input_as_handled()
				_attack()
			KEY_E:
				get_viewport().set_input_as_handled()
				_interact()
			KEY_F:
				get_viewport().set_input_as_handled()
				Game.notice.emit("林地溪水不宜直接饮用，回家井边补水。")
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
			Game.notice.emit("空格攻击，E 拾取或返回。")
