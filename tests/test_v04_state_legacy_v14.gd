extends SceneTree
## V1.4 fixture: intentional schema13 and expanded building catalog; prior tests retained.
## V1.3 fixture: intentional schema13, catalog/relationship expansion; old test retained.
## V1.2 regression: intentional schema13 and catalog expansion only; retained V1.1 test.
## V1.1 regression fixture: preserve prior new-game start explicitly (legacy=true); schema13 envelope only. Original test retained.
## Godot headless: --path . --script res://tests/test_v04_state_regression_v9.gd
## V0.4 regression; only intended envelope version 4→9 and label updated.
var game: Node
var checks:=0
var failures:=0
var original_path:String
var respawns:Array[Dictionary]=[]
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func _snapshot()->Dictionary:return game._state(game.player_position).duplicate(true)
func _cleanup()->void:
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func _to_forest()->bool:return game.travel_to("village") and game.travel_to("forest")
func _run()->void:
    game=root.get_node_or_null("Game")
    if game==null:quit(2);return
    original_path=game.save_path
    game.save_path="user://v04-state-isolated-%d.save"%OS.get_process_id()
    game.respawn_requested.connect(func():respawns.append({"state":_snapshot(),"frozen":game.world_frozen,"saved":game._read_json(game.save_path)}))
    _cleanup()
    game.new_game(true)
    _check(game.current_map=="home" and game.enemy_hp=={"boar":35,"spirit":28} and game.pending_loot=={"boar":0,"spirit":0},"new enemy health and loot defaults")
    _check(game.equipment=={"weapon":"","armor":""} and game.attack_power()==7 and game.armor_bonus()==0,"empty equipment and basic power")
    _check(game.recipe_list("craft").size()==10 and game.recipes["wooden_blade"]["stamina"]==4 and game.recipes["woven_vest"]["stamina"]==4,"previous two equipment recipes + V1.2 crafting")
    var snap:=_snapshot()
    _check(not game.attack_enemy("boar") and not game.receive_damage(8) and not game.collect_loot("boar") and _snapshot()==snap,"no battle/injury/loot at home")
    _check(not game.travel_to("forest") and _snapshot()==snap,"forest not adjacent to home")
    _check(game.travel_to("village") and game.player_position==Vector2(80,289),"home to village initial spawn preserved")
    _check(game.travel_to("forest") and game.player_position==Vector2(80,289),"village to forest proper entrance")
    var after:=_snapshot();after["position"]=snap["position"];after["current_map"]=snap["current_map"]
    _check(after==snap,"all non-map state unchanged on travel")
    snap=_snapshot()
    _check(not game.travel_to("home") and not game.travel_to("forest") and _snapshot()==snap,"forest nonadjacent/repeated route rejected")
    game.set_frozen(true)
    _check(not game.attack_enemy("boar") and not game.receive_damage(8) and not game.collect_loot("spirit") and _snapshot()==snap,"frozen modal prevents combat actions")
    game.set_frozen(false)
    _check(not game.attack_enemy("invalid") and not game.receive_damage(0) and _snapshot()==snap,"invalid battle inputs do not mutate")
    _check(game.attack_enemy("boar") and game.enemy_hp["boar"]==28 and game.stamina==98,"bare-handed damage 7 and cost 2")
    _check(game.travel_to("village") and game.player_position==Vector2(596,235),"forest returns to village east gate")
    _check(game.travel_to("forest") and game.enemy_hp["boar"]==28,"reentry preserves enemy wounded HP")
    for i in 4:
        game.attack_enemy("boar")
    _check(game.enemy_hp["boar"]==0 and game.item_count("wild_hide")==2 and game.stamina==90 and game.pending_loot["boar"]==0,"boar defeated, loot exactly once auto collected")
    snap=_snapshot()
    _check(not game.attack_enemy("boar") and not game.collect_loot("boar") and _snapshot()==snap,"dead enemy no repeated rewards or stamina cost")
    game.hunger=0;game.thirst=0;game.stamina=3;snap=_snapshot()
    _check(not game.attack_enemy("spirit") and _snapshot()==snap,"hunger/thirst and insufficient energy reject before hit")
    game.stamina=4
    _check(game.attack_enemy("spirit") and game.stamina==0 and game.enemy_hp["spirit"]==21,"low meters double not quadruple attack cost")
    game.hunger=80;game.thirst=100;game.stamina=100
    game.travel_to("village");game.travel_to("home")
    _check(game.player_position==Vector2(611,123),"village to home old east spawn preserved")
    game.gather("fiber");game.craft("woven_vest")
    _check(game.item_count("woven_vest")==1 and game.item_count("wild_hide")==0 and game.item_count("fiber")==0 and game.stamina==94,"woven vest consumes right materials and stamina")
    game.gathered["fiber"]=false # fixture to exercise second recipe without advancing day
    game.gather("fiber");game.craft("rope")
    var wood_before:int=game.item_count("wood")
    _check(game.craft("wooden_blade") and game.item_count("wooden_blade")==1 and game.item_count("wood")==wood_before-2 and game.item_count("rope")==0,"wooden blade ingredients")
    game.set_frozen(true)
    _check(game.equip_item("wooden_blade") and game.equip_item("woven_vest") and game.attack_power()==15 and game.armor_bonus()==3,"equip weapon/armor while bag frozen")
    _check(game.item_count("wooden_blade")==1 and game.item_count("woven_vest")==1 and game.equipment["weapon"]=="wooden_blade","equipment is inventory reference")
    snap=_snapshot()
    _check(not game.equip_item("wood") and not game.equip_item("wooden_blade") and not game.remove_item("wooden_blade") and not game.shop_sell("woven_vest") and _snapshot()==snap,"invalid equips, duplicate equip, sell/remove equipment refused")
    _check(game.unequip("weapon") and game.attack_power()==7 and game.item_count("wooden_blade")==1,"unequip restores base power without consuming")
    _check(game.equip_item("wooden_blade") and game.attack_power()==15,"reequip restores bonus")
    game.set_frozen(false)
    game.travel_to("village");game.travel_to("forest")
    _check(game.attack_enemy("spirit") and game.enemy_hp["spirit"]==6,"weapon applies 15 damage")
    _check(game.attack_enemy("spirit") and game.enemy_hp["spirit"]==0 and game.item_count("spirit_herb")==1,"spirit delivers one herb")
    game.health=100
    _check(game.receive_damage(8) and game.health==95,"armor reduces 8 damage to 5")
    _check(game.receive_damage(1) and game.health==94,"armor still permits minimum one damage")
    _check(game.consume("spirit_herb") and game.health==100 and game.item_count("spirit_herb")==0,"herb restores health capped at 100")
    snap=_snapshot()
    _check(not game.consume("spirit_herb") and _snapshot()==snap,"missing herb no change")
    game.unequip("armor");game.health=100
    _check(game.receive_damage(8) and game.health==92,"removed armor no longer protects")
    # Full-pack combat persists drops without destroying them across maps/day.
    game.new_game(true)
    _to_forest()
    for i in game.inventory.size():
        if game.inventory[i]["id"]=="":game.inventory[i]={"id":"stone","count":99}
    for i in 5:game.attack_enemy("boar")
    _check(game.enemy_hp["boar"]==0 and game.pending_loot["boar"]==2 and game.item_count("wild_hide")==0,"full pack stores pending drop")
    snap=_snapshot()
    _check(not game.collect_loot("boar") and _snapshot()==snap,"failed collect preserves pending exactly")
    game.travel_to("village");game.travel_to("home");game.sleep_day()
    _check(game.enemy_hp["boar"]==35 and game.enemy_hp["spirit"]==28 and game.pending_loot["boar"]==2,"next day respawns enemies but retains loot")
    game.travel_to("village");game.travel_to("forest")
    for i in 5:game.attack_enemy("boar")
    _check(game.pending_loot["boar"]==4,"second-day overflow accumulates instead of overwriting")
    game.remove_item("cabbage_seed",5)
    _check(game.collect_loot("boar") and game.pending_loot["boar"]==0 and game.item_count("wild_hide")==4,"collect accumulated loot atomically after slot freed")
    snap=_snapshot()
    _check(not game.collect_loot("boar") and _snapshot()==snap,"collected bag cannot repeat")
    # Save and restart with partially wounded enemy, pending drop and equipment.
    game.new_game(true);game.add_item("wooden_blade",1);game.equip_item("wooden_blade")
    game.travel_to("village"); game.travel_to("forest")
    for i in game.inventory.size():
        if game.inventory[i]["id"]=="":game.inventory[i]={"id":"stone","count":99}
    for i in 3:game.attack_enemy("boar")
    game.attack_enemy("spirit")
    game.player_position=Vector2(312,242)
    snap=_snapshot()
    _check(game.save_game(),"save v9 forest data")
    game.new_game(true)
    _check(game.load_game() and _snapshot()==snap and game.enemy_hp["spirit"]==13 and game.pending_loot["boar"]==2 and game.attack_power()==15,"reload forest precise creature, drop, equipment and old state")
    # Validate save rejects wrong type/slot/item link.
    var corrupt:=snap.duplicate(true);corrupt["equipment"]["armor"]="wooden_blade"
    _check(not game._validate(corrupt),"schema rejects incorrect equipment slot")
    corrupt=snap.duplicate(true);corrupt["equipment"]["armor"]="woven_vest"
    _check(not game._validate(corrupt),"schema rejects dangling equipped item")
    corrupt=snap.duplicate(true);corrupt["enemy_hp"]["spirit"]=29
    _check(not game._validate(corrupt),"schema rejects max HP exceeded")
    corrupt=snap.duplicate(true);corrupt["pending_loot"]["boar"]=3
    _check(not game._validate(corrupt),"schema rejects impossible partial drop")
    # Damage at forest zero redirects home and settles once before signalling.
    var day_before:int=game.day
    var owned:Array=game.inventory.duplicate(true)
    game.health=7
    _check(game.receive_damage(8) and game.current_map=="home" and game.player_position==Vector2(320,214) and game.day==day_before+1 and game.minute==360 and game.health==50 and game.inventory==owned,"combat faint returns home one day later no losses")
    _check(respawns.size()==1 and respawns[0]["frozen"] and respawns[0]["saved"]["current_map"]=="home" and respawns[0]["saved"]["position"]==[320.0,214.0],"respawn freezes old scene and autosaves before signal")
    snap=_snapshot()
    _check(not game.receive_damage(8) and _snapshot()==snap,"old forest damage callback cannot apply after respawn")
    game.set_frozen(false)
    _check(_to_forest(),"can reenter after rebuilding home")
    game.health=5;game.hunger=0;game.thirst=0;game.minute=1430
    day_before=game.day
    game.advance_minutes(10)
    _check(game.current_map=="home" and game.day==day_before+1 and game.health==50 and game.minute==360 and respawns.size()==2,"midnight survival faint returns home once")
    _check(game._read_json(game.save_path)["version"]==13,"v13 save envelope")
    _cleanup()
    game.save_path=original_path
    print("RESULT ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
