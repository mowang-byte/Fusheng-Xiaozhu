# V1.1 fixture copy; original remains unchanged. Explicit legacy state except live title new-start.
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
    var settings:Node=root.get_node("Settings")
    var original:=FileAccess.get_file_as_string(game.save_path)
    var old:Dictionary=JSON.parse_string(original)
    var main:Node=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    var cont:=_button(main.menu_root,"继续游戏")
    if not cont or cont.disabled:printerr("LEGACY title continue disabled");quit(1);return
    cont.pressed.emit()
    var now:Dictionary=JSON.parse_string(JSON.stringify(game._state(game.player_position)))
    var ok:bool=old.get("version")==9 and game.active_game and game.current_map=="shrine" and main.world.get_script().resource_path.ends_with("shrine_world.gd") and is_instance_valid(main.hud)
    ok=ok and now==old and game.story["chapter"]==3 and game.story["visited_shrine"] and original==FileAccess.get_file_as_string(game.save_path)
    main.show_pause()
    var pref:=_button(main.menu_root,"设置")
    if pref:pref.pressed.emit()
    else:ok=false
    ok=ok and main.subpage=="settings"
    settings.set_audio("Music",23,true)
    main.close_subpage()
    ok=ok and original==FileAccess.get_file_as_string(game.save_path)
    var save:=_button(main.menu_root,"保存进度")
    if not save:ok=false
    else:save.pressed.emit()
    var saved:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(game.save_path))
    ok=ok and saved==old and saved.get("version")==9 and original==FileAccess.get_file_as_string(game.save_path+".bak")
    print("LEGACY V9 TITLE PASS: genuine v9 shrine continued, exact all fields and bytes, settings independent, schema9 retained and exact backup" if ok else "LEGACY V9 TITLE FAIL")
    quit(0 if ok else 1)
