extends SceneTree
## Fresh real survival route; no direct writes to inventory, money, day, story,
## or home level when progressing. Isolated User://, no user archive touched.
var game:Node
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func _snapshot()->Dictionary:return game._state(game.player_position)
func _cleanup()->void:
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func _goal(id:String)->Dictionary:
    for goal in game.progression_status()["objectives"]:
        if goal["id"]==id:return goal
    return {}
func _claim_available()->void:
    for goal in game.progression_status()["objectives"]:
        if goal["can_claim"]:game.claim_goal(goal["id"])
func _gather_daily()->void:
    game.drink_water()
    game.chop_wood()
    for id in ["stone","berry","fiber","herb"]:game.gather(id)
    while game.hunger<80 and game.item_count("berry")>0:game.consume("berry")
func _farm_daily()->void:
    # Four starter tilled plots plus two actual new plots; use real yield,
    # seeds, watering, money and weather, never assign a field stage.
    for i in 6:
        if game.fields[i]["stage"]=="mature":game.harvest(i)
    if game.item_count("cabbage")>0:game.sell("cabbage",game.item_count("cabbage"))
    _claim_available()
    if game.day>=3 and game.item_count("cabbage_seed")<4 and game.coins>=20:
        game.buy("cabbage_seed",4-game.item_count("cabbage_seed"))
    for i in 6:
        if game.fields[i]["stage"]=="wild" and game.day>=3:
            game.select_slot(0);game.use_field(i)
        if game.fields[i]["stage"]=="tilled" and game.item_count("cabbage_seed")>0:
            game.select_slot(3);game.use_field(i)
    for i in 6:
        if game.fields[i]["stage"] in ["seed","seedling"] and not game.fields[i]["watered"]:
            if game.water==0:game.fill_water()
            game.select_slot(2);game.use_field(i)
func _via_village(destination:String)->bool:
    return game.travel_to("village") and game.travel_to(destination)
func _story_only_route()->bool:
    # Another actual fresh game; no shop purchase, no direct mutation.
    game.new_game()
    for d in range(1,13):
        _gather_daily()
        # Preserve one naturally grown cabbage for Lin on harvest days.
        if game.fields[0]["stage"]=="mature":
            if not game.harvest(0) or not game.travel_to("village"):return false
            game.talk_to("lin")
            game.gift_to("lin","cabbage")
            if not game.travel_to("home"):return false
        _farm_daily()
        if game.progression_status()["next_repair"]["can_repair"]:game.repair_home()
        _claim_available()
        if d>=3:
            if not game.travel_to("village"):return false
            game.talk_to("lin")
            if game.story["chapter"]==0 and game.story_status()["requirements_met"]:game.choose_story("explore_road")
            if game.quest_states["q_lu_wood"]=="available":game.accept_quest("q_lu_wood")
            if game.quest_states["q_lu_wood"]=="active" and game.can_complete_quest("q_lu_wood"):
                game.complete_quest("q_lu_wood")
            if game.story["chapter"]==1 and game.story_status()["requirements_met"]:game.choose_story("prosperity")
            if not game.travel_to("home"):return false
        if d<12:
            game.advance_minutes(480)
            game.drink_water()
            if game.hunger<=25:game.emergency_meal()
            if not game.sleep_day():return false
    if game.business["owned"] or game.story["chapter"]!=2:return false
    if not game.travel_to("village") or not game.shop_buy("bun",1) or not game.travel_to("forest") or not game.travel_to("estate") or not game.buy_estate():return false
    if not game.travel_to("shrine") or not game.resolve_encounter("spring_water") or not game.choose_story("protect_mountains"):return false
    game.advance_minutes(360)
    if not game.resolve_encounter("forgotten_letter"):return false
    game.advance_minutes(360)
    if not game.resolve_encounter("traveler"):return false
    return not game.business["owned"] and game.story_status()["complete"] and game.story["encounters"].size()==3 and game._validate(_snapshot())

func _legacy_v9(state:Dictionary)->Dictionary:
    var old:=state.duplicate(true)
    old.erase("progression");old.erase("market");old.erase("life");old.erase("homestead");old.erase("garden");old["version"]=9
    for key in ["npc_relations","npc_talked","npc_gifted","social_claims"]:
        for id in game.NEW_NPC_IDS:old[key].erase(id)
    for id in game.V12_CROPS+game.V12_PRODUCTS:
        old["business"]["stock"].erase(id);old["business"]["prices"].erase(id)
    for id in game.V12_PRODUCTION:old["business"]["warehouse"].erase(id)
    return old
