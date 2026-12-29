extends SceneTree
## V1.4 fixture: intentional schema13 and expanded building catalog; prior tests retained.
## V1.3 fixture: intentional schema13, catalog/relationship expansion; old test retained.
## V1.2 regression: intentional schema13 and catalog expansion only; retained V1.1 test.
## V1.1 regression fixture: preserve prior new-game start explicitly (legacy=true); schema13 envelope only. Original test retained.
## Godot headless: --path . --script res://tests/test_v05_state_regression_v9.gd
## V0.5 regression; only intended envelope version 5→9 updated.
var game:Node
var checks:=0
var failures:=0
var original_path:String
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func _state()->Dictionary:return game._state(game.player_position).duplicate(true)
func _cleanup()->void:
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func _run()->void:
    game=root.get_node_or_null("Game")
    if game==null:quit(2);return
    original_path=game.save_path
    game.save_path="user://v05-state-isolated-%d.save"%OS.get_process_id()
    _cleanup()
    game.new_game(true)
    _check(game.buildings.is_empty() and game.next_build_id==1 and game.build_catalog().size()==21,"twenty-one facilities and empty stable construction state")
    _check(game.shop_price("chick",true)==20 and game.shop_price("feed",true)==3 and game.shop_price("egg",false)==6,"shop contains chicken/feed/egg prices")
    var snap:=_state()
    _check(game.place_build("fence",Vector2i(4,2))=="" and not game.remove_build("b1") and not game.add_chick("b1") and _state()==snap,"construction and animal actions blocked outside yard")
    _check(game.travel_to("yard") and game.player_position==Vector2(80,289),"home to yard proper spawn")
    var after:=_state();after["position"]=snap["position"];after["current_map"]=snap["current_map"]
    _check(after==snap,"travel preserves all original fields")
    snap=_state()
    _check(not game.travel_to("village") and not game.travel_to("forest") and _state()==snap,"yard adjacent only to home")
    # Add test supplies explicitly, leaving stable IDs and old economy intact.
    game.add_item("wood",30);game.add_item("stone",20);game.add_item("herb",5);game.add_item("fiber",10)
    snap=_state()
    _check(game.place_build("invalid",Vector2i(4,2))=="" and game.place_build("fence",Vector2i(4,2),2)=="" and game.place_build("lamp",Vector2i(4,2),1)=="" and _state()==snap,"invalid kind/rotation zero loss")
    for cell in [Vector2i(3,2),Vector2i(18,2),Vector2i(4,1),Vector2i(4,10),Vector2i(4,6),Vector2i(17,6)]:
        _check(game.place_build("fence",cell)=="" and _state()==snap,"outside/protected row refused "+str(cell))
    _check(game.place_build("coop",Vector2i(9,7))=="" and game.place_build("coop",Vector2i(10,5))=="" and game.place_build("coop",Vector2i(17,9))=="" and _state()==snap,"coop all footprint cells must be outdoor legal area")
    game.player_position=Vector2(144,96)
    snap=_state()
    _check(game.place_build("bench",Vector2i(4,3))=="" and _state()==snap,"placed directly beneath player rejected")
    game.player_position=Vector2(121,100)
    snap=_state()
    _check(game.place_build("fence",Vector2i(4,3))=="" and _state()==snap,"player near footprint edge rejected with tolerance")
    game.player_position=Vector2(80,289)
    game.set_frozen(true);snap=_state()
    _check(game.place_build("fence",Vector2i(4,2))=="" and _state()==snap,"frozen modal cannot place")
    game.set_frozen(false)
    var wood_before:int=game.item_count("wood")
    var fence: String=game.place_build("fence",Vector2i(4,2),1)
    _check(fence=="b1" and game.buildings[fence]["rotation"]==1 and game.item_count("wood")==wood_before-1 and game.next_build_id==2,"fence rotated and exact wood deducted")
    snap=_state()
    _check(game.place_build("rug",Vector2i(4,2))=="" and _state()==snap,"all facility types reject overlapping footprint")
    var path: String=game.place_build("stone_path",Vector2i(5,2))
    var lamp: String=game.place_build("lamp",Vector2i(6,2))
    var bench: String=game.place_build("bench",Vector2i(7,2),1)
    var flower:String=game.place_build("flower_pot",Vector2i(8,2))
    var rug:String=game.place_build("rug",Vector2i(4,3))
    var coop:String=game.place_build("coop",Vector2i(10,7))
    _check(path=="b2" and lamp=="b3" and bench=="b4" and flower=="b5" and rug=="b6" and coop=="b7" and game.buildings.size()==7,"all twenty-one facilities built with monotonic IDs")
    _check(game.building_catalog["stone_path"]["solid"]==false and game.building_catalog["rug"]["solid"]==false and game.building_catalog["coop"]["solid"]==true,"floor and physical facilities classified")
    _check(game.find_building(Vector2i(10,7))==coop and game.find_building(Vector2i(11,8))==coop and game.find_building(Vector2i(12,8))=="","find by every cell of multi-tile crop footprint")
    snap=_state()
    _check(game.place_build("fence",Vector2i(11,8))=="" and _state()==snap,"coop footprint overlap refused")
    game.set_frozen(true);snap=_state()
    _check(not game.remove_build(fence) and _state()==snap,"frozen remove blocked")
    game.set_frozen(false)
    wood_before=game.item_count("wood")
    _check(game.remove_build(fence) and game.item_count("wood")==wood_before+1 and game.find_building(Vector2i(4,2))=="" and game.next_build_id==8,"remove refunds exact materials and never reuses ID")
    _check(game.place_build("fence",Vector2i(4,2))=="b8","replacement gets new stable ID")
    var empty_coop:String=game.place_build("coop",Vector2i(13,7))
    _check(not empty_coop.is_empty() and game.remove_build(empty_coop),"empty coop can demolish")
    game.travel_to("home");game.travel_to("village")
    _check(game.player_position==Vector2(80,289),"yard returning via home preserves existing route")
    var copper_before:int=game.coins
    _check(game.shop_buy("chick",3) and game.shop_buy("feed",1) and game.coins==copper_before-63,"actual store buys 3 chickens and 1 feed")
    game.travel_to("home");game.travel_to("yard")
    game.set_frozen(true)
    snap=_state()
    _check(not game.add_chick(path) and not game.feed_coop("invalid") and not game.collect_eggs(lamp) and _state()==snap,"non-coop calls rejected")
    _check(game.add_chick(coop) and game.add_chick(coop) and game.item_count("chick")==1 and game.coop_info(coop)["animals"].size()==2,"two chickens added from inventory while modal frozen")
    snap=_state()
    _check(not game.add_chick(coop) and not game.feed_coop(coop) and not game.collect_eggs(coop) and _state()==snap,"capacity/insufficient feed/no eggs all atomic")
    game.add_item("feed",3)
    _check(game.feed_coop(coop) and game.item_count("feed")==2 and game.coop_info(coop)["animals"][0]["fed"],"feed both children all or nothing, exact quantity")
    snap=_state()
    _check(not game.feed_coop(coop) and _state()==snap,"same-day repeat feeding does not charge")
    # Returned info is deep copy, no direct modification of Game state.
    var info:Dictionary=game.coop_info(coop)
    info["animals"][0]["age"]=999
    _check(game.coop_info(coop)["animals"][0]["age"]==0,"coop_info snapshot isolated")
    game.set_frozen(false)
    snap=_state()
    _check(not game.remove_build(coop) and _state()==snap,"cannot demolish while chickens remain")
    game.travel_to("home")
    _check(game.player_position==Vector2(305,268),"yard exit returns to correct home spawn")
    _check(game.sleep_day() and game.coop_info(coop)["animals"][0]["age"]==1 and game.coop_info(coop)["animals"][1]["age"]==1 and game.coop_info(coop)["eggs"]==0 and not game.coop_info(coop)["animals"][0]["fed"],"fed chicks grow after a day with no egg")
    snap=_state()
    _check(not game.add_chick(coop) and not game.feed_coop(coop) and not game.collect_eggs(coop) and _state()==snap,"coop mutations restricted to yard")
    game.travel_to("yard");game.set_frozen(true)
    _check(game.feed_coop(coop) and game.item_count("feed")==0,"adult feeding consumes two feed")
    game.set_frozen(false);game.travel_to("home")
    _check(game.sleep_day() and game.coop_info(coop)["eggs"]==2 and not game.coop_info(coop)["animals"][0]["fed"],"two fed adult chickens produce two eggs")
    _check(game.sleep_day() and game.coop_info(coop)["eggs"]==2,"unfed adults do not produce or die, existing eggs retained")
    game.travel_to("yard");game.add_item("feed",2);game.feed_coop(coop);game.travel_to("home");game.sleep_day()
    _check(game.coop_info(coop)["eggs"]==4,"adult egg production accumulates across days")
    game.travel_to("yard");game.set_frozen(true)
    _check(game.collect_eggs(coop) and game.item_count("egg")==4 and game.coop_info(coop)["eggs"]==0,"collect all eggs while frozen")
    snap=_state()
    _check(not game.collect_eggs(coop) and _state()==snap,"cannot collect eggs twice")
    game.set_frozen(false);game.travel_to("home");game.travel_to("village")
    copper_before=game.coins
    _check(game.shop_sell("egg",4) and game.coins==copper_before+24 and game.item_count("egg")==0,"egg sales exact price")
    # Resource failure, partial refund impossible and full inventory egg retrieval.
    game.new_game(true);game.travel_to("yard")
    snap=_state()
    _check(game.place_build("coop",Vector2i(10,7))=="" and _state()==snap,"insufficient material placement doesn't spend")
    game.add_item("stone",6);game.add_item("wood",10)
    lamp=game.place_build("lamp",Vector2i(4,2))
    coop=game.place_build("coop",Vector2i(10,7))
    # Eggs-only state fixture exercises refund protection independent of live animals.
    game.buildings[coop]["eggs"]=2;snap=_state()
    _check(not game.remove_build(coop) and _state()==snap,"cannot demolish eggs-only coop")
    for i in game.inventory.size():
        if game.inventory[i]["id"] in ["","wood","stone"]:
            game.inventory[i]={"id":"wood" if game.inventory[i]["id"]=="wood" else "stone","count":99}
    snap=_state()
    _check(not game.remove_build(lamp) and _state()==snap,"full inventory refund leaves building and all materials")
    game.remove_item("wood",99)
    snap=_state()
    _check(not game.remove_build(lamp) and _state()==snap,"one free slot cannot accept multi-material refund; no partial addition")
    game.remove_item("stone",99)
    _check(game.remove_build(lamp) and game.item_count("wood")==1,"two freed slots permit full refund")
    for i in game.inventory.size():
        if game.inventory[i]["id"]=="":game.inventory[i]={"id":"stone","count":99}
    # All occupied, no existing egg stack.
    snap=_state()
    _check(not game.collect_eggs(coop) and _state()==snap,"full pack collection preserves eggs")
    game.remove_item("cabbage_seed",5)
    _check(game.collect_eggs(coop) and game.item_count("egg")==2 and game.coop_info(coop)["eggs"]==0,"collect after freeing slot")
    # Save and reload a fully legal layout with live fed animals.
    game.new_game(true);game.travel_to("yard")
    game.add_item("wood",6);game.add_item("stone",4);game.add_item("chick",2);game.add_item("feed",4)
    fence=game.place_build("fence",Vector2i(4,2),1);coop=game.place_build("coop",Vector2i(10,7))
    game.add_chick(coop);game.add_chick(coop);game.feed_coop(coop);game.sleep_day();game.feed_coop(coop);game.sleep_day()
    game.add_item("feed",2);game.feed_coop(coop);game.player_position=Vector2(195,268)
    snap=_state()
    _check(game.save_game() and game._read_json(game.save_path)["version"]==13,"v13 valid save")
    game.new_game(true)
    _check(game.load_game() and _state()==snap and game.coop_info(coop)["eggs"]==2 and game.coop_info(coop)["animals"][0]["fed"],"exact layout, rotation, ages, feed status/eggs and original state reload")
    var invalid:=snap.duplicate(true);invalid["buildings"][coop]["x"]=4
    _check(not game._validate(invalid),"schema rejects illegal coop placement")
    invalid=snap.duplicate(true);invalid["buildings"][coop]["animals"].append({"age":1,"fed":false})
    _check(not game._validate(invalid),"schema rejects overcapacity chicken record")
    invalid=snap.duplicate(true);invalid["buildings"][coop]["animals"][0]["fed"]="false"
    _check(not game._validate(invalid),"schema rejects incorrect feed flag")
    invalid=snap.duplicate(true);invalid["buildings"][coop]["eggs"]=-1
    _check(not game._validate(invalid),"schema rejects negative eggs")
    invalid=snap.duplicate(true);invalid["next_build_id"]=1
    _check(not game._validate(invalid),"schema rejects reused next ID")
    invalid=snap.duplicate(true);invalid["buildings"][fence]["x"]=11;invalid["buildings"][fence]["y"]=8
    _check(not game._validate(invalid),"schema rejects overlapping buildings")
    _cleanup();game.save_path=original_path
    print("RESULT ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
