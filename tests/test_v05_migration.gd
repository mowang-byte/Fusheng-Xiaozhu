extends SceneTree
## Use isolated XDG_DATA_HOME and actual delivered old archives:
## v1 writer -- write; v2 migration -- migrate; v3 migration -- migrate 2;
## v4 migration -- migrate 3. For desired legacy schema stop after its generation.
## V5 then runs -- migrate/restart/recover 1|2|3|4 in separate processes.
var game:Node
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func _normalized_state()->Dictionary:
    # Normalize runtime ints and saved JSON numeric types to the same representation.
    return JSON.parse_string(JSON.stringify(game._state(game.player_position)))
func _matches_legacy(old:Dictionary)->bool:
    var current:=_normalized_state()
    for key in old:
        if key=="version":continue
        if not current.has(key) or current[key]!=old[key]:
            print("Legacy field mismatch: ",key)
            return false
    # Newly added schema fields never borrow stale runtime state.
    if int(old["version"])==1:
        if game.thirst!=100 or game.gathered.values().count(false)!=5:return false
    if int(old["version"])<3:
        if game.current_map!="home" or game.npc_relations.values().count(0)!=3 or game.quest_states.values().count("available")!=3:return false
    if int(old["version"])<4:
        if game.enemy_hp!={"boar":35,"spirit":28} or game.pending_loot!={"boar":0,"spirit":0} or game.equipment!={"weapon":"","armor":""}:return false
    return game.buildings.is_empty() and game.next_build_id==1
func _prepare_v5()->bool:
    if game.current_map=="forest" and not game.travel_to("village"):return false
    if game.current_map=="village" and not game.travel_to("home"):return false
    if not game.travel_to("yard"):return false
    # V4 fixture source intentionally has a full inventory of stone. Remove
    # test fixture stone stacks to make space; production old fields were verified
    # against the read-only old document before this controlled mutation.
    if game.item_count("stone")>0:game.remove_item("stone",game.item_count("stone"))
    if not game.add_item("wood",6) or not game.add_item("stone",4) or not game.add_item("chick",1) or not game.add_item("feed",1):return false
    if game.place_build("fence",Vector2i(4,2),1)!="b1":return false
    if game.place_build("coop",Vector2i(10,7))!="b2":return false
    if not game.add_chick("b2") or not game.feed_coop("b2"):return false
    # Fixture of previously accumulated eggs; actual natural growth/egg production
    # is tested in test_v05_state. No sleep here to avoid autosave rotating legacy backup.
    game.buildings["b2"]["eggs"]=3
    game.player_position=Vector2(207,264)
    return true
func _v5_exact()->bool:
    return game.current_map=="yard" and game.player_position==Vector2(207,264) and game.next_build_id==3 and game.buildings.size()==2 and game.buildings["b1"]=={"id":"b1","kind":"fence","x":4,"y":2,"rotation":1,"animals":[],"eggs":0} and game.coop_info("b2")["animals"]==[{"age":0,"fed":true}] and game.coop_info("b2")["eggs"]==3
func _cleanup()->void:
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func _corrupt()->void:
    var f:=FileAccess.open(game.save_path,FileAccess.WRITE)
    f.store_string("intentionally corrupt isolated test fixture")
    f.close()
func _run()->void:
    game=root.get_node_or_null("Game")
    if game==null:quit(2);return
    game.save_path="user://restart-isolated-test.save"
    var args:=OS.get_cmdline_user_args()
    if args.size()!=2 or args[1] not in ["1","2","3","4"]:printerr("Use -- migrate/restart/recover 1/2/3/4");quit(2);return
    var version:=int(args[1])
    match args[0]:
        "migrate":
            var old:Dictionary=game._read_json(game.save_path)
            var digest:=FileAccess.get_sha256(game.save_path)
            _check(old.get("version")==version,"actual legacy envelope version")
            _check(game.load_game() and _matches_legacy(old),"every legacy persisted field equals source and additional defaults correct")
            _check(FileAccess.get_sha256(game.save_path)==digest,"load didn't rewrite old bytes")
            _check(_prepare_v5() and _v5_exact(),"yard building/rotation/chicken/eggs on legacy state")
            _check(game.save_game() and game._read_json(game.save_path)["version"]==5,"normal save writes new envelope")
            _check(FileAccess.get_sha256(game.save_path+".bak")==digest,"byte-identical old backup retained")
        "restart":
            var stored:Dictionary=game._read_json(game.save_path)
            var original:Dictionary=game._read_json(game.save_path+".bak")
            var digest:=FileAccess.get_sha256(game.save_path+".bak")
            _check(game.load_game() and _v5_exact() and _normalized_state()==stored,"independent process exact v5 layout/animals/eggs and every persisted field")
            _check(original["version"]==version,"backup is actual source format")
            _corrupt()
            _check(game.load_game() and _matches_legacy(original),"corrupt v5 main restores full genuine legacy backup")
            _check(FileAccess.get_sha256(game.save_path+".bak")==digest,"recovery does not modify source backup")
            _check(_prepare_v5() and game.save_game() and _v5_exact(),"recreate v5 after recovery")
            _check(FileAccess.get_sha256(game.save_path+".bak")==digest,"invalid main never rotates into backup")
            _check(game.save_game() and game._read_json(game.save_path+".bak")["version"]==5,"subsequent valid v5 save rotates backup")
        "recover":
            var expected:Dictionary=game._read_json(game.save_path+".bak")
            var digest:=FileAccess.get_sha256(game.save_path+".bak")
            _corrupt()
            _check(game.load_game() and _v5_exact() and _normalized_state()==expected,"corrupt v5 main restores all exact fields from v5 backup")
            _check(game.save_game() and FileAccess.get_sha256(game.save_path+".bak")==digest,"resave after recovery keeps valid backup")
            _cleanup()
        _:printerr("Unknown stage");quit(2);return
    print("RESULT v",version," ",args[0],": ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
