extends SceneTree
## Run against actual prior executable/source generated save in isolated XDG dir.
func _initialize()->void:call_deferred("_run")
func _button(node:Node,label:String)->Button:
    if node is Button and node.text==label:return node
    for child in node.get_children():
        var found:=_button(child,label)
        if found:return found
    return null
func _run()->void:
    var game:Node=root.get_node("Game")
    var original:=FileAccess.get_file_as_string(game.save_path)
    var old:Dictionary=JSON.parse_string(original)
    var main:Node=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    var cont:=_button(main.menu_root,"继续游戏")
    if not cont or cont.disabled:printerr("LEGACY title continue disabled");quit(1);return
    cont.pressed.emit()
    var now:Dictionary=JSON.parse_string(JSON.stringify(game._state(game.player_position)))
    var ok:bool=old.get("version")==9 and game.active_game and game.current_map=="shrine" and main.world.get_script().resource_path.ends_with("shrine_world.gd") and is_instance_valid(main.hud)
    for k in old:
        if k!="version" and old[k]!=now.get(k):
            ok=false;printerr("MISMATCH ",k)
    ok=ok and game.progression["legacy"] and game.progression["home_level"]==3 and not main.hud.has_modal() and main.subpage.is_empty()
    ok=ok and original==FileAccess.get_file_as_string(game.save_path)
    main.show_pause()
    var save:=_button(main.menu_root,"保存进度")
    if not save:ok=false
    else:save.pressed.emit()
    var upgraded:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(game.save_path))
    ok=ok and upgraded.get("version")==10 and upgraded.get("current_map")=="shrine" and original==FileAccess.get_file_as_string(game.save_path+".bak")
    print("V1.1 LEGACY TITLE ", "PASS: actual V1.0 schema9 continued, all old fields unchanged and legacy progression; saved schema10 backup exact" if ok else "FAIL")
    quit(0 if ok else 1)
