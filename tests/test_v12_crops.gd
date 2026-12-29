extends SceneTree
## V1.2 crop/production/yard core: natural first route + explicit instrumented
## seeded 112-day season stress, isolated user path. No user data.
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
func _plant(i:int,seed:String)->bool:
    if game.fields[i]["stage"]=="wild":
        game.select_slot(0)
        if not game.use_field(i):return false
    return game.assign_seed(seed) and game.use_field(i)
func _water(i:int)->bool:
    var info:Dictionary=game.field_info(i)
    if info["watered"]:return true
    if game.water<int(info["water_cost"]):game.fill_water()
    game.select_slot(2)
    return game.use_field(i)
func _natural()->bool:
    # Genuine start, initial eight copper, real resource income pays for crops.
    game.new_game()
    if not game.buy("radish_seed",2) or not _plant(0,"radish_seed") or not _plant(1,"radish_seed"):return false
    if not game.chop_wood() or not game.sell("wood",2) or not game.buy("tea_seed",1) or not _plant(2,"tea_seed"):return false
    if not _plant(3,"cabbage_seed") or not _plant(4,"cabbage_seed"):return false
    if not _water(0) or not _water(1) or not _water(2) or not _water(3) or not _water(4) or not game.gather("herb"):return false
    if not game.sleep_day() or not game.harvest(0) or not game.harvest(1):return false
    if not game.craft("pickled_radish") or game.item_count("pickled_radish")!=1:return false
    var payout:int=game.market_price("pickled_radish")
    var before:int=game.coins
    if not game.sell("pickled_radish") or game.coins!=before+payout:return false
    if not _water(2) or not _water(3) or not _water(4) or not game.sleep_day():return false
    if not game.harvest(3) or not game.harvest(4) or not game.travel_to("village"):return false
    var order:Dictionary={}
    for row in game.market_contracts():
        if row["template_id"]=="cabbage_crate" and row["available"]:order=row
    if order.is_empty():return false
    var money:int=game.coins
    if not game.deliver_market_contract(order["contract_id"]) or game.coins!=money+int(order["payout"]):return false
    if game.deliver_market_contract(order["contract_id"]) or not game.claim_goal("market_first") or game.claim_goal("market_first"):return false
    if not game.travel_to("home") or not _water(2) or not game.sleep_day() or not game.harvest(2):return false
    if not game.craft("tea_packet") or not game.chop_wood() or not game.craft("firewood") or not game.craft("tea_drink"):return false
    var cash:int=game.coins
    var price:int=game.market_price("tea_drink")
    if not game.travel_to("village") or not game.shop_sell("tea_drink") or game.coins!=cash+price:return false
    return game.day==4 and game.coins>8 and game._validate(_state())
func _season_stress()->void:
    game.new_game()
    var crops:Array[String]=["cabbage","radish","rice","lotus_root","sweet_potato","tea_leaf"]
    var seeds:Dictionary={}
    for id in crops:
        var seed:String=game.crops[id]["seed"]
        game.add_item(seed,95)
        seeds[id]=seed
    var yielded:Dictionary={}
    var paused:Dictionary={}
    var weather:Dictionary={}
    var start:=Time.get_ticks_msec()
    for d in 112:
        var old_infos:Array[Dictionary]=[]
        for i in crops.size():
            var id:=crops[i]
            var info:Dictionary=game.field_info(i)
            if info["stage"]=="mature":
                var expected_yield:=int(game.crops[id]["yield"])
                var count:int=game.item_count(id)
                if not game.harvest(i) or game.item_count(id)!=count+expected_yield:
                    _check(false,"harvest exact independent crop "+id);return
                yielded[id]=int(yielded.get(id,0))+expected_yield
                if not game.sell(id,expected_yield):
                    _check(false,"crop sale "+id);return
                info=game.field_info(i)
            var allowed:bool=game.current_season() in game.crops[id]["seasons"]
            if info["stage"] in ["wild","tilled"] and allowed and game.item_count(seeds[id])>0:
                if not _plant(i,seeds[id]):_check(false,"plant %s on day%d"%[id,game.day]);return
                info=game.field_info(i)
            if info["stage"] in ["seed","seedling"]:
                if allowed and not _water(i):_check(false,"water %s day%d"%[id,game.day]);return
                if not allowed:
                    var snap:=_state()
                    game.select_slot(2);snap=_state()
                    if game.use_field(i) or _state()!=snap:_check(false,"dormant crop incorrectly consumes water");return
                    paused[id]=true
            old_infos.append(game.field_info(i))
        if game._goal_metric("market_crop_variety")>=3 and not game.progression["claimed"].has("crop_diversity"):
            _check(game.claim_goal("crop_diversity") and not game.claim_goal("crop_diversity"),"real recent market diversity earns one-time milestone")
        weather[game.weather_id]=true
        var day_before:int=game.day
        if not game.sleep_day() or game.day!=day_before+1:
            _check(false,"natural next day %d"%day_before);return
        var correct:=true
        for i in crops.size():
            var old:=old_infos[i]
            var info:Dictionary=game.field_info(i)
            if old["stage"] in ["seed","seedling"]:
                var expected:=int(old["growth_days"])+(1 if old["watered"] and old["can_grow"] else 0)
                if int(info["growth_days"])!=expected:correct=false
                if info["stage"] in ["seed","seedling"] and info["watered"]!=(game.weather_id=="rain" and info["can_grow"]):correct=false
        _check(correct and game._validate(_state()),"day%d/%d seasonal water/growth, dormant preservation, schema valid"%[d+1,112])
        if (d+1)%28==0:
            var expected:=_state()
            game.new_game()
            _check(game.load_game() and _state()==expected,"quarterly exact crop/market/seed slot restoration")
    _check(game.progression["claimed"].has("crop_diversity"),"rolling variety milestone retained after history expiry")
    _check(yielded.size()==6 and weather.size()==4 and game.year_number()==2,"all six crops harvested across all weather and year boundary")
    _check(paused.has("rice") or paused.has("lotus_root") or paused.has("sweet_potato") or paused.has("radish"),"at least one real seasonal crop becomes dormant across boundary")
    print("112-DAY CROPS ",yielded," dormant ",paused.keys()," elapsed ",Time.get_ticks_msec()-start," ms")
