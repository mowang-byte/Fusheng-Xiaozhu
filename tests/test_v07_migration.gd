extends SceneTree
## Real source formats are generated with delivered old ZIPs, isolated XDG_DATA_HOME:
## v1 test_save_restart.gd -- write; v2 test_v02_migration.gd -- migrate;
## v3 test_v03_migration.gd -- migrate 2; v4 test_v04_migration.gd -- migrate 3;
## v5 test_v05_migration.gd -- migrate 4; v6 test_v06_migration.gd -- migrate 5.
## Then in separate v7 processes run -- migrate/restart/recover 1|2|3|4|5|6.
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
    return game.weather_id==game._weather_for_day(game.day) and game.festival_claims.is_empty() and game.social_claims=={"lin":[],"lu":[],"yue":[]}
func _prepare_v7()->bool:
    if game.current_map=="yard" and not game.travel_to("home"):return false
    if game.current_map in ["forest","shop"] and not game.travel_to("village"):return false
    if game.current_map=="home" and not game.travel_to("village"):return false
    # Old archive v4 fixture had full stone stacks. Remove them after every old
    # field compared. Supplies and dates are test fixtures, not production data.
    if game.item_count("stone")>0:game.remove_item("stone",game.item_count("stone"))
    if not game.add_item("cabbage",2):return false
    game.day=14;game.refresh_calendar()
    if not game.join_festival():return false
    # Controlled relation fixture for serializing two genuinely claimed milestone
    # rewards. Daily relationship progression covered by test_v07_state.
    game.npc_relations["lin"]=25
    if not game.claim_social_reward("lin") or not game.claim_social_reward("lin"):return false
    game.player_position=Vector2(325,218)
    return true
func _v7_exact()->bool:
    return game.current_map=="village" and game.player_position==Vector2(325,218) and game.day==14 and game.season_day()==14 and game.current_season()=="spring" and game.year_number()==1 and game.weather_id=="cloud" and game.festival_claims=={"1_spring_lantern":true} and game.npc_relations["lin"]==25 and game.social_claims["lin"]==[10,25] and game.social_status("lin")["next_threshold"]==50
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
    if args.size()!=2 or args[1] not in ["1","2","3","4","5","6"]:printerr("Use -- migrate/restart/recover 1/2/3/4/5/6");quit(2);return
    var v:=int(args[1])
    match args[0]:
        "migrate":
            var old:Dictionary=game._read_json(game.save_path)
            var digest:=FileAccess.get_sha256(game.save_path)
            _check(old.get("version")==v,"genuine legacy envelope")
            _check(game.load_game() and _matches_legacy(old),"every old persisted field exact, all new defaults correct")
            _check(FileAccess.get_sha256(game.save_path)==digest,"read-only migration old bytes untouched")
            _check(_prepare_v7() and _v7_exact(),"legacy state accepts real festival and social rewards with calendar")
            _check(game.save_game() and game._read_json(game.save_path)["version"]==7,"normal save writes schema7")
            _check(FileAccess.get_sha256(game.save_path+".bak")==digest,"old valid backup byte identical")
        "restart":
            var expected:Dictionary=game._read_json(game.save_path)
            var old:Dictionary=game._read_json(game.save_path+".bak")
            var digest:=FileAccess.get_sha256(game.save_path+".bak")
            _check(game.load_game() and _v7_exact() and _normalized()==expected,"independent process exact v7 calendar/festival/social and all old fields")
            _check(old["version"]==v,"backup genuine earlier schema")
            _corrupt()
            _check(game.load_game() and _matches_legacy(old),"corrupt v7 main restores genuine old backup every field")
            _check(FileAccess.get_sha256(game.save_path+".bak")==digest,"old backup unchanged by rescue")
            _check(_prepare_v7() and game.save_game() and _v7_exact(),"regenerate v7 after recovery")
            _check(FileAccess.get_sha256(game.save_path+".bak")==digest,"corrupt main never rotates")
            _check(game.save_game() and game._read_json(game.save_path+".bak")["version"]==7,"next valid v7 save rotates backup")
        "recover":
            var expected:Dictionary=game._read_json(game.save_path+".bak")
            var digest:=FileAccess.get_sha256(game.save_path+".bak")
            _corrupt()
            _check(game.load_game() and _v7_exact() and _normalized()==expected,"bad v7 main recovers all fields from v7 backup")
            _check(game.save_game() and FileAccess.get_sha256(game.save_path+".bak")==digest,"save after recovery keeps valid backup")
            _cleanup()
        _:printerr("Unknown stage");quit(2);return
    print("RESULT v",v," ",args[0],": ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
