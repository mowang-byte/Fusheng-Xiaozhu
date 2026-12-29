extends SceneTree
## Actual Main nine-map route, resident collision-aware movement, resource and discovery tests;
## fixture dates/tool supplies only, actual E/WASD and map transitions.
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


func _route(pos:Vector2,target:String)->void:
	await _place(pos)
	await _tap(KEY_E)
	await _physics(4)
	_current()
	_check(game.current_map==target,"actual E route "+target)
func _schedule_positions()->Dictionary:
	var d:Dictionary={}
	for id in world.npc_nodes:d[id]=world.npc_nodes[id].position
	return d
func _all_at_schedule()->bool:
	for id in world.npc_nodes:
		if world.npc_nodes[id].position.distance_to(game.npc_schedule(id).position)>3.5:return false
	return true
func _gather(id:String)->void:
	var row:Dictionary={}
	for record in game.region_nodes(game.current_map):
		if record.id==id:row=record;break
	if row.is_empty():_check(false,"region row exists "+id);return
	await _place(row.position+Vector2(0,8))
	var before:int=game.item_count(str(row.item_id))
	var qty:int=int(row.quantity)
	var energy:int=game.stamina
	await _tap(KEY_E)
	_check(game.item_count(str(row.item_id))==before+qty and game.stamina<energy and game.life.gathered_today[id],id+" actual E region resource grants exact quantity")
	_check(world.resource_sprites[id].modulate.a<.8 and world.hint.text.contains("今日已采"),id+" visible daily cooldown")
	await _tap(KEY_E)
	_check(game.item_count(str(row.item_id))==before+qty,id+" repeat same-day E cannot farm")
func _discover(id:String)->void:
	for row in game.region_discoveries(game.current_map):
		if row.id==id:
			await _place(row.position+Vector2(0,6))
			await _tap(KEY_E)
			_check(game.life.discoveries.has(id),id+" real location E discovery")
			var count:int=game.life.discoveries.size()
			await _tap(KEY_E)
			_check(game.life.discoveries.size()==count,id+" no repeat discovery")
			return
	_check(false,id+" discovery configured")
