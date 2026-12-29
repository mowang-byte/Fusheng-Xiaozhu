extends SceneTree
## Market policy and real Game integration. Natural campaign uses only normal
## buy/plant/water/harvest/craft/travel/deliver/sell/sleep APIs; no injected coins
## or items. Explicit fixtures are isolated and labeled for edge coverage.
var game:Node
var count:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    count+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func _row(rows:Array,id:String,key:String="id")->Dictionary:
    for row:Dictionary in rows:
        if row.get(key)==id:return row
    return {}
func _price(id:String)->int:return game.market_price(id)
func _normalize(v:Variant)->Variant:return JSON.parse_string(JSON.stringify(v))
func _season(day:int)->String:return ["spring","summer","autumn","winter"][int(posmod(day-1,112)/28)]
func _policy()->void:
    var cfg:Dictionary=game.market_cfg
    _check(MarketV12.validate_config(cfg,game.items),"actual market config 12 goods/18 contracts and legal payout/cost ranges")
    _check(cfg.goods.size()==12 and cfg.contracts.size()==18,"catalog counts")
    var state:=MarketV12.fresh(cfg,1,"spring")
    _check(MarketV12.validate(cfg,state,1),"fresh strict state")
    _check(MarketV12.price(cfg,state,"cabbage",12,1,"spring")==12,"fixed cabbage price unaffected")
    var first:=MarketV12.price(cfg,state,"radish",9,1,"spring")
    MarketV12.record_sale(cfg,state,"radish",12,1)
    _check(MarketV12.price(cfg,state,"radish",9,1,"spring")==first and state.sold_today.radish==12 and state.supply.radish==0,"today price stable despite successful sales")
    MarketV12.advance_day(cfg,state,2,"spring")
    var cheap:=MarketV12.price(cfg,state,"radish",9,2,"spring")
    _check(cheap<first and state.supply.radish==12 and state.sold_today.radish==0,"supply depresses tomorrow price")
    var saved:Dictionary=state.duplicate(true)
    MarketV12.advance_day(cfg,state,2,"spring")
    _check(state==saved,"daily transition idempotent")
    MarketV12.advance_day(cfg,state,5,"spring")
    _check(MarketV12.price(cfg,state,"radish",9,5,"spring")>cheap,"scarcity restores demand price")
    _check(MarketV12.validate(cfg,_normalize(state),5),"strict JSON roundtrip accepts integral persisted fields")
    var invalid:Dictionary=state.duplicate(true)
    invalid.history.radish[0].price=1000
    _check(not MarketV12.validate(cfg,invalid,5),"tampered history price rejected")
    invalid=state.duplicate(true);invalid.supply.radish=121
    _check(not MarketV12.validate(cfg,invalid,5),"out-of-bound supply rejected")
    invalid=state.duplicate(true);invalid.fulfilled=["1:bad"]
    _check(not MarketV12.validate(cfg,invalid,5),"fake completed contract rejected")
    var order:=_row(MarketV12.contracts(cfg,state,5,"spring",{"radish":2}),"radish_basket")
    _check(order.active and order.available and order.quantity==2,"first-week available genuine radish order")
    var key:String=order.contract_id
    var bad:=MarketV12.can_deliver(cfg,state,5,"spring",key,{"radish":1})
    _check(not bad.ok and not bad.error.is_empty(),"missing material rejected")
    _check(MarketV12.commit_delivery(cfg,state,5,"spring",key) and state.reputation==2,"module commit once (Game owns debit)")
    _check(not MarketV12.commit_delivery(cfg,state,5,"spring",key) and state.reputation==2,"same weekly contract cannot repeat")
    MarketV12.advance_day(cfg,state,8,"spring")
    _check(state.fulfilled.is_empty() and not MarketV12.can_deliver(cfg,state,8,"spring",key,{"radish":2}).ok,"expired previous-week contract rejected")
    _check(MarketV12.validate(cfg,_normalize(state),8),"new week state valid")
    # All configured contracts rotate naturally over two in-game years.
    var seen:Dictionary={}
    var bounds:=true
    for day in range(8,225):
        MarketV12.advance_day(cfg,state,day,_season(day))
        for row in MarketV12.contracts(cfg,state,day,_season(day)):
            if row.active:seen[row.id]=true
        for p in MarketV12.preview(cfg,state,day,_season(day)):
            bounds=bounds and p.price>=ceili(p.base_price*.75) and p.price<=floori(p.base_price*1.30)
        if day%3==0:MarketV12.record_sale(cfg,state,"tea_leaf",200,day)
        if not MarketV12.validate(cfg,_normalize(state),day):bounds=false;break
    _check(seen.size()==18 and bounds,"224-day deterministic all-contract rotation / price bounds / strict history")
