extends SceneTree
## V1.4 fixture: intentional schema13 and expanded building catalog; prior tests retained.
## V1.3 fixture: intentional schema13, catalog/relationship expansion; old test retained.
## V1.2 regression: intentional schema13 and catalog expansion only; retained V1.1 test.
## V1.1 regression fixture: preserve prior new-game start explicitly (legacy=true); schema13 envelope only. Original test retained.
## Godot headless: --path . --script res://tests/test_v03_state_regression_v9.gd
## V0.3 regression; only planned shop count and envelope version 3→9 updated.
var game: Node
var checks:=0
var failures:=0
var original_path:String
func _initialize() -> void: call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok: print("PASS ",label)
    else: failures+=1;printerr("FAIL ",label)
func _snapshot()->Dictionary: return game._state(game.player_position).duplicate(true)
func _cleanup()->void:
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func _run()->void:
    game=root.get_node_or_null("Game")
    if game==null:quit(2);return
    original_path=game.save_path
    game.save_path="user://v03-state-isolated-%d.save"%OS.get_process_id()
    _cleanup()
    game.new_game(true)
    _check(game.current_map=="home" and game.player_position==Vector2(320,214),"new game home and original start")
    _check(game.npcs.size()==6 and game.npc_relations.values().count(0)==6 and game.quest_states.values().count("available")==3,"six NPCs and three original quests, zero relationships")
    _check(game.shop_items(true).size()==13 and game.shop_items(false).size()==26,"all previous plus V1.2 shop offerings")
    _check(game.shop_price("wood",true)==5 and game.shop_price("wood",false)==3 and game.shop_price("fish",true)==10 and game.shop_price("fish",false)==6,"shop buy above sell price")
    game.harvest(0)
    game.fill_water()
    game.select_slot(2)
    game.use_field(4)
    game.gather("herb")
    game.advance_minutes(60)
    var snap:=_snapshot()
    _check(not game.travel_to("home") and not game.travel_to("outside") and _snapshot()==snap,"invalid and repeated map rejected atomically")
    game.set_frozen(true)
    _check(not game.travel_to("village") and _snapshot()==snap,"modal blocks travel")
    game.set_frozen(false)
    _check(game.travel_to("village") and game.player_position==Vector2(80,289) and game.current_map=="village","travel to village spawn")
    var after:=_snapshot();after["position"]=snap["position"];after["current_map"]=snap["current_map"]
    _check(after==snap,"travel preserves all non-map state including farms/resources/time/inventory")
    game.set_frozen(true)
    for id in ["lin","lu","yue"]:
        _check(not game.talk_to(id).is_empty() and game.npc_relations[id]==1 and game.npc_talked[id],"first conversation +1: "+id)
        snap=_snapshot()
        _check(not game.talk_to(id).is_empty() and _snapshot()==snap,"repeat talk no extra points: "+id)
    snap=_snapshot()
    _check(game.talk_to("none")=="" and not game.gift_to("none","wood") and not game.gift_to("lin","wood") and _snapshot()==snap,"invalid NPC/wrong gift no loss")
    _check(game.gift_to("lin","cabbage") and game.item_count("cabbage")==0 and game.npc_relations["lin"]==5,"lin likes cabbage: consumes one and +4")
    _check(game.gift_to("lu","wood") and game.item_count("wood")==2 and game.npc_relations["lu"]==5,"lu likes wood")
    _check(game.gift_to("yue","herb") and game.item_count("herb")==1 and game.npc_relations["yue"]==5,"yue likes herb")
    snap=_snapshot()
    _check(not game.gift_to("lu","wood") and _snapshot()==snap,"daily gift limit no loss")
    game.set_frozen(false)
    _check(game.travel_to("home") and game.player_position==Vector2(611,123),"return home spawn")
    _check(game.fields[4]["watered"] and game.gathered["herb"] and game.npc_relations["lin"]==5,"home state preserved across both maps")
    _check(game.sleep_day() and game.npc_talked.values().count(false)==6 and game.npc_gifted.values().count(false)==6,"next day resets talk and gift flags")
    _check(game.npc_relations["lin"]==5 and game.npc_relations["lu"]==5,"relationships persist days")
    game.travel_to("village")
    _check(not game.talk_to("lin").is_empty() and game.npc_relations["lin"]==6,"next-day conversation grants relation")
    game.npc_relations["lu"]=99
    _check(game.gift_to("lu","wood") and game.npc_relations["lu"]==100,"relationship cap 100")
    _check(not game.talk_to("lu").is_empty() and game.npc_relations["lu"]==100,"talk cap 100")
    _check(game.quest_for("lin")["id"]=="q_lin_meal" and game.quest_for("none").is_empty(),"NPC quest lookup")
    var qids: Array=["q_lin_meal","q_lu_wood","q_yue_herb"]
    for id in qids:
        snap=_snapshot()
        _check(not game.complete_quest(id) and not game.can_complete_quest(id) and _snapshot()==snap,"must accept before completion: "+id)
        _check(game.accept_quest(id) and game.quest_states[id]=="active","accept "+id)
        snap=_snapshot()
        _check(not game.accept_quest(id) and _snapshot()==snap,"accept not repeated: "+id)
        _check(not game.complete_quest(id) and not game.can_complete_quest(id) and _snapshot()==snap,"missing materials atomic failure: "+id)
    snap=_snapshot()
    _check(not game.accept_quest("missing") and not game.complete_quest("missing") and _snapshot()==snap,"invalid quest does not mutate")
    game.add_item("grilled_fish",1)
    game.add_item("wood",2)
    game.add_item("stone",2)
    game.add_item("herb",1)
    game.set_frozen(true)
    var copper:int=game.coins;var before_relation:int=game.npc_relations["lin"]
    _check(game.complete_quest("q_lin_meal") and game.item_count("grilled_fish")==0 and game.coins==copper+30 and game.npc_relations["lin"]==before_relation+5,"lin quest consumes item and gives exact reward in NPC modal")
    copper=game.coins
    _check(game.complete_quest("q_lu_wood") and game.item_count("wood")==0 and game.item_count("stone")==0 and game.coins==copper+24 and game.npc_relations["lu"]==100,"multi-material quest atomic consumption and capped relation")
    copper=game.coins;before_relation=game.npc_relations["yue"]
    _check(game.complete_quest("q_yue_herb") and game.item_count("herb")==0 and game.coins==copper+20 and game.npc_relations["yue"]==before_relation+5,"yue quest consumes two herbs for 20")
    _check(game.quest_states.values().count("complete")==3,"all three quest completion flags")
    snap=_snapshot()
    _check(not game.complete_quest("q_lin_meal") and not game.accept_quest("q_lin_meal") and _snapshot()==snap,"quest reward cannot repeat")
    game.set_frozen(false)
    _check(game.travel_to("home") and game.sleep_day() and game.quest_states.values().count("complete")==3,"quests persist across map/day")
    game.new_game(true)
    game.harvest(0)
    game.travel_to("village")
    game.set_frozen(true)
    _check(game.shop_sell("cabbage",1) and game.coins==400 and game.first_sale_rewarded,"village first cabbage shares original reward")
    _check(game.shop_buy("wood",2) and game.coins==390 and game.item_count("wood")==5,"shop buy price and material count")
    _check(game.shop_sell("wood",2) and game.coins==396 and game.item_count("wood")==3,"shop sell below buy (no arbitrage)")
    snap=_snapshot()
    _check(not game.shop_buy("stone",1) and not game.shop_sell("bun",1) and not game.shop_buy("wood",0) and not game.shop_buy("wood",100) and not game.shop_sell("wood",-1) and not game.shop_sell("wood",100) and _snapshot()==snap,"invalid shop IDs/qty preserve state")
    _check(not game.shop_sell("wood",99) and _snapshot()==snap,"insufficient stock no charge")
    game.coins=0;snap=_snapshot()
    _check(not game.shop_buy("cabbage_seed",1) and _snapshot()==snap,"insufficient copper no loss")
    game.coins=396;game.set_frozen(false)
    game.travel_to("home");game.harvest(1)
    _check(game.sell("cabbage") and game.coins==408,"subsequent home sale 12 only after shop reward")
    for i in game.inventory.size():
        if game.inventory[i]["id"]=="":
            game.inventory[i]={"id":"stone","count":99}
    snap=_snapshot()
    _check(not game.shop_buy("herb",1) and _snapshot()==snap,"full pack shop buy preserves copper and inventory")
    # New save and reload exact village state.
    game.new_game(true)
    game.travel_to("village")
    game.talk_to("lin");game.gift_to("lu","wood");game.accept_quest("q_yue_herb");game.add_item("herb",2);game.complete_quest("q_yue_herb")
    game.accept_quest("q_lin_meal")
    game.player_position=Vector2(145,265)
    snap=_snapshot()
    _check(game.save_game(),"save version 13 village data")
    game.new_game(true)
    _check(game.load_game() and _snapshot()==snap,"load map, player position, relations, quests and all original state exactly")
    _check(game._read_json(game.save_path)["version"]==13,"serialized version 13")
    _cleanup()
    game.save_path=original_path
    print("RESULT ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
