extends SceneTree
## V1.4 fixture: intentional schema13 and expanded building catalog; prior tests retained.
## V1.3 fixture: intentional schema13, catalog/relationship expansion; old test retained.
## V1.2 regression: intentional schema13 and catalog expansion only; retained V1.1 test.
## V1.1 regression fixture: preserve prior new-game start explicitly (legacy=true); schema13 envelope only. Original test retained.
## Godot 4.8 headless: --path . --script res://tests/test_v08_state_regression_v9.gd
## V0.8 regression; intended envelope version 8→9 only.
var game:Node
var checks:=0
var failures:=0
var original_path:String
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func _state()->Dictionary:return game._state(game.player_position).duplicate(true)
func _cleanup()->void:
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func _to_estate()->bool:return game.travel_to("village") and game.travel_to("forest") and game.travel_to("estate")
func _to_shop()->bool:return game.travel_to("forest") and game.travel_to("village") and game.travel_to("shop")
func _back_estate()->bool:return game.travel_to("village") and game.travel_to("forest") and game.travel_to("estate")
func _supply_materials()->void:
    game.add_item("wood",40);game.add_item("stone",40);game.add_item("plank",10)
func _run()->void:
    game=root.get_node_or_null("Game")
    if game==null:quit(2);return
    original_path=game.save_path
    game.save_path="user://v08-state-isolated-%d.save"%OS.get_process_id()
    _cleanup();game.new_game(true)
    var estate:Dictionary=game.estate
    _check(estate["level"]==0 and estate["facilities"].is_empty() and estate["last_day"]==0 and not estate["steward"],"unowned estate defaults")
    _check(game.estate_summary()["capacity"]=={"supplies":50,"warehouse":40,"shop_auto_ship":100},"estate storage capacity configuration")
    var snap:=_state()
    _check(not game.travel_to("estate") and not game.buy_estate() and not game.build_estate_facility("farm") and not game.deposit_estate("wood",1) and not game.hire_estate_steward() and _state()==snap,"non-estate operation denied")
    _check(_to_estate() and game.current_map=="estate" and game.player_position==Vector2(80,289),"forest adjacent estate entry spawn")
    var after:=_state();after["position"]=snap["position"];after["current_map"]=snap["current_map"]
    _check(after==snap,"estate travel preserves all old state")
    snap=_state()
    _check(not game.travel_to("home") and not game.travel_to("village") and not game.travel_to("estate") and _state()==snap,"nonadjacent and same routes refused")
    _check(not game.upgrade_estate() and not game.build_estate_facility("farm") and not game.deposit_estate("wood",1) and not game.set_estate_auto_ship("cabbage",true) and _state()==snap,"unowned refuses construction, upgrade, supplies and shipping")
    _supply_materials()
    game.coins=119;snap=_state()
    _check(not game.buy_estate() and _state()==snap,"insufficient purchase copper no loss")
    game.coins=1000
    game.remove_item("stone",game.item_count("stone"));snap=_state()
    _check(not game.buy_estate() and _state()==snap,"insufficient purchase stone no copper or material loss")
    game.add_item("stone",40)
    var wood:int=game.item_count("wood");var stone:int=game.item_count("stone");var copper:int=game.coins
    game.set_frozen(true)
    _check(game.buy_estate() and estate["level"]==1 and game.coins==copper-120 and game.item_count("wood")==wood-5 and game.item_count("stone")==stone-4,"purchase exact price and materials in frozen modal")
    snap=_state()
    _check(not game.buy_estate() and not game.build_estate_facility("coop") and not game.build_estate_facility("mill") and not game.build_estate_facility("invalid") and _state()==snap,"purchase repeat and level-locked facilities atomic")
    wood=game.item_count("wood");stone=game.item_count("stone")
    _check(game.build_estate_facility("farm") and game.build_estate_facility("lumber") and game.item_count("wood")==wood-7 and game.item_count("stone")==stone-2 and estate["enabled"]["farm"] and estate["enabled"]["lumber"],"build level1 facilities exact costs auto-enabled")
    snap=_state()
    _check(not game.build_estate_facility("farm") and not game.set_estate_enabled("coop",true) and _state()==snap,"duplicate facility and non-built toggle no debit")
    wood=game.item_count("wood");stone=game.item_count("stone");copper=game.coins
    _check(game.upgrade_estate() and estate["level"]==2 and game.coins==copper-80 and game.item_count("wood")==wood-5 and game.item_count("stone")==stone-3,"level2 exact upgrade")
    _check(game.build_estate_facility("coop") and estate["facilities"]["coop"],"level2 coop available")
    var boards:int=game.item_count("plank");stone=game.item_count("stone");copper=game.coins
    _check(game.upgrade_estate() and estate["level"]==3 and game.coins==copper-120 and game.item_count("plank")==boards-4 and game.item_count("stone")==stone-6,"level3 exact upgrade")
    _check(game.build_estate_facility("mill") and estate["facilities"].size()==4,"level3 mill and all facilities built")
    snap=_state()
    _check(not game.upgrade_estate() and _state()==snap,"max level cannot consume extra")
    copper=game.coins
    _check(game.hire_estate_steward() and estate["steward"] and game.coins==copper-40,"hire steward once cost40")
    snap=_state()
    _check(not game.hire_estate_steward() and _state()==snap,"duplicate hiring no charge")
    _check(game.dismiss_estate_steward() and not estate["steward"] and game.coins==copper-40,"dismiss no refund")
    _check(game.hire_estate_steward() and game.coins==copper-80,"hire again allowed with normal fee")
    var summary:Dictionary=game.estate_summary()
    summary["facilities"]["farm"]=false
    _check(estate["facilities"]["farm"],"summary deep copy prevents state mutation")
    # Capacity and invalid supply operations.
    game.add_item("cabbage_seed",50);game.add_item("feed",4)
    _check(game.deposit_estate("cabbage_seed",50) and game.estate_summary()["supply_total"]==50,"aggregate supply fills exactly50")
    snap=_state()
    _check(not game.deposit_estate("feed",1) and not game.deposit_estate("stone",1) and not game.deposit_estate("wood",0) and not game.withdraw_estate_supply("cabbage_seed",51) and _state()==snap,"full/invalid supply transfers atomic")
    _check(game.withdraw_estate_supply("cabbage_seed",44) and estate["supplies"]["cabbage_seed"]==6,"withdraw exact raw quantity")
    _check(game.deposit_estate("feed",3) and game.deposit_estate("wood",8),"feed/wood supply accepted")
    snap=_state()
    _check(not game.set_estate_auto_ship("fish",true) and not game.collect_estate("cabbage",1) and _state()==snap,"invalid shipment/nonexistent product fails")
    _check(game.set_estate_auto_ship("cabbage",true),"auto shipping may be set before owning store")
    game.set_frozen(false)
    # Leave estate and allow independent daily operation.
    _check(game.travel_to("forest") and game.player_position==Vector2(503,260),"return forest correct spawn")
    game.travel_to("village");game.travel_to("home")
    snap=_state()
    _check(not game.collect_estate("wood",1) and not game.set_estate_enabled("farm",false) and _state()==snap,"cannot manage remotely")
    var old_day:int=game.day;copper=game.coins
    _check(game.sleep_day() and estate["last_day"]==old_day+1 and game.coins==copper-8 and estate["farm_planted"] and estate["supplies"]["cabbage_seed"]==4 and estate["warehouse"]["cabbage"]==0,"day1 funded estate plants two seeds, cost8")
    _check(estate["warehouse"]["wood"]==2 and estate["warehouse"]["egg"]==2 and estate["warehouse"]["plank"]==1 and estate["supplies"]["feed"]==2 and estate["supplies"]["wood"]==6,"day1 lumber/coop/mill exact outputs and inputs")
    snap=_state();game._estate_next_day()
    _check(_state()==snap,"same-day repeated internal settlement no wage/input/output")
    _check(game.sleep_day() and not estate["farm_planted"] and estate["supplies"]["cabbage_seed"]==4 and estate["warehouse"]["cabbage"]==2,"day2 harvest without new seed debit")
    _check(str(estate["last_report"]).contains("尚未购置店铺") and estate["warehouse"]["wood"]==4 and estate["warehouse"]["egg"]==4 and estate["warehouse"]["plank"]==2,"auto shipment without store falls back warehouse and reports reason")
    _check(game.sleep_day() and estate["farm_planted"] and estate["supplies"]["cabbage_seed"]==2 and estate["warehouse"]["wood"]==6 and estate["warehouse"]["egg"]==6 and estate["warehouse"]["plank"]==3 and estate["supplies"]["feed"]==0 and estate["supplies"]["wood"]==2,"day3 another plant step and all supply consumption")
    # Disable all facilities, unpaid and shortage boundaries.
    _to_estate()
    for id in ["farm","lumber","coop","mill"]:game.set_estate_enabled(id,false)
    copper=game.coins;snap=_state()
    _check(game.sleep_day() and game.coins==copper and estate["farm_planted"] and estate["warehouse"]==snap["estate"]["warehouse"] and str(estate["last_report"]).contains("无启用"),"disabled facilities no wage, planted crop preserved")
    game.set_estate_enabled("farm",true);game.coins=7
    snap=_state()
    _check(game.sleep_day() and game.coins==7 and estate["farm_planted"] and estate["warehouse"]==snap["estate"]["warehouse"] and estate["supplies"]==snap["estate"]["supplies"] and str(estate["last_report"]).contains("停工"),"wage shortage no input/output/no debt")
    game.coins=100
    game.estate["warehouse"]={"cabbage":2,"wood":35,"egg":1,"plank":1} # fixture 39/40
    snap=_state()
    _check(game.sleep_day() and game.coins==92 and estate["farm_planted"] and estate["supplies"]==snap["estate"]["supplies"] and estate["warehouse"]==snap["estate"]["warehouse"],"whole harvest blocked by one remaining slot, seed not recharged")
    _check(str(estate["last_report"]).contains("保留待收"),"full crop report explicit waiting")
    _check(game.collect_estate("wood",2) and game.sleep_day() and not estate["farm_planted"] and estate["warehouse"]["cabbage"]==4 and estate["supplies"]["cabbage_seed"]==2,"next capacity available harvests awaiting crop once")
    # Auto shipment with actual owned store, whole-batch receiving guard.
    game.coins=500
    _check(_to_shop() and game.open_business(),"open real earlier shop")
    _check(_back_estate(),"return estate from shop")
    _check(game.set_estate_enabled("farm",false) and game.set_estate_enabled("lumber",true) and game.set_estate_auto_ship("wood",true),"enable lumber automatic shipping")
    var shop_before:int=game.business["stock"]["wood"];copper=game.coins
    _check(game.sleep_day() and game.coins==copper-8 and game.business["stock"]["wood"]==shop_before+2 and game.business["cash"]==0,"auto ship produces real shop stock not fake sales")
    _check(game.business["ledger"].back()["type"]=="estate_ship" and str(estate["last_report"]).contains("自动发往店铺"),"shipment ledger/reports")
    # Existing manual stock can exceed limit. Automatic 2-unit batch cannot split.
    game.business["stock"]["wood"]=99
    game.estate["warehouse"]={"cabbage":0,"wood":0,"egg":0,"plank":0}
    _check(game.sleep_day() and game.business["stock"]["wood"]==99 and estate["warehouse"]["wood"]==2 and str(estate["last_report"]).contains("店铺自动收货容量不足"),"whole batch falls back when shop only has one unit capacity")
    game.estate["warehouse"]={"cabbage":0,"wood":39,"egg":0,"plank":0}
    game.set_estate_enabled("lumber",false);game.set_estate_enabled("mill",true)
    game.set_estate_auto_ship("plank",true)
    # Mill batch one fits the 1 receiving unit. Next day shop full and warehouse full: no input loss.
    _check(game.sleep_day() and game.business["stock"]["plank"]==1 and estate["supplies"]["wood"]==0,"exact remaining automatic capacity accepts single-unit output")
    game.add_item("wood",2);game.deposit_estate("wood",2)
    game.estate["warehouse"]["wood"]=40;snap=_state()
    _check(game.sleep_day() and estate["supplies"]["wood"]==2 and estate["warehouse"]==snap["estate"]["warehouse"] and game.business["stock"]==snap["business"]["stock"],"both destinations full atomically retains mill raw inputs")
    # Revenue is recognized only after a real existing-shop sale.
    _check(_to_shop(),"walk route to shop for sale")
    game.minute=530
    game.advance_minutes(10)
    _check(game.business["cash"]==5 and game.business["stock"]["wood"]==98 and game.business["total_sales"]==1,"actual hourly business sale consumes transferred stock")
    # Employee wage paid first then estate shortage cannot overdraft.
    game.hire_employee("afu");game.assign_employee("afu","sales")
    game.coins=12
    old_day=game.day;snap=_state()
    _check(game.sleep_day() and game.day==old_day+1 and game.coins==7 and estate["supplies"]==snap["estate"]["supplies"] and estate["warehouse"]==snap["estate"]["warehouse"],"old staff paid first, estate shortage no overdraw")
    # Full bag blocks raw and product collection atomically.
    _back_estate()
    for i in game.inventory.size():
        if game.inventory[i]["id"]=="":game.inventory[i]={"id":"stone","count":99}
        elif game.inventory[i]["id"]=="wood":game.inventory[i]["count"]=99
    snap=_state()
    _check(not game.withdraw_estate_supply("wood",1) and not game.collect_estate("wood",1) and _state()==snap,"full pack raw and product withdrawal atomic")
    # Save, exact state reload, and corruption validation.
    game.player_position=Vector2(226,289)
    snap=_state()
    _check(game.save_game() and game._read_json(game.save_path)["version"]==13,"save schema13 with estate")
    game.new_game(true)
    _check(game.load_game() and _state()==snap,"load estate location and every old/new field exactly")
    var invalid:=snap.duplicate(true);invalid["estate"]["level"]=1
    _check(not game._validate(invalid),"schema rejects built facility requiring higher level")
    invalid=snap.duplicate(true);invalid["estate"]["supplies"]["feed"]=50
    _check(not game._validate(invalid),"schema rejects aggregate supply overcapacity")
    invalid=snap.duplicate(true);invalid["estate"]["warehouse"]["cabbage"]=1
    _check(not game._validate(invalid),"schema rejects aggregate warehouse overcapacity")
    invalid=snap.duplicate(true);invalid["estate"]["last_day"]=game.day+1
    _check(not game._validate(invalid),"schema rejects future settlement")
    invalid=snap.duplicate(true);invalid["estate"]["auto_ship"]["wood"]="true"
    _check(not game._validate(invalid),"schema rejects invalid ship flags")
    _cleanup();game.save_path=original_path
    print("RESULT ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
