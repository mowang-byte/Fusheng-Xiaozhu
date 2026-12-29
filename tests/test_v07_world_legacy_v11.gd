extends SceneTree
## Actual Main season/weather layer and village festival route, using real
## key input, real day transitions, and scene texture/particle assertions.
## Absolute-day fixtures skip unrelated days; each target rollover uses sleep_day.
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
func _rollover(target_day:int)->void:
	game.day=target_day-1
	game.refresh_calendar()
	game.sleep_day()
	await _physics(3)
func _variants_match(suffix:String)->bool:
	if season.replaced_trees.is_empty():return false
	for sprite in season.replaced_trees:
		var orig:Texture2D=season.original_textures[sprite]
		if not sprite.texture.resource_path.ends_with(suffix+".png") or sprite.texture.get_size()!=orig.get_size():return false
	return true
func _all_original()->bool:
	if not season.replaced_trees.is_empty():return false
	for sprite in season.original_textures:
		if sprite.texture!=season.original_textures[sprite]:return false
	return true
func _has_particle(kind:String)->bool:
	if kind not in season.particle_kinds:return false
	for i in season.particle_kinds.size():
		if season.particle_kinds[i]==kind and not season.particle_sprites[i].texture.resource_path.ends_with("/"+kind+".png"):return false
	return true
