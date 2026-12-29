extends SceneTree
## User-path regression: real main/title, inputs, world interactions and modal
## transactions. Positions at later landmarks are isolated test shortcuts.
const Guide=preload("res://scripts/opening_v15.gd")
var app:Node
var game:Node
var world:Node2D
var hud:CanvasLayer
var checks:int=0
var fails:int=0
var capture:bool=false
func _initialize()->void:call_deferred("_run")
func check(ok:bool,label:String)->void:
	checks+=1
	if ok:print("PASS ",label)
	else:fails+=1;printerr("FAIL ",label)
func frames(n:int=2)->void:
	for i in range(n):
		await physics_frame
		await process_frame
func button(node:Node,label:String)->Button:
	if node is Button and node.text==label:return node
	for child in node.get_children():
		var b:=button(child,label)
		if b:return b
	return null
func click(node:Node,label:String)->bool:
	var b:=button(node,label)
	if b==null or b.disabled:return false
	b.pressed.emit()
	await frames()
	return true
func key(code:int,pressed:bool)->void:
	var e:=InputEventKey.new()
	e.keycode=code;e.physical_keycode=code;e.pressed=pressed
	Input.parse_input_event(e);Input.flush_buffered_events()
func tap(code:int)->void:
	key(code,true);await frames();key(code,false);await frames()
func walk(code:int,n:int)->void:
	key(code,true);await frames(n);key(code,false);await frames()
func place(pos:Vector2)->void:
	world.player.position=pos
	world.player.velocity=Vector2.ZERO
	await frames()
func field_click(index:int,slot:int)->void:
	await tap(KEY_1+slot)
	var position:Vector2=world.get_global_transform_with_canvas()*(Vector2(world._field_cell(index)*32)+Vector2(16,16))
	for pressed in [true,false]:
		var e:=InputEventMouseButton.new()
		e.button_index=MOUSE_BUTTON_LEFT;e.position=position;e.global_position=position;e.pressed=pressed
		root.push_input(e,true)
		await frames()
func stage(expected:String)->bool:
	var goal:Dictionary=Guide.choose(game)
	if goal.get("id","")!=expected:printerr("  expected ",expected," got ",goal)
	return goal.get("id","")==expected
func photo(name:String)->void:
	if not capture:return
	await frames(4)
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	if img==null or img.is_empty():printerr("Empty screenshot ",name);return
	img.save_png("user://"+name+".png")
