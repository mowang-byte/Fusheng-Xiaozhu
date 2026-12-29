# V1.1 fixture copy; original remains unchanged. Explicit legacy state except live title new-start.
extends SceneTree
var game:Node
var main:Node
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func _hop(map:String)->void:
    main.world.emit_signal("request_travel",map)
    await process_frame
    await process_frame
func _press_key(key:Key)->void:
    var event:=InputEventKey.new()
    event.keycode=key
    event.physical_keycode=key
    event.pressed=true
    Input.parse_input_event(event)
    await process_frame
    event=InputEventKey.new()
    event.keycode=key
    event.physical_keycode=key
    event.pressed=false
    Input.parse_input_event(event)
    await process_frame
func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://calendar-menu-isolated-%d.save"%OS.get_process_id()
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    _check(main.title_open and not is_instance_valid(main.season_visual),"title no active seasonal module")
    main.start_new(false,true)
    _check(main.season_visual.season_id=="spring" and main.season_visual.weather_id=="sun","initial actual home visual spring sun")
    _check(game.get_date_text()=="春 03日","initial calendar date unchanged")
    game.day=6
    game.sleep_day()
    await process_frame
    _check(game.weather_id=="rain" and main.season_visual.weather_id=="rain" and not main.season_visual.particle_sprites.is_empty(),"sleep to spring rain updates actual home visual")
    var drop:Sprite2D=main.season_visual.particle_sprites[0]
    main.show_pause()
    var pos:Vector2=drop.position
    await create_timer(0.1,true).timeout
    _check(drop.position==pos and game.world_frozen,"pause freezes weather particles")
    main.close_pause()
    await create_timer(0.08,true).timeout
    _check(drop.position!=pos,"resuming pause restarts weather")
    main.hud.open_bag()
    pos=drop.position
    await create_timer(0.1,true).timeout
    _check(drop.position==pos and game.world_frozen and not paused,"modal freeze stops weather without tree pause")
    await _press_key(KEY_ESCAPE)
    var prior:Node=main.season_visual
    await _hop("village")
    _check(not is_instance_valid(prior) and main.season_visual.weather_id=="rain" and not main.season_visual.particle_sprites.is_empty(),"map removal and village rain reconstruction")
    await _hop("shop")
    _check(main.season_visual.weather_id=="rain" and main.season_visual.particle_sprites.is_empty() and main.season_visual.snow_patches.is_empty(),"shop indoor rain excluded")
    var before_map:String=game.current_map
    var before_date:int=game.day
    main.show_title()
    _check(game.current_map==before_map and game.day==before_date and not is_instance_valid(main.season_visual),"title preview no calendar/map mutation")
    main.start_new(false,true)
    game.day=90
    game.sleep_day()
    await process_frame
    _check(game.current_season()=="winter" and game.season_day()==7 and game.weather_id=="snow" and main.season_visual.weather_id=="snow","absolute date winter snow updates home")
    _check(not main.season_visual.particle_sprites.is_empty(),"actual outdoor snow particles")
    await _hop("yard")
    _check(main.season_visual.weather_id=="snow" and not main.season_visual.particle_sprites.is_empty(),"yard seasonal visual rebuilt")
    await _hop("home")
    await _hop("village")
    await _hop("forest")
    _check(main.season_visual.weather_id=="snow" and not main.season_visual.particle_sprites.is_empty(),"forest seasonal visual")
    await _hop("village")
    await _hop("shop")
    _check(main.season_visual.weather_id=="snow" and main.season_visual.particle_sprites.is_empty(),"shop indoor snow excluded")
    game.day=112
    game.sleep_day()
    await process_frame
    _check(game.year_number()==2 and game.current_season()=="spring" and game.season_day()==1 and main.season_visual.season_id=="spring","new year updates indoor season status")
    await _hop("village")
    await _press_key(KEY_L)
    _check(main.hud.has_modal() and game.world_frozen,"L opens social book and freezes time")
    await _press_key(KEY_ESCAPE)
    _check(not main.hud.has_modal() and not main.pause_open and not game.world_frozen,"Esc closes social book first")
    main.show_title()
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        var path:String=game.save_path+suffix
        if FileAccess.file_exists(path):DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    print("V0.7 CALENDAR MENU ",checks-failures,"/",checks)
    quit(0 if failures==0 else 1)
