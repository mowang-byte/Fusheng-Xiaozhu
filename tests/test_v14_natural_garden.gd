extends SceneTree
## Natural V1.4 route: mixed farm, cooking, actual economy, optional garden.
## No fixtures: all materials and money originate in ordinary Game actions.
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
var expansion_day:int=0
var garden_spend:int=0
var theme_claim_days:Dictionary={}
var visitor_days:Array[int]=[]
var homestead_purchases:Dictionary={}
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
    while game.thirst<80:
        if not game.drink_water():break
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
    if not game.active_game or game.crops.is_empty() or game.garden.is_empty():
        check(false,"Game failed to initialize");return
    starting_gold=game.coins
    check(game.day==1 and starting_gold==8 and game.item_count("cabbage")==0,"natural hard start, no injected resources")
    for d in range(1,61):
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
            market_sell("stone",maxi(0,game.item_count("stone")-20))
            market_sell("wood",maxi(0,game.item_count("wood")-20))
            if game.item_count("bun")<2 and game.coins>50:game.shop_buy("bun",2-game.item_count("bun"))
            market_buy_seeds()
            check(travel("home"),"actual return home day %d"%d)
        farm_plant()
        if d>=5:garden_daily()
        finish_day()
    check(game.day==61 and game.current_season()=="autumn","60 real nights include first summer and autumn harvest")
    check(harvests.size()>=4 and harvests.has("radish") and harvests.has("tea_leaf"),"multiple naturally harvested species")
    check(recipes_done.has("pickled_radish") and recipes_done.has("tea_packet"),"multiple real new recipes")
    check(sales.size()>=3 and total_sales>total_seed_cost,"earned copper covers seed spend")
    check(game.coins>starting_gold and game.progression.home_level==3 and low_health>=50,"sustainable money, full home repair and safe health")
    check(natural_deliveries>0,"naturally grown/processed contract delivery")
    check(expansion_day>=12 and game.garden_expanded(),"natural land expansion after real costs")
    check(theme_claim_days.size()>=2,"two independently completed spatial garden themes")
    check(visitor_days.size()>0,"actual invited visitor received and claimed")
    check(homestead_purchases.size()==4 and game.water_capacity()==12,"natural long-term tool/reservoir investments have actual tier benefits")
    var saved:Dictionary=game._state(game.player_position)
    check(game.save_game() and game.load_game() and game._state(game.player_position)==saved,"natural autumn save roundtrip")
    print("NATURAL_METRICS harvests=",JSON.stringify(harvests)," planted=",JSON.stringify(planted)," recipes=",JSON.stringify(recipes_done)," sales=",JSON.stringify(sales)," sale_gold=",total_sales," seeds_cost=",total_seed_cost," deliveries=",natural_deliveries," repairs=",repairs," ending_gold=",game.coins," lowest_health=",low_health," modeled_active_minutes=",simulated_minutes," expansion_day=",expansion_day," garden_spend=",garden_spend," theme_claim_days=",theme_claim_days," visitor_days=",visitor_days," homestead_purchases=",homestead_purchases)

func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://v14-natural-garden-%d.save"%OS.get_process_id()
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

var moon_layout:Array=[["garden_arch",4,2],["pebble_path",4,3],["pebble_path",5,3],["stepping_stone",5,4],["stone_lantern",6,4]]
var tea_layout:Array=[["tea_table",22,2],["bamboo_lattice",22,3],["bench",24,2],["flower_bed",21,4]]
var layouts_built:Dictionary={}
var refunded_once:=false
var invited_day:=0
func layout(rows:Array)->void:
    for entry in rows:
        var kind:String=entry[0]
        var cell:=Vector2i(entry[1],entry[2])
        if not game.find_building(cell).is_empty():continue
        if game.build_error(kind,cell).is_empty():
            var id:String=game.place_build(kind,cell)
            if not id.is_empty():
                layouts_built[id]=kind
                tick(5)
