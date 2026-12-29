extends SceneTree
## Real Game natural campaign (no injected resources/day/story) plus explicitly
## segregated full-layout/atomic fixture. User data never touched.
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
func _claim_goals()->void:
    for row in game.progression_status()["objectives"]:
        if row["can_claim"]:game.claim_goal(row["id"])
func _farm()->void:
    game.drink_water();game.chop_wood()
    for id in ["stone","fiber","herb","berry"]:game.gather(id)
    while game.hunger<80 and game.item_count("berry")>0:game.consume("berry")
    for i in range(8):
        var info:Dictionary=game.field_info(i)
        if info["stage"]=="mature":
            var id:String=info["harvest_id"]
            if game.harvest(i):game.sell(id,game.item_count(id))
    _claim_goals()
    if game.progression_status()["next_repair"]["can_repair"]:game.repair_home()
    for i in range(8):
        var info:Dictionary=game.field_info(i)
        if info["stage"]=="wild":
            game.select_slot(0);game.use_field(i)
        if game.fields[i]["stage"]!="tilled":continue
        var seed:String="cabbage_seed" if i<2 else ("radish_seed" if game.current_season() in ["spring","autumn"] else "tea_seed")
        if game.item_count(seed)==0 and game.coins>=int(game.item_price(seed,true))+3:game.buy(seed)
        if game.item_count(seed)>0 and game.assign_seed(seed):game.use_field(i)
    for i in range(8):
        var info:Dictionary=game.field_info(i)
        if info["stage"] in ["seed","seedling"] and info["can_grow"] and not info["watered"]:
            if game.water<int(info["water_cost"]):game.fill_water()
            game.select_slot(2);game.use_field(i)
    _claim_goals()
    game.advance_minutes(480)
    game.drink_water()
    if game.hunger<=25:game.emergency_meal()
    if game.hunger<60 and game.item_count("bun")>0:game.consume("bun")
func _build(kind:String,x:int,y:int)->String:return game.place_build(kind,Vector2i(x,y))
func _natural()->void:
    game.new_game()
    var expanded_day:=0
    for round in range(60):
        _farm()
        if game.day>=12 and game.progression["home_level"]>=2 and game.coins>=420 and game.item_count("wood")>=8 and game.item_count("stone")>=6:
            game.travel_to("yard")
            if game.expand_garden():expanded_day=game.day;break
            game.travel_to("home")
        game.sleep_day()
    _check(expanded_day>=12 and expanded_day<=60 and game.garden_expanded() and game.story["chapter"]==0 and not game.business["owned"] and game.estate["level"]==0,"actual fresh farming income purchases east expansion, no injection/commerce/story requirement")
    if expanded_day==0:return
    print("NATURAL EXPANSION DAY ",expanded_day," remaining cash ",game.coins," wood ",game.item_count("wood")," stone ",game.item_count("stone"))
    while game.item_count("wood")<2 or game.item_count("stone")<10:
        game.travel_to("home");game.sleep_day();_farm();game.travel_to("yard")
    var layout:Array=[["moon_gate",20,2],["pebble_path",20,3],["pebble_path",21,3],["stone_lantern",22,3],["stepping_stone",21,4]]
    var built_ok:=true
    for part in layout:
        if _build(part[0],part[1],part[2]).is_empty():built_ok=false
    _check(built_ok and game.garden_theme_status("moon_path")["qualifies"],"natural resources actually build qualifying moon path in expanded land")
    print("NATURAL THEME DAY ",game.day)
    if built_ok and game.garden_theme_status("moon_path")["qualifies"]:
        _check(game.claim_garden_theme("moon_path") and not game.claim_garden_theme("moon_path"),"natural one-time theme reward")
        _check(game.invite_garden_visitor("moon_path"),"natural earned layout invites next-day visitor")
        game.travel_to("home");game.sleep_day();game.travel_to("yard");game.advance_minutes(180)
        _check(game.garden_visitor_status()["present"] and game.claim_garden_visitor(),"actual next-day natural visitor reward")
    var expected:=_state()
    _check(game.save_game(),"natural expanded yard save")
    game.new_game()
    _check(game.load_game() and _state()==expected,"natural expansion and real layout exact reload")
