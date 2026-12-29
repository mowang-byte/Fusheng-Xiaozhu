extends SceneTree
## Real legacy format generated using the delivered old ZIPs in isolated XDG_DATA_HOME:
## v1 test_save_restart.gd -- write; v2 test_v02_migration.gd -- migrate;
## v3 test_v03_migration.gd -- migrate 2; v4 test_v04_migration.gd -- migrate 3;
## v5 test_v05_migration.gd -- migrate 4. Then separate v6 processes:
## -- migrate/restart/recover 1|2|3|4|5
var game:Node
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok: print("PASS ",label)
    else: failures+=1; printerr("FAIL ",label)
func _normalized()->Dictionary:return JSON.parse_string(JSON.stringify(game._state(game.player_position)))
func _matches_legacy(old:Dictionary)->bool:
    var current:=_normalized()
    for key in old:
        if key=="version":continue
        if not current.has(key) or current[key]!=old[key]:
            print("Legacy field mismatch: ",key)
            return false
    var version:=int(old["version"])
    if version==1 and (game.thirst!=100 or game.gathered.values().count(false)!=5):return false
    if version<3 and (game.current_map!="home" or game.npc_relations.values().count(0)!=3 or game.quest_states.values().count("available")!=3):return false
    if version<4 and (game.enemy_hp!={"boar":35,"spirit":28} or game.pending_loot!={"boar":0,"spirit":0} or game.equipment!={"weapon":"","armor":""}):return false
    if version<5 and (not game.buildings.is_empty() or game.next_build_id!=1):return false
    return current["business"]==JSON.parse_string(JSON.stringify(game._fresh_business()))
func _prepare_v6()->bool:
    if game.current_map=="yard" and not game.travel_to("home"):return false
    if game.current_map=="forest" and not game.travel_to("village"):return false
    if game.current_map=="home" and not game.travel_to("village"):return false
    if not game.travel_to("shop"):return false
    # Old archived v4 fixture contains a completely full inventory. Explicitly
    # remove its test-stone stacks ONLY after every old field was verified; grant
    # materials in the test fixture to demonstrate unchanged old data + new orders.
    if game.item_count("stone")>0:game.remove_item("stone",game.item_count("stone"))
    if not game.add_item("wood",6) or not game.add_item("herb",2):return false
    if not game.open_business() or not game.hire_employee("afu") or not game.hire_employee("aning"):return false
    if not game.assign_employee("afu","sales") or not game.assign_employee("aning","production"):return false
    if not game.deposit_stock("wood",3) or not game.queue_production("plank") or not game.queue_production("dried_herb"):return false
    game.minute=530
    game.advance_minutes(70)
    game.player_position=Vector2(240,260)
    return true
func _v6_exact()->bool:
    var b:Dictionary=game.business
    return game.current_map=="shop" and game.player_position==Vector2(240,260) and game.minute==600 and b["owned"] and b["open"] and b["cash"]==10 and b["total_sales"]==2 and b["stock"]["wood"]==1 and b["warehouse"]["plank"]==1 and b["production"]==[{"recipe_id":"dried_herb","remaining_hours":2}] and b["employees"]["afu"]=={"hired":true,"role":"sales","paid_day":game.day} and b["employees"]["aning"]=={"hired":true,"role":"production","paid_day":game.day} and b["ledger"].size()>=9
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
    if args.size()!=2 or args[1] not in ["1","2","3","4","5"]:printerr("Use -- migrate/restart/recover 1/2/3/4/5");quit(2);return
    var version:=int(args[1])
    match args[0]:
        "migrate":
            var old:Dictionary=game._read_json(game.save_path)
            var digest:=FileAccess.get_sha256(game.save_path)
            _check(old.get("version")==version,"genuine legacy envelope")
            _check(game.load_game() and _matches_legacy(old),"all original fields exact; all added defaults correct")
            _check(FileAccess.get_sha256(game.save_path)==digest,"load old archive does not modify bytes")
            _check(_prepare_v6() and _v6_exact(),"real business transactions/time/production/staff on migrated state")
            _check(game.save_game() and game._read_json(game.save_path)["version"]==6,"normal save writes schema6")
            _check(FileAccess.get_sha256(game.save_path+".bak")==digest,"original old backup byte identical")
        "restart":
            var expected:Dictionary=game._read_json(game.save_path)
            var old:Dictionary=game._read_json(game.save_path+".bak")
            var digest:=FileAccess.get_sha256(game.save_path+".bak")
            _check(game.load_game() and _v6_exact() and _normalized()==expected,"independent process exact all v6 fields, shop, ledger, employee/stock/pending order")
            _check(old["version"]==version,"backup genuine source schema")
            _corrupt()
            _check(game.load_game() and _matches_legacy(old),"corrupt v6 main restores every original old-backup field")
            _check(FileAccess.get_sha256(game.save_path+".bak")==digest,"backup unchanged during recovery")
            _check(_prepare_v6() and game.save_game() and _v6_exact(),"regenerate v6 from recovered old save")
            _check(FileAccess.get_sha256(game.save_path+".bak")==digest,"corrupt main never rotated")
            _check(game.save_game() and game._read_json(game.save_path+".bak")["version"]==6,"valid v6 then rotates latest backup")
        "recover":
            var expected:Dictionary=game._read_json(game.save_path+".bak")
            var digest:=FileAccess.get_sha256(game.save_path+".bak")
            _corrupt()
            _check(game.load_game() and _v6_exact() and _normalized()==expected,"corrupt v6 main recovers exact v6 backup")
            _check(game.save_game() and FileAccess.get_sha256(game.save_path+".bak")==digest,"re-save preserves valid backup")
            _cleanup()
        _:printerr("Unknown stage");quit(2);return
    print("RESULT v",version," ",args[0],": ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
