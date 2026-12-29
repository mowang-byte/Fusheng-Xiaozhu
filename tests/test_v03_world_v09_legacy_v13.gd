extends SceneTree
## Exercises real Main -> World -> travel signal -> Main reconstruction using
## actual keyboard input. Fixture placement is indicated wherever used; bridge,
## village lane and return gate are physically walked.
var app:Node
var game:Node
var world:Node2D
var checks:=0
var failed:=0
var old_path:=""
var notices:Array[String]=[]

func _initialize()->void:
	call_deferred("_run")

func _check(ok:bool,label:String)->void:
	checks+=1
	if ok: print("PASS "+label)
	else:
		failed+=1
		printerr("FAIL "+label)

func _frames(n:int=1)->void:
	for i in n: await process_frame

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

func _hold(code:int,count:int)->void:
	_key(code,true)
	await _physics(count)
	_key(code,false)
	await _physics(2)

func _tap(code:int)->void:
	_key(code,true)
	await process_frame
	_key(code,false)
	await _physics(3)

func _place(pos:Vector2)->void:
	world.player.position=pos
	world.player.velocity=Vector2.ZERO
	await _physics(2)

func _cleanup()->void:
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(game.save_path+suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))

func _run()->void:
	create_timer(60,true).timeout.connect(func():printerr("V03 World timeout");quit(3))
	game=root.get_node_or_null("Game")
	if game==null:
		printerr("No Game singleton")
		quit(2)
		return
	old_path=game.save_path
	game.save_path="user://world-v03-%d.save"%OS.get_process_id()
	_cleanup()
	game.notice.connect(func(message:String):notices.append(message))
	root.size=Vector2i(640,360)
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	await _frames(3)
	app.start_new(false,true)
	await _physics(3)
	world=app.world
	_check(game.current_map=="home" and world.player.position.distance_to(Vector2(320,214))<.1,"fresh Main starts home")
	# Keep an actual home farm/inventory flag for cross-map preservation.
	game.add_item("wood",1)
	game.gather("herb")
	game.select_slot(2)
	var fields_before: Array=game.fields.duplicate(true)
	var bag_before: int=game.item_count("wood")
	var energy_before: int=game.stamina
	# Fixture at west approach, then walk east across existing physical bridge.
	await _place(Vector2(455,124))
	await _hold(KEY_D,94)
	_check(world.player.position.x>585,"walk actual home bridge east")
	await _hold(KEY_W,14)
	_check(world.player.position.distance_to(world.VILLAGE_SIGN_POS)<45.0 and world.target_id=="village","walk into new route-sign reach")
	await _tap(KEY_E)
	world=app.world
	_check(game.current_map=="village" and world.get_script().resource_path.ends_with("village_world.gd"),"E route sign reconstructs actual village")
	if game.current_map!="village":
		_cleanup()
		game.save_path=old_path
		quit(2)
		return
	_check(world.player.position.distance_to(Vector2(80,289))<.1 and world.player is CharacterBody2D and world.tiles is TileMapLayer,"village spawn, physics and independent tile layer")
	_check(world.npc_sprites.size()==4 and world.npc_sprites.has("lin") and world.npc_sprites.has("lu") and world.npc_sprites.has("yue") and world.npc_sprites.has("storyteller") and world.player_sprite is AnimatedSprite2D,"all three original NPCs preserved plus V09 storyteller and animated player")
	_check(game.gathered.herb and game.item_count("wood")==bag_before and game.stamina==energy_before and game.fields==fields_before and game.selected_slot==2,"travel preserves actual home gameplay state")
	# Walk from village spawn up entrance lane and right into market square.
	await _hold(KEY_W,38)
	await _hold(KEY_D,39)
	_check(world.player.position.distance_to(world.npc_nodes["lin"].position)<45.0,"walk entrance into Lin reach")
	await _tap(KEY_E)
	_check(game.npc_talked.lin and game.npc_relations.lin==1 and game.world_frozen,"E opens actual NPC dialog and freezes movement")
	var frozen_pos:Vector2=world.player.position
	await _hold(KEY_D,12)
	_check(world.player.position.distance_to(frozen_pos)<.1,"NPC modal freezes village physics")
	await _tap(KEY_ESCAPE)
	_check(not game.world_frozen,"Esc resumes village")
	# Fixture for shop wall and walking through a non-solid NPC.
	await _place(Vector2(145,200))
	await _hold(KEY_W,42)
	_check(world.player.position.y>165 and world.player.position.y<190,"shop foundation physical collision")
	await _place(Vector2(113,194))
	await _hold(KEY_D,39)
	_check(world.player.position.x>165,"walk through non-solid NPC position")
	await _place(world.npc_nodes["lu"].position)
	await _tap(KEY_E)
	_check(game.npc_talked.lu and game.world_frozen,"Lu at carpenter interactable by E")
	await _tap(KEY_ESCAPE)
	await _place(world.npc_nodes["yue"].position)
	await _tap(KEY_E)
	_check(game.npc_talked.yue and game.world_frozen,"Yue at garden interactable by E")
	await _tap(KEY_ESCAPE)
	await _place(Vector2(218,228))
	var expected_saved:Vector2=world.player.position
	_check(game.save_game(expected_saved),"save legal village position")
	app.show_title()
	await _frames(3)
	_check(game.current_map=="village" and game.player_position.distance_to(expected_saved)<.1,"title preview does not write saved village location")
	app.resume_game()
	await _physics(3)
	world=app.world
	_check(game.current_map=="village" and world.player.position.distance_to(expected_saved)<.1 and game.npc_talked.yue,"continue restores actual village and NPC state")
	await _place(Vector2(80,275))
	await _hold(KEY_S,24)
	_check(world.target_id=="exit","walk to return sign")
	await _tap(KEY_E)
	world=app.world
	_check(game.current_map=="home" and world.get_script().resource_path.ends_with("/world.gd") and world.player.position.distance_to(Vector2(611,123))<.1,"E return reconstructs correct home east-bank spawn")
	_check(game.gathered.herb and game.fields==fields_before and game.item_count("wood")==bag_before and game.npc_talked.lin,"roundtrip preserves home and village state")
	_cleanup()
	game.save_path=old_path
	print("V0.3 WORLD ",checks-failed,"/",checks," passed")
	quit(0 if failed==0 else 1)
