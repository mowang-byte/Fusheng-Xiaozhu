# V1.1 fixture copy; original remains unchanged. Explicit legacy state except live title new-start.
extends SceneTree
var game:Node
var main:Node
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func _button(node:Node,label:String)->Button:
    if node is Button and node.text==label:return node
    for child in node.get_children():
        var found:=_button(child,label)
        if found:return found
    return null
func _hop(map:String)->void:
    main.world.emit_signal("request_travel",map)
    await process_frame
    await process_frame
func _escape()->void:
    var event:=InputEventKey.new()
    event.keycode=KEY_ESCAPE
    event.physical_keycode=KEY_ESCAPE
    event.pressed=true
    Input.parse_input_event(event)
    await process_frame
    event=InputEventKey.new()
    event.keycode=KEY_ESCAPE
    event.physical_keycode=KEY_ESCAPE
    event.pressed=false
    Input.parse_input_event(event)
    await process_frame
func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://shop-menu-isolated-%d.save"%OS.get_process_id()
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    main.start_new(false,true)
    await _hop("shop")
    _check(game.current_map=="home","non-adjacent shop travel rejected")
    await _hop("village")
    await _hop("shop")
    _check(game.current_map=="shop" and main.world.get_script().resource_path.ends_with("shop_world.gd") and game.player_position.distance_to(Vector2(80,289))<1,"village to shop exact map/spawn")
    main.world.emit_signal("request_business","shop")
    _check(main.hud.has_modal() and game.world_frozen,"counter signal opens business HUD and freezes")
    await _hop("village")
    _check(game.current_map=="shop","cannot travel with modal open")
    _check(game.open_business(),"own business from shop")
    _check(game.business["open"] and game.set_shop_open(false) and game.set_shop_open(true),"toggle shop open")
    game.add_item("wood",5)
    _check(game.deposit_stock("wood",2),"deposit inventory")
    _check(game.hire_employee("afu") and game.assign_employee("afu","sales"),"hire and assign worker")
    _check(game.queue_production("plank"),"enqueue production")
    var before:Dictionary=game.business_snapshot()
    await _escape()
    _check(not main.hud.has_modal() and not game.world_frozen and not main.pause_open,"Esc closes business modal before pause")
    await _escape()
    _check(main.pause_open and paused,"Esc opens pause")
    var save:=_button(main.menu_root,"保存进度")
    if save:save.pressed.emit()
    _check(game.has_save(),"pause menu saves shop")
    var pos:Vector2=game.player_position
    main.show_title()
    _check(game.current_map=="shop" and game.player_position==pos and game.business_snapshot()==before,"title does not mutate shop")
    var cont:=_button(main.menu_root,"继续游戏")
    if cont:cont.pressed.emit()
    _check(game.current_map=="shop" and main.world.get_script().resource_path.ends_with("shop_world.gd") and game.business_snapshot()==before,"title continues shop exact business")
    await _hop("village")
    _check(game.current_map=="village" and game.player_position.distance_to(Vector2(318,151))<1,"shop to village exact return spawn")
    await _hop("forest")
    _check(game.current_map=="forest","forest still reachable")
    await _hop("village")
    await _hop("home")
    await _hop("yard")
    _check(game.current_map=="yard","yard still reachable")
    await _hop("home")
    await _hop("village")
    await _hop("shop")
    _check(game.current_map=="shop" and game.business_snapshot()==before,"five-map round trip retains business")
    main.show_title()
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        var path:String=game.save_path+suffix
        if FileAccess.file_exists(path):DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    print("V0.6 SHOP MENU ",checks-failures,"/",checks)
    quit(0 if failures==0 else 1)
