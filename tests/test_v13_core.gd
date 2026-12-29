extends SceneTree
## V1.3 real Game entry, isolated archive. Natural routes never inject
## money/items/day/relationship; explicitly isolated fixture for all branches.
var game:Node
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func _state()->Dictionary:return game._state(game.player_position)
func _cleanup()->void:
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func _route(target:String)->bool:
    if game.current_map==target:return true
    var paths:Dictionary={game.current_map:[]}
    var queue:Array=[game.current_map]
    while not queue.is_empty():
        var here:String=queue.pop_front()
        for dest in game.MAP_SPAWNS[here]:
            if paths.has(dest):continue
            paths[dest]=paths[here]+[dest]
            queue.append(dest)
    if not paths.has(target):return false
    for map in paths[target]:
        if not game.travel_to(map):return false
    return true
func _natural_lin()->bool:
    game.new_game()
    if not _route("village") or game.talk_to("lin").is_empty() or not game.advance_sidequest("lin_shared_tea"):return false
    if not _route("tea_hills") or not game.discover("tea_view") or not game.gather_region("tea_shoot"):return false
    if not _route("village") or not game.advance_sidequest("lin_shared_tea"):return false
    if not game.advance_sidequest("lin_shared_tea","neighbors"):return false
    return game.sidequest_status("lin_shared_tea")["complete"] and game.item_count("radish_seed")==3 and game.item_count("wild_tea")==0 and game.item_count("tea_seed")==2 and game.coins==13 and game.story["chapter"]==0 and not game.business["owned"]
func _natural_tea()->bool:
    game.new_game()
    if not _route("tea_hills") or game.talk_to("tea_master").is_empty() or not game.advance_sidequest("tea_first_cup"):return false
    if not game.discover("tea_view") or not game.gather_region("tea_shoot") or not game.advance_sidequest("tea_first_cup"):return false
    if not game.discover("tea_pavilion") or not game.advance_sidequest("tea_first_cup","fresh"):return false
    return game.sidequest_status("tea_first_cup")["complete"] and game.npc_relations["tea_master"]==9 and game.item_count("tea_seed")==3 and game.item_count("fiber")==2 and game.coins==16
func _schedule()->void:
    game.new_game()
    _check(game.npc_schedules().size()==7 and game.npcs.size()==6 and game.npc_relations.size()==6,"seven scheduled characters, six social residents")
    var expected:Dictionary={"lin":"village","lu":"village","yue":"village","storyteller":"village","tea_master":"tea_hills","boatman":"creek_valley","herbalist":"creek_valley"}
    for id in expected:
        game.minute=360
        var a:Dictionary=game.npc_schedule(id)
        game.advance_minutes(240)
        var b:Dictionary=game.npc_schedule(id)
        game.advance_minutes(360)
        var c:Dictionary=game.npc_schedule(id)
        _check(a["map"]==expected[id] and b["map"]==a["map"] and c["map"]==a["map"] and a["position"]!=b["position"] and b["position"]!=c["position"] and a["position"]!=c["position"] and a["next_position"]==b["position"] and b["next_position"]==c["position"] and a["until_minute"]==600 and b["until_minute"]==960 and c["until_minute"]==360,"three deterministic time blocks "+id)
        # Reset stamina/hunger only through new game for next isolated clock test.
        game.new_game()
    game.day=7;game.refresh_calendar();game.minute=720
    _check(game.weather_id=="rain" and game.npc_schedule("lin")["position"]==Vector2(144,194) and game.npc_schedule("boatman")["position"]==Vector2(720,314),"rainy schedule retreats to designated shelter anchors")
