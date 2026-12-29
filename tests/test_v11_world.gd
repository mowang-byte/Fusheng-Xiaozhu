extends SceneTree
## Actual Main exploration and scroll-camera tests. Old route anchors retained;
## input-driven walks reach new discoveries and return, including saved negative positions.
var app:Node
var game:Node
var world:Node2D
var season:Node2D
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
	season=app.season_visual
	hud=app.hud
func _cleanup()->void:
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(game.save_path+suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))

func _camera_ok()->bool:
	var center:Vector2=world.camera.get_screen_center_position()
	return center.distance_to(world.player.position)<2.0
func _route(pos:Vector2,target:String)->void:
	await _place(pos)
	await _tap(KEY_E)
	await _physics(4)
	_current()
	_check(game.current_map==target,"actual old E route to "+target)
func _expanded(label:String)->void:
	_check(world.tiles.get_used_cells().size()==240 and world.expansion.tiles.get_used_cells().size()==1372,label+" 1612 total real terrain cells, preserves 240 legacy cells")
	_check(world.camera.limit_left==-512 and world.camera.limit_right==1152 and world.camera.limit_top==-288 and world.camera.limit_bottom==704,label+" true expanded camera limits")
	await _physics(3)
	_check(_camera_ok(),label+" spawn camera centered on character")
func _run()->void:
	create_timer(240,true).timeout.connect(func():printerr("V11 World timeout");quit(3))
	game=root.get_node("Game")
	old_path=game.save_path
	game.save_path="user://world-v11-%d.save"%OS.get_process_id()
	_cleanup()
	root.size=Vector2i(640,360)
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.start_new(false,false)
	await _physics(3)
	_current()
	# First-run help may be present; close via real Esc.
	if game.world_frozen:await _tap(KEY_ESCAPE)
	_check(game.current_map=="home","new survival Main home")
	await _expanded("home")
	_check(world.house_sprite.texture.resource_path.ends_with("house_ruined.png"),"new survival home has real ruined house sprite")
	_check(world.night.color.r>.90 and world.night.color.g>.84,"06:00 dawn is readable warm light")
	# Mouse input is expressed in real canvas coordinates after the camera scroll.
	await _place(Vector2(48,226))
	game.select_slot(0)
	var point:Vector2=world.get_global_transform_with_canvas()*Vector2(48,208)
	for pressed in [true,false]:
		var event:=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.position=point
		event.global_position=point
		event.pressed=pressed
		root.push_input(event,true)
		await process_frame
	_check(game.fields[0].stage=="tilled","actual camera-transformed mouse tills original field")
	await _place(Vector2(252,156))
	await _tap(KEY_E)
	_check(game.world_frozen and hud.modal=="progression","actual E repair post opens progression modal")
	await _tap(KEY_ESCAPE)
	# Fixture supplies permit real transactions; no direct milestone mutation.
	game.day=8
	game.coins=100
	game.add_item("wood",20)
	game.add_item("stone",15)
	game.changed.emit()
	for level in [1,2,3]:
		_check(game.repair_home(),"actual stage "+str(level)+" repair transaction")
		await _physics(2)
		var expected:String=["","house_repaired.png","house_improved.png","house.png"][level]
		_check(world.house_sprite.texture.resource_path.ends_with(expected) and world.repair_decors[level][0].visible,"visible house stage "+str(level)+" and new courtyard decorations")
	# Move from original courtyard into new southern/western meadow on actual keys.
	await _place(Vector2(320,240))
	await _hold(KEY_S,111)
	_check(world.player.position.y>384 and _camera_ok(),"player genuinely walks south beyond old boundary; scrolling centered camera")
	await _hold(KEY_A,302)
	_check(world.player.position.x<0 and _camera_ok(),"player genuinely walks west beyond old boundary")
	await _tap(KEY_E)
	_check(game.progression.discovered.has("home_blossom"),"actual E discovery at reachable blossom vista")
	var saved:Vector2=world.player.position
	_check(game.save_game(),"save negative exploration position")
	app.show_title()
	await _physics(4)
	app.resume_game()
	await _physics(4)
	_current()
	_check(world.player.position.distance_to(saved)<.1 and game.progression.discovered.has("home_blossom"),"Continue restores negative explored coordinate and discovery")
	_check(_camera_ok(),"camera centered after negative coordinate Continue")
	# New southern span of the river is a physical obstacle except real bridge.
	await _place(Vector2(448,405))
	await _hold(KEY_D,38)
	_check(world.player.position.x<480,"new extended river stops real movement")
	await _place(Vector2(440,469))
	await _hold(KEY_D,114)
	_check(world.player.position.x>576,"second actual bridge crosses expanded river")
	await _hold(KEY_A,114)
	_check(world.player.position.x<480,"second bridge walkable in reverse")
	await _route(Vector2(600,96),"village")
	await _expanded("village")
	await _hold(KEY_S,82)
	await _hold(KEY_D,444)
	_check(world.player.position.x>640 and world.player.position.y>384 and _camera_ok(),"physical southeast village market exploration")
	await _tap(KEY_E)
	_check(game.progression.discovered.has("village_market"),"actual E discovers village market")
	await _route(Vector2(609,237),"forest")
	await _expanded("forest")
	await _hold(KEY_S,90)
	await _hold(KEY_A,155)
	await _hold(KEY_W,300)
	_check(world.player.position.x<0 and world.player.position.y<0 and _camera_ok(),"physical forest external trail to northwestern falls")
	await _tap(KEY_E)
	_check(game.progression.discovered.has("forest_falls"),"actual E discovers forest falls")
	var fall:Texture2D=world.expansion.waterfall_sprite.texture
	await _physics(28)
	_check(world.expansion.waterfall_sprite.texture!=fall,"actual waterfall independent frame animation")
	await _tap(KEY_B)
	var clock:float=world.expansion._clock
	var texture:Texture2D=world.expansion.waterfall_sprite.texture
	await _physics(30)
	_check(game.world_frozen and world.expansion._clock==clock and world.expansion.waterfall_sprite.texture==texture,"real bag freezes extension animation")
	await _tap(KEY_ESCAPE)
	game.minute=1320
	game.changed.emit()
	await _physics(3)
	_check(world.night.color.r<.60 and world.night.color.b>.65,"real late night remains blue and dark")
	game.day=91
	game.refresh_calendar()
	await _physics(4)
	_check(season.winter_ground_active and season.extension_atlas.texture==season.extension_winter and season.screen_fx is CanvasLayer,"actual extension snowy ground and camera-independent weather")
	game.day=113
	game.refresh_calendar()
	await _physics(4)
	_check(season.extension_atlas.texture==season.extension_original and not season.winter_ground_active,"spring restores extension source exactly")
	await _route(Vector2(503,260),"estate")
	await _route(Vector2(80,300),"forest")
	await _route(Vector2(80,300),"village")
	await _route(Vector2(80,300),"home")
	_check(game.progression.discovered.size()==3,"all three discoveries persist after map roundtrip")
	_cleanup()
	game.save_path=old_path
	print("V11 WORLD %d/%d passed"%[checks-failed,checks])
	await root.get_node("Soundscape").shutdown_audio()
	quit(0 if failed==0 else 1)