func _spatial()->void:
    game.new_game(true)
    var snap:=_state()
    _check(not game.expand_garden() and _state()==snap,"expansion wrong map denied atomically")
    game.travel_to("yard")
    for id in ["wood","stone","fiber","herb","lotus_root","river_reed","plank"]:game.add_item(id,95)
    snap=_state()
    _check(not game.expand_garden() and _state()==snap,"expansion before day12 denied")
    _check(_build("pebble_path",20,2).is_empty(),"east cell before expansion denied")
    while game.day<12:game.sleep_day()
    snap=_state()
    _check(not game.expand_garden() and _state()==snap,"real expansion unaffordable despite materials/day gate")
    # Explicit fixture only for coverage: funds sufficient all building cases.
    game.coins=1000
    var before:int=game.coins
    var wood:int=game.item_count("wood")
    var stone:int=game.item_count("stone")
    _check(game.expand_garden() and game.coins==before-420 and game.item_count("wood")==wood-8 and game.item_count("stone")==stone-6,"paid expansion exact cost and persisted expanded flag")
    snap=_state()
    _check(not game.expand_garden() and _state()==snap,"expansion cannot repeat or take more money")
    for cell in [Vector2i(19,2),Vector2i(20,6),Vector2i(20,12),Vector2i(34,2),Vector2i(20,18)]:
        _check(game.place_build("stone_lantern",cell).is_empty() and _state()==snap,"protected or out-of-range east cell "+str(cell))
    _check(_build("viewing_pavilion",20,5).is_empty() and _build("viewing_pavilion",20,11).is_empty(),"multi-cell footprint cannot cross reserved rows")
    _check(_build("tea_table",17,2).is_empty(),"footprint cannot bridge connector")
    var layout:Array=[
        ["moon_gate",20,2],["pebble_path",20,3],["pebble_path",21,3],["stone_lantern",22,3],["stepping_stone",21,4],
        ["tea_table",24,2],["bamboo_lattice",24,3],["bamboo_screen",25,3],["bench",26,2],["flower_pot",26,3],["pebble_path",24,4],
        ["viewing_pavilion",20,7],["lotus_basin",22,7],["stepping_stone",20,9],["stepping_stone",21,9],["flower_pot",22,9],["pebble_path",23,9],
        ["garden_rock",26,7],["flower_bed",27,7],["pebble_path",26,8],["willow_planter",27,8],["stone_lantern",28,8],
        ["hanging_lantern",20,13],["garden_arch",21,13],["hanging_lantern",23,13],["pebble_path",20,14],["pebble_path",21,14],["pebble_path",22,14],["pebble_path",23,14],
        ["garden_arch",26,13],["bamboo_screen",26,14],["bamboo_lattice",27,14],["rug",28,13],["flower_pot",29,13],["bench",28,14],["stepping_stone",29,14],["pebble_path",30,13]]
    var ids:Array[String]=[]
    for part in layout:
        var id:=_build(part[0],part[1],part[2])
        ids.append(id)
        if id.is_empty():print("PLACEMENT FAILED ",part," ",game.build_error(part[0],Vector2i(part[1],part[2])))
    _check(ids.all(func(id):return not id.is_empty()),"real six layout clusters placed")
    var actual_bag:Array=game.inventory.duplicate(true)
    for i in game.inventory.size():
        if game.inventory[i]["id"]=="":game.inventory[i]={"id":"wood","count":99}
        elif game.inventory[i]["id"] in ["stone","fiber"]:game.inventory[i]["count"]=99
    snap=_state()
    _check(game.garden_theme_status("moon_path")["qualifies"] and not game.claim_garden_theme("moon_path") and _state()==snap,"full bag theme reward cannot consume one-time entitlement")
    game.inventory.assign(actual_bag)
    for row in game.garden_themes():
        print("THEME ",row["id"]," ",row["qualifies"]," ",row["condition_lines"])
        _check(row["qualifies"],"spatial theme qualifies "+str(row["id"]))
        if row["qualifies"]:_check(game.claim_garden_theme(row["id"]) and not game.claim_garden_theme(row["id"]),"one-time real reward "+str(row["id"]))
    var summary:Dictionary=game.garden_summary()
    _check(summary["qualified_count"]>=6 and summary["claimed_count"]>=6,"all six themes truly evaluated and claimed")
    _check(game.invite_garden_visitor("moon_path") and not game.invite_garden_visitor("moon_path"),"invite actual qualifying theme at most once rolling seven days")
    _check(not game.garden_visitor_status()["present"] and not game.claim_garden_visitor(),"no same-day visitor payout")
    game.sleep_day()
    _check(not game.garden_visitor_status()["present"],"next day visitor absent before 09")
    game.advance_minutes(180)
    var visitor:Dictionary=game.garden_visitor_status()
    _check(visitor["present"] and visitor["can_claim"] and game.npc_schedule(visitor["npc_id"])["map"]=="yard","real next-day visitor and relocated NPC during slot")
    game.travel_to("home")
    snap=_state()
    _check(not game.claim_garden_visitor() and _state()==snap,"visitor reward cannot be claimed remotely")
    game.travel_to("yard")
    var guest_bag:Array=game.inventory.duplicate(true)
    for i in game.inventory.size():
        if game.inventory[i]["id"]=="":game.inventory[i]={"id":"wood","count":99}
        elif game.inventory[i]["id"]=="wood":game.inventory[i]["count"]=99
    snap=_state()
    _check(not game.claim_garden_visitor() and _state()==snap,"packed visitor reward remains claimable without mutation")
    game.inventory.assign(guest_bag)
    _check(game.claim_garden_visitor() and not game.claim_garden_visitor(),"visitor reward actual once")
    _check(not game.invite_garden_visitor("tea_retreat"),"rolling weekly invitation cooldown spans themes")
    game.advance_minutes(540)
    _check(not game.garden_visitor_status()["present"] and game.npc_schedule(visitor["npc_id"])["map"]!="yard","visitor departs at 18")
    _check(game.remove_build(ids[0]) and not game.garden_theme_status("moon_path")["qualifies"] and game.garden_theme_status("moon_path")["claimed"],"dismantling loses qualification, not claimed history")
    _check(not _build("moon_gate",20,2).is_empty() and game.garden_theme_status("moon_path")["qualifies"] and not game.claim_garden_theme("moon_path"),"rebuild cannot farm theme reward")
    while game.day<19:game.sleep_day()
    _check(game.invite_garden_visitor("tea_retreat"),"new qualified invitation allowed after exactly rolling seven days")
    _check(game.remove_build(ids[5]),"dismantle qualifying anchor after invitation")
    game.sleep_day();game.advance_minutes(180)
    _check(not game.garden_visitor_status()["present"] and not game.claim_garden_visitor(),"invited theme must still qualify during visit slot")
    _check(not _build("tea_table",24,2).is_empty() and game.garden_visitor_status()["present"] and game.claim_garden_visitor(),"restored layout within visit slot permits single reward")
    game.player_position=Vector2(1000,540) # explicit geometry fixture; actual movement by World tests
    snap=_state()
    _check(game.save_game(),"expanded far-east position saves")
    game.new_game()
    _check(game.load_game() and _state()==snap,"entire garden expanded layout claims visitor exact reload")
    var bad:=snap.duplicate(true);bad["garden"]["expanded"]=false
    _check(not game._validate(bad),"unexpanded state cannot contain east facilities")
    bad=snap.duplicate(true);bad["position"]=[1153,640]
    _check(not game._validate(bad),"outside expanded position rejected")
func _run()->void:
    game=root.get_node("Game");game.save_path="user://v14-core-garden-isolated-%d.save"%OS.get_process_id()
    _cleanup();_natural();_spatial();_cleanup()
    print("RESULT ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
