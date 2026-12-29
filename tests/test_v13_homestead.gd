extends SceneTree
var game:Node
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func _row(id:String)->Dictionary:
    for row:Dictionary in game.homestead_catalog():
        if row.id==id:return row
    return {}
func _normalized(v:Variant)->Variant:return JSON.parse_string(JSON.stringify(v))
func _policy()->void:
    var cfg:Dictionary=game.homestead_cfg
    _check(HomesteadV13.validate_config(cfg,game.items),"homestead config valid, two tracks/four tiers")
    var state:=HomesteadV13.fresh(cfg)
    _check(HomesteadV13.validate(cfg,state) and HomesteadV13.energy_cost(cfg,state,5)==5 and HomesteadV13.water_capacity(cfg,state)==6,"default old behavior exact")
    var early:=HomesteadV13.can_upgrade(cfg,state,4,1,180,{"wood":3,"stone":2},"tools:1")
    _check(not early.ok,"early unlock rejected")
    var missing:=HomesteadV13.can_upgrade(cfg,state,5,1,180,{"wood":2,"stone":2},"tools:1")
    _check(not missing.ok,"material shortfall rejected")
    var valid:=HomesteadV13.can_upgrade(cfg,state,5,1,180,{"wood":3,"stone":2},"tools:1")
    _check(valid.ok and valid.cost_coins==180 and valid.materials=={"wood":3,"stone":2},"exact quote")
    _check(HomesteadV13.commit(cfg,state,"tools:1") and not HomesteadV13.commit(cfg,state,"tools:1") and HomesteadV13.energy_cost(cfg,state,5)==4,"expected tier commit, repeated ID rejected")
    _check(HomesteadV13.commit(cfg,state,"tools:2") and HomesteadV13.energy_cost(cfg,state,5)==3 and HomesteadV13.energy_cost(cfg,state,2)==1 and HomesteadV13.energy_cost(cfg,state,0)==0,"tools tier2 real conservative cost")
    _check(not HomesteadV13.commit(cfg,state,"reservoir:2") and HomesteadV13.commit(cfg,state,"reservoir:1") and HomesteadV13.water_capacity(cfg,state)==9 and not HomesteadV13.rain_refill(cfg,state),"reservoir cannot skip level and tier1 capacity")
    _check(HomesteadV13.commit(cfg,state,"reservoir:2") and HomesteadV13.water_capacity(cfg,state)==12 and HomesteadV13.rain_refill(cfg,state),"tier2 capacity and rain benefit")
    _check(HomesteadV13.validate(cfg,_normalized(state)) and not HomesteadV13.validate(cfg,{"tools":3,"reservoir":2}) and not HomesteadV13.validate(cfg,{"tools":1.5,"reservoir":0}),"strict JSON state and invalid levels rejected")
func _water()->bool:
    for index in game.fields.size():
        var info:Dictionary=game.field_info(index)
        if info.stage in ["seed","seedling"] and info.can_grow and not info.watered:
            if game.water<int(info.water_cost):game.fill_water()
            game.select_slot(2)
            if not game.use_field(index):return false
    return true
