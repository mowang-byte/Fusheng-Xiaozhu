extends SceneTree
func _initialize()->void:call_deferred("_run")
func _shot(path:String)->void:
    for i in range(8):await process_frame
    root.get_texture().get_image().save_png(path)
func _run()->void:
    var args:=OS.get_cmdline_user_args()
    var dir:String=args[0] if not args.is_empty() else "res://evidence/v11-main"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
    var main:Node=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    await _shot(dir+"/title.png")
    main.show_intro()
    await _shot(dir+"/intro.png")
    main.close_subpage()
    main.show_settings()
    await _shot(dir+"/settings.png")
    main.close_subpage()
    main.show_help()
    await _shot(dir+"/help.png")
    main.close_subpage()
    main.start_new(false)
    for i in range(4):await process_frame
    main.show_pause()
    await _shot(dir+"/pause.png")
    await root.get_node("Soundscape").shutdown_audio()
    quit()
