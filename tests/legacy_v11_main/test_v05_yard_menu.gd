# V1.1 fixture copy; original remains unchanged. Explicit legacy state except live title new-start.
extends SceneTree
var game:Node
var main:Node
var checks:=0
var fails:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:fails+=1;printerr("FAIL ",label)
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
    game.save_path="user://yard-menu-isolated-%d.save"%OS.get_process_id()
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    main.start_new(false,true)
    await _hop("yard")
    _check(game.current_map=="yard" and main.world.get_script().resource_path.ends_with("yard_world.gd") and game.player_position.distance_to(Vector2(80,289))<1,"home to yard correct spawn")
    _check(main.world.begin_build("fence") and main.world.build_active,"begin build mode")
    await _escape()
    _check(not main.world.build_active and not main.pause_open and not paused,"first Esc cancels build only")
    await _escape()
    _check(main.pause_open and paused,"second Esc opens pause")
    await _escape()
    _check(not main.pause_open and not paused and not game.world_frozen,"Esc resumes pause")
    _check(main.world.begin_build("fence"),"build active before modal")
    main.hud.open_bag()
    _check(main.hud.has_modal() and game.world_frozen and not main.world.build_active,"opening bag cancels preview and freezes")
    await _escape()
    _check(not main.hud.has_modal() and not main.pause_open,"Esc closes HUD modal before pause")
    await _escape()
    _check(main.pause_open and paused,"second Esc after bag opens pause")
    await _escape()
    _check(not paused and not main.pause_open,"third Esc resumes")
    game.add_item("wood",9)
    game.add_item("stone",4)
    game.add_item("chick",1)
    game.add_item("feed",2)
    var bench_id: String=game.place_build("bench",Vector2i(4,2),1)
    var coop_id: String=game.place_build("coop",Vector2i(10,7),0)
    await process_frame
    _check(not bench_id.is_empty() and not coop_id.is_empty() and game.buildings[bench_id]["rotation"]==1,"build bench and coop with rotation")
    _check(game.add_chick(coop_id) and game.feed_coop(coop_id),"chicken state added and fed")
    var before: Dictionary=game.buildings.duplicate(true)
    main.show_pause()
    var save:=_button(main.menu_root,"保存进度")
    if save:save.pressed.emit()
    var saved_position:Vector2=game.player_position
    main.show_title()
    _check(game.current_map=="yard" and game.player_position==saved_position and game.buildings==before,"title preview does not mutate yard state")
    var cont:=_button(main.menu_root,"继续游戏")
    if cont:cont.pressed.emit()
    _check(game.current_map=="yard" and main.world.get_script().resource_path.ends_with("yard_world.gd") and game.buildings==before,"continue rebuilds yard and exact buildings/animals")
    await _hop("home")
    _check(game.current_map=="home" and game.player_position.distance_to(Vector2(305,268))<1,"yard to home correct spawn")
    await _hop("village")
    await _hop("forest")
    _check(game.current_map=="forest" and main.world.get_script().resource_path.ends_with("forest_world.gd"),"all four map route works")
    await _hop("village")
    await _hop("home")
    await _hop("yard")
    _check(game.current_map=="yard" and game.buildings==before,"four-map round trip retains yard state")
    main.show_title()
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        var path:String=game.save_path+suffix
        if FileAccess.file_exists(path):DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    print("V0.5 YARD MENU ",checks-fails,"/",checks)
    quit(0 if fails==0 else 1)