func _water_fields()->bool:
    for i in game.fields.size():
        var info:Dictionary=game.field_info(i)
        if info.stage in ["seed","seedling"] and not info.watered and info.can_grow:
            if game.water<int(info.water_cost):
                game.fill_water()
            game.select_slot(2)
            if not game.use_field(i):return false
    return true
func _natural()->void:
    game.new_game()
    _check(game.coins==8 and game.item_count("cabbage_seed")==2,"natural fresh survival inventory")
    _check(game.travel_to("village") and game.shop_buy("radish_seed",2) and game.coins==2 and game.travel_to("home"),"buy seeds with only earned/starting coins")
    _check(game.assign_seed("cabbage_seed") and game.use_field(0) and game.use_field(1) and game.assign_seed("radish_seed") and game.use_field(2) and game.use_field(3),"plant two actual crops")
    _check(_water_fields() and game.sleep_day() and game.day==2,"water all via real watering can and sleep")
    _check(game.harvest(2) and game.harvest(3) and game.item_count("radish")==2,"day2 genuine radish harvest")
    _check(game.travel_to("village"),"travel to market")
    var radish:=_row(game.market_contracts(),"radish_basket")
    var balance:int=game.coins
    _check(radish.available and game.deliver_market_contract(radish.contract_id) and game.coins==balance+radish.payout and game.item_count("radish")==0,"actual market deliver requested goods and payout")
    var digest:Variant=_normalize(game._state(game.player_position))
    _check(not game.deliver_market_contract(radish.contract_id) and _normalize(game._state(game.player_position))==digest,"repeated delivery changes no saved state")
    _check(game.shop_buy("radish_seed",2) and game.travel_to("home") and game.assign_seed("radish_seed") and game.use_field(2) and game.use_field(3),"reinvest earned contract coins")
    _check(_water_fields() and game.sleep_day() and game.day==3,"actual day3 crop growth")
    _check(game.harvest(0) and game.harvest(1) and game.harvest(2) and game.harvest(3),"harvest real four crops")
    _check(game.gather("herb") and game.craft("pickled_radish") and game.item_count("pickled_radish")==1,"real raw crop + herb craft chain")
    _check(game.travel_to("village"),"return village market with processed goods")
    var cabbage:=_row(game.market_contracts(),"cabbage_crate")
    var pickled:=_row(game.market_contracts(),"pickled_radish_single")
    _check(cabbage.available and game.deliver_market_contract(cabbage.contract_id),"real cabbage contract without changing cabbage fixed price")
    _check(pickled.available and game.deliver_market_contract(pickled.contract_id),"processed order unlocked by genuine reputation")
    _check(game.market.reputation>=5 and game.market.total_contracts==3 and game.travel_to("home"),"three natural deliveries, independent reputation")
    var sold:=0
    var harvested:=0
    var days_ok:=true
    var price_changed:=false
    # Daily farm routine: harvest, visit village, deliver available orders, sell
    # surplus, buy same-season seed, plant and water, sleep. No grants/injections.
    while game.day<=112:
        var date:int=game.day
        for index in game.fields.size():
            if game.field_info(index).stage=="mature":
                if game.harvest(index):harvested+=1
        if not game.travel_to("village"):days_ok=false;break
        for order in game.market_contracts():
            if order.available:game.deliver_market_contract(order.contract_id)
        for p in game.market_preview():
            var qty:int=game.item_count(p.id)
            if qty>0:
                var previous:int=game.market_price(p.id)
                if game.shop_sell(p.id,qty):
                    sold+=qty
                    if game.market_price(p.id)!=previous:days_ok=false
        var seed_id:="radish_seed"
        var season:String=game.current_season()
        if season=="summer":seed_id="rice_seed"
        elif season=="winter":seed_id="tea_seed"
        if game.season_day()>24:seed_id="tea_seed"
        var open_plots:=0
        for index in game.fields.size():
            if index<4 and game.field_info(index).stage in ["wild","tilled"]:open_plots+=1
        var need:=maxi(0,open_plots-game.item_count(seed_id))
        var unit:int=game.shop_price(seed_id,true)
        if need>0 and game.coins>=unit:game.shop_buy(seed_id,mini(need,int(game.coins/unit)))
        if not game.travel_to("home"):days_ok=false;break
        if game.item_count(seed_id)>0:
            game.assign_seed(seed_id)
            for index in range(4):
                if game.fields[index].stage=="tilled" and game.item_count(seed_id)>0:game.use_field(index)
        game.drink_water()
        if game.hunger<=25:game.emergency_meal()
        if not _water_fields():days_ok=false;break
        var old_price:int=game.market_price("radish")
        if not game.sleep_day() or game.day!=date+1:days_ok=false;break
        price_changed=price_changed or game.market_price("radish")!=old_price
        if not MarketV12.validate(game.market_cfg,_normalize(game.market),game.day):days_ok=false;break
        if date==30:
            _check(game.coins>=0 and harvested>10 and sold>10 and game.market.history.radish.size()==14,"natural 30-day checkpoint, cross-season balance and bounded history")
    _check(days_ok and game.day==113 and harvested>50 and sold>50 and game.coins>=0,"112-day natural farming/trading stress, no coin/items injected")
    _check(price_changed and game.market.total_contracts>=3 and game.market.history.radish.size()==14,"actual price updates + rolling history after 112 days")
    var saved:Variant=_normalize(game._state(game.player_position))
    _check(game.save_game() and game.load_game() and _normalize(game._state(game.player_position))==saved,"new market save reload exact")
    print("NATURAL 112 DAYS harvested plots=",harvested," sold=",sold," coins=",game.coins," reputation=",game.market.reputation," completed=",game.market.total_contracts)
