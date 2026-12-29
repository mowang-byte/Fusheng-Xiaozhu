extends SceneTree
## Actual Godot window renders. Resource fixtures fund the genuine estate
## GUI, construction, production, shipment and seasonal world.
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
func _tab(id:String)->void:
    main.hud.estate_tabs[id].pressed.emit()
    await _settle()
func _run()->void:
    output_dir=ProjectSettings.globalize_path("res://evidence")
    DirAccess.make_dir_recursive_absolute(output_dir)
    game=root.get_node("Game")
    game.save_path="user://capture-v08-%d.save"%OS.get_process_id()
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    await _capture("00-title")
    main.start_new(false)
    await _settle()
    game.coins=1500
    game.add_item("wood",45)
    game.add_item("stone",25)
    game.add_item("plank",12)
    game.add_item("cabbage_seed",10)
    game.add_item("feed",8)
    await _travel("village")
    await _travel("shop")
    assert(game.open_business())
    await _travel("village")
    await _travel("forest")
    main.world.player.position=Vector2(514,253)
    await _settle()
    await _capture("01-forest-trail")
    main.world._interact()
    await _settle()
    assert(game.current_map=="estate")
    game.minute=510
    game.changed.emit()
    await _settle()
    await _capture("02-estate-unbuilt")
    main.world.player.position=Vector2(320,177)
    main.world._interact(main.world._nearest())
    await _settle()
    assert(main.hud.modal=="estate")
    await _capture("03-estate-deed")
    main.hud.estate_buttons.upgrade.pressed.emit()
    await _settle()
    assert(game.estate.level==1)
    main.hud.estate_buttons.hire.pressed.emit()
    await _settle()
    main.hud.close_modal()
    await _settle()
    await _capture("04-estate-level1")
    main.world._interact(main.world._nearest())
    await _settle()
    main.hud.estate_buttons.upgrade.pressed.emit()
    await _settle()
    main.hud.estate_buttons.upgrade.pressed.emit()
    await _settle()
    assert(game.estate.level==3 and game.estate.steward)
    await _tab("facilities")
    for id in ["farm","lumber","coop","mill"]:
        main.hud.estate_rows[id].button.pressed.emit()
        await _settle()
        assert(game.estate.facilities.get(id,false))
    await _capture("05-estate-facilities")
    await _tab("supplies")
    for id in ["cabbage_seed","feed","wood"]:
        main.hud.estate_rows[id].five.pressed.emit()
        await _settle()
    await _capture("06-estate-supplies")
    await _tab("warehouse")
    main.hud.estate_rows.cabbage.ship.pressed.emit()
    await _settle()
    main.hud.close_modal()
    await _settle()
    assert(game.sleep_day())
    await _settle()
    assert(game.estate.farm_planted)
    game.minute=510
    game.changed.emit()
    await _settle()
    await _capture("07-estate-planted")
    assert(game.sleep_day())
    await _settle()
    assert(game.business.stock.cabbage>=2)
    assert(game.estate.warehouse.egg>=2)
    game.minute=510
    game.changed.emit()
    main.world._interact(main.world._nearest())
    await _settle()
    assert(main.hud.modal=="estate")
    await _tab("warehouse")
    await _capture("08-estate-warehouse")
    await _tab("report")
    await _capture("09-estate-report")
    main.hud.close_modal()
    await _settle()
    await _capture("10-estate-level3")
    game.day=91
    game.refresh_calendar()
    await create_timer(.8).timeout
    await _capture("11-estate-winter")
    DisplayServer.window_set_position(Vector2i(0,0))
    DisplayServer.window_set_size(Vector2i(1920,1080))
    await create_timer(.8).timeout
    await _capture("12-estate-winter-1920x1080")
    print("CAPTURES ",captures,"/13")
    quit(0 if captures==13 else 1)
