extends SceneTree
func _initialize() -> void: call_deferred("_run")
func _find_button(node: Node, label: String) -> Button:
    if node is Button and node.text == label: return node
    for child in node.get_children():
        var result := _find_button(child,label)
        if result: return result
    return null
func _run() -> void:
    var game: Node = root.get_node("Game")
    var original := FileAccess.get_file_as_string(game.save_path)
    var old: Dictionary = JSON.parse_string(original)
    var main: Node = load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    var button := _find_button(main.menu_root,"继续游戏")
    if button == null or button.disabled:
        printerr("FAIL title does not allow real v2 save");quit(1);return
    button.pressed.emit()
    var ok: bool = old.get("version")==2 and game.active_game and not main.title_open and is_instance_valid(main.hud) and is_instance_valid(main.world) and game.current_map=="home"
    ok = ok and game.day==3 and game.minute==830 and game.coins==396 and game.player_position==Vector2(280,210)
    ok = ok and game.thirst==96 and game.gathered["fishing"] and game.item_count("fishing_rod")==1
    ok = ok and game.first_sale_rewarded and game.stump_chopped and game.fields[4]["watered"]
    ok = ok and game.npc_relations.values().all(func(v): return v==0) and game.quest_states.values().all(func(v): return v=="available")
    ok = ok and original==FileAccess.get_file_as_string(game.save_path)
    main.show_pause()
    var save := _find_button(main.menu_root,"保存进度")
    if save == null: ok=false
    else: save.pressed.emit()
    var migrated: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(game.save_path))
    ok = ok and migrated.get("version")==3 and migrated.get("current_map")=="home" and original==FileAccess.get_file_as_string(game.save_path+".bak")
    print("LEGACY V2 TITLE PASS: true v2 continued, all fields/new defaults preserved, old bytes unchanged until pause save then exact v2 backup" if ok else "LEGACY V2 TITLE FAIL")
    quit(0 if ok else 1)
