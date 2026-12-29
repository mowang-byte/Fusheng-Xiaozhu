extends SceneTree
## V1.4 actual Main garden expansion, ten new facilities and real guest.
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
			while hud.build_page<int(i/7):await _button(hud.build_pager.get_meta("next"))
			while hud.build_page>int(i/7):await _button(hud.build_pager.get_meta("prev"))
			await _button(hud.build_choices[i])
			await _button(hud.build_confirm)
			return
func _cleanup()->void:
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(game.save_path+suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))

func _current()->void:
	world=app.world
	hud=app.hud
func _click_world(p:Vector2)->void:
	await _click(world.get_global_transform_with_canvas()*p)
func _motion_world(p:Vector2)->void:
	await _motion(world.get_global_transform_with_canvas()*p)
func _route(pos:Vector2,target:String)->void:
	await _place(pos)
	await _tap(KEY_E)
	await _physics(4)
	_current()
	_check(game.current_map==target,"actual E route "+target)
func _fund()->void:
	game.day=35
	game.minute=500
	game.refresh_calendar()
	game.coins=3000
	for id in ["wood","stone","fiber","herb"]:
		game.add_item(id,45 if id in ["wood","stone"] else 20)
	game.changed.emit()
func _build(kind:String,cell:Vector2i,checks:bool=true)->String:
	await _select(kind)
	if checks:_check(world.build_active and world.build_kind==kind,"actual catalog picks "+kind)
	var p:=Vector2(cell*32)+Vector2(16,16)
	await _motion_world(p)
	if checks:_check(world.ghost_cell==cell and world.ghost_reason.is_empty() and world.ghost_fill.color.g>world.ghost_fill.color.r,"actual green ghost at east cell "+str(cell))
	await _click_world(p)
	var id:String=game.find_building(cell)
	if checks:_check(not id.is_empty() and world.building_nodes.has(id),"actual mouse places "+kind)
	await _tap(KEY_ESCAPE)
	return id