func cleanup()->void:
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func _run()->void:
	create_timer(150,true).timeout.connect(func():printerr("V15 timeout");quit(3))
	capture="--capture-opening" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless"
	game=root.get_node("Game")
	game.save_path="user://v15-opening-%d.save"%OS.get_process_id()
	cleanup();root.size=Vector2i(1280,720)
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app);await frames()
	check(await click(app.menu_root,"新游戏") and app.subpage=="intro","title enters atmospheric intro without auto-start")
	await photo("v15-intro")
	check(await click(app.subpage_root,"入院"),"actual intro enters game")
	world=app.world;hud=app.hud
	check(game.day==1 and game.coins==8 and game.item_count("cabbage_seed")==2,"real sparse start unchanged")
	check(stage("drink") and hud.opening_panel.visible and not hud.social_button.visible and not hud.quest_panel.visible and not hud.slot_buttons[4].visible and hud.slot_buttons[7].visible,"one goal and simplified compact hotbar")
	check(world.opening_marker.visible and world.opening_marker.position.distance_to(Vector2(435,235))<1,"real well waypoint")
	await photo("v15-opening")
	hud.menus_toggle.pressed.emit();await frames()
	check(hud.social_button.visible and hud.route_button.visible and not hud.opening_panel.visible,"full menu accessible at any time")
	await photo("v15-full-menu")
	hud.menus_toggle.pressed.emit();await frames()
	var start:Vector2=world.player.position
	await walk(KEY_D,58)
	check(world.player.position.x>start.x+50 and world.player.position.distance_to(Vector2(435,235))<=45,"genuine movement toward well")
	await tap(KEY_F)
	check(int(game.progression.metrics.drinks)==1 and stage("berry"),"real F drinks then advances goal automatically")
	await photo("v15-berry-directed")
	await place(Vector2(252,294));await tap(KEY_E)
	check(game.item_count("berry")>0 and stage("eat"),"actual E gathers berries")
	await tap(KEY_B)
	var idx:int=-1
	for i in game.inventory.size():
		if game.inventory[i].id=="berry":idx=i;break
	check(hud.modal=="bag" and idx>=0,"actual B opens bag")
	if idx>=0:
		hud.inventory_buttons[idx].pressed.emit();await frames()
		hud.inventory_use.pressed.emit();await frames()
	await tap(KEY_ESCAPE)
	check(int(game.progression.metrics.meals)>0 and stage("plant"),"real consume changes next guide")
	await place(Vector2(70,225));await field_click(0,3);await field_click(1,3)
	check(game.fields[0].stage=="seed" and game.fields[1].stage=="seed" and stage("fill"),"two real seed clicks, next missing water")
	await place(Vector2(435,247));await tap(KEY_E)
	check(game.water==game.water_capacity() and stage("water"),"world E fills watering can")
	await photo("v15-watering-directed")
	await place(Vector2(70,225));await field_click(0,2);await field_click(1,2)
	check(game.fields[0].watered and game.fields[1].watered and stage("wood"),"real waterings lead to roof materials")
	await place(Vector2(274,148));await tap(KEY_E)
	check(game.item_count("wood")==2 and stage("stone"),"real wood collection")
	await place(Vector2(592,270));await tap(KEY_E)
	check(game.item_count("stone")==2 and stage("rest"),"stone and first day rest cue")
	await place(Vector2(130,186));await tap(KEY_E)
	check(hud.modal=="sleep","actual sleep interaction")
	await photo("v15-first-night")
	check(await click(hud.overlay,"安心休息") and game.day==2 and game.fields[0].stage=="seedling","real next day seedlings")
	await place(Vector2(70,225));await field_click(0,2);await field_click(1,2)
	await place(Vector2(274,148));await tap(KEY_E)
	check(stage("repair") and game.item_count("wood")==4,"next morning material permits repair without goal claim")
	await place(Vector2(252,164));await tap(KEY_E)
	check(hud.modal=="progression" and hud.progress_tab=="repair","E repair post opens right tab, no menu chase")
	var coins:int=game.coins
	if hud.progress_buttons.has("repair"):hud.progress_buttons.repair.pressed.emit()
	await frames()
	check(int(game.progression.home_level)==1 and game.item_count("wood")==1 and game.item_count("stone")==0 and game.coins==coins,"repair real materials consumed")
	await tap(KEY_ESCAPE)
	await photo("v15-repaired")
	await place(Vector2(130,186));await tap(KEY_E)
	check(await click(hud.overlay,"安心休息") and game.day==3 and game.fields[0].stage=="mature","second sleep matures cabbage")
	await place(Vector2(48,208));await tap(KEY_E)
	check(game.item_count("cabbage")>0 and stage("trade"),"E harvest real cabbage")
	await place(Vector2(214,185));await tap(KEY_E)
	check(hud.modal=="trade" and not hud.trade_button.disabled,"actual E trade")
	hud.trade_button.pressed.emit();await frames()
	await tap(KEY_ESCAPE)
	check(game.first_sale_rewarded and game.coins>coins,"actual first sale")
	check(not Guide.active(game) and hud.opening_panel.visible and not hud.social_button.visible and not world.opening_marker.visible and hud.opening_title.text.contains("自在浮生"),"guide naturally ends after shelter and first sale without dumping menus")
	await photo("v15-freedom")
	check(game.save_game(),"ordinary save succeeds")
	var state:Dictionary=game._state(game.player_position)
	check(game.load_game() and game._state(game.player_position)==state,"same schema unchanged by guide")
	app.start_new(false,true);await frames();world=app.world;hud=app.hud
	check(not Guide.active(game) and not hud.opening_panel.visible and hud.social_button.visible and not world.opening_marker.visible,"legacy start stays full normal HUD")
	cleanup()
	app.queue_free()
	await frames(3)
	print("V15 OPENING ",checks-fails,"/",checks)
	quit(0 if fails==0 else 1)
