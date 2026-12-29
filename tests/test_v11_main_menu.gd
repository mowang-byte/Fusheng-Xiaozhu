extends SceneTree
var game:Node
var settings:Node
var main:Node
var checks:=0
var fails:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,text:String)->void:
    checks+=1
    if ok:print("PASS ",text)
    else:fails+=1;printerr("FAIL ",text)
func _button(node:Node,label:String)->Button:
    if node is Button and node.text==label:return node
    for child in node.get_children():
        var b:=_button(child,label)
        if b:return b
    return null
func _click(node:Node,label:String)->bool:
    var b:=_button(node,label)
    if not b or b.disabled:return false
    b.pressed.emit()
    await process_frame
    return true
func _key(key:Key)->void:
    var e:=InputEventKey.new();e.keycode=key;e.physical_keycode=key;e.pressed=true
    Input.parse_input_event(e);await process_frame
    e=InputEventKey.new();e.keycode=key;e.physical_keycode=key;e.pressed=false
    Input.parse_input_event(e);await process_frame
func _hop(id:String)->void:
    main.world.emit_signal("request_travel",id)
    await process_frame
    await process_frame
func _run()->void:
    game=root.get_node("Game")
    settings=root.get_node("Settings")
    game.save_path="user://v11-main-%d.save"%OS.get_process_id()
    settings.config_path="user://v11-main-%d.cfg"%OS.get_process_id()
    settings.reload()
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    _check(main.title_open and not game.active_game and not is_instance_valid(main.world),"fresh title only shows preview")
    _check(await _click(main.menu_root,"设置") and main.subpage=="settings","actual title settings")
    var amb_idx:=AudioServer.get_bus_index("Ambient")
    _check(amb_idx>=0 and settings.ambient_percent==45 and not settings.ambient_muted,"new independent ambient default")
    main.settings_ambient_slider.value=27
    main.settings_ambient_mute.pressed.emit()
    _check(settings.ambient_percent==27 and settings.ambient_muted and AudioServer.is_bus_mute(amb_idx),"actual ambient slider and mute")
    settings.reload()
    _check(settings.ambient_percent==27 and settings.ambient_muted and settings.music_percent==30,"ambient independent saved preferences")
    await _key(KEY_ESCAPE)
    _check(main.title_open and main.subpage.is_empty() and not FileAccess.file_exists(game.save_path),"settings Esc no game save created")
    _check(await _click(main.menu_root,"新游戏") and main.subpage=="intro" and not game.active_game,"new game opens non-mutating intro")
    _check(not FileAccess.file_exists(game.save_path),"intro has not written save")
    await _key(KEY_ESCAPE)
    _check(main.title_open and main.subpage.is_empty() and not game.active_game,"Esc cancels intro")
    await _click(main.menu_root,"新游戏")
    _check(await _click(main.subpage_root,"跳过序章") and game.active_game and not main.title_open,"skip enters game")
    _check(game.day==1 and game.coins==8 and game.progression["home_level"]==0 and not game.progression["legacy"] and game.item_count("cabbage_seed")==2,"real user start starts survival")
    _check(is_instance_valid(main.world) and is_instance_valid(main.hud) and not main.hud.has_modal() and main.subpage.is_empty(),"new start no stale UI")
    _check(FileAccess.file_exists(game.save_path),"actual started game creates save")
    var digest:=FileAccess.get_sha256(game.save_path)
    main.show_title()
    _check(main.title_open and main.subpage.is_empty(),"return title")
    await _click(main.menu_root,"新游戏")
    _check(is_instance_valid(main.confirmation),"existing save overwrite confirmation")
    await _click(main.menu_root,"确定")
    _check(main.subpage=="intro" and FileAccess.get_sha256(game.save_path)==digest,"confirmed intro still preserves save bytes")
    await _key(KEY_ESCAPE)
    _check(main.title_open and main.subpage.is_empty() and FileAccess.get_sha256(game.save_path)==digest,"intro cancel preserves old save")
    _check(await _click(main.menu_root,"继续游戏") and game.active_game and game.day==1 and not game.progression["legacy"],"continue opens new schema survival without intro")
    _check(FileAccess.get_sha256(game.save_path)==digest,"continue does not rewrite save")
    main.show_title()
    await _click(main.menu_root,"新游戏")
    await _click(main.menu_root,"确定")
    _check(await _click(main.subpage_root,"入院") and game.active_game and game.day==1 and not game.progression["legacy"],"affirmative intro enters survival")
    var preview:Node=main.title_world
    main.start_new(false,true)
    _check(game.progression["legacy"] and game.day==3 and game.coins==368 and not is_instance_valid(preview),"explicit legacy fixture works only test API")
    await _hop("village")
    _check(game.current_map=="village" and main.world.get_script().resource_path.ends_with("village_world.gd"),"village actual route")
    await _hop("forest")
    await _hop("estate")
    await _hop("shrine")
    _check(game.current_map=="shrine" and game.story["visited_shrine"] and main.season_visual.map_id=="shrine","forest estate shrine route season")
    await _hop("estate")
    await _hop("forest")
    await _hop("village")
    await _hop("shop")
    _check(game.current_map=="shop" and main.season_visual.particle_sprites.is_empty(),"shop remains indoor")
    await _hop("village")
    await _hop("home")
    await _hop("yard")
    _check(game.current_map=="yard","yard return route")
    main.show_title()
    for path:String in [game.save_path,settings.config_path]:
        for suffix in ["",".bak",".tmp",".old",".bak.tmp"]:
            if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
    print("V1.1 MAIN MENU ",checks-fails,"/",checks)
    quit(0 if fails==0 else 1)
