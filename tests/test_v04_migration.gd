extends SceneTree
## In an isolated XDG_DATA_HOME, generate legacy data using actual delivered:
## v1 test_save_restart.gd -- write; v2 test_v02_migration.gd -- migrate;
## v3 test_v03_migration.gd -- migrate 2. Run each version in a separate process.
## Then v4 test_v04_migration.gd -- migrate/restart/recover 1|2|3.
var game:Node
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func _legacy_core(v:int)->bool:
    var common:bool=game.day==3 and game.first_sale_rewarded and game.stump_chopped and game.water==5 and game.health==100 and game.inventory.size()==24 and game.item_count("cabbage_seed")==6 and game.fields[0]["stage"]=="tilled" and game.fields[4]["stage"]=="seedling" and game.fields[4]["watered"] and game.selected_slot==2 and game.hotbar[2]=="watering_can"
    if v==3:
        return common and game.current_map=="village" and game.player_position==Vector2(155,278) and game.minute==830 and game.hunger==77 and game.coins==416 and game.thirst==96 and game.gathered["herb"] and game.gathered["fiber"] and game.gathered["fishing"] and game.item_count("wood")==2 and game.item_count("fish")==2 and game.item_count("fishing_rod")==1 and game.npc_relations=={"lin":1,"lu":4,"yue":5} and game.npc_talked["lin"] and game.npc_gifted["lu"] and game.quest_states=={"q_lin_meal":"active","q_lu_wood":"available","q_yue_herb":"complete"}
    common=common and game.current_map=="home" and game.player_position==Vector2(280,210) and game.coins==396 and game.minute==(770 if v==1 else 830) and game.hunger==(80 if v==1 else 77) and game.item_count("wood")== (5 if v==1 else 3) and game.npc_relations.values().count(0)==3 and game.quest_states.values().count("available")==3
    if v==1:return common and game.thirst==100 and game.gathered.values().count(false)==5 and game.item_count("fishing_rod")==0
    return common and game.thirst==96 and game.gathered["herb"] and game.gathered["fiber"] and game.gathered["fishing"] and not game.gathered["berry"] and not game.gathered["stone"] and game.item_count("fishing_rod")==1 and game.item_count("herb")==2 and game.item_count("fish")==2
func _v4_defaults()->bool:
    return game.equipment=={"weapon":"","armor":""} and game.enemy_hp=={"boar":35,"spirit":28} and game.pending_loot=={"boar":0,"spirit":0}
func _v4_exact(v:int)->bool:
    var common:bool=game.current_map=="forest" and game.player_position==Vector2(312,242) and game.day==3 and game.minute==(770 if v==1 else 830) and game.coins==(416 if v==3 else 396) and game.first_sale_rewarded and game.stump_chopped and game.water==5 and game.thirst==(100 if v==1 else 96) and game.hunger==(80 if v==1 else 77) and game.health==100 and game.item_count("cabbage_seed")==6 and game.fields[4]["watered"] and game.item_count("wood")== (5 if v==1 else (3 if v==2 else 2)) and game.item_count("fishing_rod")== (0 if v==1 else 1) and game.enemy_hp=={"boar":0,"spirit":13} and game.pending_loot=={"boar":2,"spirit":0} and game.attack_power()==15 and game.armor_bonus()==3 and game.equipment=={"weapon":"wooden_blade","armor":"woven_vest"} and game.item_count("wooden_blade")==1 and game.item_count("woven_vest")==1
    if v==3:return common and game.npc_relations=={"lin":1,"lu":4,"yue":5} and game.quest_states=={"q_lin_meal":"active","q_lu_wood":"available","q_yue_herb":"complete"} and game.npc_talked["lin"] and game.npc_gifted["lu"]
    return common and game.npc_relations.values().count(0)==3 and game.quest_states.values().count("available")==3
func _prepare_v4()->bool:
    if game.current_map=="home" and not game.travel_to("village"):return false
    if not game.travel_to("forest"):return false
    # Test fixture grants equipment and fills free inventory slots to isolate
    # persisted drops. Actual crafting is covered by test_v04_state.
    if not game.add_item("wooden_blade",1) or not game.add_item("woven_vest",1):return false
    if not game.equip_item("wooden_blade") or not game.equip_item("woven_vest"):return false
    for i in game.inventory.size():
        if game.inventory[i]["id"]=="":game.inventory[i]={"id":"stone","count":99}
    for i in 3:
        if not game.attack_enemy("boar"):return false
    if not game.attack_enemy("spirit"):return false
    game.player_position=Vector2(312,242)
    return true
func _cleanup()->void:
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func _corrupt()->void:
    var f:=FileAccess.open(game.save_path,FileAccess.WRITE)
    f.store_string("intentionally corrupt isolated test data")
    f.close()
func _run()->void:
    game=root.get_node_or_null("Game")
    if game==null:quit(2);return
    game.save_path="user://restart-isolated-test.save"
    var args:=OS.get_cmdline_user_args()
    if args.size()!=2 or args[1] not in ["1","2","3"]:printerr("Use -- migrate/restart/recover 1/2/3");quit(2);return
    var version:=int(args[1])
    match args[0]:
        "migrate":
            var old_digest:=FileAccess.get_sha256(game.save_path)
            _check(game._read_json(game.save_path).get("version")==version,"actual legacy envelope version")
            _check(game.load_game() and _legacy_core(version),"v4 loads exact legacy fields incl v3 map/NPC/quests")
            _check(_v4_defaults(),"v4 new enemy HP, pending drops, equipment start default")
            _check(FileAccess.get_sha256(game.save_path)==old_digest,"read-only upgrade leaves original SHA256 unchanged")
            _check(_prepare_v4() and _v4_exact(version),"legacy data supports forest battle, gear and pending loot")
            _check(game.save_game() and game._read_json(game.save_path)["version"]==4,"normal save upgrades envelope to 4")
            _check(FileAccess.get_sha256(game.save_path+".bak")==old_digest,"byte-identical old-version backup")
        "restart":
            _check(game.load_game() and _v4_exact(version),"independent v4 restart exact forest map/gear/HP/drop/old state")
            var backup_digest:=FileAccess.get_sha256(game.save_path+".bak")
            _check(game._read_json(game.save_path+".bak")["version"]==version,"backup is genuine old version")
            _corrupt()
            _check(game.load_game() and _legacy_core(version) and _v4_defaults(),"bad v4 main recovered from genuine prior legacy backup")
            _check(FileAccess.get_sha256(game.save_path+".bak")==backup_digest,"backup unchanged by load recovery")
            _check(_prepare_v4() and game.save_game() and _v4_exact(version),"regenerate v4 after legacy recovery")
            _check(FileAccess.get_sha256(game.save_path+".bak")==backup_digest,"corrupt main not rotated")
            _check(game.save_game() and game._read_json(game.save_path+".bak")["version"]==4,"valid v4 rotates backup subsequently")
        "recover":
            var digest:=FileAccess.get_sha256(game.save_path+".bak")
            _corrupt()
            _check(game.load_game() and _v4_exact(version),"bad v4 main restores current-version backup exactly")
            _check(game.save_game() and FileAccess.get_sha256(game.save_path+".bak")==digest,"recovered save keeps valid backup")
            _cleanup()
        _:printerr("Unknown stage");quit(2);return
    print("RESULT v",version," ",args[0],": ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
