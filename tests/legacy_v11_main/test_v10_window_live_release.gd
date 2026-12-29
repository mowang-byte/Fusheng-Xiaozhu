# V1.1 fixture copy; original remains unchanged. Explicit legacy state except live title new-start.
extends SceneTree
## Requires real X11 OpenGL window (dev-tools/virtual-display.sh is suitable).
var settings:Node
var main:Node
func _initialize()->void:call_deferred("_run")
func _settle()->void:
    for i in range(12):await process_frame
    await create_timer(0.15,true).timeout
func _report(label:String)->void:
    print("WINDOW ",label," requested=",settings.scale," fullscreen=",settings.fullscreen," native=",DisplayServer.window_get_size()," root=",root.size," logical=",root.content_scale_size," mode=",root.mode)
func _run()->void:
    settings=root.get_node("Settings")
    settings.config_path="user://v10-window-test-%d.cfg"%OS.get_process_id()
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    main.show_settings()
    await _settle()
    _report("initial")
    for factor in [1,2,3]:
        main.settings_scale_buttons[factor-1].pressed.emit()
        await _settle()
        _report("scale"+str(factor))
    main.settings_fullscreen_button.pressed.emit()
    await _settle()
    _report("full")
    main.settings_fullscreen_button.pressed.emit()
    await _settle()
    _report("return")
    main.settings_scale_buttons[1].pressed.emit()
    await _settle()
    _report("restore")
    var args:=OS.get_cmdline_user_args()
    if args.size()>0:
        DirAccess.make_dir_recursive_absolute(args[0])
        root.get_texture().get_image().save_png(args[0]+"/settings.png")
        main.close_subpage()
        main.show_help()
        await _settle()
        root.get_texture().get_image().save_png(args[0]+"/help.png")
    for suffix in ["",".tmp",".old"]:
        if FileAccess.file_exists(settings.config_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(settings.config_path+suffix))
    await root.get_node("Soundscape").shutdown_audio()
    quit()
