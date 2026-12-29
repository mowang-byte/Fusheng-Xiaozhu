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
func _hop(id:String)->void:
    main.world.emit_signal("request_travel",id)
    await process_frame;await process_frame
func _key(key:Key)->void:
    var e:=InputEventKey.new();e.keycode=key;e.physical_keycode=key;e.pressed=true
    Input.parse_input_event(e);await process_frame
    e=InputEventKey.new();e.keycode=key;e.physical_keycode=key;e.pressed=false
    Input.parse_input_event(e);await process_frame
func _save_title_continue(expected_map:String)->bool:
    main.show_pause()
    var save:=_button(main.menu_root,"保存进度")
    if not save:return false
    save.pressed.emit()
    var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(game.save_path))
    var old:String=FileAccess.get_file_as_string(game.save_path)
    var position:Vector2=game.player_position
    main.show_title()
    await process_frame
    if not await _click(main.menu_root,"继续游戏"):return false
    return game.current_map==expected_map and game.player_position.distance_to(position)<1 and FileAccess.get_file_as_string(game.save_path)==old and data.get("version")==13 and not main.hud.has_modal()
func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://v13-main-region-%d.save"%OS.get_process_id()
    main=load("res://scenes/main.tscn").instantiate();root.add_child(main)
    _check(main.title_open and ProjectSettings.get_setting("application/config/version")=="1.4.0","title version and actual default entry")
    _check(await _click(main.menu_root,"新游戏") and main.subpage=="intro","actual intro")
    _check(await _click(main.subpage_root,"入院") and game.active_game and game.day==1 and game.coins==8 and not game.progression.legacy,"fresh survival no grants")
    _check(game.npc_schedules().size()==7 and game.sidequest_list().size()>=6 and game.region_nodes("tea_hills").size()==3 and game.region_nodes("creek_valley").size()==3,"new real data catalogs")
    await _hop("tea_hills")
    _check(game.current_map=="home","non-adjacent region rejected")
    await _hop("village")
    var old_visual:Node=main.season_visual
    await _hop("tea_hills")
    _check(game.current_map=="tea_hills" and main.world.get_script().resource_path.ends_with("tea_hills_world.gd") and game.player_position.distance_to(Vector2(320,480))<1,"tea hills actual route and spawn")
    _check(not is_instance_valid(old_visual) and main.season_visual.map_id=="tea_hills","tea season/camera lifecycle")
    _check(game.gather_region("tea_shoot") and game.item_count("wild_tea")==2 and not game.gather_region("tea_shoot"),"actual tea harvest daily limit")
    _check(game.discover("tea_view") and game.item_count("tea_seed")==2,"actual tea scenic discovery reward")
    _check(await _save_title_continue("tea_hills") and game.life.gathered_today.tea_shoot and game.life.discoveries.has("tea_view"),"new tea save/title continued exact region")
    await _hop("village")
    _check(game.current_map=="village" and game.player_position.distance_to(Vector2(610,-45))<1,"tea return negative village coordinate")
    _check(await _save_title_continue("village") and game.player_position.y<0,"negative-coordinate actual save/title reload")
    await _hop("forest")
    await _hop("creek_valley")
    _check(game.current_map=="creek_valley" and main.world.get_script().resource_path.ends_with("creek_valley_world.gd") and game.player_position.distance_to(Vector2(320,480))<1,"creek actual route/spawn")
    _check(main.season_visual.map_id=="creek_valley" and game.gather_region("creek_reed") and game.item_count("river_reed")==2,"creek actual region resource")
    _check(game.discover("creek_bridge") and game.item_count("stone")==2,"creek real discovery reward")
    _check(await _save_title_continue("creek_valley") and game.life.discoveries.has("creek_bridge"),"new creek save/title reload")
    await _hop("forest")
    _check(game.player_position.distance_to(Vector2(805,425))<1,"creek return expanded forest coordinate")
    await _hop("estate");await _hop("shrine")
    _check(game.current_map=="shrine" and game.story.visited_shrine,"old forest estate shrine route retained")
    await _hop("estate");await _hop("forest");await _hop("village");await _hop("shop")
    _check(game.current_map=="shop" and main.season_visual.particle_sprites.is_empty(),"old shop indoors retained")
    await _hop("village");await _hop("home");await _hop("yard")
    _check(game.current_map=="yard" and game.life.discoveries.has("tea_view") and game.life.discoveries.has("creek_bridge"),"all nine map route retains discoveries")
    main.show_title()
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
    print("V1.4 LEGACY MAIN REGIONS ",checks-fails,"/",checks)
    quit(0 if fails==0 else 1)
