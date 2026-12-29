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
func _choice()->bool:
    var status:Dictionary=game.story_chapter_status()
    if status.get("choices",[]).is_empty():return false
    return game.choose_story(str(status["choices"][0]["id"]))
func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://shrine-menu-isolated-%d.save"%OS.get_process_id()
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    main.start_new(false,true)
    await _hop("shrine")
    _check(game.current_map=="home" and not game.story["visited_shrine"],"non-adjacent shrine rejected")
    await _press_key(KEY_N)
    _check(main.hud.modal=="story_journal" and game.world_frozen,"N opens journal and freezes actual game")
    await _press_key(KEY_ESCAPE)
    _check(not main.hud.has_modal() and not main.pause_open and not game.world_frozen,"Esc closes journal before pause")
    game.add_item("cabbage",1)
    _check(game.sell("cabbage",1) and game.first_sale_rewarded,"first cabbage sale")
    await _hop("village")
    game.talk_to("lu")
    main.world.emit_signal("request_story")
    _check(main.hud.modal=="story" and game.world_frozen,"village storyteller opens story panel")
    _check(_choice() and game.story["chapter"]==1,"chapter1 branch actual reward")
    await _press_key(KEY_ESCAPE)
    game.add_item("wood",15)
    game.add_item("stone",8)
    _check(game.accept_quest("q_lu_wood") and game.complete_quest("q_lu_wood"),"complete actual wood quest")
    await _hop("shop")
    _check(game.open_business(),"open actual shop for chapter2")
    await _hop("village")
    main.world.emit_signal("request_story")
    _check(_choice() and game.story["chapter"]==2,"chapter2 branch actual reward")
    await _press_key(KEY_ESCAPE)
    await _hop("forest")
    await _hop("estate")
    _check(game.buy_estate(),"purchase estate for chapter3")
    var old_visual:Node=main.season_visual
    await _hop("shrine")
    _check(game.current_map=="shrine" and main.world.get_script().resource_path.ends_with("shrine_world.gd") and game.player_position.distance_to(Vector2(80,289))<1 and game.story["visited_shrine"],"estate to shrine correct spawn and story visit")
    _check(not is_instance_valid(old_visual) and main.season_visual.map_id=="shrine","shrine season visual rebuilt")
    main.world.emit_signal("request_story")
    _check(main.hud.modal=="story" and game.world_frozen,"shrine plaque opens story panel")
    _check(_choice() and game.story["chapter"]==3,"chapter3 branch completed")
    await _press_key(KEY_ESCAPE)
    game.minute=480
    main.world.emit_signal("request_encounter","spring_water")
    _check(main.hud.modal=="encounter" and game.world_frozen,"shrine spring signal opens encounter")
    _check(game.resolve_encounter("spring_water"),"actual spring encounter reward")
    await _hop("estate")
    _check(game.current_map=="shrine","travel blocked during encounter")
    await _press_key(KEY_ESCAPE)
    game.day=90
    game.sleep_day()
    await process_frame
    _check(main.season_visual.season_id=="winter" and main.season_visual.weather_id=="snow" and not main.season_visual.particle_sprites.is_empty(),"shrine outdoor winter snow")
    var before:Dictionary=game.story.duplicate(true)
    await _press_key(KEY_ESCAPE)
    _check(main.pause_open and paused,"Esc pauses shrine")
    var save:=_button(main.menu_root,"保存进度")
    if save:save.pressed.emit()
    var pos:Vector2=game.player_position
    main.show_title()
    _check(game.current_map=="shrine" and game.player_position==pos and game.story==before and not is_instance_valid(main.season_visual),"title preview doesn't change story/shrine")
    var cont:=_button(main.menu_root,"继续游戏")
    if cont:cont.pressed.emit()
    _check(game.current_map=="shrine" and game.story==before and game.player_position==pos and main.season_visual.weather_id=="snow","continue reconstructs exact shrine story")
    await _hop("estate")
    _check(game.current_map=="estate" and game.player_position.distance_to(Vector2(520,312))<1,"shrine return correct estate spawn")
    await _hop("forest")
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
    await _hop("shrine")
    _check(game.current_map=="shrine" and game.story==before,"seven map roundtrip retains branch and encounter")
    main.show_title()
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        var path:String=game.save_path+suffix
        if FileAccess.file_exists(path):DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    print("V0.9 SHRINE MENU ",checks-failures,"/",checks)
    quit(0 if failures==0 else 1)