func _boundaries()->void:
    game.new_game()
    game.add_item("rice_seed",1)
    game.assign_seed("rice_seed")
    var snap:=_state()
    _check(not game.use_field(0) and _state()==snap,"summer rice rejects spring planting without seed loss")
    game.day=56;game.refresh_calendar()
    _check(_plant(0,"rice_seed") and game.field_info(0)["water_cost"]==2,"late summer rice requires two water")
    game.fill_water();game.select_slot(2)
    var water:int=game.water
    _check(game.use_field(0) and game.water==water-2,"rice consumes two units exactly")
    _check(game.sleep_day() and game.current_season()=="autumn" and game.field_info(0)["growth_days"]==1 and not game.field_info(0)["can_grow"],"late season crop safely carries growth into dormancy")
    snap=_state()
    _check(not game.use_field(0) and _state()==snap,"dormant rice cannot waste water/stamina")
    var bad:=_state();bad["fields"][0]["growth_days"]=4
    _check(not game._validate(bad),"schema rejects mature-duration/seedling contradiction")
    bad=_state();bad["hotbar"][3]="wood"
    _check(not game._validate(bad),"schema rejects nonseed assignment")
    # Real business production and yard placement on explicitly legacy
    # sandbox; ingredients inserted only for unit boundary coverage.
    game.new_game(true);game.add_item("rice",1);game.add_item("tea_leaf",2)
    game.travel_to("village");game.travel_to("shop")
    _check(game.open_business() and game.queue_production("rice_flour") and game.queue_production("tea_packet"),"two actual new production orders consume crops")
    game.advance_minutes(360)
    _check(game.collect_product("rice_flour",1) and game.collect_product("tea_packet",1),"actual workshop output recovered")
    _check(game.deposit_stock("rice_flour",1) and game.deposit_stock("tea_packet",1),"new goods accepted by real business stock")
    _check(game.withdraw_stock("rice_flour",1) and game.withdraw_stock("tea_packet",1),"withdraw real new goods for kitchen chains")
    # Explicit ingredient fixtures exercise remaining kitchen products and
    # authored input/output recipes without altering natural scenario.
    game.travel_to("village");game.travel_to("home")
    game.add_item("lotus_root",1);game.add_item("sweet_potato",1);game.gather("herb")
    game.craft("firewood");game.craft("firewood")
    _check(game.craft("rice_cake") and game.craft("lotus_soup") and game.craft("roasted_sweet_potato"),"remaining new kitchen recipes produce real food")
    _check(game.item_count("rice_flour")==0 and game.item_count("lotus_root")==0 and game.item_count("sweet_potato")==0 and game.item_count("rice_cake")==1 and game.item_count("lotus_soup")==1 and game.item_count("roasted_sweet_potato")==1,"three cooking chains debit source goods exactly and yield distinct outputs")
    var before:int=game.coins
    var prices:int=game.market_price("rice_cake")+game.market_price("lotus_soup")+game.market_price("roasted_sweet_potato")
    _check(game.sell("rice_cake") and game.sell("lotus_soup") and game.sell("roasted_sweet_potato") and game.coins==before+prices,"new finished products sold at actual current market quote")
    _check(game.claim_goal("product_diversity") and not game.claim_goal("product_diversity"),"three distinct finished products earn actual trade diversity milestone")
    game.travel_to("yard")
    game.add_item("wood",10);game.add_item("stone",12);game.add_item("fiber",4);game.add_item("lotus_root",1)
    var ids:Array[String]=[]
    for pair in [["moon_gate",Vector2i(5,3)],["bamboo_screen",Vector2i(8,3)],["stone_lantern",Vector2i(10,3)],["lotus_basin",Vector2i(12,3)]]:
        ids.append(game.place_build(pair[0],pair[1]))
    _check(ids.all(func(id):return not id.is_empty()) and game.buildings.size()==4,"all four new landscape facilities placed with real costs/footprints")
    snap=_state()
    _check(game.place_build("stone_lantern",Vector2i(12,3))=="" and _state()==snap,"new 2x2 basin overlap denied atomically")
    _check(game.claim_goal("garden_landscape") and not game.claim_goal("garden_landscape"),"new diverse garden milestone can be earned exactly once")
    _check(game.remove_build(ids[0]) and game._validate(_state()),"legitimate dismantling does not invalidate claimed garden milestone")
    _check(game.save_game(),"new buildings and market state save")
    var expected:=_state()
    game.new_game()
    _check(game.load_game() and _state()==expected,"exact saved new structures/business/crop state")
func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://v12-crops-isolated-%d.save"%OS.get_process_id()
    _cleanup()
    _check(_natural(),"fresh natural route radish/tea → pickles/tea drink → actual trade and first contract/goal, no injections")
    _boundaries()
    _season_stress()
    _cleanup()
    print("RESULT ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
