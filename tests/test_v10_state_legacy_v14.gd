extends SceneTree
## V1.4 fixture: intentional schema13 and expanded building catalog; prior tests retained.
## V1.3 fixture: intentional schema13, catalog/relationship expansion; old test retained.
## V1.2 regression: intentional schema13 and catalog expansion only; retained V1.1 test.
## V1.1 regression fixture: preserve prior new-game start explicitly (legacy=true); schema13 envelope only. Original test retained.
## Real Godot headless core transactions; isolated test save only.
## --path . --script res://tests/test_v10_state.gd
var game:Node
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if not ok:failures+=1;printerr("FAIL ",label)
    else:print("PASS ",label)
func _state()->Dictionary:return game._state(game.player_position)
func _cleanup()->void:
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func _to_estate()->bool:return game.travel_to("forest") and game.travel_to("estate")
func _to_village()->bool:return game.travel_to("forest") and game.travel_to("village")
func _boundary()->void:
    game.new_game(true)
    _check(game.harvest(0),"harvest before checking wallet limit")
    game.coins=99999999
    var snapshot:=_state()
    _check(game._validate(snapshot),"wallet fixture is legal schema13")
    _check(not game.sell("cabbage") and _state()==snapshot,"first sale bonus overflow rejected without removing crop or marking reward")
    game.coins=99999968
    _check(game.sell("cabbage") and game.coins==100000000 and game.first_sale_rewarded,"exact wallet limit allowed, first-sale bonus included")
    _check(game.save_game(),"exact wallet cap remains saveable")
    var digest:=FileAccess.get_sha256(game.save_path)
    snapshot=_state()
    _check(not game.save_game(Vector2(INF,0)) and _state()==snapshot and FileAccess.get_sha256(game.save_path)==digest,"invalid position save leaves live state and old file unchanged")
    game.travel_to("village");game.talk_to("lin")
    snapshot=_state()
    _check(not game.choose_story("root_farmer") and _state()==snapshot,"capped story choice reward atomic")
    game.travel_to("shop")
    game.open_business();game.business["cash"]=81 # cap fixture: legal original schema
    snapshot=_state()
    _check(game._validate(snapshot) and not game.collect_business_cash() and _state()==snapshot,"capped shop collection leaves revenue intact")
    game.business["cash"]=80
    _check(game.collect_business_cash() and game.coins==100000000,"exact-cap shop collection accepted")
    game.travel_to("village")
    game.add_item("stone",2);game.accept_quest("q_lu_wood")
    snapshot=_state()
    _check(not game.complete_quest("q_lu_wood") and _state()==snapshot,"capped commission does not consume materials or mark done")
    game.day=14;game.refresh_calendar();game.add_item("cabbage",5)
    snapshot=_state()
    _check(not game.join_festival() and _state()==snapshot,"capped festival retains materials and claim")
    game.npc_relations["lin"]=25
    _check(game.claim_social_reward("lin"),"nonmonetary social reward still allowed at wallet cap")
    snapshot=_state()
    _check(not game.claim_social_reward("lin") and _state()==snapshot,"capped monetary social reward retains claim")
    game.new_game(true);game.travel_to("village");game.travel_to("shop");game.open_business()
    game.business["stock"]["wood"]=100000000
    snapshot=_state()
    _check(game._validate(snapshot) and not game.deposit_stock("wood",1) and _state()==snapshot,"capped shop stock cannot invalidate save")
    game.business["cash"]=1000000000
    game.business["warehouse"]["plank"]=100000000
    game.queue_production("plank")
    game.advance_minutes(180)
    _check(game.business["cash"]==1000000000 and game.business["stock"]["wood"]==100000000 and game.business["production"][0]["remaining_hours"]==1 and game._validate(_state()),"full shop cash and finished-goods warehouse preserve pending transactions")
    game.coins=0;game.business["cash"]=100000000
    _check(game.collect_business_cash() and game.collect_product("plank",1),"free shop capacity with actual withdrawal")
    game.advance_minutes(60)
    _check(game.business["stock"]["wood"]==99999999 and game.business["cash"]==5 and game.business["production"].is_empty() and game.business["warehouse"]["plank"]==100000000 and game._validate(_state()),"pending sales and production resume exactly once when capacity freed")
    game.new_game(true)
    var before:int=game.day
    game.advance_minutes(9223372036854775807)
    _check(game.day==before+1 and game.minute==360 and game._validate(_state()),"extreme positive minute advance cannot wrap negative or settle twice")
