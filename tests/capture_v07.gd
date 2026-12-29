extends SceneTree
## Actual Godot renders. Deterministic day fixtures exercise live calendar,
## weather layer, independent season textures and real festival/social panels.
var game:Node
var main:Node
var captures:=0
var output_dir:String
func _initialize()->void:call_deferred("_run")
func _capture(name:String)->void:
    await process_frame
    await process_frame
    await RenderingServer.frame_post_draw
    var img:=root.get_texture().get_image()
    if img==null or img.is_empty():printerr("ERROR empty viewport");return
    var err:=img.save_png(output_dir.path_join(name+".png"))
    print("CAPTURE ",name," viewport ",img.get_size()," window ",DisplayServer.window_get_size()," result ",err)
    if err==OK:captures+=1
    if OS.has_feature("linux") and FileAccess.file_exists("/usr/bin/import"):
        var out:Array=[]
        var handle:=DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE)
        var result:=OS.execute("/usr/bin/import",["-window",str(handle),output_dir.path_join(name+"-window.png")],out,true)
        print("WINDOW_CAPTURE ",name," status ",result)
func _set_day(day:int)->void:
    game.day=day
    game.minute=500
    game.refresh_calendar()
    await process_frame
    await create_timer(.7).timeout
    print("CALENDAR ",game.calendar_info())
func _key(code:int)->void:
    var e:=InputEventKey.new()
    e.keycode=code
    e.physical_keycode=code
    e.pressed=true
    root.push_input(e,true)
func _run()->void:
    output_dir=ProjectSettings.globalize_path("res://evidence")
    DirAccess.make_dir_recursive_absolute(output_dir)
    game=root.get_node("Game")
    game.save_path="user://capture-v07-%d.save"%OS.get_process_id()
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    await _capture("00-title")
    main.start_new(false)
    await _set_day(3)
    await create_timer(3.5).timeout
    await _capture("01-spring")
    await _set_day(31)
    await _capture("02-summer")
    await _set_day(59)
    await _capture("03-autumn")
    await _set_day(91)
    await _capture("04-winter-snow")
    await _set_day(7)
    await _capture("05-spring-rain")
    await _set_day(14)
    game.add_item("cabbage",2)
    game.add_item("herb",1)
    main.world.request_travel.emit("village")
    await process_frame
    await process_frame
    if game.current_map!="village":printerr("ERROR village not entered");quit(1);return
    await _capture("06-festival-village")
    main.world.request_festival.emit()
    await process_frame
    await _capture("07-festival-panel")
    game.join_festival()
    main.hud.close_modal()
    await process_frame
    game.talk_to("yue")
    game.gift_to("yue","herb")
    _key(KEY_L)
    await process_frame
    await _capture("08-social")
    main.hud.close_modal()
    await process_frame
    DisplayServer.window_set_position(Vector2i(0,0))
    DisplayServer.window_set_size(Vector2i(1920,1080))
    DisplayServer.window_set_position(Vector2i(0,0))
    await create_timer(.8).timeout
    await _capture("09-festival-1920x1080")
    print("CAPTURES ",captures,"/10")
    quit(0 if captures==10 else 1)