func _run()->void:
	create_timer(300,true).timeout.connect(func():printerr("V14 World timeout");quit(3))
	game=root.get_node("Game")
	old_path=game.save_path
	game.save_path="user://world-v14-%d.save"%OS.get_process_id()
	_cleanup()
	root.size=Vector2i(640,360)
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.start_new(false,true)
	await _physics(3)
	_current()
	if game.world_frozen:await _tap(KEY_ESCAPE)
	_fund()
	await _route(Vector2(305,290),"yard")
	_check(not world.expanded and world.tiles.get_used_cells().size()==240 and world.camera.limit_right==640,"original yard size remains locked before purchase")
	await _place(Vector2(616,208))
	await _hold(KEY_D,40)
	_check(world.player.position.x<640,"actual unpurchased east boundary blocks")
	await _place(Vector2(80,289))
	var old_id:String=await _build("bench",Vector2i(6,3),false)
	_check(not old_id.is_empty() and world.building_bodies.has(old_id),"existing old courtyard real build before expansion")
	await _place(world.GARDEN_BOARD_POS)
	await _tap(KEY_E)
	_check(hud.modal=="garden" and game.world_frozen,"actual E garden design board")
	await _button(hud.garden_tabs.expansion)
	_check(hud.garden_tab=="expansion" and not hud.garden_buttons.expand.disabled,"actual expansion tab displays eligible cost")
	var saved:Vector2=world.player.position
	var coins:int=game.coins
	var previous:WeakRef=weakref(world)
	await _button(hud.garden_buttons.expand)
	await _physics(8)
	_current()
	_check(game.garden_expanded() and world.expanded and world.tiles.get_used_cells().size()==720 and previous.get_ref()==null,"actual GUI purchase opens new 36×20 yard and rebuilds")
	_check(game.coins==coins-420 and world.player.position.distance_to(saved)<1.0 and world.building_nodes.has(old_id),"real expansion cost, player and original building preserved")
	_check(world.camera.limit_right==1152 and world.camera.limit_bottom==640 and not game.world_frozen,"expanded camera limits and resumed input")
	await _place(Vector2(320,208))
	await _hold(KEY_D,305)
	_check(world.player.position.x>640 and world.player.position.x<850,"actual WASD reaches purchased east plots")
	_check(world.camera.get_screen_center_position().distance_to(world.player.position)<3,"east scrolling camera follows player")
	await _select("garden_arch")
	await _motion_world(Vector2(19*32+16,5*32+16))
	_check(not world.ghost_reason.is_empty(),"connector footprint is illegal")
	await _motion_world(Vector2(22*32+16,6*32+16))
	_check(world.ghost_reason.contains("主路"),"east row6 protected")
	var before_cell:Vector2i=world.ghost_cell
	await _hold(KEY_A,32)
	_check(world.ghost_cell.x<before_cell.x,"stationary screen mouse follows scrolling world cell")
	await _tap(KEY_ESCAPE)
	await _place(Vector2(900,400))
	await _select("viewing_pavilion")
	await _motion_world(Vector2(30*32+16,11*32+16))
	_check(world.ghost_reason.contains("主路"),"footprint spanning protected east row12 rejected")
	await _tap(KEY_ESCAPE)
	await _place(Vector2(820,208))
	var kinds:Array[String]=["tea_table","bamboo_lattice","flower_bed","garden_rock","willow_planter","pebble_path","hanging_lantern","garden_arch","stepping_stone","viewing_pavilion"]
	var cells:Array[Vector2i]=[Vector2i(22,3),Vector2i(24,3),Vector2i(25,3),Vector2i(31,4),Vector2i(30,4),Vector2i(21,4),Vector2i(24,5),Vector2i(20,5),Vector2i(22,5),Vector2i(28,8)]
	var ids:Dictionary={}
	var retained:Node=world.building_nodes[old_id]
	for i in kinds.size():
		var kind:=kinds[i]
		var cell:=cells[i]
		if kind=="viewing_pavilion":await _place(Vector2(900,350))
		var id:String=await _build(kind,cell)
		ids[kind]=id
		if id.is_empty():continue
		var is_solid:bool=bool(game.building_catalog[kind].solid)
		var sprite:Sprite2D=world.building_nodes[id].get_child(0)
		_check((sprite.texture.resource_path.ends_with("/v14_world/build_"+kind+".png") or (kind=="flower_bed" and sprite.texture.resource_path.ends_with("build_flower_bed_summer.png"))) and world.building_bodies.has(id)==is_solid,kind+" correct independent authored art / true solid setting")
		if is_solid:
			var size:Array=game.building_catalog[kind]["size"]
			_check(world.building_bodies[id].get_child(0).shape.size==Vector2(float(size[0])*32,float(size[1])*32),kind+" real footprint collider")
	_check(world.building_nodes[old_id]==retained,"incremental rebuild retained old unchanged holder")
	await _place(Vector2(820,208))
	var tea_bench:String=await _build("bench",Vector2i(22,4),false)
	_check(not tea_bench.is_empty() and bool(game.garden_theme_status("tea_retreat").qualifies),"real adjacent tea table, lattice, bench, flower bed qualify tea retreat")
	await _place(Vector2(682,112))
	await _hold(KEY_D,45)
	_check(world.player.position.x<704,"real tea table collider blocks player")
	await _place(Vector2(675,208))
	await _hold(KEY_W,35)
	_check(world.player.position.y<160,"walkable arch lets character pass through its opening")
	var flower_id:String=ids.get("flower_bed","")
	var lantern_id:String=ids.get("hanging_lantern","")
	game.day=85
	game.minute=1320
	game.refresh_calendar()
	await _physics(4)
	_check(world.seasonal_buildings[flower_id].texture.resource_path.ends_with("_winter.png") and world.seasonal_buildings[lantern_id].texture.resource_path.ends_with("_night.png") and world.building_glows[lantern_id].modulate.a>.5,"actual winter flower variation and warm dusk lantern")
	game.day=113
	game.minute=500
	game.refresh_calendar()
	await _physics(4)
	_check(world.seasonal_buildings[flower_id].texture.resource_path.ends_with("build_flower_bed.png") and world.building_glows[lantern_id].modulate.a==0.0,"season/day restore without building reconstruction")
	await _place(Vector2(160,490))
	await _hold(KEY_D,50)
	_check(world.player.position.x<192,"expanded ornamental pond has physical water barrier")
	await _place(world.GARDEN_BOARD_POS)
	await _tap(KEY_E)
	if hud.garden_rows.has("tea_retreat"):await _button(hud.garden_rows.tea_retreat.button)
	await _button(hud.garden_buttons.claim)
	_check(bool(game.garden_theme_status("tea_retreat").claimed),"actual theme claim records one-time reward")
	await _button(hud.garden_tabs.visitors)
	_check(not hud.garden_buttons.invite.disabled,"actual qualified invitation available")
	await _button(hud.garden_buttons.invite)
	_check(not world.visitor_present and int(game.garden_visitor_status().visit_day)==game.day+1,"invite schedules next-day visit; no fabricated current actor")
	await _tap(KEY_ESCAPE)
	game.hunger=100;game.thirst=100
	game.sleep_day()
	game.minute=600
	game.changed.emit()
	await _physics(5)
	var status:Dictionary=game.garden_visitor_status()
	_check(bool(status.present) and world.visitor_present and world.visitor_node.visible and world.visitor_sprite.sprite_frames.get_frame_count("idle")==2,"actual qualified guest appears only at scheduled visit")
	_check(game.npc_schedule(str(status.npc_id)).map=="yard","visitor is actual resident temporarily away from origin")
	await _place(world.VISITOR_POS)
	await _tap(KEY_E)
	_check(hud.modal=="garden" and hud.garden_tab=="visitors" and not hud.garden_buttons.visitor_claim.disabled,"actual E visitor opens feedback and reward")
	await _button(hud.garden_buttons.visitor_claim)
	_check(bool(game.garden_visitor_status().claimed) and hud.garden_buttons.visitor_claim.disabled,"actual GUI guest reward once")
	await _tap(KEY_ESCAPE)
	# The same invited resident must not remain visibly duplicated at the
	# original location. Travel using actual route E, not direct map mutation.
	await _route(Vector2(80,300),"home")
	await _route(Vector2(600,96),"village")
	await _route(Vector2(610,-85),"tea_hills")
	_check(not world.npc_nodes["tea_master"].visible and game.npc_schedule("tea_master").map=="yard","invited tea master absent from origin during actual garden visit")
	await _route(Vector2(320,520),"village")
	await _route(Vector2(80,300),"home")
	await _route(Vector2(305,290),"yard")
	_check(world.visitor_present and world.visitor_node.visible,"same resident appears only in actual yard")
	await _place(Vector2(900,350))
	var pavilion_id:String=ids.get("viewing_pavilion","")
	await _motion_world(Vector2(28*32+16,8*32+16))
	await _tap(KEY_X)
	_check(game.find_building(Vector2i(28,8)).is_empty() and not world.building_nodes.has(pavilion_id) and not world.building_bodies.has(pavilion_id),"actual X removes solid east pavilion and collider")
	await _place(Vector2(820,208))
	var path_id:String=ids.get("pebble_path","")
	await _motion_world(Vector2(21*32+16,4*32+16))
	await _tap(KEY_X)
	_check(game.find_building(Vector2i(21,4)).is_empty() and not world.building_nodes.has(path_id),"actual camera transformed X removes purchased east path")
	await _place(Vector2(900,400))
	var save_pos:Vector2=world.player.position
	var saved_ok:bool=game.save_game()
	_check(saved_ok,"actual expanded yard save")
	if not saved_ok:print("SAVE DEBUG ",hud.notice_label.text," day=",game.day," visitor=",game.garden_visitor_status())
	app.show_title()
	await _physics(4)
	app.resume_game()
	await _physics(4)
	_current()
	if world==null:
		_cleanup()
		quit(2)
		return
	_check(world.expanded and game.current_map=="yard" and world.player.position.distance_to(save_pos)<1.0 and world.building_nodes.has(old_id),"Continue restores expansion, exact position and old building")
	await _route(Vector2(80,300),"home")
	_check(game.garden_expanded(),"expanded title/route state persists")
	_cleanup()
	game.save_path=old_path
	print("V14 WORLD %d/%d passed"%[checks-failed,checks])
	quit(0 if failed==0 else 1)
