extends SceneTree
## Main-entry world integration: real keyboard and Viewport button/mouse events,
## physical furniture blocking vs floor decor, coop animals through actual HUD.
## Materials/food fixtures are explicit; shop transactions are tested elsewhere.
var app:Node
var game:Node
var world:Node2D
var hud:CanvasLayer
var checks:=0
var failed:=0
var old_path:=""
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
	checks+=1
	if ok:print("PASS "+label)
	else:
		failed+=1
		printerr("FAIL "+label)
func _frames(n:int=1)->void:
	for i in n:await process_frame
func _physics(n:int=1)->void:
	for i in n:
		await physics_frame
		await process_frame
func _key(code:int,down:bool)->void:
	var e:=InputEventKey.new()
	e.keycode=code
	e.physical_keycode=code
	e.pressed=down
	Input.parse_input_event(e)
	Input.flush_buffered_events()
func _tap(code:int)->void:
	_key(code,true)
	await process_frame
	_key(code,false)
	await _physics(2)
func _hold(code:int,n:int)->void:
	_key(code,true)
	await _physics(n)
	_key(code,false)
	await _physics(2)
func _motion(pos:Vector2)->void:
	var e:=InputEventMouseMotion.new()
	e.position=pos
	e.global_position=pos
	root.push_input(e,true)
	await _physics(2)
func _mouse(pos:Vector2,down:bool)->void:
	var e:=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=pos
	e.global_position=pos
	e.pressed=down
	root.push_input(e,true)
func _click(pos:Vector2)->void:
	await _motion(pos)
	_mouse(pos,true)
	await _frames()
	_mouse(pos,false)
	await _physics(3)
func _button(button:Button)->void:
	await _click(button.get_global_rect().get_center())
func _place(pos:Vector2)->void:
	world.player.position=pos
	world.player.velocity=Vector2.ZERO
	await _physics(2)
func _select(kind:String)->void:
	await _tap(KEY_K)
	if hud.modal!="build":return
	for i in hud.build_catalog.size():
		if str(hud.build_catalog[i].id)==kind:
			await _button(hud.build_choices[i])
			await _button(hud.build_confirm)
			return
