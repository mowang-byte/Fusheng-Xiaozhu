# V1.1 fixture copy; original remains unchanged. Explicit legacy state except live title new-start.
extends SceneTree
var game:Node
var settings:Node
var main:Node
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func _button(node:Node,label:String)->Button:
    if node is Button and node.text==label:return node
    for child in node.get_children():
        var found:=_button(child,label)
        if found:return found
    return null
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
func _cleanup(path:String)->void:
    for suffix in ["",".bak",".tmp",".old",".bak.tmp"]:
        if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
func _run()->void:
    game=root.get_node("Game")
    settings=root.get_node("Settings")
    game.save_path="user://v10-settings-menu-game-%d.save"%OS.get_process_id()
    settings.config_path="user://v10-settings-menu-%d.cfg"%OS.get_process_id()
    _cleanup(game.save_path)
    _cleanup(settings.config_path)
    settings.reload()
    _check(settings.scale==2 and not settings.fullscreen and settings.music_percent==30 and settings.effects_percent==65,"safe fresh settings defaults")
    var music_idx:=AudioServer.get_bus_index("Music")
    var effects_idx:=AudioServer.get_bus_index("SFX")
    _check(music_idx>=0 and effects_idx>=0 and music_idx!=effects_idx,"separate Music/SFX buses")
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    var state:Dictionary=game._state(game.player_position)
    var settings_button:=_button(main.menu_root,"设置")
    if settings_button:settings_button.pressed.emit()
    _check(main.subpage=="settings" and main.title_open and not game.active_game,"title settings opens without gameplay")
    main.settings_scale_buttons[2].pressed.emit()
    _check(settings.scale==3 and not settings.fullscreen,"actual 3× settings button")
    main.settings_fullscreen_button.pressed.emit()
    _check(settings.fullscreen,"actual fullscreen settings button")
    main.settings_fullscreen_button.pressed.emit()
    _check(not settings.fullscreen and settings.scale==3,"return from fullscreen retains scale")
    main.settings_music_slider.value=42
    main.settings_effects_slider.value=0
    _check(settings.music_percent==42 and settings.effects_percent==0,"volume sliders apply actual changes")
    _check(is_equal_approx(AudioServer.get_bus_volume_db(music_idx),linear_to_db(0.42)) and AudioServer.is_bus_mute(effects_idx),"actual independent bus volume/mute")
    main.settings_music_mute.pressed.emit()
    _check(settings.music_muted and AudioServer.is_bus_mute(music_idx),"music mute toggles")
    main.settings_music_mute.pressed.emit()
    _check(not settings.music_muted and not AudioServer.is_bus_mute(music_idx) and settings.music_percent==42,"unmute restores previous volume")
    _check(FileAccess.file_exists(settings.config_path) and not FileAccess.file_exists(game.save_path) and game._state(game.player_position)==state,"settings persist independently and do not create save")
    await _press_key(KEY_ESCAPE)
    _check(main.subpage.is_empty() and main.title_open,"Esc returns to title")
    await _press_key(KEY_F1)
    _check(main.subpage=="help" and main.title_open,"title F1 opens help")
    await _press_key(KEY_ESCAPE)
    _check(main.subpage.is_empty() and main.title_open,"Esc closes title help")
    settings.scale=1
    settings.music_percent=0
    settings.reload()
    _check(settings.scale==3 and settings.music_percent==42 and settings.effects_percent==0,"reload saved config restores exact values")
    main.start_new(true,true)
    var digest:=FileAccess.get_sha256(game.save_path)
    var minute:int=game.minute
    main.show_pause()
    settings_button=_button(main.menu_root,"设置")
    if settings_button:settings_button.pressed.emit()
    _check(main.subpage=="settings" and main.pause_open and paused and game.world_frozen,"pause settings retains frozen gameplay")
    main.settings_scale_buttons[0].pressed.emit()
    main.settings_effects_slider.value=71
    main.settings_effects_mute.pressed.emit()
    _check(settings.scale==1 and settings.effects_percent==71 and settings.effects_muted and AudioServer.is_bus_mute(effects_idx),"pause settings scales and mutes effects independently")
    _check(FileAccess.get_sha256(game.save_path)==digest and game.minute==minute,"preference edits preserve save bytes and time")
    await _press_key(KEY_ESCAPE)
    _check(main.subpage.is_empty() and main.pause_open and paused,"first Esc returns to pause")
    await _press_key(KEY_ESCAPE)
    _check(not main.pause_open and not paused and not game.world_frozen,"second Esc resumes game")
    main.show_pause()
    settings_button=_button(main.menu_root,"设置")
    if settings_button:settings_button.pressed.emit()
    var reset:=_button(main.subpage_root,"恢复默认")
    if reset:reset.pressed.emit()
    _check(settings.scale==2 and not settings.fullscreen and settings.music_percent==30 and settings.effects_percent==65 and not settings.effects_muted,"reset defaults actual UI")
    main.close_subpage()
    # Structurally valid but corrupt/out-of-range preference values must not crash or leak into engine state.
    var bad:=ConfigFile.new()
    bad.set_value("display","scale",99)
    bad.set_value("display","fullscreen","bad")
    bad.set_value("audio","music_percent",-500)
    bad.set_value("audio","effects_percent",120)
    bad.set_value("audio","music_muted","no")
    bad.set_value("audio","effects_muted",8)
    bad.save(settings.config_path)
    settings.reload()
    _check(settings.scale==2 and not settings.fullscreen and settings.music_percent==30 and settings.effects_percent==65 and not settings.music_muted and not settings.effects_muted,"corrupt config values fallback safely")
    _check(FileAccess.get_sha256(game.save_path)==digest,"corrupt preferences never touch game save")
    main.show_title()
    _cleanup(settings.config_path)
    _cleanup(game.save_path)
    print("V1.0 SETTINGS MENU ",checks-failures,"/",checks)
    quit(0 if failures==0 else 1)
