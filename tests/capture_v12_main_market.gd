extends SceneTree
func _initialize()->void:call_deferred("_run")
func _shot(path:String)->void:
    for i in range(8):await process_frame
    root.get_texture().get_image().save_png(path)
func _run()->void:
    var args:=OS.get_cmdline_user_args()
    var dir:String=args[0] if not args.is_empty() else "res://evidence/v12-main"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
    var main:Node=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    await _shot(dir+"/title.png")
    main.start_new(false)
    main.hud.open_crop_calendar()
    await _shot(dir+"/crop-calendar.png")
    main.hud.close_modal()
    main.world.emit_signal("request_travel","village")
    await process_frame;await process_frame
    main.world.emit_signal("request_market")
    await _shot(dir+"/market-prices.png")
    main.hud.market_tabs["contracts"].pressed.emit()
    await _shot(dir+"/market-contracts.png")
    await root.get_node("Soundscape").shutdown_audio()
    quit()
