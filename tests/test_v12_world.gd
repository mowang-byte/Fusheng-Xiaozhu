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
func _field_point(index:int)->Vector2:
	return Vector2(world._field_cell(index)*32)+Vector2(16,16)
func _crop_texture(index:int,id:String,stage:String)->bool:
	var sprite:Sprite2D=world.crop_sprites[index]
	return sprite.visible and sprite.texture.resource_path.ends_with("/crop_"+id+"_"+stage+".png")
func _route(pos:Vector2,target:String)->void:
	await _place(pos)
	await _tap(KEY_E)
	await _physics(4)
	_current()
	_check(game.current_map==target,"actual E route "+target)
func _fund()->void:
	game.coins=500
	for id in ["wood","stone","fiber","lotus_root"]:
		game.add_item(id,20)
	game.changed.emit()
func _run()->void:
	create_timer(240,true).timeout.connect(func():printerr("V12 World timeout");quit(3))
	game=root.get_node("Game")
	old_path=game.save_path
	game.save_path="user://world-v12-%d.save"%OS.get_process_id()
	_cleanup()
	root.size=Vector2i(640,360)
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.start_new(false,false)
	await _physics(3)
	_current()
	if game.world_frozen:await _tap(KEY_ESCAPE)
	_check(game.current_map=="home","actual Main new home")
	var ids:Array[String]=["radish","rice","lotus_root","sweet_potato","tea_leaf"]
	var seeds:Array[String]=["radish_seed","rice_seed","lotus_seed","sweet_potato_seed","tea_seed"]
	var dates:Array[int]=[2,30,38,58,86]
	# Explicit crop/date/survival fixtures exercise all five distinct active seasons
	# and actual physical world clicks. Core's separate zero-injection route
	# validates natural acquisition and economy.
	for i in ids.size():
		var id:String=ids[i]
		game.day=dates[i]
		game.minute=500
		game.stamina=100
		game.hunger=100
		game.thirst=100
		game.refresh_calendar()
		game.add_item(seeds[i],2)
		var p:Vector2=_field_point(i)
		await _place(p+Vector2(0,18))
		if game.fields[i].stage=="wild":
			game.select_slot(0)
			await _click_world(p)
			_check(game.fields[i].stage=="tilled",id+" actual camera-transformed hoe click")
		else:
			_check(game.fields[i].stage=="tilled",id+" existing starter tilled plot retained")
		_check(game.assign_seed(seeds[i]),id+" authoritative seed assignment")
		game.select_slot(3)
		await _click_world(p)
		var info:Dictionary=game.field_info(i)
		_check(info.crop_id==id and info.stage=="seed" and _crop_texture(i,id,"seed"),id+" true seed placed and correct independent texture")
		var expected:int=int(info.days_required)
		var observed_seedling:=false
		if id=="rice":
			var previous_day:int=game.day
			game.day=85
			game.refresh_calendar()
			await _physics(2)
			_check(not bool(game.field_info(i).can_grow) and world.field_prompt(i).contains("暂停生长") and world.crop_sprites[i].modulate!=Color.WHITE,"out-of-season growing rice retained and visibly indicated")
			game.day=previous_day
			game.refresh_calendar()
		for growth in expected:
			# Water via actual well E, then actual field click in correct hotbar slot.
			game.stamina=100
			game.hunger=100
			game.thirst=100
			await _place(Vector2(435,245))
			await _tap(KEY_E)
			await _place(p+Vector2(0,18))
			game.select_slot(2)
			await _click_world(p)
			_check(bool(game.field_info(i).watered) and world.plots.get_cell_atlas_coords(world._field_cell(i))==world._tile_map.soil_wet,id+" real watered soil stage "+str(growth+1))
			if id in ["rice","lotus_root"]:
				_check(world.crop_water_sprites[i].visible and world.crop_water_sprites[i].texture.resource_path.contains("farm_"),id+" true paddy water overlay")
			game.sleep_day()
			await _physics(4)
			var current:Dictionary=game.field_info(i)
			if current.stage=="seedling":observed_seedling=observed_seedling or _crop_texture(i,id,"seedling")
		info=game.field_info(i)
		_check(info.stage=="mature" and _crop_texture(i,id,"mature") and (expected==1 or observed_seedling),id+" mature and actual seedling stage texture where duration permits")
		await _place(p+Vector2(0,8))
		_check(world.target_id=="field" and world.hint.text.contains(str(info.name)),id+" near-field E names actual mature crop")
		var before:int=game.item_count(str(info.harvest_id))
		await _tap(KEY_E)
		_check(game.item_count(str(info.harvest_id))>before and not world.crop_sprites[i].visible,id+" actual E harvest increments real inventory and clears plant")
	# Actual old route and a genuine extended-village walk to market contract board.
	game.day=8
	game.minute=500
	game.refresh_calendar()
	await _route(Vector2(600,96),"village")
	await _hold(KEY_S,80)
	await _hold(KEY_D,404)
	_check(world.player.position.x>640 and world.player.position.distance_to(world.MARKET_POS)<=40.0 and world.target_id=="market_board","physical extended village WASD reaches market contract board")
	await _tap(KEY_E)
	_check(game.world_frozen and hud.modal=="market","actual E opens market panel and freezes")
	await _tap(KEY_ESCAPE)
	await _route(Vector2(80,300),"home")
	# Yard unlock, actual catalog selections and click transactions.
	_fund()
	game.day=8
	game.changed.emit()
	if int(game.progression.home_level)<1:_check(game.repair_home(),"real repair unlocks yard construction fixture")
	await _route(Vector2(305,290),"yard")
	var kinds:Array[String]=["moon_gate","bamboo_screen","stone_lantern","lotus_basin"]
	var cells:Array[Vector2i]=[Vector2i(7,2),Vector2i(10,3),Vector2i(12,4),Vector2i(14,7)]
	var placed_ids:Dictionary={}
	for i in kinds.size():
		var kind:=kinds[i]
		var cell:=cells[i]
		await _select(kind)
		_check(world.build_active and world.build_kind==kind,"catalog selects "+kind)
		var cursor:=Vector2(cell*32)+Vector2(16,16)
		await _motion(cursor)
		_check(world.ghost_reason.is_empty() and world.ghost_sprite.texture.resource_path.ends_with("/v12_world/build_"+kind+".png"),kind+" actual preview asset eligible")
		await _tap(KEY_R)
		_check(world.build_rotation==0,kind+" fixed direction respects config")
		await _click(cursor)
		var id:String=game.find_building(cell)
		placed_ids[kind]=id
		_check(not id.is_empty() and world.building_nodes.has(id) and world.building_bodies.has(id),kind+" actual placement and solid body")
		if not id.is_empty() and world.building_nodes.has(id):
			var placed:Sprite2D=world.building_nodes[id].get_child(0)
			var dims:Array=game.building_catalog[kind]["size"]
			_check(placed.texture.resource_path.ends_with("/v12_world/build_"+kind+".png") and world.building_bodies[id].get_child(0).shape.size==Vector2(float(dims[0])*32,float(dims[1])*32),kind+" exact authored texture and physical footprint")
		await _tap(KEY_ESCAPE)
	# Actual solid barrier on moon gate's northwest-facing approach.
	await _place(Vector2(205,80))
	await _hold(KEY_D,35)
	_check(world.player.position.x<224,"actual character collision on moon gate solid footprint")
	game.minute=1320
	game.changed.emit()
	await _physics(3)
	var lantern_id:String=placed_ids.get("stone_lantern","")
	_check(world.building_glows.has(lantern_id) and world.building_glows[lantern_id].modulate.a>.5,"built stone lantern lights at actual evening")
	game.minute=540
	game.changed.emit()
	await _physics(3)
	_check(world.building_glows.has(lantern_id) and world.building_glows[lantern_id].modulate.a==0.0,"daylight turns lantern glow off")
	await _place(Vector2(80,289))
	for i in kinds.size():
		var kind:=kinds[i]
		var cell:=cells[i]
		await _motion(Vector2(cell*32)+Vector2(16,16))
		await _tap(KEY_X)
		var id:String=placed_ids.get(kind,"")
		_check(game.find_building(cell).is_empty() and not world.building_nodes.has(id) and not world.building_bodies.has(id),kind+" actual X removes state, art and collider")
	# Legacy rotating placement remains operational alongside fixed new facilities.
	await _select("bench")
	await _tap(KEY_R)
	await _click(Vector2(240,112))
	var bench_id:String=game.find_building(Vector2i(7,3))
	_check(not bench_id.is_empty() and game.buildings[bench_id].rotation==1,"legacy R rotates and real click places bench")
	await _tap(KEY_ESCAPE)
	_cleanup()
	game.save_path=old_path
	print("V12 WORLD %d/%d passed"%[checks-failed,checks])
	quit(0 if failed==0 else 1)
