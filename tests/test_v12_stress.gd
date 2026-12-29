extends SceneTree
## Explicit synthetic fixture stress. Resources intentionally minted only in
## this separate test. Uses real APIs for crops, recipes, sales and deliveries.
## 112 consecutive sleeps, all four seasons plus year rollover.
var game:Node
var checks:int=0
var failures:int=0
var seasons_seen:Dictionary={}
var crops_done:Dictionary={}
var recipes_done:Dictionary={}
var deliveries:Dictionary={}
var price_ranges:Dictionary={}
var weeks:Dictionary={}
var fixture_units:int=0
func _initialize()->void:call_deferred("_run")
func check(ok:bool,label:String)->void:
    checks+=1
    if not ok:failures+=1;printerr("FAIL ",label)
func fixture(id:String,qty:int)->bool:
    if qty<=0:return true
    fixture_units+=qty
    return game.add_item(id,qty)
func empty_item(id:String)->void:
    var count:int=game.item_count(id)
    if count>0:game.remove_item(id,count)
func clean_items()->void:
    # Test only: leave tool items and remove leftover synthetic resources so
    # many material varieties cannot obstruct the 24-slot inventory.
    for id in game.items:
        if id not in ["hoe","axe","watering_can","cabbage_seed"]:empty_item(id)
func exercise_prices()->void:
    for row in game.market_preview():
        var id:String=row["id"]
        var price:int=row["price"]
        check(price>=ceili(int(row["base_price"])*0.75) and price<=floori(int(row["base_price"])*1.30),"integer price inside 75–130% bounds "+id)
        check(row["history"].size()<=15,"bounded 14-day history plus today "+id)
        if not price_ranges.has(id):price_ranges[id]=[price,price]
        price_ranges[id]=[mini(price,price_ranges[id][0]),maxi(price,price_ranges[id][1])]
        var buying:int=game.shop_price(id,true)
        if buying>0:check(price<=buying,"same-item shop buy/sell spread "+id)
func exercise_deliveries()->void:
    check(game.travel_to("village"),"travel village")
    for row in game.market_contracts():
        if not row.get("active",false) or row.get("claimed",false):continue
        var id:String=str(row["contract_id"])
        weeks[str(row["week"])]=true
        var item:String=row["item_id"]
        var n:int=row["quantity"]
        if not fixture(item,maxi(0,n-game.item_count(item))):continue
        var before:int=game.item_count(item)
        var money:int=game.coins
        if game.deliver_market_contract(id):
            deliveries[id]=true
            check(game.item_count(item)==before-n and game.coins==money+int(row["payout"]),"delivery material and amount "+id)
            var snapshot:Dictionary=game._state(game.player_position)
            check(not game.deliver_market_contract(id) and snapshot==game._state(game.player_position),"delivery repeat blocked "+id)
        empty_item(item)
    check(game.travel_to("home"),"travel home")
func exercise_recipes()->void:
    for recipe in ["pickled_radish","tea_packet","rice_flour","rice_cake","lotus_soup","roasted_sweet_potato","tea_drink"]:
        var r:Dictionary=game.recipes[recipe]
        for id in r["ingredients"]:
            check(fixture(id,maxi(0,int(r["ingredients"][id])-game.item_count(id))),"fixture recipe input "+id)
        var product:String=r["output"]["id"]
        var before:int=game.item_count(product)
        check(game.craft(recipe) and game.item_count(product)==before+int(r["output"]["count"]),"actual recipe "+recipe)
        recipes_done[recipe]=true
        empty_item(product)
