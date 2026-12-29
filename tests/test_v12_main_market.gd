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
        var b:=_button(child,label)
        if b:return b
    return null
func _click(node:Node,label:String)->bool:
    var b:=_button(node,label)
    if not b or b.disabled:return false
    b.pressed.emit()
    await process_frame
    return true
func _key(key:Key)->void:
    var e:=InputEventKey.new();e.keycode=key;e.physical_keycode=key;e.pressed=true
    Input.parse_input_event(e);await process_frame
    e=InputEventKey.new();e.keycode=key;e.physical_keycode=key;e.pressed=false
    Input.parse_input_event(e);await process_frame
func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://v12-main-market-%d.save"%OS.get_process_id()
    main=load("res://scenes/main.tscn").instantiate();root.add_child(main)
    _check(ProjectSettings.get_setting("application/config/version")=="1.2.0" and main.title_open,"title V1.2 project metadata")
    _check(await _click(main.menu_root,"新游戏") and main.subpage=="intro","real new game intro")
    _check(await _click(main.subpage_root,"入院") and game.active_game and game.day==1 and game.coins==8 and not game.progression.legacy,"normal survival start no injected resources")
    _check(game.seed_catalog().size()==6 and game.market_preview().size()==12 and game.market_contracts().size()==18,"new crop and market catalogs initialized")
    await _key(KEY_C)
    _check(main.hud.modal=="crops" and game.world_frozen,"actual C opens farming calendar")
    await _key(KEY_ESCAPE)
    _check(not main.hud.has_modal() and not game.world_frozen,"Esc closes calendar")
    main.world.emit_signal("request_travel","village")
    await process_frame;await process_frame
    _check(game.current_map=="village" and main.world.has_signal("request_market"),"village Main route with market anchor")
    main.world.emit_signal("request_market")
    _check(main.hud.modal=="market" and game.world_frozen,"actual request_market connected to HUD")
    await _key(KEY_ESCAPE)
    _check(not main.hud.has_modal() and not main.pause_open,"Esc closes market before pause")
    main.show_pause()
    var save:=_button(main.menu_root,"保存进度")
    if save:save.pressed.emit()
    var raw:=FileAccess.get_file_as_string(game.save_path)
    var before:Dictionary=game.market.duplicate(true)
    main.show_title()
    _check(await _click(main.menu_root,"继续游戏") and game.current_map=="village" and game.market==before,"title continues market-era save in village")
    _check(FileAccess.get_file_as_string(game.save_path)==raw and not main.hud.has_modal(),"continue preserves bytes and no stale UI")
    main.show_title()
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
    print("V1.2 MAIN MARKET ",checks-fails,"/",checks)
    quit(0 if fails==0 else 1)
