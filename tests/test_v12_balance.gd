extends SceneTree
## Natural route models actual home gardening/food, village transactions and sleep.
## Clock advances represent walking/considering choices, not a GUI frame benchmark.
## NO inventory, coins, calendar, field, progression or market fixture writes.
var game:Node
var checks:int=0
var failures:int=0
var harvests:Dictionary={}
var planted:Dictionary={}
var recipes_done:Dictionary={}
var sales:Dictionary={}
var repairs:Array[int]=[]
var total_sales:int=0
var total_seed_cost:int=0
var starting_gold:int=0
var low_health:int=100
var simulated_minutes:int=0
var natural_deliveries:int=0
var new_crop_ids:Array[String]=[]
var market_days:Array[int]=[]
func _initialize()->void:call_deferred("_run")
func check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func claim()->void:
    for goal in game.progression_status()["objectives"]:
        if goal["can_claim"]:game.claim_goal(goal["id"])
func tick(minutes:int)->void:
    game.advance_minutes(minutes)
    simulated_minutes+=minutes
func travel(id:String)->bool:
    if not game.travel_to(id):return false
    tick(20)
    return true
func gather()->void:
    game.drink_water()
    game.chop_wood()
    for id in ["stone","berry","fiber","herb","fishing"]:
        if id!="fishing" or game.item_count("fishing_rod")>0:game.gather(id)
    tick(70)
func nourish()->void:
    while game.thirst<80:game.drink_water()
    for id in ["berry","bun","veggie_soup","grilled_fish"]:
        while game.hunger<75 and game.item_count(id)>0:
            if not game.consume(id):break
    if game.health<65 and game.can_craft("herbal_wrap"):game.craft("herbal_wrap");game.consume("herbal_wrap")
    if game.hunger<=25:game.emergency_meal()
func repair()->void:
    if game.progression_status()["next_repair"]["can_repair"]:
        if game.repair_home():repairs.append(game.day)
func do_recipe(id:String)->bool:
    if not game.can_craft(id):return false
    if not game.craft(id):return false
    recipes_done[id]=int(recipes_done.get(id,0))+1
    tick(10)
    return true
func _cleanup()->void:
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))

func crop_for_plot(i:int)->String:
    var candidates:Array[String]=["cabbage"]
    for id in new_crop_ids:
        if game.current_season() in game.crops[id]["seasons"]:candidates.append(id)
    return candidates[i % candidates.size()]
func farm_harvest()->void:
    for i in range(8):
        if game.fields[i]["stage"]=="mature":
            var before:Dictionary={}
            for id in game.crops:before[id]=game.item_count(game.crops[id]["harvest"])
            if game.harvest(i):
                for id in game.crops:
                    var delta:int=game.item_count(game.crops[id]["harvest"])-before[id]
                    if delta>0:harvests[id]=int(harvests.get(id,0))+delta
                tick(5)
func farm_plant()->void:
    for i in range(8 if game.day>=3 else 4):
        if game.fields[i]["stage"]=="wild":
            game.select_slot(0)
            if game.use_field(i):tick(5)
        if game.fields[i]["stage"]!="tilled":continue
        var id:String=crop_for_plot(i)
        if game.day<3:id="cabbage"
        var seed:String=game.crops[id]["seed"]
        if game.item_count(seed)==0:continue
        if game.assign_seed(seed) and game.use_field(i):
            planted[id]=int(planted.get(id,0))+1
            tick(5)
    for i in range(8):
        if game.fields[i]["stage"] not in ["seed","seedling"] or game.fields[i]["watered"]:continue
        if game.water<2:game.fill_water()
        game.select_slot(2)
        if game.use_field(i):tick(5)
    claim()

func market_sell(id:String,quantity:int)->bool:
    if quantity<=0:return false
    var before:int=game.coins
    if not game.shop_sell(id,quantity):return false
    sales[id]=int(sales.get(id,0))+quantity
    total_sales+=game.coins-before
    tick(5)
    return true
func market_buy_seeds()->void:
    var needed:Dictionary={}
    for i in range(8):
        if game.fields[i]["stage"] not in ["tilled","wild"]:continue
        var seed:String=game.crops[crop_for_plot(i)]["seed"]
        needed[seed]=int(needed.get(seed,0))+1
    for seed in needed:
        var wanted:int=maxi(0,int(needed[seed])-game.item_count(seed))
        var allowed:int=mini(wanted,maxi(0,game.coins-16)/maxi(1,game.shop_price(seed,true)))
        if allowed<=0:continue
        var before:int=game.coins
        if game.shop_buy(seed,allowed):total_seed_cost+=before-game.coins;tick(5)
func finish_day()->void:
    while game.minute<1080:
        tick(mini(120,1080-game.minute))
        nourish()
    low_health=mini(low_health,game.health)
    claim()
    print("DAY %d %s health=%d hunger=%d thirst=%d stamina=%d copper=%d home=%d"%[game.day,game.current_season(),game.health,game.hunger,game.thirst,game.stamina,game.coins,game.progression.home_level])
    var going_to_sleep:int=game.day
    check(game.sleep_day(),"sleep day %d"%going_to_sleep)

