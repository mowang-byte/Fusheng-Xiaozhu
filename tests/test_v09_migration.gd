extends SceneTree
## Genuine source generation from delivered archives in isolated XDG_DATA_HOME:
## v1 test_save_restart.gd -- write; v2 test_v02_migration.gd -- migrate;
## v3 test_v03_migration.gd -- migrate 2; v4 test_v04_migration.gd -- migrate 3;
## v5 test_v05_migration.gd -- migrate 4; v6 test_v06_migration.gd -- migrate 5;
## v7 test_v07_migration.gd -- migrate 6; v8 test_v08_migration.gd -- migrate 7.
## Then independent v9 processes -- migrate/restart/recover 1|2|3|4|5|6|7|8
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
    if v<8 and current["estate"]!=JSON.parse_string(JSON.stringify(game._fresh_estate())):return false
    return current["story"]==JSON.parse_string(JSON.stringify(game._fresh_story()))
func _prepare_v9(version:int)->bool:
    if game.current_map=="yard" and not game.travel_to("home"):return false
    if game.current_map=="estate" and not game.travel_to("forest"):return false
    if game.current_map in ["forest","shop"] and not game.travel_to("village"):return false
    if game.current_map=="home" and not game.travel_to("village"):return false
    # V4 legacy migration intentionally filled every slot with fixture stone.
    # Remove those test stone stacks only AFTER comparing every old field.
    if game.item_count("stone")>0:game.remove_item("stone",game.item_count("stone"))
    if game.talk_to("lin").is_empty() or not game.choose_story("root_farmer"):return false
    # The genuine V8 source already has a completed commission, business and
    # purchased estate, all obtained by the previous version test writers.
    if version==8 and not game.choose_story("neighbors"):return false
    if not game.travel_to("forest") or not game.travel_to("estate") or not game.travel_to("shrine"):return false
    if version==8 and not game.choose_story("protect_mountains"):return false
    game.minute=360 # time fixture only, not story progression
    if not game.resolve_encounter("spring_water"):return false
    game.player_position=Vector2(226,279)
    return true
func _v9_exact(version:int)->bool:
    var common:bool=game.current_map=="shrine" and game.player_position==Vector2(226,279) and game.minute==360 and game.story["visited_shrine"] and game.story["choices"]["returning"]=="root_farmer" and game.story["encounters"]=={"spring_water":true}
    if version==8:return common and game.story["chapter"]==3 and game.story["choices"]=={"returning":"root_farmer","village":"neighbors","shrine":"protect_mountains"} and game.story["seen"]==["returning","village","shrine"] and game.story_status()["complete"]
    return common and game.story["chapter"]==1 and game.story["seen"]==["returning"] and game.story["choices"].size()==1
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
    if args.size()!=2 or args[1] not in ["1","2","3","4","5","6","7","8"]:printerr("Use -- migrate/restart/recover 1/2/3/4/5/6/7/8");quit(2);return
    var v:=int(args[1])
    match args[0]:
        "migrate":
            var old:Dictionary=game._read_json(game.save_path)
            var digest:=FileAccess.get_sha256(game.save_path)
            _check(old.get("version")==v,"genuine legacy envelope")
            _check(game.load_game() and _matches_legacy(old),"every old persisted field exact; all defaults")
            _check(FileAccess.get_sha256(game.save_path)==digest,"load does not rewrite old bytes")
            _check(_prepare_v9(v) and _v9_exact(v),"genuine story choice and encounter progression on old state")
            _check(game.save_game() and game._read_json(game.save_path)["version"]==9,"normal save writes schema9")
            _check(FileAccess.get_sha256(game.save_path+".bak")==digest,"old backup byte identical")
        "restart":
            var expected:Dictionary=game._read_json(game.save_path)
            var old:Dictionary=game._read_json(game.save_path+".bak")
            var digest:=FileAccess.get_sha256(game.save_path+".bak")
            _check(game.load_game() and _v9_exact(v) and _normalized()==expected,"independent process exact v9 story and old fields")
            var snap:=_normalized()
            _check(not game.resolve_encounter("spring_water") and not game.choose_story("root_farmer") and _normalized()==snap,"restored one-time choices and encounter cannot repeat")
            _check(old["version"]==v,"backup exact earlier schema")
            _corrupt()
            _check(game.load_game() and _matches_legacy(old),"corrupt v9 main restores genuine old backup every field")
            _check(FileAccess.get_sha256(game.save_path+".bak")==digest,"old backup unchanged by rescue")
            _check(_prepare_v9(v) and game.save_game() and _v9_exact(v),"regenerate v9 after recovery")
            _check(FileAccess.get_sha256(game.save_path+".bak")==digest,"corrupt main never rotates")
            _check(game.save_game() and game._read_json(game.save_path+".bak")["version"]==9,"next valid v9 save rotates backup")
        "recover":
            var expected:Dictionary=game._read_json(game.save_path+".bak")
            var digest:=FileAccess.get_sha256(game.save_path+".bak")
            _corrupt()
            _check(game.load_game() and _v9_exact(v) and _normalized()==expected,"bad v9 main recovers all fields from v9 backup")
            _check(game.save_game() and FileAccess.get_sha256(game.save_path+".bak")==digest,"save after recovery keeps valid backup")
            _cleanup()
        _:printerr("Unknown stage");quit(2);return
    print("RESULT v",v," ",args[0],": ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
