extends SceneTree
## Actual Godot viewport and X11 window capture. Test fixtures prepare materials
## and position/survival states to make each V0.2 panel reproducible.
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
        printerr("ERROR empty rendered viewport: ",name)
        return
    var error:=img.save_png(output_dir.path_join(name+".png"))
    print("CAPTURE ",name," Godot render ",img.get_size()," actual window ",DisplayServer.window_get_size()," save=",error)
    if error==OK: captures+=1
    if OS.has_feature("linux") and FileAccess.file_exists("/usr/bin/import"):
        var handle: int=DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE)
        var out: Array=[]
        var status:=OS.execute("/usr/bin/import",["-window",str(handle),output_dir.path_join(name+"-window.png")],out,true)
        print("WINDOW_CAPTURE ",name," result=",status)
func _run() -> void:
    output_dir=ProjectSettings.globalize_path("res://evidence")
    DirAccess.make_dir_recursive_absolute(output_dir)
    game=root.get_node("Game")
    game.save_path="user://capture-v02-%d.save"%OS.get_process_id()
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    await _capture("00-title")
    main.start_new(false)
    await process_frame
    game.minute=500
    game.changed.emit()
    await _capture("01-day")
    # Add ordinary materials and show actual production UI, via real Game API.
    game.gather("fiber")
    game.gather("herb")
    game.gather("berry")
    game.gather("stone")
    game.harvest(0)
    main.hud.open_craft("craft")
    await _capture("02-workbench")
    main.hud.close_modal()
    await process_frame
    game.craft("firewood")
    game.craft("rope")
    game.craft("fishing_rod")
    game.gather("fishing")
    main.hud.open_craft("cook")
    await _capture("03-kitchen")
    main.hud.close_modal()
    await process_frame
    game.craft("grilled_fish")
    game.craft("veggie_soup")
    main.hud.open_bag()
    await _capture("04-backpack")
    main.hud.close_modal()
    await process_frame
    game.minute=1320
    game.thirst=65
    game.changed.emit()
    await create_timer(.5).timeout
    await _capture("05-night")
    game.minute=500
    game.changed.emit()
    DisplayServer.window_set_position(Vector2i(0,0))
    DisplayServer.window_set_size(Vector2i(1920,1080))
    DisplayServer.window_set_position(Vector2i(0,0))
    await create_timer(.9).timeout
    await _capture("06-day-1920x1080")
    print("CAPTURES ",captures,"/7")
    quit(0 if captures==7 else 1)
