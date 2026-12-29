extends SceneTree
## Use the genuine delivered original chronology in a separate XDG_DATA_HOME:
## original v1 -- write; v2 -- migrate; v3..v9 -- migrate 2..8
## Then this script in V1.0: -- resume, followed by another process -- reload.
var game:Node
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func _normalized()->Dictionary:return JSON.parse_string(JSON.stringify(game._state(game.player_position)))
func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://restart-isolated-test.save"
    var args:=OS.get_cmdline_user_args()
    if args.size()!=1 or args[0] not in ["resume","reload"]:quit(2);return
    var expected:Dictionary=game._read_json(game.save_path)
    var digest:=FileAccess.get_sha256(game.save_path)
    _check(expected.get("version")==9,"genuine original release schema9; unchanged V1.0 schema")
    var start:=Time.get_ticks_usec()
    _check(game.load_game() and _normalized()==expected,"independent process exact every persisted field")
    print("LOAD genuine V0.9: %.3f ms"%((Time.get_ticks_usec()-start)/1000.0))
    _check(FileAccess.get_sha256(game.save_path)==digest,"load leaves V0.9 bytes unchanged")
    _check(game.story_status()["complete"] and game.story["choices"]=={"returning":"root_farmer","village":"neighbors","shrine":"protect_mountains"} and game.story["encounters"]=={"spring_water":true},"original completed story and encounter exact")
    var state:=_normalized()
    _check(not game.choose_story("repair_ferry") and not game.resolve_encounter("spring_water") and _normalized()==state,"cannot claim already completed reward or choose alternate ending")
    if args[0]=="resume":
        _check(game.save_game() and FileAccess.get_sha256(game.save_path+".bak")==digest,"first V1.0 normal save archives original binary byte-for-byte")
        _check(game._read_json(game.save_path)==expected,"resave schema9 every field unchanged")
    else:
        var backup:Dictionary=game._read_json(game.save_path+".bak")
        _check(backup==expected,"independent restart old backup exact")
        var f:=FileAccess.open(game.save_path,FileAccess.WRITE)
        f.store_string("isolated intentional corruption");f.close()
        _check(game.load_game() and _normalized()==expected,"corrupt V1.0 main recovers actual original release backup every field")
        _check(game.save_game() and game._read_json(game.save_path)==expected,"save after recovery preserves same schema and all fields")
    print("RESULT v0.9 ",args[0],": ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
