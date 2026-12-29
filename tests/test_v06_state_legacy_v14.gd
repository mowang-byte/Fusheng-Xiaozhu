extends SceneTree
## V1.4 fixture: intentional schema13 and expanded building catalog; prior tests retained.
## V1.3 fixture: intentional schema13, catalog/relationship expansion; old test retained.
## V1.2 regression: intentional schema13 and catalog expansion only; retained V1.1 test.
## V1.1 regression fixture: preserve prior new-game start explicitly (legacy=true); schema13 envelope only. Original test retained.
## Godot 4.8 headless: --path . --script res://tests/test_v06_state_regression_v9.gd
## V0.6 regression; intended envelope version 6→9 only.
var game:Node
var checks:=0
var failures:=0
var original_path:String
var actual_sales:Array[Dictionary]=[]
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func _state()->Dictionary:return game._state(game.player_position).duplicate(true)
func _cleanup()->void:
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func _shop()->bool:
    return game.travel_to("village") and game.travel_to("shop")
func _run()->void:
    game=root.get_node_or_null("Game")
    if game==null:quit(2);return
    original_path=game.save_path
    game.save_path="user://v06-state-isolated-%d.save"%OS.get_process_id()
    game.business_sale.connect(func(id:String,price:int):actual_sales.append({"id":id,"price":price}))
    _cleanup()
    game.new_game(true)
    _check(not game.business["owned"] and not game.business["open"] and game.business["stock"].size()==22 and game.business["prices"].size()==22 and game.business["warehouse"].size()==5,"new business defaults and all catalog IDs")
    _check(game.business_catalog().size()==22 and game.production_catalog().size()==5 and game.staff_catalog().size()==2,"catalog counts")
    var snap:=_state()
    _check(not game.travel_to("shop") and not game.open_business() and not game.deposit_stock("wood",1) and not game.queue_production("plank") and not game.hire_employee("afu") and _state()==snap,"outside-shop operations rejected without state change")
    _check(_shop() and game.current_map=="shop" and game.player_position==Vector2(80,289),"village shop entrance spawn")
    var after:=_state();after["position"]=snap["position"];after["current_map"]=snap["current_map"]
    _check(after==snap,"visit shop preserves all gameplay")
    snap=_state()
    _check(not game.set_shop_open(true) and not game.hire_employee("afu") and not game.deposit_stock("wood",1) and _state()==snap,"license required for business")
    game.coins=79;snap=_state()
    _check(not game.open_business() and _state()==snap,"insufficient license money no debit")
    game.coins=368
    game.set_frozen(true)
    _check(game.open_business() and game.coins==288 and game.business["owned"] and game.business["open"],"frozen UI open business once costs 80")
    snap=_state()
    _check(not game.open_business() and _state()==snap,"license cannot buy twice")
    _check(game.set_shop_open(false) and game.set_shop_open(true),"shop open switch works")
    _check(game.business_price_range("cabbage")==Vector2i(13,19) and game.business_price_range("wood")==Vector2i(4,6),"integer price bounds")
    snap=_state()
    _check(not game.set_business_price("cabbage",12) and not game.set_business_price("wood",7) and not game.set_business_price("none",5) and _state()==snap,"invalid price unchanged")
    _check(game.set_business_price("cabbage",19),"valid upper price")
    game.add_item("cabbage",3)
    _check(game.deposit_stock("cabbage",3) and game.deposit_stock("wood",2) and game.item_count("cabbage")==0 and game.item_count("wood")==1,"deposit stock consumes source inventory")
    snap=_state()
    _check(not game.deposit_stock("wood",2) and not game.deposit_stock("hoe",1) and not game.deposit_stock("wood",0) and not game.withdraw_stock("wood",3) and _state()==snap,"invalid/insufficient deposit or withdrawal atomic")
    _check(game.withdraw_stock("wood",1) and game.item_count("wood")==2 and game.business["stock"]["wood"]==1,"real stock withdrawal")
    var copy: Dictionary=game.business_snapshot()
    copy["stock"]["wood"]=999
    _check(game.business["stock"]["wood"]==1,"HUD snapshot deep copy")
    snap=_state()
    game.advance_minutes(60)
    _check(_state()==snap,"frozen modal prevents all hourly work")
    game.set_frozen(false)
    game.minute=530
    game.advance_minutes(10)
    _check(game.business["stock"]["cabbage"]==3 and game.business["stock"]["wood"]==0 and game.business["cash"]==5 and game.business["total_sales"]==1 and actual_sales.size()==1 and actual_sales[0]["id"]=="wood","09 odd hour skips premium cabbage, sells lower eligible stock")
    game.advance_minutes(60)
    _check(game.business["stock"]["cabbage"]==2 and game.business["cash"]==24 and game.business["total_sales"]==2 and actual_sales[1]["price"]==19,"10 even hour sells premium first item")
    game.advance_minutes(60)
    _check(game.business["total_sales"]==2,"11 odd hour no premium sale")
    game.minute=1070
    game.advance_minutes(10)
    _check(game.business["total_sales"]==3 and game.business["stock"]["cabbage"]==1,"18 last eligible hour sells")
    game.advance_minutes(60)
    _check(game.business["total_sales"]==3,"19 no sale")
    game.set_shop_open(false)
    game.minute=590;game.advance_minutes(10)
    _check(game.business["total_sales"]==3,"closed shop no sale")
    game.set_shop_open(true)
    var before_coins:int=game.coins
    _check(game.collect_business_cash() and game.coins==before_coins+43 and game.business["cash"]==0,"withdraw sales revenue exactly once")
    snap=_state()
    _check(not game.collect_business_cash() and _state()==snap,"empty revenue no duplicate")
    # Queue three orders, payout to warehouse, independent of shop open state.
    game.add_item("herb",2);game.add_item("egg",2);game.add_item("fiber",1)
    _check(game.queue_production("plank") and game.queue_production("dried_herb") and game.queue_production("egg_basket") and game.business["production"].size()==3,"three recipes queued, consume exact materials")
    _check(game.item_count("wood")==0 and game.item_count("herb")==0 and game.item_count("egg")==0 and game.item_count("fiber")==0,"queue consumes all required materials")
    game.add_item("wood",2);snap=_state()
    _check(not game.queue_production("plank") and _state()==snap,"full queue no debit")
    game.travel_to("village")
    _check(game.player_position==Vector2(318,151),"shop exit spawn")
    game.minute=530
    game.advance_minutes(70)
    _check(game.business["production"][0]["remaining_hours"]==2 and game.business["stock"]["cabbage"]==1,"without staff, absent player means no production or sales")
    game.travel_to("shop")
    game.set_shop_open(false)
    game.minute=530;game.advance_minutes(10)
    _check(game.business["production"][0]["remaining_hours"]==1,"player presence advances first order even store closed")
    game.advance_minutes(60)
    _check(game.business["warehouse"]["plank"]==1 and game.business["production"].size()==2 and game.business["production"][0]["remaining_hours"]==2,"first order completes then next starts next hour")
    snap=_state()
    _check(not game.queue_production("dried_herb") and _state()==snap,"missing ingredients atomic despite queue space")
    _check(game.collect_product("plank",1) and game.item_count("plank")==1 and game.business["warehouse"]["plank"]==0,"warehouse product collected")
    snap=_state()
    _check(not game.collect_product("plank",1) and _state()==snap,"collected output cannot repeat")
    _check(game.deposit_stock("plank",1) and game.business["stock"]["plank"]==1,"produced item enters shop stock")
    # Hiring and roles; wages charged at rollover, not per assignment.
    game.set_shop_open(true); game.coins=24;snap=_state()
    _check(not game.hire_employee("afu") and _state()==snap,"hire insufficient wallet untouched")
    game.coins=200
    _check(game.hire_employee("afu") and game.hire_employee("aning") and game.coins==145 and game.business["employees"]["afu"]["paid_day"]==game.day and game.business["employees"]["aning"]["paid_day"]==game.day,"two hires priced 25/30 and paid current day")
    snap=_state()
    _check(not game.hire_employee("afu") and not game.pay_employee("afu") and not game.assign_employee("afu","invalid") and _state()==snap,"no repeated hire/pay or invalid role")
    _check(game.assign_employee("afu","sales") and game.assign_employee("aning","production"),"assign independent staffed roles")
    game.travel_to("village")
    game.minute=530
    var sold_before:int=game.business["total_sales"]
    game.advance_minutes(10)
    _check(game.business["total_sales"]==sold_before+1 and game.business["production"][0]["remaining_hours"]==1,"09 off-map sale/production performed by paid staff")
    game.advance_minutes(60)
    _check(game.business["warehouse"]["dried_herb"]==1 and game.business["production"][0]["recipe_id"]=="egg_basket" and game.business["total_sales"]==sold_before+2,"off-map paid staff handle one sale and production per hour")
    game.travel_to("shop")
    game.assign_employee("aning","sales")
    game.add_item("cabbage",3);game.deposit_stock("cabbage",3);game.set_business_price("cabbage",16)
    game.travel_to("village")
    game.minute=650
    sold_before=game.business["total_sales"]
    game.advance_minutes(10)
    _check(game.business["total_sales"]==sold_before+1 and game.business["production"][0]["remaining_hours"]==2,"two sales staff still sell only one item/hour; no production worker")
    game.travel_to("shop")
    game.assign_employee("aning","production")
    game.travel_to("village")
    game.coins=10
    var old_day:int=game.day
    sold_before=game.business["total_sales"]
    _check(game.sleep_day() and game.day==old_day+1 and game.coins==5 and game.business["employees"]["afu"]["paid_day"]==game.day and game.business["employees"]["aning"]["paid_day"]==old_day,"daily wage debits 5, insufficient 6 stops second")
    _check(game.business["total_sales"]==sold_before and game.business["production"][0]["remaining_hours"]==2,"sleep does not backfill business hours")
    game.minute=530
    game.advance_minutes(10)
    _check(game.business["total_sales"]==sold_before+1 and game.business["production"][0]["remaining_hours"]==2,"unpaid production employee does not work")
    game.travel_to("shop");snap=_state()
    _check(not game.pay_employee("aning") and _state()==snap,"cannot pay wage without money, no ledger debit")
    game.coins=6
    _check(game.pay_employee("aning") and game.coins==0 and game.business["employees"]["aning"]["paid_day"]==game.day,"manual wage payment restores work once")
    snap=_state()
    _check(not game.pay_employee("aning") and _state()==snap,"manual wage duplicate rejected")
    game.assign_employee("afu","idle");game.coins=10;game.sleep_day()
    _check(game.coins==4 and game.business["employees"]["afu"]["paid_day"]==game.day-1 and game.business["employees"]["aning"]["paid_day"]==game.day,"idle employee not charged, active paid")
    game.assign_employee("afu","sales")
    _check(game.business["employees"]["afu"]["paid_day"]==game.day-1,"reassignment does not automatically debit wage")
    game.coins=20
    _check(game.pay_employee("afu") and game.coins==15,"newly reassigned formerly idle can explicitly pay")
    # Full backpack protects withdrawal and product collection.
    game.new_game(true);_shop();game.open_business()
    game.deposit_stock("wood",2)
    game.add_item("wood",2);game.queue_production("plank")
    game.minute=530;game.advance_minutes(70)
    _check(game.business["warehouse"]["plank"]==1,"player production completes")
    # Put new stock after ticking so at least some remains available to withdraw.
    game.add_item("wood",2);game.deposit_stock("wood",2)
    for i in game.inventory.size():
        if game.inventory[i]["id"]=="":game.inventory[i]={"id":"stone","count":99}
    # Wood stack is not present or full, so force an occupied full wood stack too.
    for i in game.inventory.size():
        if game.inventory[i]["id"]=="wood":game.inventory[i]["count"]=99
    snap=_state()
    _check(not game.withdraw_stock("wood",1) and not game.collect_product("plank",1) and _state()==snap,"full bag preserves both stock and warehouse")
    game.remove_item("cabbage_seed",5)
    _check(game.collect_product("plank",1) and game.business["warehouse"]["plank"]==0,"freed slot allows product collection")
    # Ledger cap and exact save/reload, including unfinished queue and employee wage.
    game.new_game(true);_shop();game.open_business()
    for i in 40:game.set_shop_open(not game.business["open"])
    _check(game.business["ledger"].size()==30,"ledger capped at last 30")
    game.hire_employee("afu");game.assign_employee("afu","sales")
    game.add_item("wood",10);game.queue_production("plank");game.queue_production("plank");game.deposit_stock("wood",3)
    game.minute=530;game.advance_minutes(70)
    game.set_shop_open(false);game.player_position=Vector2(240,260)
    snap=_state()
    _check(game.save_game() and game._read_json(game.save_path)["version"]==13,"save valid schema13 with business")
    game.new_game(true)
    _check(game.load_game() and _state()==snap,"reload exact persisted business/ledger/employees/queue/warehouse")
    var invalid:=snap.duplicate(true);invalid["business"]["prices"]["wood"]=100
    _check(not game._validate(invalid),"schema rejects price outside allowed")
    invalid=snap.duplicate(true);invalid["business"]["production"][0]["remaining_hours"]=0
    _check(not game._validate(invalid),"schema rejects invalid order progress")
    invalid=snap.duplicate(true);invalid["business"]["employees"]["afu"]["paid_day"]=game.day+1
    _check(not game._validate(invalid),"schema rejects future wage")
    invalid=snap.duplicate(true);invalid["business"]["owned"]=false;invalid["business"]["open"]=true
    _check(not game._validate(invalid),"schema rejects unowned open shop")
    invalid=snap.duplicate(true);invalid["business"]["cash"]=-1
    _check(not game._validate(invalid),"schema rejects negative income")
    # Faint on hour/midnight only settles day/wages once without a sale.
    game.set_shop_open(true);game.travel_to("village");game.travel_to("forest")
    game.health=5;game.hunger=0;game.thirst=0;game.minute=1430;game.coins=10
    old_day=game.day;sold_before=game.business["total_sales"]
    game.advance_minutes(10)
    _check(game.day==old_day+1 and game.current_map=="home" and game.coins==5 and game.business["total_sales"]==sold_before and game.business["employees"]["afu"]["paid_day"]==game.day,"forest faint at midnight charges next-day wage once, no extra sales")
    _cleanup();game.save_path=original_path
    print("RESULT ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