func _claim_theme(id:String)->void:
    var row:Dictionary=game.garden_theme_status(id)
    if not row.get("can_claim",false):return
    var before_money:int=game.coins
    var before_items:Dictionary={}
    for item in row["reward"].get("items",{}):before_items[item]=game.item_count(item)
    if game.claim_garden_theme(id):
        theme_claim_days[id]=game.day
        check(game.coins-before_money==int(row["reward"].get("coins",0)),"natural theme exact cash payout "+id)
        for item in before_items:
            check(game.item_count(item)-int(before_items[item])==int(row["reward"]["items"][item]),"natural theme exact material award "+item)
        var snapshot:Dictionary=game._state(game.player_position)
        check(not game.claim_garden_theme(id) and game._state(game.player_position)==snapshot,"natural theme reward not repeatable "+id)
func garden_daily()->void:
    if expansion_day>0 and theme_claim_days.size()>=2 and not visitor_days.is_empty():
        # Real optional investment after successful garden. Keep liquidity.
        for purchase in [["reservoir:1",500],["tools:1",600],["reservoir:2",1000],["tools:2",1200]]:
            var id:String=purchase[0]
            if not homestead_purchases.has(id) and game.coins>=int(purchase[1]):
                var before:int=game.coins
                if game.upgrade_homestead(id):
                    homestead_purchases[id]={"day":game.day,"cost":before-game.coins}
                    check(before-game.coins>0,"actual optional household investment "+id)
        return
    if not travel("yard"):return
    if not theme_claim_days.has("moon_path"):
        layout(moon_layout)
        _claim_theme("moon_path")
    if theme_claim_days.has("moon_path") and not refunded_once:
        var at:=Vector2i(5,4)
        var built_id:String=game.find_building(at)
        if not built_id.is_empty():
            var before:int=game.item_count("stone")
            check(game.remove_build(built_id) and game.item_count("stone")==before+1 and not game.garden_theme_status("moon_path")["qualifies"],"natural removal restores exact material and breaks spatial theme")
            check(not game.place_build("stepping_stone",at).is_empty() and game.item_count("stone")==before and game.garden_theme_status("moon_path")["qualifies"],"natural rebuild returns same material balance and geometry")
            var state:Dictionary=game._state(game.player_position)
            check(not game.claim_garden_theme("moon_path") and game._state(game.player_position)==state,"natural rebuild does not mint second reward")
            refunded_once=true
    if expansion_day==0 and game.garden_expansion_status().get("can_expand",false):
        var before:int=game.coins
        var wood_before:int=game.item_count("wood")
        var stone_before:int=game.item_count("stone")
        if game.expand_garden():
            expansion_day=game.day
            garden_spend=before-game.coins
            check(garden_spend==420 and wood_before-game.item_count("wood")==8 and stone_before-game.item_count("stone")==6,"natural expansion exact real cost")
            check(game.garden_summary()["buildable_cells"]==294,"expanded actual legal area")
            var snapshot:Dictionary=game._state(game.player_position)
            check(not game.expand_garden() and game._state(game.player_position)==snapshot,"duplicate expansion costs unchanged")
    if expansion_day>0 and not theme_claim_days.has("tea_retreat"):
        layout(tea_layout)
        _claim_theme("tea_retreat")
    var visitor:Dictionary=game.garden_visitor_status()
    if visitor.get("can_claim",false):
        var before:Dictionary={}
        for item in visitor["reward"].get("items",{}):before[item]=game.item_count(item)
        if game.claim_garden_visitor():
            visitor_days.append(game.day)
            for item in before:
                check(game.item_count(item)-int(before[item])==int(visitor["reward"]["items"][item]),"actual invited visitor reward "+item)
            var snap:Dictionary=game._state(game.player_position)
            check(not game.claim_garden_visitor() and game._state(game.player_position)==snap,"actual visitor repeat rejected")
    elif invited_day==0 and theme_claim_days.has("moon_path") and game.garden_theme_status("moon_path")["can_invite"]:
        if game.invite_garden_visitor("moon_path"):
            invited_day=game.day
            var snap:Dictionary=game._state(game.player_position)
            check(not game.claim_garden_visitor() and not game.invite_garden_visitor("moon_path") and game._state(game.player_position)==snap,"no same-day visit or duplicate invite")
    if invited_day>0 and visitor_days.is_empty():
        # If route misses appointment, allow another actual invitation after
        # seven-day policy rather than editing time/date/state to claim.
        if game.day>invited_day+1 and game.garden_theme_status("moon_path")["can_invite"]:
            if game.invite_garden_visitor("moon_path"):invited_day=game.day
    check(travel("home"),"actual garden return day %d"%game.day)
