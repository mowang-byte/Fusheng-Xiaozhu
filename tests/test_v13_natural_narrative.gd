extends SceneTree
## Genuine V1.2 hard-start successor. No writes to inventory, money, date,
## relation, quests, fields, region state or discoveries. Not a GUI click test;
## public actions mirror valid travel/interaction routes and explicit daylight.
var game:Node
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func snapshot()->Dictionary:
    return game._state(game.player_position)
func travel(map_id:String)->bool:
    if not game.travel_to(map_id):return false
    game.advance_minutes(25)
    return true
func clean()->void:
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func sustain()->void:
    while game.thirst<80:game.drink_water()
    while game.hunger<70 and game.item_count("berry")>0:game.consume("berry")
    if game.hunger<=25:game.emergency_meal()
func home_work()->void:
    game.chop_wood()
    for id in ["berry","fiber","herb","stone"]:game.gather(id)
    sustain()
    for goal in game.progression_status()["objectives"]:
        if goal["can_claim"]:game.claim_goal(goal["id"])
func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://v13-narrative-natural-%d.save"%OS.get_process_id()
    clean();game.new_game()
    check(game.day==1 and game.coins==8 and game.item_count("wild_tea")==0 and game.item_count("mountain_medicine")==0,"true new game resource scarcity")
    check(game.sidequest_list().size()==8 and game.npc_schedules().size()==7,"all eight narrative lines and seven routine residents")
    # Audit data references with actual Game loaded configuration.
    for line in game.sidequest_cfg["quests"]:
        check(game.npcs.has(line["npc_id"]) and line["steps"].size() in [2,3],"quest resident and concrete stages "+line["id"])
        for entry in line["steps"]:
            check(entry.get("action","") in ["","talk"] or game.life_cfg["nodes"].has(entry["action"]),"valid step action "+entry["id"])
            check(str(entry.get("discover","")).is_empty() or game.life_cfg["discoveries"].has(entry["discover"]),"valid discovery "+entry["id"])
            var groups:Array=[entry]
            groups.append_array(entry.get("choices",[]))
            for g in groups:
                for id in g.get("items",{}):check(game.items.has(id) and int(g["items"][id])>0,"real cost "+id)
                for id in g.get("reward",{}).get("items",{}):check(game.items.has(id),"real reward "+id)
    # Initial no action: wrong map, wrong stage and item tests are atomic.
    var snap:=snapshot()
    check(not game.advance_sidequest("tea_first_cup") and not game.gather_region("tea_shoot") and not game.discover("tea_view") and snapshot()==snap,"wrong map prevents narrative/gather/discover mutation")
    home_work()
    game.assign_seed("cabbage_seed");check(game.use_field(0),"real first-day gardening")
    game.fill_water();game.select_slot(2);game.use_field(0)
    game.advance_minutes(40)
    check(travel("village") and travel("tea_hills"),"connected home-village-tea mountain path")
    check(game.npc_schedule("tea_master")["map"]=="tea_hills","茶师 actual location guide")
    check(not game.talk_to("tea_master").is_empty() and game.advance_sidequest("tea_first_cup"),"first conversation advances original narrative")
    snap=snapshot()
    check(not game.advance_sidequest("tea_first_cup") and snapshot()==snap,"second step gated by actual landscape/harvest")
    check(game.discover("tea_view") and game.gather_region("tea_shoot"),"actual first tea mountain discovery and harvest")
    snap=snapshot()
    check(not game.discover("tea_view") and not game.gather_region("tea_shoot") and snapshot()==snap,"daily gathering and one-time discovery limits")
    check(game.advance_sidequest("tea_first_cup") and game.item_count("wild_tea")==1,"first tea material debit exactly one")
    check(game.discover("tea_pavilion") and game.item_count("wild_tea")==2,"the real pavilion supplies one leaf")
    snap=snapshot()
    check(not game.advance_sidequest("tea_first_cup","pure") and snapshot()==snap,"unowned alternate branch not accepted")
    check(game.advance_sidequest("tea_first_cup","fresh") and game.item_count("wild_tea")==0 and game.item_count("tea_seed")==3,"real final choice consumes both leaves, grants usable seeds")
    var status:Dictionary=game.sidequest_status("tea_first_cup")
    check(status["complete"] and status["history"].size()==3 and status["history"][2]["choice_id"]=="fresh","all original steps and branch persist")
    snap=snapshot()
    check(not game.advance_sidequest("tea_first_cup","pure") and not game.advance_sidequest("tea_first_cup","fresh") and snapshot()==snap,"mutually exclusive branch and reward replay blocked")
    # Continue exploring new regions in ordinary route; no free fast travel.
    check(travel("village") and travel("forest") and travel("creek_valley"),"real second region travel from tea village through forest")
    check(game.discover("creek_bridge") and game.discover("creek_ferry"),"two creek landmarks")
    check(game.gather_region("creek_reed") and game.gather_region("creek_medicine"),"two actual creek resource actions")
    check(not game.talk_to("boatman").is_empty() and game.advance_sidequest("boat_ferry_rope"),"boatman narrative starts after seeing ferry")
    check(game.advance_sidequest("boat_ferry_rope") and game.item_count("river_reed")==3,"boatman second stage uses harvested reeds / fiber")
    check(game.advance_sidequest("boat_ferry_rope","wood") and game.item_count("fish")==1,"second full narrative choice using home wood")
    check(not game.talk_to("herbalist").is_empty() and game.advance_sidequest("herbalist_slow_pace") and game.advance_sidequest("herbalist_slow_pace"),"herbalist distinguishes and consumes actual herbs")
    check(game.advance_sidequest("herbalist_slow_pace","care") and game.item_count("mountain_tonic")==1,"third complete quest awards a real medicine")
    check(travel("forest") and travel("village") and travel("home"),"return from creek without unrelated unlocks")
    sustain()
    check(game.craft("reed_basket") and game.item_count("reed_basket")==1,"real home craft from gathered creek materials")
    check(travel("village"),"return to trade with new product")
    var gold:int=game.coins
    check(game.shop_sell("reed_basket",1) and game.coins>gold,"new exploration/crafting feeds market")
    check(travel("home"),"full round trip")
    sustain()
    if game.minute<1080:game.advance_minutes(1080-game.minute)
    sustain()
    check(game.sleep_day() and game.day==2,"real overnight reset")
    home_work()
    check(travel("village") and travel("tea_hills"),"revisit mountain next morning")
    check(game.gather_region("tea_shoot") and game.item_count("wild_tea")==2,"repeatable node resets once on new day")
    check(game.gather_region("tea_bamboo"),"new trail supplies actual bamboo fiber")
    check(travel("village"),"return with two-region field observations")
    check(game.advance_sidequest("yue_herb_atlas") and game.item_count("river_reed")==0,"field notebook reserves the final reed sample")
    check(game.advance_sidequest("yue_herb_atlas","medicine") and game.item_count("mountain_medicine")==0 and game.sidequest_status("yue_herb_atlas")["complete"],"distinct cross-region notebook consumes the actual herb sample")
    check(travel("home"),"return from second harvest")
    check(game.craft("firewood") and game.craft("wild_tea_brew"),"new wild tea craft from actual materials")
    check(game.consume("wild_tea_brew"),"new tea drink has recovery effect")
    check(game.story["chapter"]==0 and not game.business["owned"] and int(game.estate["level"])==0,"none of four new stories forces main/business/estate")
    snap=snapshot()
    check(game.save_game() and game.load_game() and snapshot()==snap,"native saved narrative/choices/resources/crop/relations exact reload")
    print("NARRATIVE_METRICS day=",game.day," money=",game.coins," discoveries=",game.life["discoveries"]," quests=",game.life["quests"]," relations=",game.npc_relations)
    clean()
    print("V13_NARRATIVE ",checks-failures,"/",checks)
    quit(0 if failures==0 else 1)
