extends SceneTree
func _initialize() -> void:call_deferred("_run")
func _find_button(node:Node,label:String)->Button:
    if node is Button and node.text==label:return node
    for child in node.get_children():
        var found:=_find_button(child,label)
        if found:return found
    return null
func _run()->void:
    var game:Node=root.get_node("Game")
    var original:=FileAccess.get_file_as_string(game.save_path)
    var old:Dictionary=JSON.parse_string(original)
    var main:Node=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    var continue_button:=_find_button(main.menu_root,"继续游戏")
    if not continue_button or continue_button.disabled:
        printerr("LEGACY V4 title continue disabled");quit(1);return
    continue_button.pressed.emit()
    var ok:bool=old.get("version")==4 and game.active_game and game.current_map=="forest" and is_instance_valid(main.hud) and is_instance_valid(main.world) and main.world.get_script().resource_path.ends_with("forest_world.gd")
    ok=ok and game.player_position==Vector2(312,242) and game.day==3 and game.minute==830 and game.coins==416 and game.thirst==96 and game.item_count("fishing_rod")==1 and game.gathered["fishing"]
    ok=ok and game.npc_relations["lin"]==1 and game.npc_relations["lu"]==4 and game.npc_relations["yue"]==5 and game.quest_states["q_lin_meal"]=="active" and game.quest_states["q_yue_herb"]=="complete"
    ok=ok and game.equipment=={"weapon":"wooden_blade","armor":"woven_vest"} and game.enemy_hp=={"boar":0,"spirit":13} and game.pending_loot=={"boar":2,"spirit":0}
    ok=ok and game.buildings.is_empty() and game.next_build_id==1 and original==FileAccess.get_file_as_string(game.save_path)
    main.show_pause()
    var save:=_find_button(main.menu_root,"保存进度")
    if not save:ok=false
    else:save.pressed.emit()
    var migrated:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(game.save_path))
    ok=ok and migrated.get("version")==5 and migrated.get("current_map")=="forest" and original==FileAccess.get_file_as_string(game.save_path+".bak")
    print("LEGACY V4 TITLE PASS: actual v4 forest continued, old values/new defaults intact, old bytes unchanged until save then exact v4 backup" if ok else "LEGACY V4 TITLE FAIL")
    quit(0 if ok else 1)
