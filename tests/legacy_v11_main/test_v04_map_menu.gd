# V1.1 fixture copy; original remains unchanged. Explicit legacy state except live title new-start.
extends SceneTree
var game: Node
var main: Node
var checks:=0
var fails:=0

func _initialize() -> void:call_deferred("_run")
func _check(condition: bool,label: String) -> void:
    checks+=1
    if condition:print("PASS ",label)
    else:fails+=1;printerr("FAIL ",label)
func _button(node: Node,label: String) -> Button:
    if node is Button and node.text==label:return node
    for child in node.get_children():
        var result:=_button(child,label)
        if result:return result
    return null
func _hop(map: String) -> void:
    main.world.emit_signal("request_travel",map)
    await process_frame
    await process_frame
func _run() -> void:
    game=root.get_node("Game")
    game.save_path="user://map-menu-v04-%d.save"%OS.get_process_id()
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    main.start_new(false,true)
    _check(game.current_map=="home" and main.world.get_script().resource_path.ends_with("/world.gd"),"home created")
    game.coins=499
    game.thirst=72
    game.fields[4]["watered"]=true
    await _hop("village")
    _check(game.current_map=="village" and game.player_position.distance_to(Vector2(80,289))<1,"village spawned")
    await _hop("forest")
    _check(game.current_map=="forest" and main.world.get_script().resource_path.ends_with("forest_world.gd"),"forest created")
    _check(game.player_position.distance_to(Vector2(80,289))<1 and game.coins==499 and game.thirst==72 and game.fields[4]["watered"],"safe forest ingress retains prior state")
    main.show_pause()
    main.world.emit_signal("request_travel","village")
    await process_frame
    _check(game.current_map=="forest" and paused and game.world_frozen,"pause prevents travel")
    var save:=_button(main.menu_root,"保存进度")
    if save:save.pressed.emit()
    var saved_position: Vector2=game.player_position
    main.show_title()
    _check(game.current_map=="forest" and game.player_position==saved_position,"title does not rewrite forest save location")
    var cont:=_button(main.menu_root,"继续游戏")
    if cont:cont.pressed.emit()
    _check(game.current_map=="forest" and main.world.get_script().resource_path.ends_with("forest_world.gd") and game.player_position==saved_position,"continue recreates saved forest")
    await _hop("village")
    _check(game.current_map=="village" and game.player_position.distance_to(Vector2(596,235))<1,"forest return correct village spawn")
    await _hop("home")
    _check(game.current_map=="home" and game.player_position.distance_to(Vector2(611,123))<1,"village return correct home spawn")
    await _hop("village")
    await _hop("forest")
    var old_day: int=game.day
    game.health=1
    var old_world: Node=main.world
    old_world.emit_signal("request_travel","village") # queue stale travel before faint
    _check(game.receive_damage(8),"combat damage triggers core faint")
    _check(game.current_map=="home" and game.world_frozen and game.player_position==Vector2(320,214) and old_world.process_mode==Node.PROCESS_MODE_DISABLED,"core committed respawn and old world immediately disabled")
    game.player_position=Vector2(512,185) # emulate outgoing physics callback attempting late write
    await process_frame
    await process_frame
    _check(game.current_map=="home" and main.world.get_script().resource_path.ends_with("/world.gd") and game.player_position.distance_to(Vector2(320,214))<1 and not game.world_frozen,"deferred home rebuild restores committed coordinate; stale travel rejected")
    _check(game.day==old_day+1 and game.health>=50 and game.coins==499 and game.item_count("wood")==3,"faint next day once and inventory preserved")
    var saved: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(game.save_path))
    _check(saved["current_map"]=="home" and saved["position"]==[320.0,214.0] and saved["day"]==old_day+1,"core faint autosave retains correct home data")
    await _hop("village")
    await _hop("forest")
    old_day=game.day
    game.health=1
    game.hunger=0
    game.thirst=0
    game.advance_minutes(60)
    await process_frame
    await process_frame
    _check(game.current_map=="home" and game.day==old_day+1 and game.health>=50 and not game.world_frozen and main.world.get_script().resource_path.ends_with("/world.gd"),"dehydration faint also rebuilds home safely")
    main.show_title()
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        var path: String=game.save_path+suffix
        if FileAccess.file_exists(path):DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    print("V0.4 MAP MENU ",checks-fails,"/",checks)
    quit(0 if fails==0 else 1)