func _cleanup()->void:
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(game.save_path+suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func _run()->void:
	create_timer(180,true).timeout.connect(func():printerr("V07 World timeout");quit(3))
	game=root.get_node_or_null("Game")
	if game==null:
		quit(2)
		return
	old_path=game.save_path
	game.save_path="user://world-v07-%d.save"%OS.get_process_id()
	_cleanup()
	root.size=Vector2i(640,360)
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.start_new(false,true)
	await _physics(3)
	_current()
	_check(game.current_map=="home" and season.season_id=="spring" and season.weather_id=="sun" and not season.original_textures.is_empty() and _all_original(),"start home in original spring sun")
	var tree_offsets:Dictionary={}
	for sprite in season.original_textures:tree_offsets[sprite]=[sprite.offset,sprite.position,sprite.scale]
	_check(_has_particle("spring_petal"),"independent actual spring petal PNGs")
	await _rollover(7)
	_check(game.day==7 and game.weather_id=="rain" and season.weather_id=="rain" and _has_particle("rain_drop"),"actual day rollover triggers rain particles")
	_check(game.fields[4].watered and game.water==0,"rain naturally wets home seedling without watering can use")
	var rain_index:int=season.particle_kinds.find("rain_drop")
	var p0:Vector2=season.particle_sprites[rain_index].position
	await _physics(10)
	_check(season.particle_sprites[rain_index].position.distance_to(p0)>10,"rain particle physically moves")
	await _tap(KEY_B)
	var frozen:Vector2=season.particle_sprites[rain_index].position
	await _physics(28)
	_check(game.world_frozen and season.particle_sprites[rain_index].position==frozen,"real bag freezes weather particle motion")
	await _tap(KEY_ESCAPE)
	await _physics(8)
	_check(not game.world_frozen and season.particle_sprites[rain_index].position.distance_to(frozen)>5,"weather resumes after actual Esc")
	await _rollover(29)
	_check(season.season_id=="summer" and season.weather_id=="sun" and _variants_match("_summer") and season.snow_patches.is_empty(),"actual summer boundary replaces eligible tree canvases")
	var anchors_ok:=true
	for sprite in tree_offsets:
		anchors_ok=anchors_ok and sprite.offset==tree_offsets[sprite][0] and sprite.position==tree_offsets[sprite][1] and sprite.scale==tree_offsets[sprite][2]
	_check(anchors_ok,"summer texture replacement preserves exact tree anchors/scales")
	await _rollover(57)
	_check(season.season_id=="autumn" and _variants_match("_autumn") and _has_particle("autumn_leaf"),"actual autumn boundary uses independent autumn variants and leaves")
	_check(not world.petals[0].visible,"old spring-only petals hidden in autumn")
	await _rollover(85)
	_check(season.season_id=="winter" and _variants_match("_winter") and not season.snow_patches.is_empty(),"winter boundary changes tree textures and ground snow patches")
	var patch:Sprite2D=season.snow_patches[0]
	_check(patch.texture.resource_path.contains("/snow_patch") and season.ground_overlay.get_parent()==world and season.ground_overlay.get_index()>world.tiles.get_index() and season.ground_overlay.get_index()<world.sorted.get_index(),"actual snow overlay lies between tile layer and foot-sorted objects")
	await _rollover(91)
	_check(season.weather_id=="snow" and _has_particle("snowflake"),"winter seventh actual day emits independent falling snow")
	await _rollover(113)
	_check(game.year_number()==2 and game.season_day()==1 and season.season_id=="spring" and _all_original() and season.snow_patches.is_empty(),"cross-year rollover restores original spring textures and removes snow")
	_check(world.petals[0].visible,"legacy spring petals restored")
	# Reenter a different outdoor map during an actual winter-snow state.
	await _rollover(91)
	await _place(Vector2(455,124))
	await _hold(KEY_D,94)
	await _hold(KEY_W,14)
	await _tap(KEY_E)
	_current()
	_check(game.current_map=="village" and season.map_id=="village" and season.season_id=="winter" and _variants_match("_winter") and _has_particle("snowflake"),"physical bridge and E rebuild seasonal village")
	_check(world.festival_decor.size()>=3 and not world.festival_decor[0].visible,"ordinary day festival flags hidden")
	await _rollover(14)
	var flags_visible:=true
	for decor:Sprite2D in world.festival_decor:flags_visible=flags_visible and decor.visible and decor.texture.resource_path.contains("/festival_")
	_check(game.festival_status().active and flags_visible,"actual spring fourteenth rollover shows independent festival flags and lanterns")
	await _place(Vector2(334,174))
	await _tap(KEY_E)
	_check(hud.modal=="festival" and game.world_frozen,"actual E at village board opens festival panel and freezes")
	await _tap(KEY_ESCAPE)
	await _rollover(15)
	var flags_hidden:=true
	for decor:Sprite2D in world.festival_decor:flags_hidden=flags_hidden and not decor.visible
	_check(not game.festival_status().active and flags_hidden,"next day hides festival props")
	await _tap(KEY_E)
	_check(hud.modal=="festival","nonfestival board remains usable as calendar")
	await _tap(KEY_ESCAPE)
	# Existing V0.6 return spawn still selects shop, never the nearby festival board.
	await _rollover(91)
	await _place(Vector2(318,151))
	await _tap(KEY_E)
	_current()
	_check(game.current_map=="shop" and season.map_id=="shop" and season.weather_id=="snow" and season.particle_sprites.is_empty() and season.snow_patches.is_empty() and season.season_tint==null,"existing shop route preserved, no indoor snow/tint")
	await _place(Vector2(80,299))
	await _tap(KEY_E)
	_current()
	_check(game.current_map=="village" and _has_particle("snowflake"),"return village resumes outdoor snow")
	await _place(Vector2(609,237))
	await _tap(KEY_E)
	_current()
	_check(game.current_map=="forest" and season.map_id=="forest" and _variants_match("_winter") and _has_particle("snowflake") and season.snow_patches.size()>0,"forest actual map uses independent winter pine/shrub variants and snow")
	await _place(Vector2(80,299))
	await _tap(KEY_E)
	_current()
	await _place(Vector2(80,299))
	await _tap(KEY_E)
	_current()
	_check(game.current_map=="home" and _has_particle("snowflake"),"forest through village returns seasonal home")
	await _place(Vector2(305,293))
	await _tap(KEY_E)
	_current()
	_check(game.current_map=="yard" and season.map_id=="yard" and _variants_match("_winter") and _has_particle("snowflake"),"actual rear yard route applies winter assets")
	_cleanup()
	game.save_path=old_path
	print("V0.7 WORLD ",checks-failed,"/",checks," passed")
	quit(0 if failed==0 else 1)
