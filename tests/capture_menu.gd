extends SceneTree
func _initialize() -> void:
    call_deferred("_run")
func _run() -> void:
    var scene: Node = load("res://scenes/main.tscn").instantiate()
    root.add_child(scene)
    await process_frame
    await RenderingServer.frame_post_draw
    var out := OS.get_cmdline_user_args()[0]
    root.get_texture().get_image().save_png(out.path_join("title.png"))
    scene.start_new(false)
    scene.show_pause()
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(out.path_join("pause.png"))
    quit()
