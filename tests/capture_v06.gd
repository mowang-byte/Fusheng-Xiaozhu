extends SceneTree
## Actual Godot window captures, with deterministic inventory/time fixtures
## passed through the real production Game transactions and Main map/UI signals.
var main:Node
var game:Node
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
func _travel(target:String)->void:
    main.world.request_travel.emit(target)
    await process_frame
    await process_frame
func _tab(name:String)->void:
    if main.hud.has_modal():main.hud.close_modal()
    await process_frame
    main.world.request_business.emit(name)
    await process_frame
func _run()->void:
    output_dir=ProjectSettings.globalize_path("res://evidence")
    DirAccess.make_dir_recursive_absolute(output_dir)
    game=root.get_node("Game")
    game.save_path="user://capture-v06-%d.save"%OS.get_process_id()
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    await _capture("00-title")
    main.start_new(false)
    for id in {"cabbage":5,"wood":8,"herb":5,"fish":3,"fiber":4,"egg":3}:
        var amounts:Dictionary={"cabbage":5,"wood":8,"herb":5,"fish":3,"fiber":4,"egg":3}
        game.add_item(id,int(amounts[id]))
    await _travel("village")
    await _travel("shop")
    if game.current_map!="shop":printerr("ERROR shop not entered");quit(1);return
    await create_timer(3.7).timeout
    await _capture("01-shop-unowned")
    await _tab("shop")
    await _capture("02-open-business")
    if not game.open_business():printerr("ERROR cannot open business");quit(1);return
    game.deposit_stock("cabbage",3)
    game.deposit_stock("wood",2)
    game.deposit_stock("fish",1)
    game.hire_employee("afu")
    game.assign_employee("afu","sales")
    game.hire_employee("aning")
    game.assign_employee("aning","production")
    game.queue_production("plank")
    game.queue_production("dried_herb")
    await create_timer(3.6).timeout
    await _capture("03-stock-pricing")
    await _tab("staff")
    await _capture("04-staff")
    await _tab("production")
    await _capture("05-production")
    main.hud.close_modal()
    await process_frame
    game.minute=530
    game.advance_minutes(130)
    await _travel("village")
    game.advance_minutes(60)
    await _travel("shop")
    game.advance_minutes(60)
    print("Actual business sales ",game.business.get("total_sales")," cash ",game.business.get("cash")," warehouse ",game.business.get("warehouse"))
    if int(game.business.get("total_sales",0))<1:printerr("ERROR no real sale");quit(1);return
    await _capture("06-shop-operating")
    await _tab("ledger")
    await create_timer(3.6).timeout
    await _capture("07-ledger")
    await _tab("production")
    await _capture("08-warehouse")
    main.hud.close_modal()
    await process_frame
    DisplayServer.window_set_position(Vector2i(0,0))
    DisplayServer.window_set_size(Vector2i(1920,1080))
    DisplayServer.window_set_position(Vector2i(0,0))
    await create_timer(.8).timeout
    await _capture("09-shop-1920x1080")
    print("CAPTURES ",captures,"/10")
    quit(0 if captures==10 else 1)
