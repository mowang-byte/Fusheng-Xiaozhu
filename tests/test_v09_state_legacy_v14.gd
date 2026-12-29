extends SceneTree
## V1.4 fixture: intentional schema13 and expanded building catalog; prior tests retained.
## V1.3 fixture: intentional schema13, catalog/relationship expansion; old test retained.
## V1.2 regression: intentional schema13 and catalog expansion only; retained V1.1 test.
## V1.1 regression fixture: preserve prior new-game start explicitly (legacy=true); schema13 envelope only. Original test retained.
## Godot 4.8 headless: --path . --script res://tests/test_v09_state.gd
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
func _to_shrine()->bool:return game.travel_to("forest") and game.travel_to("estate") and game.travel_to("shrine")
func _return_village()->bool:return game.travel_to("estate") and game.travel_to("forest") and game.travel_to("village")
func _setup_ch1()->bool:
    return game.harvest(0) and game.sell("cabbage") and game.gather("stone") and game.travel_to("village") and not game.talk_to("lin").is_empty()
func _quest_lu()->bool:
    return game.accept_quest("q_lu_wood") and game.complete_quest("q_lu_wood")
func _fill_empty_slots()->void:
    for i in game.inventory.size():
        if game.inventory[i]["id"]=="":game.inventory[i]={"id":"stone","count":99}