func _run()->void:
	create_timer(240,true).timeout.connect(func():printerr("V13 World timeout");quit(3))
	game=root.get_node("Game")
	old_path=game.save_path
	game.save_path="user://world-v13-%d.save"%OS.get_process_id()
	_cleanup()
	root.size=Vector2i(640,360)
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.start_new(false,true)
	await _physics(3)
	_current()
	if game.world_frozen:await _tap(KEY_ESCAPE)
	_check(game.current_map=="home","actual Main legacy fixture start for retained systems")
	# Real home upgrade transactions, explicit material/time fixture.
	game.day=12
	game.coins=1000
	game.add_item("wood",20)
	game.add_item("stone",20)
	game.changed.emit()
	_check(game.upgrade_homestead("reservoir:1") and game.water_capacity()==9,"real first reservoir purchase changes water capacity")
	await _physics(2)
	_check(world.reservoir_sprites[1].visible and not world.reservoir_sprites[2].visible,"tier1 jar actual owned visual")
	_check(game.upgrade_homestead("reservoir:2") and game.water_capacity()==12,"real second reservoir purchase changes capacity")
	await _physics(2)
	_check(not world.reservoir_sprites[1].visible and world.reservoir_sprites[2].visible,"tier2 replaces yard reservoir art")
	game.minute=500
	game.weather_id="sun"
	game.changed.emit()
	await _route(Vector2(600,96),"village")
	_check(world.npc_nodes.size()==4 and _all_at_schedule(),"village four real resident bodies start at morning schedule")
	var first:Dictionary=_schedule_positions()
	game.minute=620
	game.changed.emit()
	await _physics(10)
	var during:Dictionary=_schedule_positions()
	var advancing:=true
	for id in during:
		advancing=advancing and during[id].distance_to(first[id])>1.0 and during[id].distance_to(game.npc_schedule(id).position)>3.0
	_check(advancing,"four residents visibly walk instead of teleporting at noon")
	await _physics(205)
	_check(_all_at_schedule(),"all four physical routines arrive at noon anchors")
	# A frozen conversation pauses actual resident animation/movement.
	game.minute=1000
	game.changed.emit()
	await _physics(10)
	await _tap(KEY_B)
	var frozen:Dictionary=_schedule_positions()
	await _physics(40)
	_check(game.world_frozen and _schedule_positions()==frozen,"real bag freezes resident paths")
	await _tap(KEY_ESCAPE)
	await _physics(245)
	_check(_all_at_schedule(),"all four residents arrive at evening anchors")
	await _place(world.npc_nodes["lu"].position)
	await _tap(KEY_E)
	_check(hud.modal=="npc" and hud.npc_current=="lu","actual E follows moving Lu location")
	await _tap(KEY_ESCAPE)
	await _place(world.SHOP_COUNTER_POS)
	await _tap(KEY_E)
	_check(hud.modal=="shop","permanent Lin merchant access while resident away")
	await _tap(KEY_ESCAPE)
	game.weather_id="rain"
	game.changed.emit()
	await _physics(300)
	_check(_all_at_schedule() and game.npc_schedule("lin").weather=="rain","rain shelter routine physically arrives")
	# Actual travel across the expanded northern tea lane (fixture starts at lane).
	game.weather_id="sun"
	game.minute=500
	game.changed.emit()
	await _place(Vector2(320,-85))
	await _hold(KEY_D,176)
	_check(world.player.position.distance_to(world.TEA_SIGN_POS)<45 and world.target_id=="tea_hills","physical north village lane reaches tea route")
	await _tap(KEY_E)
	await _physics(4)
	_current()
	_check(game.current_map=="tea_hills" and world.player.position.distance_to(Vector2(320,480))<1.0 and world.tiles.get_used_cells().size()==630,"actual tea_hills entry and 630-cell independent map")
	_check(world.terrace_cells.size()>10 and world.pavilion_sprite.texture.resource_path.ends_with("tea_pavilion.png") and world.npc_nodes.has("tea_master"),"distinct terrace tiles, pavilion, tea master art")
	# Real physical approach from tea entry toward central court.
	await _hold(KEY_W,83)
	print("TEA PATH north ",world.player.position)
	await _hold(KEY_D,126)
	print("TEA PATH east ",world.player.position)
	await _hold(KEY_W,31)
	print("TEA PATH court ",world.player.position)
	_check(world.player.position.distance_to(Vector2(540,288))<48,"physical tea paths reach central drying court")
	await _place(world.npc_nodes["tea_master"].position)
	await _tap(KEY_E)
	_check(hud.modal=="npc" and hud.npc_current=="tea_master","actual E tea master new dialogue")
	await _tap(KEY_ESCAPE)
	var before:Vector2=world.npc_nodes["tea_master"].position
	game.minute=620
	game.changed.emit()
	await _physics(12)
	_check(world.npc_nodes["tea_master"].position.distance_to(before)>2 and world.npc_nodes["tea_master"].position.distance_to(game.npc_schedule("tea_master").position)>3,"tea master visible physical noon walk")
	await _physics(220)
	_check(_all_at_schedule(),"tea master arrives noon court")
	game.stamina=100
	await _gather("tea_shoot")
	await _gather("tea_bamboo")
	await _gather("tea_stone")
	await _discover("tea_view")
	await _discover("tea_pavilion")
	game.hunger=100
	game.thirst=100
	game.sleep_day()
	await _physics(4)
	_check(not bool(game.life.gathered_today.tea_shoot) and world.resource_sprites.tea_shoot.modulate.a==1.0,"next day true tea resource regrowth")
	await _route(Vector2(320,520),"village")
	_check(world.player.position.distance_to(Vector2(610,-45))<1.0,"tea returns exact safe expanded village coordinate")
	await _route(Vector2(609,237),"forest")
	await _place(Vector2(455,469))
	await _hold(KEY_D,210)
	_check(world.player.position.distance_to(world.CREEK_SIGN_POS)<45 and world.target_id=="creek_valley","actual forest expanded bridge lane reaches creek sign")
	await _tap(KEY_E)
	await _physics(4)
	_current()
	_check(game.current_map=="creek_valley" and world.tiles.get_used_cells().size()==630 and world.npc_nodes.size()==2,"actual independent creek entry and two residents")
	_check(world.water_cells.size()>60 and world.bridge_sprite.texture.resource_path.ends_with("valley_bridge.png") and world.boat_sprite.texture.resource_path.ends_with("valley_boat.png"),"distinct winding water, bridge and ferry boat textures")
	# Walk from western spawn toward bridge; then prove actual creek collision.
	await _place(Vector2(420,397))
	await _hold(KEY_D,70)
	_check(world.player.position.x<480,"real winding stream blocks off-bridge crossing")
	await _place(Vector2(411,320))
	await _hold(KEY_D,104)
	_check(world.player.position.x>544,"real bridge walkable west to east")
	await _hold(KEY_A,104)
	_check(world.player.position.x<448,"real bridge walkable east to west")
	for id in ["boatman","herbalist"]:
		await _place(world.npc_nodes[id].position)
		await _tap(KEY_E)
		_check(hud.modal=="npc" and hud.npc_current==id,"actual E new "+id+" dialogue")
		await _tap(KEY_ESCAPE)
	game.minute=620
	game.weather_id="sun"
	game.changed.emit()
	await _physics(220)
	_check(_all_at_schedule(),"both creek residents physically reach noon")
	game.stamina=100
	await _gather("creek_reed")
	# Fishing actual tool requirement; explicit fixture then actual E.
	game.add_item("fishing_rod",1)
	await _gather("creek_fish")
	await _gather("creek_medicine")
	await _discover("creek_bridge")
	await _discover("creek_ferry")
	game.day=91
	game.refresh_calendar()
	await _physics(4)
	_check(season.season_id=="winter" and season.winter_ground_active and season.snow_patches.size()>0 and season.screen_fx is CanvasLayer,"creek receives actual winter ground and screen weather")
	var clock:float=world._clock
	await _tap(KEY_B)
	await _physics(15)
	_check(game.world_frozen and absf(world._clock-clock)<.2,"weather/boat animations freeze with bag")
	await _tap(KEY_ESCAPE)
	await _route(Vector2(320,520),"forest")
	_check(world.player.position.distance_to(Vector2(805,425))<1.0 and game.life.discoveries.size()==4,"creek safe expanded return with all four discoveries persisted")
	_cleanup()
	game.save_path=old_path
	print("V13 WORLD %d/%d passed"%[checks-failed,checks])
	quit(0 if failed==0 else 1)
