extends SceneTree
## Independent campaign integration: actual crops, resources, sale, quest and
## store/estate purchases, then real E dialogues, choice+confirm, time-specific
## encounters and journal. No injected material/currency or progress flags.
var game:Node
var main:Node
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    print(("PASS " if ok else "FAIL ")+label)
    if not ok:failures+=1
func _frames()->void:
    for i in range(4):await process_frame
func _hop(id:String)->void:
    main.world.request_travel.emit(id)
    await _frames()
func _at(p:Vector2)->void:
    main.world.player.position=p
    game.player_position=p
    await _frames()
func _key(code:int)->void:
    var e:=InputEventKey.new()
    e.keycode=code
    e.physical_keycode=code
    e.pressed=true
    root.push_input(e,true)
    await _frames()
    e=InputEventKey.new()
    e.keycode=code
    e.physical_keycode=code
    e.pressed=false
    root.push_input(e,true)
    await _frames()
func _choose(id:String)->void:
    main.hud.story_choice_buttons[id].pressed.emit()
    await _frames()
    main.hud.story_confirm.pressed.emit()
    await _frames()
func _encounter(id:String,p:Vector2,time:int)->void:
    game.minute=time
    game.changed.emit()
    await _frames()
    await _at(p)
    await _key(KEY_E)
    _check(main.hud.modal=="encounter" and not main.hud.encounter_confirm.disabled,id+" true interaction and legal time")
    if main.hud.modal!="encounter":quit(1);return
    main.hud.encounter_confirm.pressed.emit()
    await _frames()
    _check(game.encounter_status(id).get("claimed",false) and main.hud.encounter_confirm.disabled,id+" actual reward and no duplicate")
    main.hud.close_modal()
    await _frames()
func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://visual-v09-%d.save"%OS.get_process_id()
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    main.start_new(false,true)
    await _frames()
    _check(game.story.chapter==0 and not game.story.visited_shrine,"actual new game story defaults")
    _check(game.harvest(0) and game.harvest(1) and game.harvest(2) and game.harvest(3),"actual initial ripe fields harvested")
    _check(game.sell("cabbage",game.item_count("cabbage")) and game.first_sale_rewarded,"actual first sale and copper")
    _check(game.chop_wood() and game.gather("stone") and game.gather("herb") and game.sleep_day() and game.chop_wood() and game.gather("stone"),"real resources over two dawns")
    await _hop("village")
    game.talk_to("yue")
    await _at(Vector2(450,265))
    await _key(KEY_E)
    _check(main.hud.modal=="story" and game.world_frozen,"E storyteller opens actual first chapter")
    if main.hud.modal!="story":quit(1);return
    var coins:int=game.coins
    var wood:int=game.item_count("wood")
    await _choose("explore_road")
    _check(game.story.chapter==1 and game.story.choices.returning=="explore_road" and game.coins==coins+20 and game.item_count("wood")==wood+3,"chapter1 alternate path awards actual wood and coins")
    main.hud.close_modal()
    await _frames()
    _check(game.accept_quest("q_yue_herb") and game.complete_quest("q_yue_herb"),"real herb quest handover")
    await _hop("shop")
    _check(game.open_business(),"real shop purchased with harvest proceeds")
    await _hop("village")
    await _at(Vector2(450,265))
    await _key(KEY_E)
    _check(main.hud.modal=="story","second actual E story")
    coins=game.coins
    var relation:int=game.npc_relations.yue
    await _choose("neighbors")
    _check(game.story.chapter==2 and game.story.choices.village=="neighbors" and game.coins==coins+35 and game.npc_relations.yue==relation+3,"chapter2 alternate actual relation and copper reward")
    main.hud.close_modal()
    await _frames()
    await _hop("forest")
    await _hop("estate")
    _check(game.buy_estate() and game.estate.level==1,"buy estate with naturally acquired resources")
    await _at(Vector2(555,315))
    await _key(KEY_E)
    _check(game.current_map=="shrine" and game.story.visited_shrine and main.season_visual.map_id=="shrine","actual Seventh map E and visit state")
    if game.current_map!="shrine":quit(1);return
    var world:Node=main.world
    _check(world.hall_sprite.texture.resource_path.ends_with(".png") and world.stone_sprite.texture.resource_path.ends_with(".png") and world.well_sprite.texture.resource_path.ends_with(".png") and world.pavilion_sprite.texture.resource_path.ends_with(".png"),"shrine rendering uses real independent assets")
    await _at(Vector2(320,177))
    await _key(KEY_E)
    _check(main.hud.modal=="story","third chapter at actual stone")
    coins=game.coins
    var plank:int=game.item_count("plank")
    await _choose("repair_ferry")
    _check(game.story.chapter==3 and game.story.choices.shrine=="repair_ferry" and game.coins==coins+80 and game.item_count("plank")==plank+3,"chapter3 alternate ending rewards real items and coin")
    main.hud.close_modal()
    await _frames()
    await _encounter("spring_water",Vector2(145,179),510)
    await _encounter("forgotten_letter",Vector2(478,179),780)
    var buns:int=game.item_count("bun")
    await _encounter("traveler",Vector2(490,276),1110)
    _check(game.item_count("bun")==buns-1 and game.item_count("spirit_herb")>=1,"traveler actual input consumed and medicine reward produced")
    await _key(KEY_N)
    _check(main.hud.modal=="story_journal" and main.hud.story_tabs.has("chapters") and game.world_frozen,"journal after completed story and encounters")
    main.hud.story_tabs.encounters.pressed.emit()
    await _frames()
    main.hud.close_modal()
    await _frames()
    var state:Dictionary=game.story.duplicate(true)
    game.day=91
    game.refresh_calendar()
    await _frames()
    _check(main.season_visual.map_id=="shrine" and main.season_visual.weather_id=="snow" and main.season_visual.particle_kinds.has("snowflake"),"actual shrine snowy weather")
    await _at(Vector2(80,315))
    await _key(KEY_E)
    _check(game.current_map=="estate" and game.story==state,"actual return and story state exact")
    print("V09 VISUAL RESULT ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