func natural_route()->void:
    game.new_game()
    starting_gold=game.coins
    check(game.day==1 and starting_gold==8 and game.item_count("cabbage")==0,"natural hard start, no injected resources")
    for d in range(1,36):
        check(game.day==d,"no faint/midnight auto-skipping day %d"%d)
        gather()
        nourish()
        claim()
        repair()
        farm_harvest()
        claim()
        if not game.item_count("fishing_rod"):
            if d>=5:do_recipe("rope");do_recipe("fishing_rod")
        if game.item_count("firewood")<2 and game.item_count("wood")>2:do_recipe("firewood")
        for recipe in ["pickled_radish","tea_packet","rice_flour","rice_cake","lotus_soup","roasted_sweet_potato","tea_drink"]:
            if game.item_count(recipe)<3:do_recipe(recipe)
        if game.hunger<60 and game.can_craft("veggie_soup"):do_recipe("veggie_soup")
        if game.hunger<60 and game.can_craft("grilled_fish"):do_recipe("grilled_fish")
        nourish()
        if d>=3:
            check(travel("village"),"actual village path day %d"%d)
            market_days.append(d)
            # Contract preview returns unfulfilled rows. Calling only locally
            # eligible deliveries; preserve some surplus for recipes and orders.
            deliver_available()
            for id in game.crops:
                var crop:String=game.crops[id]["harvest"]
                market_sell(crop,maxi(0,game.item_count(crop)-reserve(crop,1 if id=="cabbage" else 3)))
            for recipe in ["pickled_radish","tea_packet","rice_flour","rice_cake","lotus_soup","roasted_sweet_potato","tea_drink"]:
                market_sell(recipe,maxi(0,game.item_count(recipe)-reserve(recipe,2)))
            market_sell("berry",maxi(0,game.item_count("berry")-2))
            market_sell("stone",maxi(0,game.item_count("stone")-8))
            market_sell("wood",maxi(0,game.item_count("wood")-10))
            if game.item_count("bun")<2 and game.coins>50:game.shop_buy("bun",2-game.item_count("bun"))
            market_buy_seeds()
            check(travel("home"),"actual return home day %d"%d)
        farm_plant()
        finish_day()
    check(game.day==36 and game.current_season()=="summer","35 real nights include first summer crop harvest")
    check(harvests.size()>=4 and harvests.has("radish") and harvests.has("tea_leaf"),"multiple naturally harvested species")
    check(recipes_done.has("pickled_radish") and recipes_done.has("tea_packet"),"multiple real new recipes")
    check(sales.size()>=3 and total_sales>total_seed_cost,"earned copper covers seed spend")
    check(game.coins>starting_gold and game.progression.home_level==3 and low_health>=50,"sustainable money, full home repair and safe health")
    check(natural_deliveries>0,"naturally grown/processed contract delivery")
    var saved:Dictionary=game._state(game.player_position)
    check(game.save_game() and game.load_game() and game._state(game.player_position)==saved,"natural summer save roundtrip")
    print("NATURAL_METRICS harvests=",JSON.stringify(harvests)," planted=",JSON.stringify(planted)," recipes=",JSON.stringify(recipes_done)," sales=",JSON.stringify(sales)," sale_gold=",total_sales," seeds_cost=",total_seed_cost," deliveries=",natural_deliveries," repairs=",repairs," ending_gold=",game.coins," lowest_health=",low_health," modeled_active_minutes=",simulated_minutes)

func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://v12-natural-balance-%d.save"%OS.get_process_id()
    _cleanup()
    for id in game.crops:
        if id!="cabbage":new_crop_ids.append(id)
    natural_route()
    _cleanup()
    print("NATURAL RESULT ",checks-failures,"/",checks)
    quit(0 if failures==0 else 1)

func reserve(id:String,minimum:int)->int:
    var needed:int=0
    for contract in game.market_contracts():
        if contract.get("active",false) and not contract.get("claimed",false) and contract["item_id"]==id:
            needed+=int(contract["quantity"])
    return maxi(minimum,needed)
func deliver_available()->void:
    for contract in game.market_contracts():
        if not contract.get("available",false):continue
        var id:String=str(contract["contract_id"])
        var before:int=game.coins
        var item:String=contract["item_id"]
        var stock:int=game.item_count(item)
        if game.deliver_market_contract(id):
            natural_deliveries+=1
            check(game.coins-before==int(contract["payout"]) and stock-game.item_count(item)==int(contract["quantity"]),"contract exact payment and materials %s"%id)
            var snap:Dictionary=game._state(game.player_position)
            check(not game.deliver_market_contract(id) and game._state(game.player_position)==snap,"duplicate contract atomic denial %s"%id)
            print("DELIVERY ",id," copper=",game.coins-before)