func cleanup()->void:
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://v12-stress-%d.save"%OS.get_process_id()
    cleanup()
    game.new_game()
    # FIXTURE: high wealth and energy for coverage, not a natural player.
    game.coins=10000
    for day in range(1,113):
        game.stamina=100
        game.health=100
        game.hunger=100
        game.thirst=100
        clean_items()
        seasons_seen[game.current_season()]=true
        var allowed:Array[String]=[]
        for id in game.crops:
            if game.current_season() in game.crops[id]["seasons"]:allowed.append(id)
        for i in range(12):
            if game.fields[i]["stage"]=="mature":
                var before:Dictionary={}
                for id in game.crops:before[id]=game.item_count(game.crops[id]["harvest"])
                check(game.harvest(i),"fixture harvest")
                for id in game.crops:
                    var delta:int=game.item_count(game.crops[id]["harvest"])-before[id]
                    if delta>0:crops_done[id]=int(crops_done.get(id,0))+delta
            if game.fields[i]["stage"]=="wild":
                game.select_slot(0)
                check(game.use_field(i),"fixture till")
            if game.fields[i]["stage"]=="tilled":
                # Stop new out-of-season crops several days before rollover;
                # existing dormant plots are separately exercised below.
                var crop:String=allowed[i%allowed.size()]
                if game.season_day()>24:crop="cabbage"
                var seed:String=game.crops[crop]["seed"]
                check(fixture(seed,1) and game.assign_seed(seed) and game.use_field(i),"fixture sow "+crop)
            if game.fields[i]["stage"] in ["seed","seedling"] and not game.fields[i]["watered"]:
                if game.water<2:game.fill_water()
                game.select_slot(2)
                check(game.use_field(i),"fixture water")
        exercise_prices()
        check(game.shop_price("cabbage",false)==12 and game.item_price("cabbage_seed",true)==4,"legacy staple prices unchanged")
        if day%7==1 or day%7==5:
            game.stamina=100
            exercise_deliveries()
        if day%28==15:
            game.stamina=100
            exercise_recipes()
        if day%5==0:
            check(game.travel_to("village"),"stress market travel")
            for row in game.market_preview():
                var id:String=row["id"]
                if game.shop_price(id,false)>0 and fixture(id,10):
                    var old_price:int=game.shop_price(id,false)
                    var before_money:int=game.coins
                    var sold_today:int=game.market["sold_today"][id]
                    check(game.shop_sell(id,10),"synthetic market volume "+id)
                    check(game.coins==before_money+10*old_price and game.market["sold_today"][id]==sold_today+10 and game.shop_price(id,false)==old_price,"stable intraday price, real settlement and supply "+id)
                    empty_item(id)
            check(game.travel_to("home"),"stress market return")
        check(game.save_game(),"fixture save")
        var snap:Dictionary=game._state(game.player_position)
        if day%7==0:check(game.load_game() and game._state(game.player_position)==snap,"weekly deterministic save reload")
        check(game.sleep_day(),"real overnight settlement")
        check(game.day==day+1,"exact calendar increment")
    check(game.day==113 and game.year_number()==2 and game.current_season()=="spring" and seasons_seen.size()==4,"112 nights all seasons and year rollover")
    check(crops_done.size()==game.crops.size(),"all crop species harvested")
    check(recipes_done.size()==7,"all new recipes")
    var templates:Dictionary={}
    for id in deliveries:templates[str(id).get_slice(":",1)]=true
    check(templates.size()>=12,"at least 12 different contract templates completed")
    check(weeks.size()>=12,"weekly rotations")
    var variable:int=0
    for id in price_ranges:
        if price_ranges[id][0]<price_ranges[id][1]:variable+=1
    check(variable>=5,"actual dynamic demand changes")
    print("FIXTURE_STRESS_METRICS crops=",JSON.stringify(crops_done)," recipe_ids=",recipes_done.keys()," contract_deliveries=",deliveries.size()," unique_templates=",templates.size()," weeks=",weeks.size()," price_ranges=",JSON.stringify(price_ranges)," minted_units=",fixture_units," final_coins=",game.coins)
    cleanup()
    print("FIXTURE STRESS RESULT ",checks-failures,"/",checks)
    quit(0 if failures==0 else 1)