func _run()->void:
    game=root.get_node_or_null("Game")
    if game==null:quit(2);return
    original_path=game.save_path
    game.save_path="user://v09-state-isolated-%d.save"%OS.get_process_id()
    _cleanup();game.new_game(true)
    _check(game.story=={"chapter":0,"choices":{},"seen":[],"encounters":{},"visited_shrine":false},"new story exact default state")
    var st:Dictionary=game.story_status()
    _check(st["current_id"]=="returning" and st["chapter_total"]==3 and not st["requirements_met"] and st["choices"].size()==2,"chapter one visible in journal with real gate")
    var snap:=_state()
    game.story_chapter_status();game.encounter_status("spring_water");game.story_choices()
    _check(_state()==snap,"all story/encounter/log status reads do not mutate")
    _check(not game.choose_story("root_farmer") and not game.resolve_encounter("spring_water") and not game.travel_to("shrine") and _state()==snap,"wrong location denied; shrine not adjacent to home")
    _check(game.travel_to("village"),"village route preserved")
    snap=_state()
    _check(not game.choose_story("root_farmer") and _state()==snap,"correct location without real prerequisites denied")
    game.travel_to("home")
    _check(_setup_ch1() and game.story_status()["requirements_met"],"actual harvested cabbage sale + stone gather + NPC talk unlock chapter1")
    _check(game.first_sale_rewarded and game.coins==400 and game.npc_relations["lin"]==1,"prerequisites actual old actions")
    # Full-pack and wrong-choice atomic tests. Retain and restore original fixture inventory.
    var bag:Array=game.inventory.duplicate(true)
    _fill_empty_slots()
    for i in game.inventory.size():
        if game.inventory[i]["id"]=="cabbage_seed":game.inventory[i]["count"]=99
    snap=_state()
    _check(not game.story_status()["choices"][0]["can_choose"] and not game.choose_story("root_farmer") and _state()==snap,"chapter reward capacity failure no coin/state loss")
    game.inventory.assign(bag)
    snap=_state()
    _check(not game.choose_story("neighbors") and not game.choose_story("invalid") and _state()==snap,"future/unknown choice rejected")
    game.set_frozen(true)
    _check(game.choose_story("root_farmer") and game.story["chapter"]==1 and game.coins==420 and game.item_count("cabbage_seed")==8 and game.story["choices"]["returning"]=="root_farmer" and game.story["seen"]==["returning"],"chapter1 actual chosen reward in frozen dialog")
    snap=_state()
    _check(not game.choose_story("explore_road") and _state()==snap,"completed branch cannot repeat or switch")
    _check(game.story_status()["current_id"]=="village" and not game.story_status()["requirements_met"],"next chapter available only after prior progression")
    _check(_quest_lu() and game.quest_states["q_lu_wood"]=="complete","complete real wood/stone NPC commission")
    snap=_state()
    _check(not game.choose_story("neighbors") and _state()==snap,"commission alone without shop/10 relation insufficient")
    game.set_frozen(false);game.travel_to("shop")
    _check(game.open_business() and game.business["owned"],"buy original business to satisfy chapter2")
    snap=_state()
    _check(not game.choose_story("neighbors") and _state()==snap,"chapter2 reward not collectable at shop")
    game.travel_to("village");game.set_frozen(true)
    var coins:int=game.coins;var relations:Dictionary=game.npc_relations.duplicate()
    _check(game.story_status()["requirements_met"] and game.choose_story("neighbors") and game.story["chapter"]==2 and game.coins==coins+35,"chapter2 neighbor branch actual reward")
    var relation_ok:=true
    for id in game.OLD_NPC_IDS:relation_ok=relation_ok and game.npc_relations[id]==mini(100,int(relations[id])+3)
    _check(relation_ok and game.story["choices"]["village"]=="neighbors","neighbors boosts all NPC relations")
    game.set_frozen(false)
    snap=_state()
    _check(not game.choose_story("repair_ferry") and _state()==snap,"chapter3 cannot claim in village")
    _check(_to_shrine() and game.current_map=="shrine" and game.player_position==Vector2(80,289) and game.story["visited_shrine"],"actual estate-shrine adjacency sets visit flag")
    snap=_state()
    _check(not game.travel_to("forest") and not game.travel_to("home") and not game.travel_to("shrine") and _state()==snap,"shrine only adjacent to estate")
    _check(not game.story_status()["requirements_met"] and not game.choose_story("repair_ferry") and _state()==snap,"arrival alone does not bypass estate ownership")
    # Morning encounter time window and all-or-nothing healing/item reward.
    game.minute=359;game.thirst=90;game.stamina=85
    snap=_state()
    _check(not game.encounter_status("spring_water")["in_time_window"] and not game.resolve_encounter("spring_water") and _state()==snap,"05:59 too early")
    game.minute=720;snap=_state()
    _check(not game.resolve_encounter("spring_water") and _state()==snap,"12:00 closes spring encounter")
    game.minute=719
    _check(game.encounter_status("spring_water")["in_time_window"],"11:59 last spring minute permitted")
    game.minute=360
    bag=game.inventory.duplicate(true);_fill_empty_slots()
    snap=_state()
    _check(not game.encounter_status("spring_water")["can_resolve"] and not game.resolve_encounter("spring_water") and _state()==snap,"full pack blocks healing and herb together")
    game.inventory.assign(bag);game.set_frozen(true)
    _check(game.encounter_status("spring_water")["can_resolve"] and game.resolve_encounter("spring_water") and game.thirst==100 and game.stamina==100 and game.item_count("herb")==1 and game.story["encounters"]["spring_water"],"06:00 springs heal capped and grant herb once in modal")
    snap=_state()
    _check(not game.resolve_encounter("spring_water") and _state()==snap and game.encounter_status("spring_water")["claimed"],"spring complete text remains and no duplicate")
    game.set_frozen(false)
    # Noon encounter, quest gate and relation reward.
    game.minute=719;snap=_state()
    _check(not game.resolve_encounter("forgotten_letter") and _state()==snap,"11:59 letter not open")
    game.minute=1079
    _check(game.encounter_status("forgotten_letter")["in_time_window"],"17:59 last letter minute permitted")
    game.minute=720
    coins=game.coins;relations=game.npc_relations.duplicate()
    _check(game.resolve_encounter("forgotten_letter") and game.coins==coins+25,"12:00 letter grants 25 copper")
    relation_ok=true
    for id in game.OLD_NPC_IDS:relation_ok=relation_ok and game.npc_relations[id]==mini(100,int(relations[id])+2)
    _check(relation_ok and game.story["encounters"]["forgotten_letter"],"letter all residents +2")
    snap=_state()
    _check(not game.resolve_encounter("forgotten_letter") and _state()==snap,"letter one-time")
    # Evening traveler with real bun cost and reward capacity.
    game.minute=1079;snap=_state()
    _check(not game.resolve_encounter("traveler") and _state()==snap,"17:59 traveler unavailable")
    game.minute=1439
    _check(game.encounter_status("traveler")["in_time_window"],"23:59 last traveler minute permitted")
    game.minute=0
    _check(not game.encounter_status("traveler")["in_time_window"],"00:00 traveler closed")
    game.minute=1080
    game.remove_item("bun",game.item_count("bun"));snap=_state()
    _check(not game.resolve_encounter("traveler") and _state()==snap,"traveler missing bun no coins or gift")
    game.add_item("bun",2);bag=game.inventory.duplicate(true);_fill_empty_slots();snap=_state()
    _check(not game.resolve_encounter("traveler") and _state()==snap,"full backpack with partially consumed bun stack blocks all rewards")
    # Consume one bun from fixture to leave stack of one. Its removal frees slot.
    game.remove_item("bun",1);coins=game.coins
    _check(game.resolve_encounter("traveler") and game.item_count("bun")==0 and game.item_count("spirit_herb")==1 and game.coins==coins+30,"18:00 traveler uses freed bun slot for herb, exact reward")
    snap=_state()
    _check(not game.resolve_encounter("traveler") and _state()==snap and game.story["encounters"].size()==3,"all three encounter claims unique")
    # Remove test stone filler; actual progression gathers new resources and buys
    # materials legitimately. First journey here before ownership didn't suffice.
    game.remove_item("stone",game.item_count("stone"))
    _check(_return_village() and game.player_position==Vector2(596,235),"shrine returns estate then forest/village")
    game.shop_buy("wood",5)
    game.travel_to("home")
    # Stone node has been consumed earlier, use two natural daily resets.
    game.sleep_day();game.gather("stone");game.sleep_day();game.gather("stone")
    _check(game.item_count("wood")>=5 and game.item_count("stone")>=4,"actual shop purchase and new-day stone gathering supplies estate")
    game.travel_to("village");game.travel_to("forest");game.travel_to("estate")
    _check(game.buy_estate() and game.estate["level"]==1,"buy estate through real previous gameplay")
    _check(game.travel_to("shrine") and game.story_status()["requirements_met"],"chapter3 now genuinely unlocked")
    game.set_frozen(true)
    coins=game.coins
    _check(game.choose_story("repair_ferry") and game.story["chapter"]==3 and game.coins==coins+80 and game.item_count("plank")==3 and game.story["choices"]["shrine"]=="repair_ferry","ending repair ferry material reward")
    st=game.story_status()
    _check(st["complete"] and st["choices"].is_empty() and st["completed_choices"].size()==3 and st["description"]==game.story_config["chapters"][2]["choices"][0]["ending"],"completed journal shows three choices and ending")
    _check(st["completed_choices"][2]["choice_name"]=="重修古渡" and not str(st["completed_choices"][2]["ending"]).is_empty(),"ending stored distinct record")
    snap=_state()
    _check(not game.choose_story("protect_mountains") and _state()==snap,"alternate ending cannot overwrite completed ending")
    game.set_frozen(false)
    game.player_position=Vector2(240,260);snap=_state()
    _check(game.save_game() and game._read_json(game.save_path)["version"]==13,"save story schema13")
    game.new_game(true)
    _check(game.load_game() and _state()==snap and game.story_status()["complete"] and game.encounter_status("traveler")["claimed"],"exact completed story/choices/encounter persistent")
    var invalid:=snap.duplicate(true);invalid["story"]["seen"]=["shrine","village","returning"]
    _check(not game._validate(invalid),"schema rejects out-of-order chapter seen")
    invalid=snap.duplicate(true);invalid["story"]["choices"]["returning"]="neighbors"
    _check(not game._validate(invalid),"schema rejects choice not in chapter")
    invalid=snap.duplicate(true);invalid["story"]["visited_shrine"]=false
    _check(not game._validate(invalid),"schema rejects completed/encounter without shrine visit")
    invalid=snap.duplicate(true);invalid["first_sale_rewarded"]=false
    _check(not game._validate(invalid),"schema rejects impossible historical chapter gate")
    # Other path: complete all alternate branches via real relation gate without buying shop.
    game.new_game(true)
    game.travel_to("village");_to_shrine()
    game.minute=800;snap=_state()
    _check(not game.resolve_encounter("forgotten_letter") and _state()==snap,"letter cannot bypass chapter1")
    game.minute=1200;snap=_state()
    _check(not game.resolve_encounter("traveler") and _state()==snap,"traveler cannot bypass chapter2")
    _return_village();game.travel_to("home")
    _check(_setup_ch1() and game.choose_story("explore_road") and game.item_count("wood")==6,"alternate chapter1 wood branch")
    _check(_quest_lu(),"alternate real commission")
    # Lin receives a liked cabbage and one conversation each day until relation10.
    game.travel_to("home");game.harvest(1);game.travel_to("village")
    game.gift_to("lin","cabbage")
    game.travel_to("home");game.sleep_day();game.harvest(2);game.gather("stone");game.travel_to("village")
    game.talk_to("lin");game.gift_to("lin","cabbage")
    _check(game.npc_relations["lin"]>=10 and not game.business["owned"] and game.story_status()["requirements_met"],"real daily gift/talk unlocks chapter2 via alternate relation gate")
    coins=game.coins
    _check(game.choose_story("prosperity") and game.story["chapter"]==2 and game.item_count("plank")==2 and game.coins==coins+35,"alternate chapter2 plank reward")
    game.travel_to("home");game.chop_wood();game.sleep_day();game.gather("stone")
    game.travel_to("village");game.travel_to("forest");game.travel_to("estate")
    _check(game.buy_estate(),"alternate path naturally acquires estate")
    game.travel_to("shrine")
    coins=game.coins
    _check(game.choose_story("protect_mountains") and game.story_status()["complete"] and game.story["choices"]["shrine"]=="protect_mountains" and game.item_count("herb")==3 and game.coins==coins+80,"alternate final branch grants herbs, independent ending")
    _check(game.story_status()["description"].contains("守护山川") and game.story_choices()[2]["choice_name"]=="守护山川","alternate ending distinct story text")
    _cleanup();game.save_path=original_path
    print("RESULT ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
