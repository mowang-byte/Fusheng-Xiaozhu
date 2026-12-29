extends SceneTree
## Real Godot viewport/window captures; fixture prepares material/time and signals
## travel via production Main connection. No artwork/background compositing.
var main: Node
var game: Node
var captures:=0
var output_dir:String
func _initialize() -> void: call_deferred("_run")
func _capture(name:String) -> void:
    await process_frame
    await process_frame
    await RenderingServer.frame_post_draw
    var img:=root.get_texture().get_image()
    if img==null or img.is_empty(): printerr("ERROR missing viewport");return
    var err:=img.save_png(output_dir.path_join(name+".png"))
    print("CAPTURE ",name," viewport ",img.get_size()," window ",DisplayServer.window_get_size()," status ",err)
    if err==OK: captures+=1
    if OS.has_feature("linux") and FileAccess.file_exists("/usr/bin/import"):
        var out:Array=[]
        var handle:=DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE)
        var result:=OS.execute("/usr/bin/import",["-window",str(handle),output_dir.path_join(name+"-window.png")],out,true)
        print("WINDOW_CAPTURE ",name," status ",result)
func _run() -> void:
    output_dir=ProjectSettings.globalize_path("res://evidence")
    DirAccess.make_dir_recursive_absolute(output_dir)
    game=root.get_node("Game")
    game.save_path="user://capture-v03-%d.save"%OS.get_process_id()
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    await _capture("00-title")
    main.start_new(false)
    await process_frame
    await _capture("01-home")
    main.world.request_travel.emit("village")
    await process_frame
    await process_frame
    if game.current_map!="village": printerr("ERROR travel did not succeed");quit(1);return
    await create_timer(3.7).timeout
    await _capture("02-village")
    # Visual fixture: position player within conversation reach, then send real E.
    main.world.player.position=Vector2(144,218)
    await physics_frame
    var e:=InputEventKey.new()
    e.keycode=KEY_E
    e.physical_keycode=KEY_E
    e.pressed=true
    root.push_input(e,true)
    await process_frame
    await _capture("03-npc")
    main.hud.open_shop()
    await _capture("04-shop")
    main.hud.close_modal()
    await process_frame
    main.hud.close_modal()
    await process_frame
    main.hud.open_journal()
    await _capture("05-journal")
    main.hud.close_modal()
    await process_frame
    game.minute=1320
    game.changed.emit()
    await _capture("06-village-night")
    game.minute=500
    game.changed.emit()
    DisplayServer.window_set_position(Vector2i(0,0))
    DisplayServer.window_set_size(Vector2i(1920,1080))
    DisplayServer.window_set_position(Vector2i(0,0))
    await create_timer(.9).timeout
    await _capture("07-village-1920x1080")
    print("CAPTURES ",captures,"/8")
    quit(0 if captures==8 else 1)