func _regions()->void:
    game.new_game()
    _check(_route("village") and game.travel_to("tea_hills") and game.player_position==Vector2(320,480),"village tea hills adjacency and exact arrival")
    var snap:=_state()
    _check(not game.travel_to("creek_valley") and _state()==snap,"nonadjacent route denied")
    _check(game.region_nodes("tea_hills").size()==3 and game.region_discoveries("tea_hills").size()==2,"tea hill activities and discoveries")
    _check(game.gather_region("tea_shoot") and game.item_count("wild_tea")==2 and not game.gather_region("tea_shoot"),"independent daily tea harvest limit")
    _check(game.gather_region("tea_bamboo") and game.gather_region("tea_stone") and game.item_count("fiber")==2 and game.item_count("stone")==2,"separate tea hill bamboo and stone yields")
    _check(game.discover("tea_view") and game.item_count("tea_seed")==2 and not game.discover("tea_view"),"first discovery real reward once")
    _check(game.sleep_day() and game.gather_region("tea_shoot") and game.item_count("wild_tea")==4,"next day resets regional node; ever flag retained")
    _check(game.travel_to("village") and game.player_position==Vector2(610,-45),"tea return expanded village negative coordinate")
    _check(game.save_game() and game._validate(_state()),"negative valid old-map coordinates save")
    _check(_route("forest") and game.travel_to("creek_valley") and game.player_position==Vector2(320,480),"forest creek adjacency and exact arrival")
    snap=_state()
    _check(not game.gather_region("creek_fish") and _state()==snap,"fishing without rod no resource/stamina mutation")
    _check(game.gather_region("creek_reed") and game.gather_region("creek_medicine") and game.discover("creek_bridge") and game.discover("creek_ferry"),"distinct creek gathering/discoveries")
    _check(game.gather_region("tea_shoot")==false,"cannot gather remote region")
    snap=_state()
    _check(not game.save_game(Vector2(-1,480)) and _state()==snap,"invalid new-map coordinate rejected atomically")
    _check(game.save_game(),"current new region saved")
    snap=_state();var digest:=FileAccess.get_sha256(game.save_path)
    game.new_game()
    _check(game.load_game() and _state()==snap and FileAccess.get_sha256(game.save_path)==digest,"exact new map/regions/rewards reload without rewrite")
    _check(not game.discover("creek_ferry") and not game.gather_region("creek_reed"),"restart retains daily/one-time limits")
    _check(game.travel_to("forest") and game.player_position==Vector2(805,425),"creek return exact forest coords")
    _route("home");game.chop_wood();game.gather("herb")
    _check(game.craft("firewood") and game.craft("wild_tea_brew") and game.craft("reed_basket") and game.craft("mountain_tonic"),"actual new regional materials produce three original craft goods")
    _route("village")
    var earned:int=game.coins
    _check(game.shop_sell("wild_tea_brew") and game.shop_sell("reed_basket") and game.shop_sell("mountain_tonic") and game.coins==earned+47,"new regional products sold at real established shop prices")