func _cleanup()->void:
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(game.save_path+suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func _run()->void:
	create_timer(90,true).timeout.connect(func():printerr("V05 World timeout");quit(3))
	game=root.get_node_or_null("Game")
	if game==null:
		printerr("Missing Game singleton")
		quit(2)
		return
	old_path=game.save_path
	game.save_path="user://world-v05-%d.save"%OS.get_process_id()
	_cleanup()
	root.size=Vector2i(640,360)
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.start_new(false,true)
	await _physics(3)
	world=app.world
	hud=app.hud
	_check(game.current_map=="home","Main fresh home")
	await _hold(KEY_S,45)
	_check(world.player.position.distance_to(world.YARD_SIGN_POS)<45.0,"WASD walk home to new rear gate")
	await _tap(KEY_E)
	world=app.world
	hud=app.hud
	_check(game.current_map=="yard" and world.player.position.distance_to(Vector2(80,289))<.2 and world.tiles is TileMapLayer,"E rear gate opens actual yard tile map")
	if game.current_map!="yard":
		_cleanup()
		game.save_path=old_path
		quit(2)
		return
	var start_wood:int=game.item_count("wood")
	await _tap(KEY_K)
	_check(hud.modal=="build" and game.world_frozen and hud.build_catalog.size()==21,"K opens real twenty-one-item construction directory")
	await _click(Vector2(40,330))
	_check(game.buildings.is_empty() and game.item_count("wood")==start_wood,"directory blocks underlying world clicks")
	for i in hud.build_catalog.size():
		if str(hud.build_catalog[i].id)=="bench":
			await _button(hud.build_choices[i])
			await _button(hud.build_confirm)
			break
	_check(world.build_active and world.build_kind=="bench" and not game.world_frozen and not hud.has_modal(),"real chosen catalog button enters bench placement")
	await _tap(KEY_R)
	_check(world.build_rotation==1,"actual R rotates bench")
	await _motion(Vector2(240,208))
	_check(world.ghost_reason.contains("主路") and world.ghost_fill.color.r>world.ghost_fill.color.g,"red ghost explains protected lane")
	await _click(Vector2(240,208))
	_check(game.buildings.is_empty() and game.item_count("wood")==start_wood,"protected lane click loses no materials")
	await _motion(Vector2(240,112))
	_check(world.ghost_cell==Vector2i(7,3) and world.ghost_reason.is_empty() and world.ghost_fill.color.g>world.ghost_fill.color.r,"green 32px ghost on eligible patio")
	await _click(Vector2(240,112))
	var bench_id:String=game.find_building(Vector2i(7,3))
	_check(not bench_id.is_empty() and int(game.buildings[bench_id].rotation)==1 and game.item_count("wood")==start_wood-2,"real left click places rotated bench and spends exactly two wood")
	_check(world.building_bodies.has(bench_id) and world.building_nodes[bench_id].get_child(0).texture.resource_path.ends_with("build_bench_v.png"),"deferred solid collider and rotated authored PNG exist")
	await _click(Vector2(240,112))
	_check(game.buildings.size()==1 and game.item_count("wood")==start_wood-2 and world.ghost_reason.contains("重叠"),"overlap click rejected without loss")
	await _click(Vector2(272,112))
	_check(game.buildings.size()==1 and world.ghost_reason.contains("缺少"),"material shortage rejected by world ghost")
	await _place(Vector2(208,112))
	await _click(Vector2(208,112))
	_check(world.ghost_reason.contains("离开") and game.buildings.size()==1,"footprint cannot be built under player")
	await _place(Vector2(80,289))
	await _tap(KEY_ESCAPE)
	_check(not world.build_active and not app.pause_open,"Esc cancels placement before pause")
	await _motion(Vector2(240,112))
	await _tap(KEY_X)
	_check(game.find_building(Vector2i(7,3)).is_empty() and not world.building_bodies.has(bench_id) and game.item_count("wood")==start_wood,"X demolishes and refunds with collider removed")
	await _select("fence")
	await _click(Vector2(208,112))
	var fence:String=game.find_building(Vector2i(6,3))
	await _tap(KEY_ESCAPE)
	await _place(Vector2(180,112))
	await _hold(KEY_D,42)
	_check(not fence.is_empty() and world.player.position.x<192 and world.player.position.x>180,"physical WASD is blocked by solid fence footprint")
	# Non-solid paving draws but never adds a physics body.
	game.add_item("stone",5)
	await _select("stone_path")
	await _click(Vector2(240,144))
	var path_id:String=game.find_building(Vector2i(7,4))
	await _tap(KEY_ESCAPE)
	await _place(Vector2(221,144))
	await _hold(KEY_D,34)
	_check(not path_id.is_empty() and not world.building_bodies.has(path_id) and world.player.position.x>256,"walk freely through independently rendered stone tile")
	# Construct coop on its designated area; real mouse rejects patio placement.
	game.add_item("wood",5)
	game.add_item("chick",1)
	game.add_item("feed",2)
	await _select("coop")
	await _click(Vector2(240,80))
	_check(world.ghost_reason.contains("室外"),"coop cannot be placed on patio")
	await _click(Vector2(368,240))
	var coop:String=game.find_building(Vector2i(11,7))
	await _tap(KEY_ESCAPE)
	_check(not coop.is_empty() and world.building_bodies.has(coop),"actual mouse builds 2x2 coop in outdoor zone")
	if coop.is_empty():
		_cleanup()
		game.save_path=old_path
		quit(2)
		return
	await _place(Vector2(337,258))
	await _tap(KEY_E)
	_check(hud.modal=="coop" and game.world_frozen,"near coop E opens actual animal HUD")
	await _button(hud.coop_add)
	await _button(hud.coop_feed)
	_check(game.coop_info(coop).animals.size()==1 and game.coop_info(coop).animals[0].fed and game.item_count("feed")==1,"actual add/feeding HUD consumes one chick/feed")
	await _tap(KEY_ESCAPE)
	await _physics(3)
	var chick_sprite:AnimatedSprite2D=world.animal_sprites[coop][0]
	var chick_frame:AtlasTexture=chick_sprite.sprite_frames.get_frame_texture("idle",0)
	_check(chick_frame.atlas.resource_path.ends_with("/chick.png"),"independent animated chick visible at coop")
	game.sleep_day()
	await _physics(3)
	var adult:AnimatedSprite2D=world.animal_sprites[coop][0]
	var adult_frame:AtlasTexture=adult.sprite_frames.get_frame_texture("idle",0)
	_check(game.coop_info(coop).animals[0].age>=1 and game.coop_info(coop).eggs==0 and adult_frame.atlas.resource_path.ends_with("/chicken.png"),"first fed day grows adult art, no egg")
	await _tap(KEY_E)
	await _button(hud.coop_feed)
	await _tap(KEY_ESCAPE)
	game.sleep_day()
	await _physics(3)
	_check(game.coop_info(coop).eggs==1,"fed adult next day produces one egg")
	await _tap(KEY_E)
	await _button(hud.coop_collect)
	await _tap(KEY_ESCAPE)
	_check(game.item_count("egg")==1 and game.coop_info(coop).eggs==0,"actual collect HUD grants one egg")
	await _motion(Vector2(368,240))
	var wood_before:int=game.item_count("wood")
	await _tap(KEY_X)
	_check(game.buildings.has(coop) and game.item_count("wood")==wood_before,"X cannot dismantle occupied coop")
	await _place(Vector2(80,286))
	await _tap(KEY_E)
	world=app.world
	_check(game.current_map=="home" and world.player.position.distance_to(Vector2(305,268))<.2,"actual E returns home at correct safe spawn")
	await _hold(KEY_S,7)
	await _tap(KEY_E)
	world=app.world
	_check(game.current_map=="yard" and game.buildings.has(coop) and world.animal_sprites[coop].size()==1,"yard re-entry reconstructs saved facilities and animals")
	_cleanup()
	game.save_path=old_path
	print("V0.5 WORLD ",checks-failed,"/",checks," passed")
	quit(0 if failed==0 else 1)
