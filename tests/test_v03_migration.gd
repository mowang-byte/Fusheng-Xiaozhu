extends SceneTree
## Use an isolated XDG_DATA_HOME. Generate real v1 save using exact delivered
## archive test_save_restart.gd -- write; for v2 also run exact v2 project
## test_v02_migration.gd -- migrate. Then run these phases in separate v3 processes:
## -- migrate 1(or2); -- restart 1(or2); -- recover 1(or2).
var game:Node
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func _legacy_core(v:int)->bool:
    return game.current_map=="home" and game.player_position==Vector2(280,210) and game.day==3 and game.coins==396 and game.first_sale_rewarded and game.stump_chopped and game.water==5 and game.health==100 and game.inventory.size()==24 and game.item_count("cabbage_seed")==6 and game.fields[0]["stage"]=="tilled" and game.fields[4]["stage"]=="seedling" and game.fields[4]["watered"] and game.selected_slot==2 and game.hotbar[2]=="watering_can" and game.minute==(770 if v==1 else 830) and game.hunger==(80 if v==1 else 77) and game.item_count("wood")== (5 if v==1 else 3)
func _legacy_new_fields(v:int)->bool:
    if v==1:return game.thirst==100 and game.gathered.values().count(false)==5 and game.item_count("fishing_rod")==0
    return game.thirst==96 and game.gathered["herb"] and game.gathered["fiber"] and game.gathered["fishing"] and not game.gathered["berry"] and not game.gathered["stone"] and game.item_count("fishing_rod")==1 and game.item_count("herb")==2 and game.item_count("fish")==2
func _v3_exact(v:int)->bool:
    return game.current_map=="village" and game.player_position==Vector2(155,278) and game.day==3 and game.minute==(770 if v==1 else 830) and game.coins==416 and game.first_sale_rewarded and game.stump_chopped and game.water==5 and game.thirst==(100 if v==1 else 96) and game.npc_relations["lin"]==1 and game.npc_relations["lu"]==4 and game.npc_relations["yue"]==5 and game.npc_talked["lin"] and game.npc_gifted["lu"] and game.quest_states["q_lin_meal"]=="active" and game.quest_states["q_lu_wood"]=="available" and game.quest_states["q_yue_herb"]=="complete" and game.item_count("wood")== (4 if v==1 else 2) and game.item_count("herb")==0 and game.item_count("cabbage_seed")==6 and game.fields[4]["watered"] and game.gathered["fishing"]==(v==2) and game.item_count("fishing_rod")==(0 if v==1 else 1)
func _prepare_v3(v:int)->bool:
    if not game.travel_to("village"):return false
    game.player_position=Vector2(155,278)
    if game.talk_to("lin").is_empty():return false
    if not game.gift_to("lu","wood"):return false
    if not game.accept_quest("q_lin_meal") or not game.accept_quest("q_yue_herb"):return false
    if v==1 and not game.add_item("herb",2):return false
    return game.complete_quest("q_yue_herb")
func _cleanup()->void:
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix): DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func _corrupt()->void:
    var f:=FileAccess.open(game.save_path,FileAccess.WRITE)
    f.store_string("intentionally corrupt test data")
    f.close()
func _run()->void:
    game=root.get_node_or_null("Game")
    if game==null:quit(2);return
    game.save_path="user://restart-isolated-test.save"
    var args:=OS.get_cmdline_user_args()
    if args.size()!=2 or args[1] not in ["1","2"]:printerr("Use -- migrate/restart/recover 1/2");quit(2);return
    var version:=int(args[1])
    match args[0]:
        "migrate":
            var old_digest:=FileAccess.get_sha256(game.save_path)
            _check(game._read_json(game.save_path).get("version")==version,"actual legacy envelope version")
            _check(game.load_game() and _legacy_core(version),"v3 loads exact legacy core")
            _check(_legacy_new_fields(version),"v1 defaults or exact v2 hydration/resources/rod")
            _check(game.npc_relations.values().count(0)==3 and game.npc_talked.values().count(false)==3 and game.npc_gifted.values().count(false)==3 and game.quest_states.values().count("available")==3,"all v3 fields migrate to defaults")
            _check(FileAccess.get_sha256(game.save_path)==old_digest,"read-only compatibility leaves old SHA256 untouched")
            _check(_prepare_v3(version) and _v3_exact(version),"village, gift, talk and quest work on legacy state")
            _check(game.save_game() and game._read_json(game.save_path)["version"]==3,"normal save upgrades envelope")
            _check(FileAccess.get_sha256(game.save_path+".bak")==old_digest,"identical legacy backup retained")
        "restart":
            _check(game.load_game() and _v3_exact(version),"new process exact v3 village state incl quests/relations")
            # Check old backup recovery, then create the identical v3 state anew.
            var backup_digest:=FileAccess.get_sha256(game.save_path+".bak")
            _check(game._read_json(game.save_path+".bak")["version"]==version,"backup is exact prior legacy format")
            _corrupt()
            _check(game.load_game() and _legacy_core(version) and _legacy_new_fields(version),"corrupt v3 main falls back to legal old v1/v2 backup")
            _check(FileAccess.get_sha256(game.save_path+".bak")==backup_digest,"recovery does not mutate old backup")
            _check(_prepare_v3(version) and game.save_game() and _v3_exact(version),"regenerate v3 after recovery")
            _check(FileAccess.get_sha256(game.save_path+".bak")==backup_digest,"saving after corrupt main preserves old valid backup")
            _check(game.save_game() and game._read_json(game.save_path+".bak")["version"]==3,"later valid v3 save rotates latest backup")
        "recover":
            var digest:=FileAccess.get_sha256(game.save_path+".bak")
            _corrupt()
            _check(game.load_game() and _v3_exact(version),"bad v3 main restored from v3 backup")
            _check(game.save_game() and FileAccess.get_sha256(game.save_path+".bak")==digest,"save never rotates corrupt main")
            _cleanup()
        _:printerr("Unknown stage");quit(2);return
    print("RESULT v",version," ",args[0],": ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
