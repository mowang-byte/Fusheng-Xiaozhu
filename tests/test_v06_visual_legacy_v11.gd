extends SceneTree
## Actual Main and ShopWorld: independent assets/physical scene and visual
## feedback derived exclusively from real Game transactions.
var count:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    count+=1
    print(("PASS " if ok else "FAIL ")+label)
    if not ok:failures+=1
func _assets(w:Node)->bool:
    var ok:=true
    for p in w._textures:
        if not ResourceLoader.exists(p):
            print("MISSING ",p);ok=false
    return ok
func _run()->void:
    var game:=root.get_node("Game")
    var main:Node=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    main.start_new(false,true)
    await process_frame
    _check(_assets(main.world),"home no fallback textures")
    main.world.request_travel.emit("village")
    await process_frame
    await process_frame
    _check(_assets(main.world),"village including shop entry sign no fallback")
    main.world.request_travel.emit("shop")
    await process_frame
    await process_frame
    var w:Node=main.world
    _check(game.current_map=="shop" and w.tiles is TileMapLayer and w.sorted.y_sort_enabled,"true separate shop TileMapLayer and y-sort")
    _check(root.get_camera_2d()!=null and root.get_camera_2d().get_parent()==w.player,"shop camera follows player")
    _check(not w.customer_node.visible and w.employee_visual_state["afu"]=="unhired","unowned store no staged fake employees/customer")
    game.add_item("cabbage",2)
    game.add_item("wood",4)
    game.open_business()
    game.deposit_stock("cabbage",2)
    _check(w.visible_stock_count==2 and w.stock_sprites.has("cabbage"),"real inventory adds visual goods")
    game.hire_employee("afu")
    game.assign_employee("afu","sales")
    game.hire_employee("aning")
    game.assign_employee("aning","production")
    _check(w.employee_nodes["afu"].visible and w.employee_nodes["aning"].visible and w.employee_visual_state["afu"]=="sales" and w.employee_visual_state["aning"]=="production","actual employees shown at assigned jobs")
    game.queue_production("plank")
    game.minute=480
    game.advance_minutes(60)
    _check(game.business.total_sales==1 and w.customer_node.visible and w.last_sale_total==1 and w.visible_stock_count==1,"committed sale triggers genuine customer feedback and removes stock")
    game.advance_minutes(60)
    _check(game.business.total_sales==2 and w.visible_stock_count==0 and w.visible_product_count==1 and w.warehouse_sprites.has("plank"),"production and sale update warehouse/display visuals")
    _check(_assets(w),"all shop scene textures incl real product staff no fallback")
    main.world.request_travel.emit("village")
    await process_frame
    await process_frame
    main.world.request_travel.emit("shop")
    await process_frame
    await process_frame
    _check(game.business.total_sales==2 and not main.world.customer_node.visible and main.world.visible_product_count==1,"reenter shows persistent warehouse without fake repeat customer")
    print("V06 VISUAL RESULT ",count-failures,"/",count," passed")
    quit(0 if failures==0 else 1)