func _alternate_story()->bool:
    # This complete path uses the actual new-game resources, no fixture money,
    # no injected quest/relationship state, and no skipped day or encounter.
    game.new_game(true)
    if not game.harvest(0) or not game.sell("cabbage") or not game.gather("stone") or not game.travel_to("village") or game.talk_to("lin").is_empty():return false
    if not game.choose_story("explore_road") or not game.accept_quest("q_lu_wood") or not game.complete_quest("q_lu_wood"):return false
    if not game.travel_to("home") or not game.harvest(1) or not game.travel_to("village") or not game.gift_to("lin","cabbage"):return false
    if not game.travel_to("home") or not game.sleep_day() or not game.harvest(2) or not game.gather("stone") or not game.travel_to("village") or game.talk_to("lin").is_empty() or not game.gift_to("lin","cabbage"):return false
    if game.business["owned"] or not game.choose_story("prosperity"):return false
    if not game.travel_to("home") or not game.chop_wood() or not game.sleep_day() or not game.gather("stone") or not game.travel_to("village") or not _to_estate() or not game.buy_estate():return false
    if not game.travel_to("shrine") or not game.resolve_encounter("spring_water") or not game.choose_story("protect_mountains"):return false
    game.advance_minutes(360)
    if not game.resolve_encounter("forgotten_letter"):return false
    game.advance_minutes(360)
    return game.resolve_encounter("traveler") and game.story_status()["complete"]
func _setup_stress()->bool:
    # Stress funding only AFTER the natural narrative, to exercise all 4
    # facilities and 2 staff for 112 continuous days without artificial skips.
    game.coins+=10000
    game.add_item("wood",40);game.add_item("stone",30);game.add_item("plank",7)
    if not game.travel_to("estate") or not game.upgrade_estate() or not game.upgrade_estate():return false
    for id in ["farm","lumber","coop","mill"]:
        if not game.build_estate_facility(id):return false
    if not game.hire_estate_steward():return false
    for id in ["cabbage","wood","egg","plank"]:
        if not game.set_estate_auto_ship(id,true):return false
    if not _to_village() or not game.travel_to("shop") or not game.open_business():return false
    if not game.hire_employee("afu") or not game.hire_employee("aning") or not game.assign_employee("afu","sales") or not game.assign_employee("aning","production"):return false
    if not game.travel_to("village") or not game.travel_to("home") or not game.sleep_day():return false
    # First day without supplies produced two lumber, which will sell on first round.
    return true
