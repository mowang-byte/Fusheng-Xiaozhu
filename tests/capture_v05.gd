extends SceneTree
## Real renderer screenshots, using actual Main/World and a prepared inventory
## fixture solely to demonstrate legal construction and husbandry layouts.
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
    print("CAPTURE ",name," viewport ",img.get_size()," window ",DisplayServer.window_get_size()," status ",err)
    if err==OK:captures+=1
    if OS.has_feature("linux") and FileAccess.file_exists("/usr/bin/import"):
        var out:Array=[]
        var handle:=DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE)
        var result:=OS.execute("/usr/bin/import",["-window",str(handle),output_dir.path_join(name+"-window.png")],out,true)
        print("WINDOW_CAPTURE ",name," result ",result)
func _key(code:int)->void:
    var e:=InputEventKey.new()
    e.physical_keycode=code
    e.keycode=code
    e.pressed=true
    root.push_input(e,true)
func _mouse(pos:Vector2,click:bool=false)->void:
    var motion:=InputEventMouseMotion.new()
    motion.position=pos
    motion.global_position=pos
    root.push_input(motion,true)
    if click:
        var e:=InputEventMouseButton.new()
        e.position=pos
        e.global_position=pos
        e.button_index=MOUSE_BUTTON_LEFT
        e.pressed=true
        root.push_input(e,true)
        e=InputEventMouseButton.new()
        e.position=pos
        e.global_position=pos
        e.button_index=MOUSE_BUTTON_LEFT
        e.pressed=false
        root.push_input(e,true)
func _run()->void:
    output_dir=ProjectSettings.globalize_path("res://evidence")
    DirAccess.make_dir_recursive_absolute(output_dir)
    game=root.get_node("Game")
    game.save_path="user://capture-v05-%d.save"%OS.get_process_id()
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    await _capture("00-title")
    main.start_new(false)
    await process_frame
    for id in {"wood":16,"stone":12,"fiber":8,"herb":3,"chick":2,"feed":4}:
        var amount:int={"wood":16,"stone":12,"fiber":8,"herb":3,"chick":2,"feed":4}[id]
        game.add_item(id,amount)
    main.world.request_travel.emit("yard")
    await process_frame
    await process_frame
    if game.current_map!="yard":printerr("ERROR yard not entered");quit(1);return
    await create_timer(3.7).timeout
    await _capture("01-yard")
    _key(KEY_K)
    await process_frame
    await _capture("02-build-catalog")
    # Use real HUD's building choice and confirmation signal.
    for i in game.build_catalog().size():
        if str(game.build_catalog()[i].get("id",""))=="bench": main.hud._select_build(i)
    main.hud.build_confirm.pressed.emit()
    await process_frame
    if not main.world.build_active: printerr("ERROR build mode did not enter");quit(1);return
    _key(KEY_R)
    _mouse(Vector2(240,112))
    await process_frame
    await _capture("03-build-preview")
    _mouse(Vector2(240,112),true)
    await process_frame
    print("PLACED via actual mouse ",game.buildings)
    if game.find_building(Vector2i(7,3)).is_empty():printerr("ERROR actual mouse placement failed");quit(1);return
    main.world.cancel_build()
    # Furnishing fixture, still validated by the normal Game transaction.
    for fixture in [["rug",Vector2i(6,3),0],["flower_pot",Vector2i(5,2),0],["flower_pot",Vector2i(8,2),0],["lamp",Vector2i(4,4),0],["bench",Vector2i(5,4),0],["lamp",Vector2i(15,8),0],["stone_path",Vector2i(10,5),0],["stone_path",Vector2i(10,7),0],["stone_path",Vector2i(10,8),0],["fence",Vector2i(11,7),1],["fence",Vector2i(11,8),1],["fence",Vector2i(14,7),1],["fence",Vector2i(14,8),1],["fence",Vector2i(12,9),0],["fence",Vector2i(13,9),0]]:
        var id:String=game.place_build(fixture[0],fixture[1],fixture[2])
        if id.is_empty():printerr("ERROR fixture ",fixture);quit(1);return
    var coop:String=game.place_build("coop",Vector2i(12,7),0)
    if coop.is_empty():printerr("ERROR coop placement");quit(1);return
    game.add_chick(coop)
    game.add_chick(coop)
    game.feed_coop(coop)
    game.sleep_day()
    game.feed_coop(coop)
    game.sleep_day()
    await process_frame
    await process_frame
    main.world.player.position=Vector2(260,172)
    await physics_frame
    game.minute=500
    game.changed.emit()
    await create_timer(3.6).timeout
    await _capture("04-furnished-yard")
    # Real coop request signal from the production world (nearby test fixture).
    main.world.player.position=Vector2(457,298)
    await physics_frame
    _key(KEY_E)
    await process_frame
    if not main.hud.has_modal(): main.world.request_coop.emit(coop)
    await _capture("05-chicken-coop")
    main.hud.close_modal()
    await process_frame
    game.minute=1320
    game.changed.emit()
    await _capture("06-yard-night")
    game.minute=500
    game.changed.emit()
    DisplayServer.window_set_position(Vector2i(0,0))
    DisplayServer.window_set_size(Vector2i(1920,1080))
    DisplayServer.window_set_position(Vector2i(0,0))
    await create_timer(.9).timeout
    await _capture("07-yard-1920x1080")
    print("CAPTURES ",captures,"/8")
    quit(0 if captures==8 else 1)
