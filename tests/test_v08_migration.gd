extends SceneTree
## Genuine source generation from delivered archives in isolated XDG_DATA_HOME:
## v1 test_save_restart.gd -- write; v2 test_v02_migration.gd -- migrate;
## v3 test_v03_migration.gd -- migrate 2; v4 test_v04_migration.gd -- migrate 3;
## v5 test_v05_migration.gd -- migrate 4; v6 test_v06_migration.gd -- migrate 5;
## v7 test_v07_migration.gd -- migrate 6. Then independent v8 processes:
## -- migrate/restart/recover 1|2|3|4|5|6|7
var game:Node
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func _normalized()->Dictionary:return JSON.parse_string(JSON.stringify(game._state(game.player_position)))
func _matches_legacy(old:Dictionary)->bool:
    var current:=_normalized()
    for key in old:
        if key=="version":continue
        if not current.has(key) or current[key]!=old[key]:
            print("Legacy field mismatch: ",key);return false
    var v:=int(old["version"])
    if v==1 and (game.thirst!=100 or game.gathered.values().count(false)!=5):return false
    if v<3 and (game.current_map!="home" or game.npc_relations.values().count(0)!=3 or game.quest_states.values().count("available")!=3):return false
    if v<4 and (game.enemy_hp!={"boar":35,"spirit":28} or game.pending_loot!={"boar":0,"spirit":0} or game.equipment!={"weapon":"","armor":""}):return false
    if v<5 and (not game.buildings.is_empty() or game.next_build_id!=1):return false
    if v<6 and current["business"]!=JSON.parse_string(JSON.stringify(game._fresh_business())):return false
    if v<7 and (game.weather_id!=game._weather_for_day(game.day) or not game.festival_claims.is_empty() or game.social_claims!={"lin":[],"lu":[],"yue":[]}):return false
    return current["estate"]==JSON.parse_string(JSON.stringify(game._fresh_estate()))
func _prepare_v8()->bool:
    if game.current_map=="yard" and not game.travel_to("home"):return false
    if game.current_map=="shop" and not game.travel_to("village"):return false
    if game.current_map=="home" and not game.travel_to("village"):return false
    if game.current_map=="village" and not game.travel_to("forest"):return false
    if not game.travel_to("estate"):return false
    # Explicit isolated legacy-fixture material grants only after checking every
    # legacy persisted field. V4 fixture stone stacks are freed for new goods.
    if game.item_count("stone")>0:game.remove_item("stone",game.item_count("stone"))
    if not game.add_item("stone",7) or not game.add_item("wood",14) or not game.add_item("cabbage_seed",6):return false
    if not game.buy_estate() or not game.build_estate_facility("farm") or not game.build_estate_facility("lumber") or not game.hire_estate_steward():return false
    if not game.deposit_estate("cabbage_seed",6) or not game.set_estate_auto_ship("wood",true):return false
    game.player_position=Vector2(226,279)
    # Natural day closure triggers actual estate production and first normal save.
    # Do not manually save again until old backup digest has been checked.
    return game.sleep_day()
func _v8_exact()->bool:
    var estate:Dictionary=game.estate
    var expected_wood:int=0 if game.business["owned"] else 2
    return game.current_map=="estate" and game.player_position==Vector2(226,279) and game.minute==360 and estate["level"]==1 and estate["facilities"]=={"farm":true,"lumber":true} and estate["enabled"]=={"farm":true,"lumber":true} and estate["steward"] and estate["supplies"]["cabbage_seed"]==4 and estate["warehouse"]["wood"]==expected_wood and estate["farm_planted"] and estate["last_day"]==game.day and estate["auto_ship"]["wood"] and estate["last_report"].size()==3 and (not game.business["owned"] or game.business["ledger"].back()["type"]=="estate_ship")
func _cleanup()->void:
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func _corrupt()->void:
    var f:=FileAccess.open(game.save_path,FileAccess.WRITE)
    f.store_string("intentionally corrupt isolated test data");f.close()
func _run()->void:
    game=root.get_node_or_null("Game")
    if game==null:quit(2);return
    game.save_path="user://restart-isolated-test.save"
    var args:=OS.get_cmdline_user_args()
    if args.size()!=2 or args[1] not in ["1","2","3","4","5","6","7"]:printerr("Use -- migrate/restart/recover 1/2/3/4/5/6/7");quit(2);return
    var v:=int(args[1])
    match args[0]:
        "migrate":
            var old:Dictionary=game._read_json(game.save_path)
            var digest:=FileAccess.get_sha256(game.save_path)
            _check(old.get("version")==v,"genuine legacy envelope")
            _check(game.load_game() and _matches_legacy(old),"every old persisted field exact, new defaults")
            _check(FileAccess.get_sha256(game.save_path)==digest,"load does not rewrite old bytes")
            _check(_prepare_v8() and _v8_exact(),"legacy state supports genuine estate purchase/build/steward/day/production")
            _check(game._read_json(game.save_path)["version"]==8,"natural day save writes schema8")
            _check(FileAccess.get_sha256(game.save_path+".bak")==digest,"old backup byte identical")
        "restart":
            var expected:Dictionary=game._read_json(game.save_path)
            var old:Dictionary=game._read_json(game.save_path+".bak")
            var digest:=FileAccess.get_sha256(game.save_path+".bak")
            _check(game.load_game() and _v8_exact() and _normalized()==expected,"independent process exact v8 estate state and every old field")
            var snap:=_normalized()
            game._estate_next_day()
            _check(_normalized()==snap,"restored last_day prevents duplicate settlement")
            _check(old["version"]==v,"backup genuine earlier schema")
            _corrupt()
            _check(game.load_game() and _matches_legacy(old),"corrupt v8 main restores genuine old backup every field")
            _check(FileAccess.get_sha256(game.save_path+".bak")==digest,"old backup unchanged by rescue")
            _check(_prepare_v8() and _v8_exact(),"regenerate v8 after recovery")
            _check(FileAccess.get_sha256(game.save_path+".bak")==digest,"corrupt main never rotates")
            _check(game.save_game() and game._read_json(game.save_path+".bak")["version"]==8,"next valid v8 save rotates backup")
        "recover":
            var expected:Dictionary=game._read_json(game.save_path+".bak")
            var digest:=FileAccess.get_sha256(game.save_path+".bak")
            _corrupt()
            _check(game.load_game() and _v8_exact() and _normalized()==expected,"bad v8 main recovers all fields from v8 backup")
            _check(game.save_game() and FileAccess.get_sha256(game.save_path+".bak")==digest,"save after recovery keeps valid backup")
            _cleanup()
        _:printerr("Unknown stage");quit(2);return
    print("RESULT v",v," ",args[0],": ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