func _stress_day(index:int)->bool:
    var start_day:int=game.day
    # Every day visits actual maps, purchases materials and supplies, queues a
    # real production order, consumes food and uses well, then sells remotely.
    if game.current_map!="home" or game.minute!=360:return false
    if game.thirst<80 and not game.drink_water():return false
    # The old home crop advances naturally too, using real planting, manual
    # watering only when needed, and automatic rain watering.
    if game.fields[0]["stage"]=="mature" and not game.harvest(0):return false
    if game.fields[0]["stage"]=="tilled":
        game.select_slot(3)
        if not game.use_field(0):return false
    var plot:Dictionary=game.fields[0]
    if not plot["watered"]:
        if game.weather_id=="rain":return false
        if game.water==0 and not game.fill_water():return false
        game.select_slot(2)
        if not game.use_field(0):return false
    var old_stage:String=plot["stage"]
    if not game.travel_to("village"):return false
    if game.hunger<70:
        if not game.shop_buy("bun",3):return false
        while game.hunger<70:
            if not game.consume("bun"):return false
    if not game.shop_buy("cabbage_seed",2) or not game.shop_buy("feed",1) or not game.shop_buy("wood",4):return false
    if not _to_estate():return false
    # Farm takes one 2-seed batch every other day: top up only as needed.
    if int(game.estate["supplies"]["cabbage_seed"])==0 and not game.deposit_estate("cabbage_seed",2):return false
    if not game.deposit_estate("feed",1) or not game.deposit_estate("wood",2):return false
    # Surplus purchased seed stays in the bag; reserve supplies remain bounded.
    if not _to_village() or not game.travel_to("shop") or not game.queue_production("plank"):return false
    if int(game.business["cash"])>0 and not game.collect_business_cash():return false
    var stock:int=game._total_units(game.business["stock"])
    var sales:int=game.business["total_sales"]
    var cash:int=game.business["cash"]
    var money:int=game.coins
    var expected_cash:=0
    for id in game.business["stock"]:
        expected_cash+=int(game.business["stock"][id])*int(game.business["prices"][id])
    if not game.travel_to("village") or not game.travel_to("home"):return false
    game.advance_minutes(720) # 06:00 -> 18:00; all paid remote jobs, ten sales hours.
    if game.minute!=1080 or game.day!=start_day or game.business["total_sales"]!=sales+stock or game.business["cash"]!=cash+expected_cash or game._total_units(game.business["stock"])!=0:return false
    if not game.business["production"].is_empty() or int(game.business["warehouse"]["plank"])!=index+1:return false
    var planted:bool=game.estate["farm_planted"]
    var seeds:int=game.estate["supplies"]["cabbage_seed"]
    if not game.sleep_day():return false
    if game.day!=start_day+1 or game.minute!=360 or game.coins!=money-19:return false
    var next_stage: String="seedling" if old_stage=="seed" else "mature"
    if game.fields[0]["stage"]!=next_stage or game.fields[0]["watered"]!=(next_stage=="seedling" and game.weather_id=="rain"):return false
    if game.estate["last_day"]!=game.day or game.estate["farm_planted"]==planted:return false
    if int(game.estate["supplies"]["cabbage_seed"])!=seeds-(0 if planted else 2):return false
    if int(game.estate["supplies"]["feed"])!=0 or int(game.estate["supplies"]["wood"])!=0:return false
    if game.business["stock"]["cabbage"]!=(2 if planted else 0) or game.business["stock"]["wood"]!=2 or game.business["stock"]["egg"]!=2 or game.business["stock"]["plank"]!=1:return false
    if game.estate_summary()["warehouse_total"]!=0 or game.business["employees"]["afu"]["paid_day"]!=game.day or game.business["employees"]["aning"]["paid_day"]!=game.day:return false
    if game.weather_id!=game._weather_for_day(game.day) or not game._validate(_state()):return false
    var before:=_state()
    game._estate_next_day();game._business_next_day()
    if _state()!=before:return false
    return true
func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://v10-state-isolated-%d.save"%OS.get_process_id()
    _cleanup()
    _boundary()
    var story_ok:=_alternate_story()
    _check(story_ok,"complete natural alternate narrative, one real commission, three encounters (zero injected resources)")
    if not story_ok:quit(1);return
    var story_snapshot:Dictionary=game.story.duplicate(true)
    var start:=Time.get_ticks_msec()
    var setup_ok:=_setup_stress()
    _check(setup_ok,"prepared funded stress scenario via genuine shop/estate purchases, four facilities/two staff")
    if not setup_ok:quit(1);return
    var initial_day:int=game.day
    var total_sales:int=game.business["total_sales"]
    var weathers:Dictionary={}
    for i in 112:
        var ok:=_stress_day(i)
        _check(ok,"day %d/112 exact crop/weather, supply, wage, auto-shipment, sales/production accounting + idempotence"%(i+1))
        if not ok:print(game.day," / ",game.minute," estate ",game.estate," business ",game.business);quit(1);return
        weathers[game.weather_id]=true
        if (i+1)%28==0:
            var snapshot:=_state()
            var digest:=FileAccess.get_sha256(game.save_path)
            game.new_game(true)
            var load_start:=Time.get_ticks_usec()
            var loaded_ok:bool=game.load_game() and _state()==snapshot
            print("LOAD %d days: %.3f ms"%[i+1,(Time.get_ticks_usec()-load_start)/1000.0])
            _check(loaded_ok and FileAccess.get_sha256(game.save_path)==digest,"quarterly exact reload, source bytes unchanged")
    _check(game.day==initial_day+112 and game.year_number()==2 and weathers.size()==4,"112 genuine daily transitions reach year 2; all weather types seen")
    _check(game.story==story_snapshot and game.story_status()["complete"],"story and encounters retain exact completed choices through year")
    _check(game.business["total_sales"]-total_sales>=500 and game.business["warehouse"]["plank"]==112,"full year automatic sales and actual 112 processed orders")
    print("STRESS: %d ms; final day %d; total sales %d; wallet %d; save bytes %d"%[Time.get_ticks_msec()-start,game.day,game.business["total_sales"],game.coins,FileAccess.get_file_as_bytes(game.save_path).size()])
    _cleanup()
    print("RESULT ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
