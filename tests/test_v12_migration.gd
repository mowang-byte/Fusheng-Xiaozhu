extends SceneTree
## Real archived writers from V0.1–V1.1. Copy source fixture into isolated
## XDG_DATA_HOME/Fusheng/restart-isolated-test.save (never user data).
## Two independent processes -- migrate N; -- restart N.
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
        elif old[key]!=new.get(key):return false
    for id in game.V12_CROPS+game.V12_PRODUCTS:
        if game.business["stock"][id]!=0 or game.business["prices"][id]!=int(game.business_cfg["stock_prices"][id]["base_price"]):return false
    for id in game.V12_PRODUCTION:
        if game.business["warehouse"][id]!=0:return false
    var expected:Dictionary=MarketV12.fresh(game.market_cfg,game.day,game.current_season())
    if game.market!=expected:return false
    for index in game.fields.size():
        if game.fields[index]["stage"] in ["seed","seedling","mature"] and game.field_info(index)["crop_id"]!="cabbage":return false
    return true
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
            _check(game.load_game() and _legacy_exact(old),"original fields exact, cabbage fields implicit, new business/market defaults")
            _check(FileAccess.get_sha256(game.save_path)==digest,"load byte preserving")
            _check(game.save_game() and int(game._read_json(game.save_path)["version"])==11 and FileAccess.get_sha256(game.save_path+".bak")==digest,"schema11 save and byte-identical old backup")
        "restart":
            var expected:Dictionary=game._read_json(game.save_path)
            var old:Dictionary=game._read_json(game.save_path+".bak")
            var digest:=FileAccess.get_sha256(game.save_path+".bak")
            _check(game.load_game() and _normalized()==expected and _legacy_exact(old),"independent exact schema11 restart")
            var f:=FileAccess.open(game.save_path,FileAccess.WRITE)
            f.store_string("intentional isolated corrupted main");f.close()
            _check(game.load_game() and _legacy_exact(old),"corrupt new main recovers genuine old backup")
            _check(game.save_game() and FileAccess.get_sha256(game.save_path+".bak")==digest and _normalized()==expected,"recovery preserves old backup and canonical state")
            _check(game.save_game() and int(game._read_json(game.save_path+".bak")["version"])==11,"subsequent canonical normal save rotates backup")
        _:quit(2);return
    print("RESULT source v",v," ",args[0],": ",checks-failures,"/",checks)
    quit(0 if failures==0 else 1)
