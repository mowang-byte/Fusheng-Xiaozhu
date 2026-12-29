extends SceneTree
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
    var ok:bool=old.get("version")==7 and game.active_game and game.current_map=="village" and main.world.get_script().resource_path.ends_with("village_world.gd") and is_instance_valid(main.hud)
    for key in old:
        if key!="version" and now.get(key)!=old[key]:ok=false;printerr("Mismatch: ",key)
    ok=ok and game.estate["level"]==0 and not game.estate["steward"] and game.estate["facilities"].is_empty() and not game.estate["farm_planted"]
    ok=ok and main.season_visual.weather_id=="cloud" and game.festival_claims.get("1_spring_lantern",false) and game.social_claims["lin"]==[10,25] and original==FileAccess.get_file_as_string(game.save_path)
    main.show_pause()
    var save:=_button(main.menu_root,"保存进度")
    if not save:ok=false
    else:save.pressed.emit()
    var upgraded:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(game.save_path))
    ok=ok and upgraded.get("version")==8 and upgraded.get("current_map")=="village" and original==FileAccess.get_file_as_string(game.save_path+".bak")
    print("LEGACY V7 TITLE PASS: genuine v7 village continued, all persisted fields + new estate defaults exact, no rewrite until schema8 and exact backup" if ok else "LEGACY V7 TITLE FAIL")
    quit(0 if ok else 1)
