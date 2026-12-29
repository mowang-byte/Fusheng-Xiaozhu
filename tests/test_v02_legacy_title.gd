extends SceneTree
func _initialize() -> void:
    call_deferred("_run")
func _find_button(node: Node, label: String) -> Button:
    if node is Button and node.text == label: return node
    for child in node.get_children():
        var result := _find_button(child,label)
        if result: return result
    return null
func _run() -> void:
    var game: Node = root.get_node("Game")
    var original := FileAccess.get_file_as_string(game.save_path)
    var main: Node = load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    var button := _find_button(main.menu_root,"继续游戏")
    if button == null or button.disabled:
        printerr("FAIL title does not allow actual v1 save")
        quit(1)
        return
    button.pressed.emit()
    var valid: bool = game.active_game and not main.title_open and game.day==3 and game.minute==770 and game.coins==396
    valid = valid and game.player_position==Vector2(280,210) and game.water==5 and game.stamina==93
    valid = valid and game.thirst==100 and game.gathered.values().all(func(value): return not value)
    valid = valid and game.first_sale_rewarded and game.stump_chopped and game.fields[4]["watered"]
    valid = valid and original==FileAccess.get_file_as_string(game.save_path)
    main.show_pause()
    var save_button := _find_button(main.menu_root,"保存进度")
    if save_button == null: valid = false
    else: save_button.pressed.emit()
    var migrated: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(game.save_path))
    valid = valid and migrated.get("version")==2 and migrated.get("thirst")==100 and original==FileAccess.get_file_as_string(game.save_path+".bak")
    print("LEGACY TITLE PASS: real v1 continue enabled, exact loaded state/new defaults and source bytes untouched until save; pause save writes v2 with exact old backup" if valid else "LEGACY TITLE FAIL")
    quit(0 if valid else 1)
