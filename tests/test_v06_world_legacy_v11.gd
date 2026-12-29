extends SceneTree
## Real Main input and World/HUD business integration. Shop time advances use
## controlled hour fixtures; all tested entries, UI selections and map exits
## are production keyboard and viewport clicks.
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
		var event:=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.position=pos
		event.global_position=pos
		event.pressed=down
		root.push_input(event,true)
		await _frames()
	await _physics(2)
func _button(b:Button)->void:
	await _click(b.get_global_rect().get_center())
func _cleanup()->void:
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(game.save_path+suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func _run()->void:
	create_timer(90,true).timeout.connect(func():printerr("V06 World timeout");quit(3))
	game=root.get_node_or_null("Game")
	if game==null:
		quit(2)
		return
	old_path=game.save_path
	game.save_path="user://world-v06-%d.save"%OS.get_process_id()
	_cleanup()
	root.size=Vector2i(640,360)
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.start_new(false,true)
	await _physics(3)
	world=app.world
	_check(game.current_map=="home","actual Main initially home")
	# West approach fixture, walk real bridge, then north to village sign.
	await _place(Vector2(455,124))
	await _hold(KEY_D,94)
	await _hold(KEY_W,14)
	await _tap(KEY_E)
	world=app.world
	_check(game.current_map=="village","bridge and E enter village")
	await _hold(KEY_W,38)
	await _hold(KEY_D,146)
	await _hold(KEY_W,63)
	_check(world.player.position.distance_to(world.SHOP_SIGN_POS)<45.0 and world.target_id=="shop","walk village entrance and middle lane into shop sign reach")
	await _tap(KEY_E)
	world=app.world
	hud=app.hud
	_check(game.current_map=="shop" and world.player.position.distance_to(Vector2(80,289))<.2 and world.tiles is TileMapLayer,"E constructs actual shop map and correct spawn")
	if game.current_map!="shop":
		_cleanup()
		game.save_path=old_path
		quit(2)
		return
	_check(world.player_sprite is AnimatedSprite2D and not world.customer_node.visible and not world.employee_nodes.afu.visible and not world.employee_nodes.aning.visible and world.state_label.text.contains("未开业"),"unlicensed shop visit accurately displays no fabricated staff/customers")
	# Real entrance aisle and collision at counter.
	await _hold(KEY_W,60)
	await _hold(KEY_D,82)
	_check(world.player.position.distance_to(world.COUNTER_POS)<45 and world.target_id=="counter","walk actual indoor aisle to counter")
	await _hold(KEY_W,38)
	_check(world.player.position.y>166 and world.player.position.y<190,"counter foundation physically blocks movement")
	await _tap(KEY_E)
	_check(hud.modal=="business" and hud.business_tab=="shop" and game.world_frozen,"E at counter opens actual shop page and freezes")
	var frozen_pos:Vector2=world.player.position
	var frozen_minute:int=game.minute
	await _hold(KEY_D,20)
	game.advance_minutes(120)
	_check(world.player.position.distance_to(frozen_pos)<.1 and game.minute==frozen_minute,"shop modal freezes indoor physics and time")
	var old_coins:int=game.coins
	await _button(hud.business_open_button)
	_check(game.business.owned and game.business.open and game.coins==old_coins-80,"actual license button spends exactly 80 once")
	game.add_item("cabbage",3)
	for i in hud.business_rows.size():
		if str(hud.business_rows[i].id)=="cabbage":
			await _button(hud.business_choices[i])
			break
	for i in 3:await _button(hud.business_deposit)
	_check(int(game.business.stock.cabbage)==3 and world.visible_stock_count==3 and world.stock_sprites.has("cabbage"),"actual inventory placement updates visible item rack")
	await _tap(KEY_ESCAPE)
	game.minute=530
	game.advance_minutes(10)
	await _physics(3)
	_check(int(game.business.total_sales)==1 and int(game.business.cash)==16 and int(game.business.stock.cabbage)==2 and world.visible_stock_count==2,"actual hourly sale updates both Game and displayed stock")
	_check(world.customer_node.visible and world.last_sale_total==1 and world.last_sale_item=="cabbage" and world.last_sale_price==16 and world.sale_feedback.text.contains("16"),"real committed sale signal creates exact customer visual and price")
	await _physics(190)
	_check(not world.customer_node.visible and int(game.business.total_sales)==1,"customer expires visually without fabricated sales")
	# Worktable physical geometry and actual E production page.
	await _place(Vector2(467,190))
	await _hold(KEY_W,40)
	_check(world.player.position.y>166 and world.player.position.y<190,"worktable base physically blocks movement")
	await _tap(KEY_E)
	_check(hud.modal=="business" and hud.business_tab=="production" and game.world_frozen,"E at worktable opens production page")
	for i in hud.production_rows.size():
		if str(hud.production_rows[i].id)=="plank":
			await _button(hud.production_choices[i])
			break
	await _button(hud.production_confirm)
	_check(game.business.production.size()==1 and int(game.business.production[0].remaining_hours)==2,"actual worktable UI queues two-hour production")
	await _tap(KEY_ESCAPE)
	await _place(world.STAFF_POS+Vector2(0,10))
	await _tap(KEY_E)
	_check(hud.modal=="business" and hud.business_tab=="staff","E staff board opens actual staffing page")
	await _button(hud.staff_hire.afu)
	await _button(hud.staff_role_buttons.afu.sales)
	await _button(hud.staff_hire.aning)
	await _button(hud.staff_role_buttons.aning.production)
	_check(world.employee_nodes.afu.visible and world.employee_nodes.aning.visible and world.employee_visual_state.afu=="sales" and world.employee_visual_state.aning=="production","actual hire/assign UI updates both visible employee roles")
	var afu_frame:AtlasTexture=world.employee_sprites.afu.sprite_frames.get_frame_texture("idle",0)
	var aning_frame:AtlasTexture=world.employee_sprites.aning.sprite_frames.get_frame_texture("idle",0)
	_check(afu_frame.atlas.resource_path.ends_with("/afu.png") and aning_frame.atlas.resource_path.ends_with("/aning.png"),"employees use independent authored sprite sheets")
	await _tap(KEY_ESCAPE)
	# Leave with actual E, allow employed staff to work while map is village.
	await _place(Vector2(80,299))
	await _tap(KEY_E)
	world=app.world
	hud=app.hud
	_check(game.current_map=="village" and world.player.position.distance_to(Vector2(318,151))<.2,"return E restores correct village middle-lane spawn")
	game.advance_minutes(120)
	await _physics(3)
	_check(int(game.business.total_sales)==3 and int(game.business.stock.cabbage)==0 and int(game.business.warehouse.plank)==1 and game.business.production.is_empty(),"paid sales/production employees operate while player away")
	await _tap(KEY_E)
	world=app.world
	hud=app.hud
	_check(game.current_map=="shop" and world.employee_visual_state.afu=="sales" and world.employee_visual_state.aning=="production" and world.visible_product_count==1 and world.warehouse_sprites.has("plank"),"reenter reconstructs hired staff, completed warehouse product and state")
	_check(not world.customer_node.visible and world.last_sale_total==int(game.business.total_sales),"reentry never replays historic sales as fake customer")
	await _place(Vector2(363,202))
	var saved:Vector2=world.player.position
	var sales:int=game.business.total_sales
	_check(game.save_game(saved),"save legal shop position and business state")
	app.show_title()
	await _frames(3)
	app.resume_game()
	await _physics(3)
	world=app.world
	_check(game.current_map=="shop" and world.player.position.distance_to(saved)<.1 and int(game.business.total_sales)==sales and world.employee_nodes.afu.visible and world.warehouse_sprites.has("plank"),"continue rebuilds exact shop position plus business visuals")
	_cleanup()
	game.save_path=old_path
	print("V0.6 WORLD ",checks-failed,"/",checks," passed")
	quit(0 if failed==0 else 1)
