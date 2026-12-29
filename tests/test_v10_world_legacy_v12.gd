# Explicit V1.2 fixture: restore market snapshot when test reverses calendar dates. Actual gameplay never reverses time. Original assertions unchanged.
extends SceneTree
## Actual Main seven-map roundtrip, terrain-wide winter atlas and precise reset.
## Inputs are real E/WASD/B/Esc; positions and dates are explicit test fixtures.
## Original atlas and world references must restore and release on every exit.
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
func _check_atlas(label:String)->void:
	var active:bool=season.winter_ground_active and season.original_ground_texture!=null and season.winter_ground_texture!=null
	_check(active and season.ground_atlas_source.texture==season.winter_ground_texture and season.winter_ground_pixels>40000,label+" widespread frost via independent authored grass")
	if not active:return
	var original:Image=season.original_ground_texture.get_image()
	var winter:Image=season.winter_ground_texture.get_image()
	var intact:=true
	var non_grass_changes:=0
	var greens:=0
	var transformed:=0
	# Sample every 4px; all water/stone, soil, boards and path colors stay byte-exact.
	for y in range(0,original.get_height(),4):
		for x in range(0,original.get_width(),4):
			var a:=original.get_pixel(x,y)
			var b:=winter.get_pixel(x,y)
			var grass:bool=a.a>=.98 and a.g-a.r>=.067 and a.g-a.b>=.118 and not (game.current_map=="home" and y<32 and x>=448)
			if grass:
				greens+=1
				if a!=b:transformed+=1
			elif a!=b:
				intact=false
				non_grass_changes+=1
	print("ATLAS ",label," pixel_count=",season.winter_ground_pixels," sampled_grass=",greens," changed_grass=",transformed," changed_other=",non_grass_changes," old_size=",original.get_size()," winter_size=",winter.get_size())
	_check(intact and greens>1000 and transformed==greens and original.get_size()==winter.get_size(),label+" every sampled non-grass pixel unchanged, all grass replaced")
	var market_fixture:Dictionary=game.market.duplicate(true)
	var old:Texture2D=season.original_ground_texture
	var source:TileSetAtlasSource=season.ground_atlas_source
	game.day=113
	game.refresh_calendar()
	await _physics(3)
	var restored:bool=source.texture==old and not season.winter_ground_active and season.snow_patches.is_empty() and season.replaced_trees.is_empty()
	for sprite in season.original_textures:restored=restored and sprite.texture==season.original_textures[sprite]
	_check(restored,label+" spring restores exact atlas and original trees")
	game.day=91
	game.market=market_fixture
	game.refresh_calendar()
	await _physics(3)
	_check(season.winter_ground_active and source.texture==season.winter_ground_texture,label+" winter reapplies cached atlas")
func _route(pos:Vector2,target:String)->void:
	var old_world:WeakRef=weakref(world)
	var old_layer:WeakRef=weakref(season)
	var old_overlay:WeakRef=weakref(season.ground_overlay) if is_instance_valid(season.ground_overlay) else null
	await _place(pos)
	await _tap(KEY_E)
	await _physics(3)
	_current()
	_check(game.current_map==target and is_instance_valid(world) and is_instance_valid(season),"actual E route to "+target)
	_check(old_world.get_ref()==null and old_layer.get_ref()==null and (old_overlay==null or old_overlay.get_ref()==null),"previous world/season/overlay released: "+target)
func _run()->void:
	create_timer(180,true).timeout.connect(func():printerr("V10 World timeout");quit(3))
	game=root.get_node("Game")
	old_path=game.save_path
	game.save_path="user://world-v10-%d.save"%OS.get_process_id()
	_cleanup()
	root.size=Vector2i(640,360)
	app=load("res://scenes/main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.start_new(false,true)
	await _physics(3)
	_current()
	_check(game.current_map=="home" and season.season_id=="spring" and not season.winter_ground_active,"new Main spring original")
	game.day=91
	game.refresh_calendar()
	await _physics(3)
	await _check_atlas("home")
	var snow_index:int=season.particle_kinds.find("snowflake")
	_check(snow_index>=0 and season.snow_patches.size()>0,"actual winter snowflake and visible drifts")
	if snow_index>=0:
		var p:Vector2=season.particle_sprites[snow_index].position
		await _physics(8)
		_check(season.particle_sprites[snow_index].position.distance_to(p)>1,"moving snowflakes")
		await _tap(KEY_B)
		var frozen:Vector2=season.particle_sprites[snow_index].position
		await _physics(10)
		_check(game.world_frozen and season.particle_sprites[snow_index].position==frozen,"real B bag freezes particles")
		await _tap(KEY_ESCAPE)
		await _physics(8)
		_check(not game.world_frozen and season.particle_sprites[snow_index].position.distance_to(frozen)>1,"Esc resumes weather")
	await _place(Vector2(440,270))
	await _hold(KEY_D,50)
	_check(world.player.position.x<480,"winter home water physically blocks")
	await _route(Vector2(600,96),"village")
	await _check_atlas("village")
	await _route(Vector2(318,121),"shop")
	_check(not season.winter_ground_active and season.ground_overlay==null and season.particle_sprites.is_empty() and season.snow_patches.is_empty(),"shop indoor never frost or precipitation")
	await _route(Vector2(80,300),"village")
	await _route(Vector2(609,237),"forest")
	await _check_atlas("forest")
	await _route(Vector2(503,260),"estate")
	await _check_atlas("estate")
	await _route(Vector2(520,312),"shrine")
	await _check_atlas("shrine")
	await _place(Vector2(350,300))
	await _hold(KEY_D,45)
	_check(world.player.position.x<384,"winter shrine creek remains impassable")
	await _place(Vector2(350,236))
	await _hold(KEY_D,79)
	_check(world.player.position.x>448,"winter shrine bridge remains passable")
	await _route(Vector2(80,300),"estate")
	await _route(Vector2(80,300),"forest")
	await _route(Vector2(80,300),"village")
	await _route(Vector2(80,300),"home")
	await _route(Vector2(305,290),"yard")
	await _check_atlas("yard")
	await _route(Vector2(80,300),"home")
	# Real save and title lifecycle: no detached season callbacks or ground overlays.
	_check(game.save_game(),"winter save for title and Continue")
	var world_ref:WeakRef=weakref(world)
	var layer_ref:WeakRef=weakref(season)
	var overlay_ref:WeakRef=weakref(season.ground_overlay)
	app.show_title()
	await _physics(3)
	_check(app.title_open and world_ref.get_ref()==null and layer_ref.get_ref()==null and overlay_ref.get_ref()==null and app.season_visual==null,"title frees all runtime season/world nodes")
	app.resume_game()
	await _physics(3)
	_current()
	_check(game.current_map=="home" and game.day==91 and season.winter_ground_active and not app.title_open,"Continue restores real saved winter atlas")
	# Exact source restoration is checked in-place, not just on a rebuilt scene.
	game.day=113
	game.refresh_calendar()
	await _physics(3)
	_check(season.ground_atlas_source.texture==season.original_ground_texture and not season.winter_ground_active,"final spring restore exact source")
	_cleanup()
	game.save_path=old_path
	print("V10 WORLD %d/%d passed"%[checks-failed,checks])
	quit(0 if failed==0 else 1)
