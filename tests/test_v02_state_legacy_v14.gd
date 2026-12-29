extends SceneTree
## V1.4 fixture: intentional schema13 and expanded building catalog; prior tests retained.
## V1.3 fixture: intentional schema13, catalog/relationship expansion; old test retained.
## V1.2 regression: intentional schema13 and catalog expansion only; retained V1.1 test.
## V1.1 regression fixture: preserve prior new-game start explicitly (legacy=true); schema13 envelope only. Original test retained.
## Godot headless: --path . --script res://tests/test_v02_state_regression_v9.gd
## V0.2 regression; only planned craft count 4→9 and envelope 2→9 updated.
var game: Node
var checks:=0
var failures:=0
var original_path: String
func _initialize() -> void:
    call_deferred("_run")
func _check(ok: bool,label: String) -> void:
    checks+=1
    if ok: print("PASS ",label)
    else:
        failures+=1
        printerr("FAIL ",label)
func _cleanup() -> void:
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        var p: String=game.save_path+suffix
        if FileAccess.file_exists(p):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
func _snapshot() -> Dictionary:
    return game._state(game.player_position).duplicate(true)
func _run() -> void:
    game=root.get_node_or_null("Game")
    if game==null: quit(2);return
    original_path=game.save_path
    game.save_path="user://v02-state-isolated-%d.save"%OS.get_process_id()
    _cleanup()
    game.new_game(true)
    _check(game.thirst==100 and game.gathered.size()==5 and game.gathered.values().count(false)==5,"new game water and all daily flags")
    _check(game.recipe_list("craft").size()==10 and game.recipe_list("cook").size()==9,"ten crafting and nine cooking recipes")
    game.advance_minutes(60)
    _check(game.hunger==77 and game.thirst==96 and game.health==100,"one hour hunger -3, thirst -4, healthy")
    game.thirst=60
    _check(game.drink_water() and game.thirst==95 and game.water==0,"drink +35 without affecting watering can")
    _check(game.drink_water() and game.thirst==100,"drink caps at 100")
    var snap:=_snapshot()
    _check(not game.drink_water() and _snapshot()==snap,"full hydration drink does not change state")
    game.set_frozen(true)
    game.thirst=40
    snap=_snapshot()
    _check(not game.drink_water() and not game.gather("herb") and _snapshot()==snap,"modal freezes drink and gather")
    game.advance_minutes(120)
    _check(_snapshot()==snap,"modal freezes hunger/thirst/health/time")
    game.set_frozen(false)
    for id in ["herb","fiber","berry","stone"]:
        var expected_cost:=3 if id=="stone" else 2
        var old_energy: int=game.stamina
        _check(game.gather(id) and game.item_count(id)==2 and game.gathered[id] and game.stamina==old_energy-expected_cost,"gather "+id+" gives two and exact stamina")
        snap=_snapshot()
        _check(not game.gather(id) and _snapshot()==snap,"duplicate "+id+" is atomic failure")
    snap=_snapshot()
    _check(not game.gather("fishing") and _snapshot()==snap,"fishing requires crafted rod")
    _check(not game.gather("invalid") and _snapshot()==snap,"unknown resource does not consume")
    game.set_frozen(true)
    var energy_before: int=game.stamina
    _check(game.can_craft("firewood") and game.craft("firewood") and game.item_count("wood")==2 and game.item_count("firewood")==2 and game.stamina==energy_before-2,"craft while modal: firewood transaction")
    _check(game.craft("rope") and game.item_count("rope")==1 and game.item_count("fiber")==0,"rope consumes both fiber")
    _check(game.craft("fishing_rod") and game.item_count("wood")==0 and game.item_count("rope")==0 and game.item_count("fishing_rod")==1,"rod consumes wood and rope, unique output")
    snap=_snapshot()
    _check(not game.craft("fishing_rod") and _snapshot()==snap,"repeat rod without resources no loss")
    game.set_frozen(false)
    energy_before=game.stamina
    _check(game.gather("fishing") and game.item_count("fish")==2 and game.stamina==energy_before-4 and game.gathered["fishing"],"fish only with rod and costs four")
    snap=_snapshot()
    _check(not game.gather("fishing") and _snapshot()==snap,"fishing only once daily")
    game.set_frozen(true)
    _check(game.craft("grilled_fish") and game.item_count("fish")==1 and game.item_count("firewood")==1 and game.item_count("grilled_fish")==1,"cook grilled fish")
    game.hunger=70;game.stamina=95
    _check(game.consume("grilled_fish") and game.hunger==100 and game.stamina==100 and game.item_count("grilled_fish")==0,"grilled fish restore capped during bag modal")
    snap=_snapshot()
    _check(not game.consume("fish") and _snapshot()==snap,"cannot eat raw fish")
    _check(game.craft("berry_dish") and game.item_count("berry")==0 and game.item_count("firewood")==0 and game.item_count("berry_dish")==1,"cook berry dish")
    game.hunger=30;game.stamina=30
    _check(game.consume("berry_dish") and game.hunger==50 and game.stamina==35,"berry dish restores exactly")
    game.set_frozen(false)
    _check(game.sleep_day() and game.day==4 and game.gathered.values().count(false)==5,"sleep resets all daily resource flags")
    _check(game.gather("fiber") and game.gather("fishing") and game.item_count("fish")==2,"after sleep fiber and fishing restored")
    _check(game.craft("herbal_wrap") and game.item_count("herb")==1 and game.item_count("fiber")==1,"herbal wrap recipe")
    game.health=90
    _check(game.consume("herbal_wrap") and game.health==100 and game.item_count("herbal_wrap")==0,"herbal wrap heals capped")
    _check(game.harvest(0) and game.chop_wood() and game.craft("firewood") and game.craft("veggie_soup"),"soup from gathered herb, cabbage, firewood")
    game.hunger=25;game.thirst=90
    _check(game.consume("veggie_soup") and game.hunger==55 and game.thirst==100,"soup restores hunger and water")
    game.hunger=5;game.thirst=5
    _check(game.gather("berry") and game.consume("berry") and game.hunger==15 and game.thirst==10,"berry raw food and water")
    game.hunger=100;game.thirst=100;snap=_snapshot()
    _check(not game.consume("berry") and _snapshot()==snap,"fully satisfied food not wasted")
    # Zero condition doubles cost exactly once, not per attribute.
    game.hunger=0;game.thirst=0;game.stamina=4
    _check(game.gather("herb") and game.stamina==0,"hunger AND thirst zero doubles, not quadruples")
    snap=_snapshot()
    _check(not game.gather("stone") and _snapshot()==snap,"zero stamina gathering no loss")
    # Unique rod validation with all materials present.
    game.stamina=100;game.hunger=50;game.thirst=50
    game.add_item("wood",2);game.add_item("rope",1);snap=_snapshot()
    _check(not game.can_craft("fishing_rod") and not game.craft("fishing_rod") and _snapshot()==snap,"duplicate rod rejected with full ingredients")
    # Full pack: consumption must free a slot before capacity calculation.
    game.new_game(true)
    for i in game.inventory.size():
        if game.inventory[i]["id"]=="":
            game.inventory[i]={"id":"stone","count":99}
    snap=_snapshot()
    _check(not game.gather("herb") and _snapshot()==snap,"full bag gather preserves node and energy")
    _check(not game.can_craft("firewood") and not game.craft("firewood") and _snapshot()==snap,"full bag craft fails atomically if output slot unavailable")
    game.inventory[4]["count"]=1
    _check(game.can_craft("firewood") and game.craft("firewood") and game.item_count("wood")==0 and game.item_count("firewood")==2,"consumed ingredient slot can hold crafted output")
    game.stamina=1;snap=_snapshot()
    _check(not game.can_craft("firewood") and not game.craft("firewood") and _snapshot()==snap,"insufficient material/stamina does not change state")
    game.new_game(true);game.stamina=1;snap=_snapshot()
    _check(not game.craft("firewood") and _snapshot()==snap,"adequate ingredients but low stamina preserves inventory")
    game.stamina=4;game.thirst=0;game.hunger=80
    _check(game.craft("firewood") and game.stamina==0,"thirst only doubles crafting stamina cost")
    # Hour damage evaluates newly exhausted meters and stops at faint.
    game.new_game(true)
    game.hunger=2;game.thirst=100;game.health=90
    game.advance_minutes(60)
    _check(game.hunger==0 and game.thirst==96 and game.health==85,"empty hunger damages health by 5")
    game.hunger=100;game.thirst=1
    game.advance_minutes(60)
    _check(game.thirst==0 and game.health==80,"empty water damages health by 5")
    game.hunger=0;game.thirst=0
    game.advance_minutes(60)
    _check(game.health==70,"both exhausted damage 10")
    game.health=5
    var old_day:int=game.day
    var owned:Array=game.inventory.duplicate(true)
    game.advance_minutes(1440)
    _check(game.day==old_day+1 and game.minute==360 and game.health>=50 and game.hunger==40 and game.thirst==40 and game.stamina==100,"faint settles exactly once even huge time step")
    _check(game.inventory==owned and game.has_save(),"faint never loses items, autosaves")
    game.advance_minutes(10)
    _check(game.day==old_day+1,"faint does not repeat next tick")
    game.health=85;game.hunger=10;game.thirst=5
    _check(game.sleep_day() and game.health==95 and game.hunger==40 and game.thirst==40,"normal sleep heals ten plus minima")
    game.health=98
    _check(game.sleep_day() and game.health==100,"normal sleep health capped")
    _check(game._state(game.player_position)["version"]==13,"v13 envelope (intended upgrade)")
    game.minute=1430;game.health=5;game.hunger=0;game.thirst=0
    old_day=game.day
    game.advance_minutes(10)
    _check(game.day==old_day+1 and game.minute==360 and game.health==50,"faint at midnight does not double settle")
    _cleanup()
    game.save_path=original_path
    print("RESULT ", checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
