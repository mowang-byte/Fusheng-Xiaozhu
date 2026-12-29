extends SceneTree
## Genuine fixtures from independent delivered archive writers (v1 test_save_restart
## -- write; v2 migration -- migrate; v3..9 migration -- migrate prior version).
## Copy each old fixture to isolated XDG_DATA_HOME/Fusheng/restart-isolated-test.save,
## run these two independent V1.1 processes -- migrate N and -- restart N.
var game:Node
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func _normalized()->Dictionary:return JSON.parse_string(JSON.stringify(game._state(game.player_position)))
func _legacy_exact(old:Dictionary)->bool:
    var state:=_normalized()
    for k in old:
        if k=="version":continue
        if not state.has(k) or old[k]!=state[k]:return false
    return game.progression["legacy"] and game.progression["home_level"]==3
func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://restart-isolated-test.save"
    var args:=OS.get_cmdline_user_args()
    if args.size()!=2:quit(2);return
    var v:=int(args[1])
    match args[0]:
        "migrate":
            var old:Dictionary=game._read_json(game.save_path)
            var digest:=FileAccess.get_sha256(game.save_path)
            _check(int(old.get("version",-1))==v,"original archived writer schema")
            _check(game.load_game() and _legacy_exact(old),"all original fields exact, legacy cohort")
            _check(FileAccess.get_sha256(game.save_path)==digest,"no rewrite on load")
            var status:Dictionary=game.progression_status()
            _check(status["legacy"] and status["home_level"]==3 and status["locks"].values().all(func(e):return e=="") and status["total"]>=12,"legacy all old capabilities; optional new goals")
            _check(game.save_game() and int(game._read_json(game.save_path)["version"])==10 and FileAccess.get_sha256(game.save_path+".bak")==digest,"first schema10 save with binary original backup")
        "restart":
            var expected:Dictionary=game._read_json(game.save_path)
            var old:Dictionary=game._read_json(game.save_path+".bak")
            var digest:=FileAccess.get_sha256(game.save_path+".bak")
            _check(int(old["version"])==v and game.load_game() and _normalized()==expected and _legacy_exact(old),"independent exact schema10 restart")
            var f:=FileAccess.open(game.save_path,FileAccess.WRITE)
            f.store_string("intentional isolated corrupted save");f.close()
            _check(game.load_game() and _legacy_exact(old),"corrupt schema10 main restores genuine older backup")
            _check(game.save_game() and FileAccess.get_sha256(game.save_path+".bak")==digest and _normalized()==expected,"recovered old state resaves without overwriting intact archive")
            var snap:=_normalized()
            _check(game._goal_metric("home_level")==3 and game.claim_goal("shelter") and not game.claim_goal("shelter") and _normalized()!=snap,"legacy player may claim new optional milestone only once")
            _check(game.save_game() and int(game._read_json(game.save_path+".bak")["version"])==10,"normal next save rotates canonical backup")
        _:quit(2);return
    print("RESULT source v",v," ",args[0],": ",checks-failures,"/",checks)
    quit(0 if failures==0 else 1)