func _natural()->void:
    game.new_game()
    _check(game.day==1 and game.coins==8 and game.homestead=={"tools":0,"reservoir":0},"natural day1 zero investment")
    var purchased:Dictionary={}
    var sale_count:=0
    var farm_count:=0
    var loop_ok:=true
    while game.day<=60:
        game.drink_water()
        if game.hunger<=25:game.emergency_meal()
        # Renewable materials genuinely collected; no resource or money grants.
        game.chop_wood();game.gather("stone")
        for index in game.fields.size():
            if game.fields[index].stage=="mature" and game.harvest(index):farm_count+=1
        if game.progression.home_level<2:game.repair_home() # real validation/cost
        if not game.travel_to("village"):loop_ok=false;break
        for offer in game.market_contracts():
            if offer.available:game.deliver_market_contract(offer.contract_id)
        for id in ["cabbage","radish","tea_leaf","rice","lotus_root","sweet_potato"]:
            var qty:int=game.item_count(id)
            if qty>0 and game.shop_sell(id,qty):sale_count+=qty
        var seed_id:="radish_seed" if game.current_season() in ["spring","autumn"] else "tea_seed"
        if game.day==1 and game.item_count("cabbage_seed")>0:seed_id="radish_seed"
        var empty:=0
        for index in game.fields.size():
            if index<8 and game.fields[index].stage in ["wild","tilled"]:empty+=1
        var need:=maxi(0,empty-game.item_count(seed_id))
        var unit:int=game.shop_price(seed_id,true)
        if need>0 and game.coins>=unit:game.shop_buy(seed_id,mini(need,int(game.coins/unit)))
        if not game.travel_to("home"):loop_ok=false;break
        # Buy the saved-state upgrades with actual earned funds, while leaving
        # enough operating capital for seeds. Home repairs remain prior gates.
        for id in ["tools","reservoir"]:
            var quote:=_row(id)
            if quote.available and game.coins>=int(quote.cost_coins)+25:
                var money:int=game.coins
                var material_before:Dictionary={}
                for material in quote.materials:material_before[material]=game.item_count(material)
                if game.upgrade_homestead(quote.upgrade_id):
                    var exact:bool=game.coins==money-int(quote.cost_coins)
                    for material in quote.materials:exact=exact and game.item_count(material)==int(material_before[material])-int(quote.materials[material])
                    if not exact:loop_ok=false
                    purchased[quote.upgrade_id]=game.day
        # Plant cabbage first on the actual two starting seeds, to improve early
        # yields/reputation; then use bought seeds on other plots.
        for index in range(8):
            if game.fields[index].stage not in ["wild","tilled"]:continue
            if game.fields[index].stage=="wild":
                game.select_slot(0)
                if not game.use_field(index):continue
            var chosen:="cabbage_seed" if game.item_count("cabbage_seed")>0 else seed_id
            if game.item_count(chosen)==0:continue
            if game.assign_seed(chosen):game.use_field(index)
        if not _water():loop_ok=false;break
        if not game.sleep_day():loop_ok=false;break
        if not HomesteadV13.validate(game.homestead_cfg,_normalized(game.homestead)):loop_ok=false;break
    _check(loop_ok and farm_count>20 and sale_count>20 and game.coins>=0 and game.day==61,"60-day natural farm and voluntary upgrades no injected resources")
    _check(purchased.has("tools:1") and purchased.has("reservoir:1"),"natural farmer earns both base functional upgrades")
    _check(purchased.size()==4 and game.homestead=={"tools":2,"reservoir":2},"natural farmer completes all four investments")
    _check(not game.business.owned and game.estate.level==0 and game.story.chapter==0,"investment independent from shop/estate/story")
    print("NATURAL homestead 60 days harvest=",farm_count," sold=",sale_count," coins=",game.coins," purchased=",purchased)
func _fixture()->void:
    # Explicit isolated edge fixture, separate from natural route.
    game.new_game(true)
    while game.day<12:game.sleep_day()
    game.coins=2000
    game.add_item("wood",30);game.add_item("stone",30)
    var before:Variant=_normalized(game._state(game.player_position))
    _check(not game.upgrade_homestead("tools:2") and _normalized(game._state(game.player_position))==before,"reject skipped tier atomic")
    game.travel_to("village")
    before=_normalized(game._state(game.player_position))
    _check(not game.upgrade_homestead("tools:1") and _normalized(game._state(game.player_position))==before,"wrong map rejected atomic")
    game.travel_to("home")
    _check(game.upgrade_homestead("tools:1") and game.upgrade_homestead("tools:2"),"actual Game tool purchases")
    var stamina:int=game.stamina
    _check(game.chop_wood() and stamina-game.stamina==3,"actual chop costs 3 not 5 after tool upgrade")
    _check(game.upgrade_homestead("reservoir:1") and game.water_capacity()==9,"actual reservoir tier1 capacity")
    _check(game.fill_water() and game.water==9,"actual fill reaches 9")
    _check(game.upgrade_homestead("reservoir:2") and game.fill_water() and game.water==12 and game.water_capacity()==12,"actual tier2 fill reaches 12")
    before=_normalized(game._state(game.player_position))
    _check(not game.upgrade_homestead("reservoir:2") and _normalized(game._state(game.player_position))==before,"repeat purchase no debit")
    # Advance legitimately to weather day21; empty reservoir in explicit fixture
    # immediately before rain demonstrates actual dawn refill path.
    while game.day<20:game.sleep_day()
    game.water=0
    _check(game.sleep_day() and game.day==21 and game.weather_id=="rain" and game.water==12,"actual dawn rain refill")
    var saved:Variant=_normalized(game._state(game.player_position))
    _check(game.save_game() and game.load_game() and _normalized(game._state(game.player_position))==saved and game.water==12,"schema12 save reload exact with expanded water")
func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://v13-homestead-%d.save"%OS.get_process_id()
    _policy()
    _natural()
    _fixture()
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
    print("V1.3 HOMESTEAD ",checks-failures,"/",checks)
    quit(0 if failures==0 else 1)