func _fixture()->void:
    game.new_game(true)
    game.travel_to("village")
    var before:Variant=_normalize(game._state(game.player_position))
    _check(not game.deliver_market_contract("invalid") and before==_normalize(game._state(game.player_position)),"invalid ID atomic")
    var order:=_row(game.market_contracts(),"radish_basket")
    _check(not order.available and not game.deliver_market_contract(order.contract_id),"missing stock atomic")
    game.add_item("radish",2) # explicit edge fixture, separate from natural campaign
    game.coins=100000000
    before=_normalize(game._state(game.player_position))
    _check(not game.deliver_market_contract(order.contract_id) and before==_normalize(game._state(game.player_position)),"coin-cap delivery rejection preserves stock/rep")
    game.coins=100
    game.travel_to("home")
    before=_normalize(game._state(game.player_position))
    _check(not game.deliver_market_contract(order.contract_id) and before==_normalize(game._state(game.player_position)),"wrong map rejection no mutation")
    # Capacity edge fixture: a completely full backpack must not lose the
    # delivery or invent items. Coin-only payout needs no free item slot.
    game.new_game(true)
    game.travel_to("village")
    game.add_item("radish",1)
    for i in game.inventory.size():
        if game.inventory[i]["id"]=="":game.inventory[i]={"id":"wood","count":99}
    order=_row(game.market_contracts(),"radish_basket")
    before=_normalize(game._state(game.player_position))
    _check(not game.deliver_market_contract(order.contract_id) and before==_normalize(game._state(game.player_position)),"full bag and insufficient order atomic")
    _check(game.add_item("radish",1),"existing stack can complete full-bag order")
    var old_money:int=game.coins
    var old_wood:int=game.item_count("wood")
    _check(game.deliver_market_contract(order.contract_id) and game.item_count("radish")==0 and game.item_count("wood")==old_wood and game.coins==old_money+int(order.payout),"full-bag valid delivery removes only requested goods, exact coin payout")
func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://v12-market-%d.save"%OS.get_process_id()
    _policy()
    _natural()
    _fixture()
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
    print("V1.2 MARKET ",count-failures,"/",count)
    quit(0 if failures==0 else 1)
