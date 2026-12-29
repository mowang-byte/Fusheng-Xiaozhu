extends SceneTree
var game:Node
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func _state()->Dictionary:return game._state(game.player_position)
func _build(kind:String,x:int,y:int)->String:return game.place_build(kind,Vector2i(x,y))
func _capacity_stress()->void:
    # Explicit funded fixture for maximum spatial occupancy and query/load
    # cost only. Every tile is placed through Game.place_build.
    game.new_game(true)
    while game.day<12:game.sleep_day()
    game.coins=1000
    game.add_item("wood",40);game.add_item("stone",350);game.add_item("fiber",20)
    game.travel_to("yard")
    _check(game.expand_garden(),"maximum-layout fixture buys expansion")
    _build("moon_gate",20,2);_build("stone_lantern",22,3)
    _build("garden_arch",24,13);_build("hanging_lantern",23,13);_build("hanging_lantern",26,13)
    var start:=Time.get_ticks_msec()
    var placed:=0
    for y in range(2,18):
        for x in range(4,34):
            var cell:=Vector2i(x,y)
            var legal:=((x<=17 and y<=9 and y!=6) or (x>=20 and y!=6 and y!=12))
            if legal and game.find_building(cell).is_empty() and not _build("pebble_path",x,y).is_empty():placed+=1
    var elapsed:=Time.get_ticks_msec()-start
    var occupied:=0
    for entry in game.buildings.values():
        var size:Vector2i=game._build_size(entry["kind"],entry["rotation"])
        occupied+=size.x*size.y
    _check(occupied==294 and game._validate(_state()),"all 294 buildable cells occupied by actual placements; schema valid")
    var worst:=0
    var total:=0
    for n in 10:
        var t:=Time.get_ticks_usec()
        var summary:Dictionary=game.garden_summary()
        var ms:=Time.get_ticks_usec()-t
        worst=maxi(worst,ms);total+=ms
        if summary["grid_width"]!=36 or summary["buildable_cells"]!=294:_check(false,"stress summary incorrect")
    var snapshot:=_state()
    var t:=Time.get_ticks_usec()
    var saved:bool=game.save_game()
    var save_us:=Time.get_ticks_usec()-t
    game.new_game()
    t=Time.get_ticks_usec()
    var loaded:bool=game.load_game() and _state()==snapshot
    var load_us:=Time.get_ticks_usec()-t
    _check(saved and loaded,"max occupancy expanded garden save/reload exact")
    print("MAX GARDEN ",occupied," cells / ",game.buildings.size()," entities, placements ",elapsed," ms, summary avg ",total/10000.0," ms max ",worst/1000.0," ms, save ",save_us/1000.0," ms load ",load_us/1000.0," ms")
func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://v14-capacity-isolated-%d.save"%OS.get_process_id()
    _capacity_stress()
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
    print("RESULT ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
