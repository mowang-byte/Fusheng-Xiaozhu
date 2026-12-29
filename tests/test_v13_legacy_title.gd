extends SceneTree
## Actual V1.2 writer output is supplied in dedicated XDG_DATA_HOME.
func _initialize()->void:call_deferred("_run")
func _button(node:Node,label:String)->Button:
    if node is Button and node.text==label:return node
    for child in node.get_children():
        var b:=_button(child,label)
        if b:return b
    return null
func _same_old(before:Variant,after:Variant)->bool:
    if before is Dictionary:
        if not after is Dictionary:return false
        for key in before:
            if not after.has(key) or not _same_old(before[key],after[key]):return false
        return true
    if before is Array:
        if not after is Array or before.size()!=after.size():return false
        for i in before.size():
            if not _same_old(before[i],after[i]):return false
        return true
    return before==after
func _run()->void:
    var game:Node=root.get_node("Game")
    var raw:=FileAccess.get_file_as_string(game.save_path)
    var old:Dictionary=JSON.parse_string(raw)
    var main:Node=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    var cont:=_button(main.menu_root,"继续游戏")
    if not cont or cont.disabled:printerr("V1.3 legacy Continue disabled");quit(1);return
    cont.pressed.emit()
    var current:Dictionary=JSON.parse_string(JSON.stringify(game._state(game.player_position)))
    var ok:bool=old.get("version")==11 and game.active_game and game.current_map=="village" and not main.hud.has_modal() and main.subpage.is_empty()
    for key in old:
        if key!="version" and not _same_old(old[key],current.get(key)):
            ok=false;printerr("MISMATCH old field ",key)
    ok=ok and game.market.reputation==2 and game.market.total_contracts==1 and MarketV12.validate(game.market_cfg,current.market,game.day)
    ok=ok and game.homestead=={"tools":0,"reservoir":0} and game.water_capacity()==6 and game.life.discoveries.is_empty() and game.life.gathered_ever.is_empty()
    ok=ok and FileAccess.get_file_as_string(game.save_path)==raw
    main.show_pause()
    var save:=_button(main.menu_root,"保存进度")
    if not save:ok=false
    else:save.pressed.emit()
    var upgraded:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(game.save_path))
    ok=ok and upgraded.get("version")==12 and raw==FileAccess.get_file_as_string(game.save_path+".bak")
    print("V1.3 LEGACY TITLE ", "PASS: genuine V1.2 schema11 natural save, all old fields retained, old market retained, new life and homestead defaults, no rewrite before schema12 save/byte exact backup" if ok else "FAIL")
    quit(0 if ok else 1)