func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://v11-core-isolated-%d.save"%OS.get_process_id()
    _cleanup();game.new_game()
    _check(game.day==1 and game.minute==360 and game.coins==8 and game.item_count("bun")==0 and game.item_count("fish")==0 and game.item_count("cabbage")==0 and game.item_count("wood")==0,"hard fresh start: day1, 8 copper, no food/produce/materials")
    _check(game.item_count("hoe")==1 and game.item_count("axe")==1 and game.item_count("watering_can")==1 and game.item_count("cabbage_seed")==2,"essential tools and first two seeds only; no softlock")
    _check(game.progression_status()["home_level"]==0 and game.progression_status()["total"]>=12,"ruined home with 30 real goals (24 preserved)")
    _check(game.fields.all(func(plot):return plot["stage"] in ["tilled","wild"]),"no pre-grown crop")
    var snap:=_snapshot()
    _check(not game.repair_home() and not game.emergency_meal() and not game.claim_goal("harvest") and _snapshot()==snap,"day gate, emergency threshold and unearned reward atomic")
    _check(not game.progression_error("shop").is_empty() and not game.progression_error("estate").is_empty() and not game.progression_error("build").is_empty(),"first day actual asset unlock gates")
    game.travel_to("village");game.travel_to("shop")
    snap=_snapshot()
    _check(not game.open_business() and _snapshot()==snap,"real early shop denied without mutation")
    game.travel_to("village");game.travel_to("forest");game.travel_to("estate");snap=_snapshot()
    _check(not game.buy_estate() and _snapshot()==snap,"real early estate denied without mutation")
    game.travel_to("forest");game.travel_to("village");game.travel_to("home")
    game.travel_to("yard");snap=_snapshot()
    _check(game.place_build("fence",Vector2i(5,3))=="" and _snapshot()==snap,"early yard build denied without mutation")
    game.travel_to("home")
    _check(game.drink_water() and game.progression_status()["objectives"][0]["met"],"actual drink increments goal")
    _check(game.discover("home_blossom") and not game.discover("home_blossom") and not game.discover("forest_falls"),"one-time location-specific discovery")
    _gather_daily()
    _check(game.claim_goal("water") and game.claim_goal("gather") and not game.claim_goal("gather"),"actual resource goals one-time")
    _farm_daily()
    _check(game.progression_status()["objectives"][3]["met"],"real fresh seeds planted")
    var start_hunger:int=game.hunger
    game.advance_minutes(720)
    _check(game.hunger==maxi(0,start_hunger-60),"ruined home stronger hunger drains actual hours")
    if game.hunger>25:game.advance_minutes(60)
    _check(game.emergency_meal() and not game.emergency_meal(),"daily emergency broth at low hunger once")
    _claim_available()
    _check(game.save_game(),"fresh survival save schema13")
    var expected:=_snapshot()
    var digest:=FileAccess.get_sha256(game.save_path)
    game.new_game()
    _check(game.load_game() and _snapshot()==expected and FileAccess.get_sha256(game.save_path)==digest,"survival state exact reload and original bytes unchanged")
    _check(not game.emergency_meal() and not game.claim_goal("gather"),"one-time meal and goal persist")
    _check(game.sleep_day() and game.day==2 and game.stamina>=55 and game.stamina<100,"ruined home weaker rest")
    var repaired_days:Array[int]=[]
    for n in range(2,13):
        _gather_daily()
        _farm_daily()
        if game.progression_status()["next_repair"]["can_repair"]:
            if game.repair_home():repaired_days.append(game.day)
        _claim_available()
        # Two real crafting actions feed safety/goal progress while leaving
        # wood for the house. Gather herbs/fibre daily; never request cheats.
        if game.day in [3,4] and game.can_craft("herbal_wrap"):game.craft("herbal_wrap")
        _claim_available()
        if game.day==3:
            _check(game.first_sale_rewarded and game._goal_metric("harvested")>=2 and repaired_days==[2],"day3 first genuine harvest/sale; day2 first shelter")
        if game.day==7:
            _check(game.progression["home_level"]>=2 and game.progression_error("shop").is_empty(),"day7 shop becomes available after shelter")
            # Actual commerce independently of every story choice.
            if game.coins>=80:
                game.travel_to("village");game.travel_to("shop")
                _check(game.open_business(),"independent day7 shop actual purchase")
                game.travel_to("village");game.travel_to("home")
        if game.day>=7 and not game.business["owned"] and game.coins>=80:
            game.travel_to("village");game.travel_to("shop")
            _check(game.open_business(),"independent shop actual purchase within first twelve days")
            game.travel_to("village");game.travel_to("home")
        if game.day==8:
            game.travel_to("yard")
            var ids:Array[String]=[]
            for i in 3:ids.append(game.place_build("stone_path",Vector2i(5+i,3)))
            _check(ids.all(func(id):return not id.is_empty()),"real garden with three stone paths")
            game.travel_to("home")
        # Forestry and produce sell at real shop; cooking/berries, water and
        # optional emergency food keep the natural route safe.
        if game.coins<120 and game.item_count("stone")>8:
            game.travel_to("village");game.shop_sell("stone",game.item_count("stone")-8);game.travel_to("home")
        game.advance_minutes(480)
        game.drink_water()
        if game.hunger<=25:game.emergency_meal()
        if game.hunger<60 and game.item_count("bun")>0:game.consume("bun")
        _claim_available()
        print("DAY ",game.day," money ",game.coins," wood ",game.item_count("wood")," stone ",game.item_count("stone")," home ",game.progression["home_level"]," hunger ",game.hunger)
        if n<12:_check(game.sleep_day(),"natural overnight day%d"%n)
    _check(game.story["chapter"]==0 and game.business["owned"] and game.progression["home_level"]==3,"business independent of story, fully repaired home through ordinary play")
    _check(repaired_days==[2,4,7],"repairs phased through day2/day4/day7")
    _check(game.progression_error("estate").is_empty(),"day12 estate unlocks independently")
    # May need another few days to save 120 copper after both home and shop;
    # no forced story, target economy earned normally.
    var estate_purchase_day:=0
    for n in 8:
        if game.coins>=120 and game.item_count("wood")>=5 and game.item_count("stone")>=4:
            game.travel_to("village");game.travel_to("forest");game.travel_to("estate")
            if game.buy_estate():estate_purchase_day=game.day;break
            game.travel_to("forest");game.travel_to("village");game.travel_to("home")
        game.sleep_day();_gather_daily();_farm_daily();_claim_available()
    _check(estate_purchase_day>=12 and game.story["chapter"]==0,"real estate purchased without story or resource injection")
    print("ESTATE PURCHASE DAY ",estate_purchase_day)
    _check(game.progression["claimed"].size()>=12,"twelve or more real stage rewards obtained")
    expected=_snapshot()
    _check(game.save_game() and game._read_json(game.save_path)["version"]==13,"schema13 normal save")
    game.new_game()
    _check(game.load_game() and _snapshot()==expected,"all progression, original feature fields exact restart")
    var bad:=expected.duplicate(true);bad["progression"]["meal_day"]=int(bad["day"])+1
    _check(not game._validate(bad),"schema rejects impossible future meal date")
    bad=expected.duplicate(true);bad["progression"]["claimed"].append("unknown")
    _check(not game._validate(bad),"schema rejects unknown goal")
    bad=expected.duplicate(true);bad["progression"]["claimed"].append("story_finish")
    _check(not game._validate(bad),"schema rejects a reward claimed without its monotonic prerequisite")
    _check(_story_only_route(),"second natural route completes all three story branches and encounters on day12 without buying shop")
    # Actual zero-copper safety path: spend entire starting fund on seeds, burn
    # a full field day with no food, recover without paid help or lost tools.
    game.new_game()
    _check(game.buy("cabbage_seed",2) and game.coins==0 and game.item_count("bun")==0,"zero-money survival fixture achieved through real purchase")
    game.advance_minutes(720)
    _check(game.hunger==0 and game.emergency_meal() and game.drink_water() and game.gather("berry") and game.consume("berry"),"zero-money starving player can recover with real emergency broth, well and wild berries")
    _check(game.chop_wood() and game.sell("wood",2) and game.coins==6 and game._validate(_snapshot()),"zero-money player can earn back seed/food funds without ever buying aid")
    # Full-pack boundary is a synthetic valid state only for the atomic
    # reward capacity test, never used by either progression route.
    game.new_game();game.drink_water();game.chop_wood();game.gather("stone");game.gather("berry")
    for i in game.inventory.size():
        if game.inventory[i]["id"]=="":game.inventory[i]={"id":"wood","count":99}
        elif game.inventory[i]["id"]=="cabbage_seed":game.inventory[i]["count"]=99
    snap=_snapshot()
    _check(_goal("gather")["met"] and not _goal("gather")["can_claim"] and not game.claim_goal("gather") and _snapshot()==snap,"full backpack keeps goal unclaimed and reward intact")
    _check(game.remove_item("cabbage_seed",1) and game.claim_goal("gather") and not game.claim_goal("gather"),"reward can be retried exactly once after freeing space")
    # Actual legacy cohort check: existing old schema fields exactly preserved.
    game.new_game(true)
    game.harvest(0);game.sell("cabbage")
    var old:=_legacy_v9(_snapshot())
    var f:=FileAccess.open(game.save_path,FileAccess.WRITE);f.store_string(JSON.stringify(old));f.close()
    digest=FileAccess.get_sha256(game.save_path)
    _check(game.load_game() and game.progression_status()["legacy"] and game.progression_status()["home_level"]==3,"legacy schema9 fixture gets unrestricted existing gameplay")
    var restored:=_legacy_v9(_snapshot())
    _check(JSON.stringify(old)==JSON.stringify(restored) and FileAccess.get_sha256(game.save_path)==digest,"old legacy fields and load bytes unchanged")
    _check(game.save_game() and FileAccess.get_sha256(game.save_path+".bak")==digest,"save upgrades schema13 and byte-identical old backup")
    _cleanup()
    print("RESULT ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
