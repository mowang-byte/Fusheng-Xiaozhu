extends SceneTree
func _initialize()->void:call_deferred("_run")
func _shot(path:String)->void:
    for i in range(8):await process_frame
    root.get_texture().get_image().save_png(path)
func _hop(main:Node,id:String)->void:
    main.world.emit_signal("request_travel",id)
    await process_frame;await process_frame
func _run()->void:
    var args:=OS.get_cmdline_user_args()
    var dir:String=args[0] if not args.is_empty() else "res://evidence/v13-main"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
    var main:Node=load("res://scenes/main.tscn").instantiate();root.add_child(main)
    await _shot(dir+"/title.png")
    main.start_new(false)
    main.hud.open_progression("upgrade")
    await _shot(dir+"/homestead.png")
    main.hud.close_modal()
    await _hop(main,"village")
    await _hop(main,"tea_hills")
    await _shot(dir+"/tea-hills-arrival.png")
    await _hop(main,"village")
    await _hop(main,"forest")
    await _hop(main,"creek_valley")
    await _shot(dir+"/creek-valley-arrival.png")
    await root.get_node("Soundscape").shutdown_audio()
    quit()
