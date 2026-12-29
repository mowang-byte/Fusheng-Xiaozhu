extends SceneTree
## Genuine archives schema1–12, isolated per fixture. Copy original fixture to
## XDG_DATA_HOME/Fusheng/restart-isolated-test.save, run independent processes:
## -- migrate N, -- restart N. No writes to source fixture or user originals.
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
    var new:=_normalized()
    for key in old:
        if key=="version":continue
        if key=="business":
            for sub in old[key]:
                if sub in ["stock","prices","warehouse"]:
                    for id in old[key][sub]:
                        if new[key][sub].get(id)!=old[key][sub][id]:return false
                elif old[key][sub]!=new[key][sub]:return false
        elif key in ["npc_relations","npc_talked","npc_gifted","social_claims"]:
            for id in old[key]:
                if new[key].get(id)!=old[key][id]:return false
        elif old[key]!=new.get(key):return false
    if int(old["version"])<12:
        for id in game.NEW_NPC_IDS:
            if game.npc_relations[id]!=0 or game.npc_talked[id] or game.npc_gifted[id] or not game.social_claims[id].is_empty():return false
    if int(old["version"])<12 and (game.life!=LifeV13.fresh(game.life_cfg,game.sidequest_cfg) or game.homestead!=HomesteadV13.fresh(game.homestead_cfg)):return false
    return game.garden==GardenV14.fresh(game.garden_cfg)
func _run()->void:
    game=root.get_node("Game");game.save_path="user://restart-isolated-test.save"
    var args:=OS.get_cmdline_user_args()
    if args.size()!=2:quit(2);return
    var v:=int(args[1])
    match args[0]:
        "migrate":
            var old:Dictionary=game._read_json(game.save_path)
            var digest:=FileAccess.get_sha256(game.save_path)
            _check(int(old.get("version",-1))==v,"genuine old archive schema")
            _check(game.load_game() and _legacy_exact(old),"all original keys exact, earlier additive defaults, new garden unexpanded")
            _check(FileAccess.get_sha256(game.save_path)==digest,"load byte-preserving")
            _check(game.save_game() and int(game._read_json(game.save_path)["version"])==13 and FileAccess.get_sha256(game.save_path+".bak")==digest,"schema13 save and byte-identical old backup")
        "restart":
            var expected:Dictionary=game._read_json(game.save_path)
            var old:Dictionary=game._read_json(game.save_path+".bak")
            var digest:=FileAccess.get_sha256(game.save_path+".bak")
            _check(game.load_game() and _normalized()==expected and _legacy_exact(old),"independent exact schema13 restart")
            var f:=FileAccess.open(game.save_path,FileAccess.WRITE)
            f.store_string("intentional isolated corrupted main");f.close()
            _check(game.load_game() and _legacy_exact(old),"corrupt new main recovers genuine old backup")
            _check(game.save_game() and FileAccess.get_sha256(game.save_path+".bak")==digest and _normalized()==expected,"recovery preserves old backup and canonical state")
            _check(game.save_game() and int(game._read_json(game.save_path+".bak")["version"])==13,"subsequent normal save rotates canonical backup")
        _:quit(2);return
    print("RESULT source v",v," ",args[0],": ",checks-failures,"/",checks)
    quit(0 if failures==0 else 1)