func _all_lines()->void:
    # Isolated explicit fixture covers material-heavy alternate lines.
    # Move and gather/discover through actual calls, sleep for age gates,
    # talk/gift real items for relationship gates; no direct quest mutation.
    game.new_game(true)
    while game.day<6:game.sleep_day()
    game.add_item("fishing_rod",1)
    for line in game.sidequest_cfg["quests"]:
        var id:String=line["id"]
        var npc_id:String=line["npc_id"]
        var steps:Array=line["steps"]
        for step in steps:
            var discovered:String=step.get("discover","")
            if not discovered.is_empty() and not game.life["discoveries"].has(discovered):
                _route(game.life_cfg["discoveries"][discovered]["map"]);game.discover(discovered)
            var action:String=step.get("action","")
            if not action.is_empty() and action!="talk" and not game.life["gathered_ever"].has(action):
                _route(game.life_cfg["nodes"][action]["map"]);game.gather_region(action)
            _route(game.npc_schedule(npc_id)["map"])
            game.talk_to(npc_id)
            while game.npc_relations[npc_id]<int(step.get("min_relation",0)):
                var liked:String=game.npcs[npc_id]["liked_item"]
                game.add_item(liked,1);game.gift_to(npc_id,liked)
                if game.npc_relations[npc_id]<int(step.get("min_relation",0)):
                    game.sleep_day();game.talk_to(npc_id)
            var choice:Dictionary=step.get("choices",[{}])[0] if not step.get("choices",[]).is_empty() else {}
            var materials:Dictionary=step.get("items",{}).duplicate(true)
            for item in choice.get("items",{}):materials[item]=int(materials.get(item,0))+int(choice["items"][item])
            for item in materials:
                var lack:int=int(materials[item])-game.item_count(item)
                if lack>0:game.add_item(item,lack)
            var status:Dictionary=game.sidequest_status(id)
            _check(status["can_advance"] and game.advance_sidequest(id,str(choice.get("id",""))),"actual transaction "+id+"/"+str(step["id"]))
        _check(game.sidequest_status(id)["complete"] and not game.advance_sidequest(id),"line completed once "+id)
    _check(game.sidequest_list().size()==8 and game.sidequest_list().all(func(q):return q["complete"]),"all 8 configured quest lines complete")
    var snapshot:=_state()
    _check(game._validate(snapshot) and game.save_game(),"all completed sidequest histories valid and saved")
    game.new_game()
    _check(game.load_game() and _state()==snapshot,"all quest steps/choices/rewards exact reload")
    var invalid:=snapshot.duplicate(true)
    invalid["life"]["quests"]["tea_first_cup"]["history"][2]["choice_id"]="bogus"
    _check(not game._validate(invalid),"reject fabricated choice history")
    invalid=snapshot.duplicate(true)
    invalid["life"]["gathered_ever"].erase("tea_shoot")
    _check(not game._validate(invalid),"reject missing actual action proof")
func _atomic_boundaries()->void:
    game.new_game()
    _route("village");game.talk_to("lin");game.advance_sidequest("lin_shared_tea")
    _route("tea_hills")
    _check(not game.advance_sidequest("lin_shared_tea"),"sidequest cannot be advanced remotely")
    # Explicit full-pack fixture: discovery reward seed has no space.
    for i in game.inventory.size():
        if game.inventory[i]["id"]=="":game.inventory[i]={"id":"wood","count":99}
    var snap:=_state()
    _check(not game.discover("tea_view") and _state()==snap and not game.gather_region("tea_shoot") and _state()==snap,"full bag preserves both discovery and node reward")
    game.remove_item("wood",99)
    _check(game.discover("tea_view"),"discovery retried after freeing slot")
    game.remove_item("wood",99)
    _check(game.gather_region("tea_shoot"),"region gather retried after freeing slot")
    _route("village");game.advance_sidequest("lin_shared_tea")
    game.add_item("wild_tea",1) # partial stack ensures debit frees no slot
    for i in game.inventory.size():
        if game.inventory[i]["id"]=="":game.inventory[i]={"id":"wood","count":99}
    snap=_state()
    _check(not game.advance_sidequest("lin_shared_tea","unknown") and _state()==snap,"unknown branch rejects without changes")
    _check(not game.advance_sidequest("lin_shared_tea","neighbors") and _state()==snap,"full pack branch leaves input/output/history unchanged")
    game.remove_item("wood",99)
    _check(game.advance_sidequest("lin_shared_tea","neighbors") and game.sidequest_status("lin_shared_tea")["complete"],"branch succeeds after freeing space, no duplicate")
    var bad:=_state();bad["homestead"]["tools"]=2
    _check(not game._validate(bad),"impossible early upgrade rejected by schema12")
func _run()->void:
    game=root.get_node("Game");game.save_path="user://v13-core-isolated-%d.save"%OS.get_process_id()
    _cleanup()
    _check(_natural_lin(),"fresh no-injection Lin sidequest with actual tea trip/gather/one-time branch")
    var snap:=_state()
    _check(not game.advance_sidequest("lin_shared_tea","travellers") and _state()==snap,"completed branch cannot switch or repeat")
    _check(_natural_tea(),"another fresh no-injection tea master multi-step discovery branch")
    _schedule()
    _regions()
    _all_lines()
    _atomic_boundaries()
    _cleanup()
    print("RESULT ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
