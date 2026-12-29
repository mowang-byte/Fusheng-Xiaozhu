extends SceneTree
## Actual Main route and E interactions: independent seventh map, bridge physical access,
## time gated traveler presence, seasons and previous route compatibility.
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
func _place(pos:Vector2)->void:
	world.player.position=pos
	world.player.velocity=Vector2.ZERO
	await _physics(2)
func _current()->void:
	world=app.world
	hud=app.hud
func _cleanup()->void:
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(game.save_path+suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func _run()->void:
	create_timer(200,true).timeout.connect(func():printerr("V09 World timeout");quit(3))
	game=root.get_node_or_null("Game")
	old_path=game.save_path
	game.save_path="user://world-v09-%d.save"%OS.get_process_id()
	_cleanup()
	root.size=Vector2i(640,360)
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.start_new(false,true)
	await _physics(3)
	_current()
	_check(game.current_map=="home","Main starts home")
	await _place(Vector2(600,96))
	await _tap(KEY_E)
	_current()
	_check(game.current_map=="village","old village route")
	await _place(world.npc_nodes["storyteller"].position)
	_check(world.npc_sprites.has("storyteller"),"independent storyteller actor")
	await _tap(KEY_E)
	_check(game.world_frozen and hud.modal!="" and world.target_id=="storyteller","actual village storyteller E opens modal")
	await _tap(KEY_ESCAPE)
	await _place(Vector2(609,237))
	await _tap(KEY_E)
	_current()
	_check(game.current_map=="forest","old village forest route")
	await _place(Vector2(503,260))
	await _tap(KEY_E)
	_current()
	_check(game.current_map=="estate","old forest estate route")
	# Walk lower edge from real gate, avoiding old wall/structure footprints.
	await _hold(KEY_S,10)
	await _hold(KEY_D,278)
	_check(world.player.position.distance_to(Vector2(555,315))<45 and world.target_id=="shrine","actual WASD reaches shrine post")
	await _tap(KEY_E)
	_current()
	_check(game.current_map=="shrine" and game.story.visited_shrine and world.player.position.distance_to(Vector2(80,289))<1.0,"actual E enters seventh map and records visit")
	if game.current_map!="shrine":
		_cleanup()
		game.save_path=old_path
		quit(2)
		return
	_check(world.tiles is TileMapLayer and world.hall_sprite.texture.resource_path.ends_with("/shrine_hall.png") and world.bridge_sprite.texture.resource_path.ends_with("/shrine_bridge.png"),"independent tiles, shrine and bridge textures")
	_check(not world.traveler_node.visible and world.traveler_post.visible,"daytime traveler absent with alternative post")
	await _hold(KEY_W,35)
	await _hold(KEY_D,40)
	await _hold(KEY_W,17)
	_check(world.player.position.distance_to(Vector2(145,179))<45,"physical walk to mountain well")
	await _tap(KEY_E)
	_check(game.world_frozen and hud.modal!="" and world.target_id=="spring_water","actual E opens mountain well encounter")
	await _tap(KEY_ESCAPE)
	await _place(Vector2(145,190))
	await _hold(KEY_W,35)
	_check(world.player.position.y>=170 and world.player.position.y<190,"solid well foot blocks movement")
	await _place(Vector2(320,184))
	await _tap(KEY_E)
	_check(game.world_frozen and hud.modal!="" and world.target_id=="story","actual E opens shrine stone story")
	await _tap(KEY_ESCAPE)
	await _place(Vector2(320,190))
	await _hold(KEY_W,60)
	_check(world.player.position.y>170,"solid stone and hall foundations block movement")
	# Physical stream banks and bridge crossing in both directions.
	await _place(Vector2(353,300))
	await _hold(KEY_D,45)
	_check(world.player.position.x<384 and world.player.position.x>360,"water blocks off-bridge crossing")
	await _place(Vector2(350,236))
	await _hold(KEY_D,79)
	_check(world.player.position.x>449 and world.player.position.x<490,"actual bridge crosses to east pavilion bank")
	await _hold(KEY_W,35)
	_check(world.player.position.distance_to(Vector2(478,179))<45,"walkable path reaches pavilion")
	game.minute=750
	game.changed.emit()
	await _physics(2)
	_check(world.letter_sprite.visible and world.letter_sprite.texture.resource_path.ends_with("/shrine_letter.png"),"actual noon letter appears in pavilion")
	await _tap(KEY_E)
	_check(game.world_frozen and hud.modal!="" and world.target_id=="forgotten_letter","actual E opens pavilion encounter")
	await _tap(KEY_ESCAPE)
	await _place(Vector2(493,190))
	await _hold(KEY_W,35)
	_check(world.player.position.y>165 and world.player.position.y<190,"pavilion solid foundations")
	await _place(Vector2(490,283))
	await _tap(KEY_E)
	_check(game.world_frozen and hud.modal!="" and world.target_id=="traveler" and not world.traveler_node.visible,"inactive traveler sign gives real encounter panel")
	await _tap(KEY_ESCAPE)
	game.minute=1120
	game.changed.emit()
	await _physics(3)
	_check(world.traveler_node.visible and world.traveler_sprite.visible and not world.traveler_post.visible,"evening shows independent traveler animation")
	await _tap(KEY_E)
	_check(game.world_frozen and hud.modal!="" and world.target_id=="traveler","active traveler E opens encounter")
	var p:Vector2=world.player.position
	await _hold(KEY_D,12)
	_check(world.player.position.distance_to(p)<.1,"encounter modal freezes actual movement")
	await _tap(KEY_ESCAPE)
	game.day=91
	game.refresh_calendar()
	await _physics(3)
	_check(app.season_visual.season_id=="winter" and app.season_visual.replaced_trees.size()>0 and app.season_visual.snow_patches.size()>0,"shrine receives actual winter tree replacements and snow ground")
	await _place(Vector2(480,236))
	await _hold(KEY_A,80)
	_check(world.player.position.x<384,"bridge walkable east to west")
	await _place(Vector2(80,300))
	await _tap(KEY_E)
	_current()
	_check(game.current_map=="estate" and world.player.position.distance_to(Vector2(520,312))<1.0,"actual exit returns to safe estate coordinate")
	_check(game.story.visited_shrine,"visit remains persisted in state")
	await _tap(KEY_E)
	_current()
	_check(game.current_map=="shrine" and world.player.position.distance_to(Vector2(80,289))<1.0,"reenter shrine with valid spawn")
	_cleanup()
	game.save_path=old_path
	print("V09 WORLD %d/%d passed"%[checks-failed,checks])
	quit(0 if failed==0 else 1)
