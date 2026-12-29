# V1.1 fixture copy; original remains unchanged. Explicit legacy state except live title new-start.
extends SceneTree
var game: Node
var main: Node
var checks:=0
var fails:=0

func _initialize() -> void: call_deferred("_run")
func _check(condition: bool, label: String) -> void:
    checks+=1
    if condition: print("PASS ",label)
    else: fails+=1;printerr("FAIL ",label)
func _button(node: Node, label: String) -> Button:
    if node is Button and node.text==label:return node
    for child in node.get_children():
        var found:=_button(child,label)
        if found:return found
    return null
func _run() -> void:
    game=root.get_node("Game")
    game.save_path="user://map-menu-isolated-%d.save"%OS.get_process_id()
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    main.start_new(false,true)
    _check(main.world.get_script().resource_path.ends_with("world.gd") and not main.world.get_script().resource_path.ends_with("village_world.gd"),"home world constructed")
    game.coins=432
    game.thirst=71
    game.fields[4]["watered"]=true
    var old_world: Node=main.world
    var old_hud: Node=main.hud
    old_world.emit_signal("request_travel","village")
    old_world.emit_signal("request_travel","village")
    await process_frame
    await process_frame
    _check(game.current_map=="village" and main.world!=old_world and main.hud!=old_hud,"deferred travel rebuilds world and HUD once")
    _check(main.world.get_script().resource_path.ends_with("village_world.gd"),"village world constructed")
    _check(game.player_position.distance_to(Vector2(80,289))<1,"village spawn valid")
    _check(game.coins==432 and game.thirst==71 and game.fields[4]["watered"],"travel preserves game state")
    var current_village: Node=main.world
    main.show_pause()
    current_village.emit_signal("request_travel","home")
    await process_frame
    _check(game.current_map=="village" and main.pause_open and paused,"queued travel rejected while paused")
    var save:=_button(main.menu_root,"保存进度")
    _check(save!=null and not save.disabled,"village save menu accessible")
    if save:save.pressed.emit()
    var saved_position: Vector2=game.player_position
    main.show_title()
    _check(game.current_map=="village" and game.player_position==saved_position and not game.active_game,"title preview does not alter current map/position")
    var cont:=_button(main.menu_root,"继续游戏")
    if cont:cont.pressed.emit()
    _check(game.current_map=="village" and game.player_position==saved_position and main.world.get_script().resource_path.ends_with("village_world.gd"),"continue restores village and saved position")
    main.world.emit_signal("request_travel","home")
    await process_frame
    await process_frame
    _check(game.current_map=="home" and game.player_position.distance_to(Vector2(611,123))<1,"return home rebuilds with correct spawn")
    _check(game.coins==432 and game.thirst==71 and game.fields[4]["watered"],"roundtrip retains prior home progression")
    main.show_title()
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        var path: String=game.save_path+suffix
        if FileAccess.file_exists(path):DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    print("MAP MENU SMOKE ",checks-fails,"/",checks)
    quit(0 if fails==0 else 1)
