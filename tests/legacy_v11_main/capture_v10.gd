# V1.1 fixture copy; original remains unchanged. Explicit legacy state except live title new-start.
extends SceneTree
## V1.0 actual Godot windows: title/settings, starter help, seven-map graph,
## all seven worlds and winter comparison. All travel goes through Main signals.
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
func _settle()->void:
    for i in range(5):await process_frame
func _travel(map_id:String)->void:
    main.world.request_travel.emit(map_id)
    await _settle()
    if game.current_map!=map_id:
        printerr("ERROR capture travel: ",map_id)
        quit(1)
func _key(code:int)->void:
    var e:=InputEventKey.new()
    e.keycode=code
    e.physical_keycode=code
    e.pressed=true
    root.push_input(e,true)
    await _settle()
    e=InputEventKey.new()
    e.keycode=code
    e.physical_keycode=code
    e.pressed=false
    root.push_input(e,true)
    await _settle()
func _at(p:Vector2)->void:
    main.world.player.position=p
    game.player_position=p
    await _settle()
func _run()->void:
    output_dir=ProjectSettings.globalize_path("res://evidence")
    DirAccess.make_dir_recursive_absolute(output_dir)
    game=root.get_node("Game")
    game.save_path="user://capture-v10-%d.save"%OS.get_process_id()
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    await _settle()
    await _capture("v10-00-title")
    main.show_settings()
    await _settle()
    await _capture("v10-01-settings")
    main.close_subpage()
    await _settle()
    main.show_help()
    await _settle()
    await _capture("v10-02-title-help")
    main.close_subpage()
    await _settle()
    main.start_new(false,true)
    await _settle()
    game.minute=510
    game.changed.emit()
    await create_timer(.7).timeout
    await _capture("v10-03-home-spring")
    await _key(KEY_F1)
    assert(main.hud.modal=="help")
    await _capture("v10-04-current-guide")
    main.hud.help_tabs["keys"].pressed.emit()
    await _settle()
    await _capture("v10-05-controls")
    main.hud.close_modal()
    await _settle()
    await _key(KEY_M)
    assert(main.hud.modal=="world_map")
    main.hud.route_nodes.shrine.button.pressed.emit()
    await _settle()
    await _capture("v10-06-world-route")
    main.hud.close_modal()
    await _settle()
    await _travel("yard")
    await _capture("v10-07-yard")
    await _travel("home")
    await _travel("village")
    await _capture("v10-08-village")
    await _travel("shop")
    await _capture("v10-09-shop")
    await _travel("village")
    await _travel("forest")
    await _capture("v10-10-forest")
    await _travel("estate")
    await _capture("v10-11-estate")
    await _travel("shrine")
    await _capture("v10-12-shrine")
    game.day=91
    game.minute=510
    game.refresh_calendar()
    await create_timer(.8).timeout
    await _capture("v10-13-shrine-winter")
    await _travel("estate")
    await _capture("v10-14-estate-winter")
    await _travel("forest")
    await _travel("village")
    await _travel("home")
    await _capture("v10-15-home-winter")
    game.day=3
    game.refresh_calendar()
    await _settle()
    await _capture("v10-16-home-restored")
    var prefs:Node=root.get_node("Settings")
    prefs.set_window(3,false)
    await create_timer(1.0).timeout
    await _capture("v10-17-home-1920x1080")
    print("CAPTURES ",captures,"/18")
    await root.get_node("Soundscape").shutdown_audio()
    quit(0 if captures==18 else 1)
