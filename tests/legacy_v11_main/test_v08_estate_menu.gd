# V1.1 fixture copy; original remains unchanged. Explicit legacy state except live title new-start.
extends SceneTree
var game:Node
var main:Node
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func _button(node:Node,label:String)->Button:
    if node is Button and node.text==label:return node
    for child in node.get_children():
        var found:=_button(child,label)
        if found:return found
    return null
func _hop(map:String)->void:
    main.world.emit_signal("request_travel",map)
    await process_frame
    await process_frame
func _press_key(key:Key)->void:
    var event:=InputEventKey.new()
    event.keycode=key
    event.physical_keycode=key
    event.pressed=true
    Input.parse_input_event(event)
    await process_frame
    event=InputEventKey.new()
    event.keycode=key
    event.physical_keycode=key
    event.pressed=false
    Input.parse_input_event(event)
    await process_frame
func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://estate-menu-isolated-%d.save"%OS.get_process_id()
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    main.start_new(false,true)
    await _hop("estate")
    _check(game.current_map=="home","non-adjacent estate rejected")
    await _hop("village")
    await _hop("forest")
    var old_visual:Node=main.season_visual
    await _hop("estate")
    _check(game.current_map=="estate" and main.world.get_script().resource_path.ends_with("estate_world.gd") and game.player_position.distance_to(Vector2(80,289))<1,"forest to estate exact spawn")
    _check(not is_instance_valid(old_visual) and main.season_visual.map_id=="estate" and main.season_visual.season_id=="spring","season visual reconstructed")
    main.world.emit_signal("request_estate")
    _check(main.hud.has_modal() and game.world_frozen,"estate signal opens management and freezes")
    await _hop("forest")
    _check(game.current_map=="estate","travel blocked while estate UI open")
    game.add_item("wood",12)
    game.add_item("stone",8)
    _check(game.buy_estate() and game.estate["level"]==1,"purchase estate in actual modal")
    _check(game.build_estate_facility("farm") and game.build_estate_facility("lumber"),"build facilities")
    _check(game.hire_estate_steward(),"hire steward")
    _check(game.deposit_estate("wood",1) and game.deposit_estate("cabbage_seed",2),"deposit independent estate supplies")
    await _press_key(KEY_ESCAPE)
    _check(not main.hud.has_modal() and not main.pause_open and not game.world_frozen,"Esc closes estate modal")
    game.day=90
    game.sleep_day()
    await process_frame
    _check(game.current_season()=="winter" and main.season_visual.weather_id=="snow" and not main.season_visual.particle_sprites.is_empty(),"winter snow visual in estate")
    _check(game.estate["last_day"]==game.day and game.estate["farm_planted"] and game.estate["warehouse"]["wood"]==2,"day settlement persisted")
    var before:Dictionary=game.estate.duplicate(true)
    await _press_key(KEY_ESCAPE)
    _check(main.pause_open and paused,"Esc opens pause")
    var save:=_button(main.menu_root,"保存进度")
    if save:save.pressed.emit()
    var pos:Vector2=game.player_position
    main.show_title()
    _check(not is_instance_valid(main.season_visual) and game.current_map=="estate" and game.player_position==pos and game.estate==before,"title preview does not mutate estate")
    var cont:=_button(main.menu_root,"继续游戏")
    if cont:cont.pressed.emit()
    _check(game.current_map=="estate" and game.player_position==pos and game.estate==before and main.season_visual.weather_id=="snow","continue reconstructs exact estate and winter")
    await _hop("forest")
    _check(game.current_map=="forest" and game.player_position.distance_to(Vector2(503,260))<1,"estate to forest exact return spawn")
    await _hop("village")
    await _hop("shop")
    _check(game.current_map=="shop" and main.season_visual.particle_sprites.is_empty(),"shop still indoor")
    await _hop("village")
    await _hop("home")
    await _hop("yard")
    _check(game.current_map=="yard","yard still reachable")
    await _hop("home")
    await _hop("village")
    await _hop("forest")
    await _hop("estate")
    _check(game.current_map=="estate" and game.estate==before,"six map roundtrip preserves estate")
    main.show_title()
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        var path:String=game.save_path+suffix
        if FileAccess.file_exists(path):DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    print("V0.8 ESTATE MENU ",checks-failures,"/",checks)
    quit(0 if failures==0 else 1)
