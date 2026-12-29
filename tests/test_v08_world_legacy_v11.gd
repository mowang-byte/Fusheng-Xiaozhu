extends SceneTree
## Real Main world/HUD integration for V0.8 estate; actual movement and E route,
## actual purchase/upgrade/build/dispatch button events. Explicit materials and
## season/day fixtures isolate this test from unrelated grinding.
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
func _click(pos:Vector2)->void:
	var motion:=InputEventMouseMotion.new()
	motion.position=pos
	motion.global_position=pos
	root.push_input(motion,true)
	await _frames()
	for down in [true,false]:
		var e:=InputEventMouseButton.new()
		e.button_index=MOUSE_BUTTON_LEFT
		e.position=pos
		e.global_position=pos
		e.pressed=down
		root.push_input(e,true)
		await _frames()
	await _physics(3)
func _button(b:Button)->void:
	await _click(b.get_global_rect().get_center())
func _current()->void:
	world=app.world
	hud=app.hud
func _cleanup()->void:
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(game.save_path+suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func _run()->void:
	create_timer(180,true).timeout.connect(func():printerr("V08 World timeout");quit(3))
	game=root.get_node_or_null("Game")
	if game==null:
		quit(2)
		return
	old_path=game.save_path
	game.save_path="user://world-v08-%d.save"%OS.get_process_id()
	_cleanup()
	root.size=Vector2i(640,360)
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.start_new(false,true)
	await _physics(3)
	_current()
	_check(game.current_map=="home","Main begins at actual home")
	await _place(Vector2(455,124))
	await _hold(KEY_D,94)
	await _hold(KEY_W,14)
	await _tap(KEY_E)
	_current()
	_check(game.current_map=="village","actual bridge E enters village")
	await _place(Vector2(609,237))
	await _tap(KEY_E)
	_current()
	_check(game.current_map=="forest" and world.player.position.distance_to(Vector2(80,289))<.2,"actual E enters forest")
	# Walk the lower clearing below logs, west of last pine root, then up
	# to the new eastern route post. No direct map signal or teleport.
	await _hold(KEY_S,7)
	await _hold(KEY_D,244)
	await _hold(KEY_W,28)
	await _hold(KEY_D,15)
	_check(world.player.position.distance_to(world.ESTATE_SIGN_POS)<45 and world.target_id=="estate","physical forest lower trail reaches estate sign")
	await _tap(KEY_E)
	_current()
	_check(game.current_map=="estate" and world.player.position.distance_to(Vector2(80,289))<.2 and world.tiles is TileMapLayer,"E opens actual estate and correct spawn")
	if game.current_map!="estate":
		_cleanup()
		game.save_path=old_path
		quit(2)
		return
	_check(world.hall_sprite.texture.resource_path.ends_with("/estate_plot.png") and world.hall_body==null and world.facility_sprites.size()==4 and world.facility_bodies.is_empty() and not world.steward_node.visible,"unowned estate shows actual unbuilt plots, no fake hall or staff")
	# Walk central path from entrance toward deed board.
	await _hold(KEY_W,49)
	await _hold(KEY_D,146)
	_check(world.player.position.distance_to(world.DEED_POS)<45 and world.target_id=="deed","actual WASD reaches deed board via open road")
	await _tap(KEY_E)
	_check(hud.modal=="estate" and hud.estate_tab=="overview" and game.world_frozen,"E deed opens management and freezes")
	var coins_before:int=game.coins
	_check(hud.estate_buttons.upgrade.disabled and int(game.estate.level)==0,"insufficient initial build materials disable purchase")
	await _button(hud.estate_buttons.upgrade)
	_check(int(game.estate.level)==0 and game.coins==coins_before,"disabled purchase causes no loss")
	# Explicit material/coin fixtures for staged world art and real buttons.
	game.coins=500
	game.add_item("wood",30)
	game.add_item("stone",30)
	game.add_item("plank",10)
	game.add_item("feed",3)
	game.changed.emit()
	await _button(hud.estate_buttons.upgrade)
	_check(int(game.estate.level)==1 and world.hall_sprite.texture.resource_path.ends_with("/estate_hall_1.png") and world.hall_body!=null and world.wall_sprites.size()==3,"actual purchase materializes first hall, wall and collision")
	var original_size:Vector2=world.hall_sprite.texture.get_size()
	await _button(hud.estate_buttons.upgrade)
	_check(int(game.estate.level)==2 and world.hall_sprite.texture.resource_path.ends_with("/estate_hall_2.png") and world.wall_sprites.size()==5 and world.hall_sprite.texture.get_size()==original_size,"actual level 2 swaps same-footprint hall and adds walls")
	await _button(hud.estate_buttons.upgrade)
	_check(int(game.estate.level)==3 and world.hall_sprite.texture.resource_path.ends_with("/estate_hall_3.png") and world.wall_sprites.size()==7 and hud.estate_buttons.upgrade.disabled,"actual level 3 visible hall and full perimeter")
	await _button(hud.estate_buttons.hire)
	var zhou_frame:AtlasTexture=world.steward_sprite.sprite_frames.get_frame_texture("down",0)
	_check(bool(game.estate.steward) and world.steward_node.visible and zhou_frame.atlas.resource_path.ends_with("/zhou.png"),"actual hire button displays independent Old Zhou")
	await _button(hud.estate_tabs.facilities)
	for id in ["farm","lumber","coop","mill"]:
		await _button(hud.estate_rows[id].button)
	var facilities_ok:=true
	for id in ["farm","lumber","coop","mill"]:
		facilities_ok=facilities_ok and bool(game.estate.facilities.get(id,false)) and world.facility_bodies.has(id) and world.facility_sprites[id].texture.resource_path.ends_with("/estate_"+id+".png")
	_check(facilities_ok,"all four actual build buttons replace plots with independent facility art/solid foundations")
	await _button(hud.estate_rows.lumber.button)
	_check(not game.estate.enabled.lumber and world.facility_labels.lumber.text.contains("停工") and world.facility_sprites.lumber.modulate!=Color.WHITE,"disable control reflects paused facility art and label")
	await _button(hud.estate_rows.lumber.button)
	_check(bool(game.estate.enabled.lumber) and world.facility_sprites.lumber.modulate==Color.WHITE,"reenable restores active facility visual")
	await _button(hud.estate_tabs.supplies)
	await _button(hud.estate_rows.cabbage_seed.five)
	await _button(hud.estate_rows.feed.one)
	await _button(hud.estate_rows.wood.five)
	_check(int(game.estate.supplies.cabbage_seed)==5 and int(game.estate.supplies.feed)==1 and int(game.estate.supplies.wood)==5,"actual supply buttons fill estate store")
	await _tap(KEY_ESCAPE)
	# Actual solid footing checks in two locations.
	await _place(Vector2(320,162))
	await _hold(KEY_W,40)
	_check(world.player.position.y>137 and world.player.position.y<162,"built hall foundation physically blocks movement")
	await _place(Vector2(140,190))
	await _hold(KEY_W,40)
	_check(world.player.position.y>163 and world.player.position.y<190,"built farm footprint physically blocks movement")
	await _tap(KEY_E)
	_check(hud.modal=="estate" and world.target_id=="farm","actual E facility access opens same estate panel")
	await _tap(KEY_ESCAPE)
	await _place(Vector2(365,185))
	await _tap(KEY_E)
	_check(hud.modal=="estate" and world.steward_node.visible,"actual E Old Zhou is usable")
	await _tap(KEY_ESCAPE)
	game.sleep_day()
	await _physics(3)
	_check(bool(game.estate.farm_planted) and world.facility_sprites.farm.texture.resource_path.ends_with("/estate_farm_planted.png") and world.facility_labels.farm.text.contains("已播种"),"actual daily planting changes independent farm PNG")
	game.sleep_day()
	await _physics(3)
	_check(not bool(game.estate.farm_planted) and int(game.estate.warehouse.cabbage)==2 and world.facility_sprites.farm.texture.resource_path.ends_with("/estate_farm.png"),"actual next-day harvest restores soil visual and real warehouse")
	# Universal outdoor season works on estate ground and trees.
	game.day=91
	game.refresh_calendar()
	await _physics(3)
	var season:Node2D=app.season_visual
	_check(season.map_id=="estate" and season.season_id=="winter" and season.weather_id=="snow" and season.replaced_trees.size()>0 and season.snow_patches.size()>0 and season.particle_kinds.has("snowflake"),"estate actual winter variant and snow layer")
	await _place(Vector2(80,299))
	await _tap(KEY_E)
	_current()
	_check(game.current_map=="forest" and world.player.position.distance_to(Vector2(503,260))<.2,"actual return E restores safe forest spawn")
	await _tap(KEY_E)
	_current()
	_check(game.current_map=="estate" and int(game.estate.level)==3 and world.facility_bodies.size()==4 and world.steward_node.visible and int(game.estate.warehouse.cabbage)==2,"actual reentry rebuilds saved estate stage, facilities, steward and production")
	await _place(Vector2(320,226))
	var saved:Vector2=world.player.position
	_check(game.save_game(saved),"save actual legal estate position")
	app.show_title()
	await _frames(3)
	app.resume_game()
	await _physics(3)
	_current()
	_check(game.current_map=="estate" and world.player.position.distance_to(saved)<.1 and world.hall_sprite.texture.resource_path.ends_with("/estate_hall_3.png"),"continue restores exact estate location and stage")
	_cleanup()
	game.save_path=old_path
	print("V0.8 WORLD ",checks-failed,"/",checks," passed")
	quit(0 if failed==0 else 1)
