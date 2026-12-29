extends SceneTree
## Run under actual OpenGL rendering, not --headless.
## The screenshot is the root viewport's rendered frame, without compositing.
var main: Node
var game: Node
var captures := 0
var output_dir: String

func _initialize() -> void:
    call_deferred("_run")

func _capture(name: String) -> void:
    await process_frame
    await process_frame
    await RenderingServer.frame_post_draw
    var img := root.get_texture().get_image()
    if img == null or img.is_empty():
        printerr("ERROR empty rendered viewport: ", name)
        return
    var filename := output_dir.path_join(name + ".png")
    var error := img.save_png(filename)
    print("CAPTURE ",name," source=Godot rendered viewport ",img.get_size()," window=",DisplayServer.window_get_size()," viewport=",root.get_visible_rect()," save=",error)
    if error==OK:
        captures+=1
    # On Linux X11, capture the actual window pixels at the requested size,
    # not a post-resized bitmap. On other platforms retain the native viewport PNG.
    if OS.has_feature("linux") and FileAccess.file_exists("/usr/bin/import"):
        var handle: int = DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE)
        var actual_name := output_dir.path_join(name + "-window.png")
        var runner_output: Array = []
        var result: int = OS.execute("/usr/bin/import", ["-window",str(handle),actual_name],runner_output,true)
        print("WINDOW_CAPTURE ",name," result=",result," handle=",handle," ",runner_output)


func _run() -> void:
    output_dir = ProjectSettings.globalize_path("res://evidence")
    DirAccess.make_dir_recursive_absolute(output_dir)
    game=root.get_node("Game")
    game.save_path="user://capture-runtime-test.save"
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    await _capture("00-title")
    main.start_new(false)
    # Keep initial state/time fixed while the actual world renders.
    await process_frame
    game.minute=500
    game.changed.emit()
    await _capture("01-day")
    main.hud.open_bag()
    await _capture("02-inventory")
    main.hud.close_modal()
    await process_frame
    await create_timer(3.6).timeout
    game.minute=1320
    game.changed.emit()
    await _capture("03-night")
    game.minute=500
    game.changed.emit()
    main.hud.open_trade()
    await _capture("04-trade")
    main.hud.close_modal()
    await process_frame
    main.show_pause()
    await _capture("05-pause")
    main.close_pause()
    # Layout at 1920x1080 with integer scaling.
    DisplayServer.window_set_position(Vector2i(0,0))
    DisplayServer.window_set_size(Vector2i(1920,1080))
    DisplayServer.window_set_position(Vector2i(0,0))
    await create_timer(0.9).timeout
    await _capture("06-day-1920x1080")
    print("CAPTURES ",captures,"/7")
    quit(0 if captures==7 else 1)
