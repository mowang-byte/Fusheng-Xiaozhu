extends SceneTree
## Exercises the production World with real Viewport key events and CharacterBody2D
## movement. Positioning is a fixture except east-bank traverse, which is walked
## across the bridge from the west. Save writes stay in a disposable test file.
var game: Node
var world: Node2D
var checks := 0
var failed := 0
var notices: Array[String] = []
var stations: Array[String] = []
var old_path := ""

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if ok: print("PASS "+label)
	else:
		failed += 1
		printerr("FAIL "+label)

func _physics(count: int = 1) -> void:
	for i in count:
		await physics_frame
		await process_frame

func _key(code: int, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode=code
	e.physical_keycode=code
	e.pressed=down
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func _tap(code: int) -> void:
	_key(code,true)
	await process_frame
	_key(code,false)
	await _physics(2)

func _hold(code: int, count: int) -> void:
	_key(code,true)
	await _physics(count)
	_key(code,false)
	await _physics(2)

func _place(pos: Vector2) -> void:
	world.player.position=pos
	world.player.velocity=Vector2.ZERO
	await _physics(2)

func _clear_test_save() -> void:
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(game.save_path+suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))

func _run() -> void:
	create_timer(150.0,true).timeout.connect(func():printerr("V0.2 World timeout");quit(3))
	game=root.get_node_or_null("Game")
	if game==null:
		printerr("Game not found")
		quit(2)
		return
	old_path=game.save_path
	game.save_path="user://world-v02-%d.save"%OS.get_process_id()
	_clear_test_save()
	game.new_game(true)
	game.active_game=true
	game.set_frozen(false)
	game.notice.connect(func(message:String):notices.append(message))
	root.size=Vector2i(640,360)
	world=load("res://scripts/world.gd").new()
	root.add_child(world)
	world.request_craft.connect(func(station:String):stations.append(station))
	await _physics(2)
	_check(world.player.position.distance_to(Vector2(320,214))<0.1,"initial world position unchanged")
	_check(world.gather_sprites.size()==5 and world.crop_sprites.size()==12,"five forage visuals and twelve original fields")
	# Missing tool and distance must never spend inventory or stamina.
	game.thirst=40
	var start_stamina: int=game.stamina
	await _tap(KEY_E)
	_check(not game.gathered.herb and not game.gathered.stone and game.stamina==start_stamina,"E away from resource cannot gather")
	await _tap(KEY_F)
	_check(game.thirst==40 and game.stamina==start_stamina and not notices.is_empty() and notices.back().contains("水井"),"F away from well refuses")
	await _place(Vector2(435,245))
	await _tap(KEY_F)
	_check(game.thirst==75 and game.stamina==start_stamina and game.water==0,"F at well restores thirst only")
	await _tap(KEY_E)
	_check(game.water==6 and game.thirst==75,"E at well retains V0.1 filling can")
	# Actual E at a fresh herb with low stamina must not alter the node.
	await _place(world.V02_NODES.herb.pos)
	game.stamina=1
	var herb_before: int=game.item_count("herb")
	await _tap(KEY_E)
	_check(not game.gathered.herb and game.item_count("herb")==herb_before and game.stamina==1,"low stamina E keeps resource unspent")
	game.stamina=start_stamina
	for id: String in ["herb","fiber","berry"]:
		var p: Vector2=world.V02_NODES[id].pos+Vector2(0,7)
		await _place(p)
		var original_texture: Texture2D = world.gather_sprites[id].texture
		var before: int=game.item_count(id)
		var energy: int=game.stamina
		_check(world.target_id==id and world.hint.text.contains("采集"),"near "+id+" exposes real prompt")
		await _tap(KEY_E)
		_check(game.gathered[id] and game.item_count(id)==before+2 and game.stamina==energy-2,"E gathers "+id+" exactly")
		_check(world.hint.text.contains("今日已采"),"depleted "+id+" prompt")
		_check(world.gather_sprites[id].texture!=original_texture and world.gather_sprites[id].texture.resource_path.ends_with("depleted_"+id+".png"),"authored depleted "+id+" art swaps")
		await _tap(KEY_E)
		_check(game.item_count(id)==before+2 and game.stamina==energy-2,"daily limit "+id)
	# Prove accessibility by WASD without teleporting to east-bank resource.
	await _place(Vector2(455,124))
	await _hold(KEY_D,94)
	_check(world.player.position.x>585,"walk actual bridge to east bank")
	await _hold(KEY_S,64)
	_check(world.player.position.distance_to(world.V02_NODES.stone.pos)<45.0,"walk south into stone reach")
	var stone_before: int=game.item_count("stone")
	await _tap(KEY_E)
	_check(game.gathered.stone and game.item_count("stone")==stone_before+2,"E gathers east-bank stone")
	await _hold(KEY_W,64)
	await _hold(KEY_A,94)
	_check(world.player.position.x<480,"walk bridge back west")
	await _place(Vector2(463,264))
	var fish_before: int=game.item_count("fish")
	var fish_energy: int=game.stamina
	await _tap(KEY_E)
	_check(not game.gathered.fishing and game.item_count("fish")==fish_before and game.stamina==fish_energy,"E fishing without rod refuses")
	game.add_item("fishing_rod",1)
	await _tap(KEY_E)
	_check(game.gathered.fishing and game.item_count("fish")==fish_before+1 and game.stamina==fish_energy-4,"E fishing with rod catches once")
	await _tap(KEY_E)
	_check(game.item_count("fish")==fish_before+1,"daily fishing limit")
	await _place(world.V02_NODES.workbench.pos)
	await _tap(KEY_E)
	await _place(world.V02_NODES.stove.pos)
	await _tap(KEY_E)
	_check(stations==["craft","cook"],"E emits both production station signals")
	game.set_frozen(true)
	var station_count:=stations.size()
	await _tap(KEY_E)
	_check(stations.size()==station_count,"frozen station does not emit")
	await _place(Vector2(435,245))
	var thirst_before: int=game.thirst
	await _tap(KEY_F)
	_check(game.thirst==thirst_before,"frozen well cannot drink")
	game.set_frozen(false)
	var day_before: int=game.day
	game.sleep_day()
	await _physics(2)
	var refreshed:=true
	for id in ["herb","fiber","berry","stone","fishing"]:
		refreshed=refreshed and not game.gathered[id]
	_check(game.day==day_before+1 and refreshed,"sleep refreshes all gathering nodes")
	_check(world.gather_sprites.herb.texture.resource_path.ends_with("/herb.png") and world.gather_sprites.fishing.modulate==Color.WHITE,"sleep restores resource art and fishing marker")
	await _place(world.V02_NODES.herb.pos)
	game.set_frozen(true)
	await _tap(KEY_E)
	_check(not game.gathered.herb and game.item_count("herb")==2,"frozen E cannot spend fresh resource")
	game.set_frozen(false)
	await _tap(KEY_E)
	_check(game.gathered.herb and game.item_count("herb")==4,"E gathers herb again next day")
	_clear_test_save()
	game.save_path=old_path
	print("V0.2 WORLD ",checks-failed,"/",checks," passed")
	quit(0 if failed==0 else 1)
