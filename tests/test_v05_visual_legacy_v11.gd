extends SceneTree
## Checks actual materialized world nodes and graphics assets on the real Main,
## using normal Game construction/husbandry transactions as fixtures.
var count:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    count+=1
    print(("PASS " if ok else "FAIL ")+label)
    if not ok:failures+=1
func _assets(w:Node)->bool:
    var ok:=true
    for path in w._textures:
        if not ResourceLoader.exists(path):
            print("MISSING ",path);ok=false
    return ok
func _run()->void:
    var game:=root.get_node("Game")
    var main:Node=load("res://scenes/main.tscn").instantiate()
    game.save_path="user://visual-v05-%d.save"%OS.get_process_id()
    root.add_child(main)
    main.start_new(false,true)
    await process_frame
    _check(_assets(main.world),"home uses actual textures including yard sign")
    main.world.request_travel.emit("yard")
    await process_frame
    await process_frame
    var w:Node=main.world
    _check(game.current_map=="yard" and w.tiles is TileMapLayer and w.sorted.y_sort_enabled,"actual yard tile map and foot sort")
    _check(root.get_camera_2d()!=null and root.get_camera_2d().get_parent()==w.player,"yard camera follows player")
    for id in {"wood":20,"stone":10,"fiber":8,"herb":2,"chick":2,"feed":4}:
        var amounts:Dictionary={"wood":20,"stone":10,"fiber":8,"herb":2,"chick":2,"feed":4}
        game.add_item(id,int(amounts[id]))
    var bench:String=game.place_build("bench",Vector2i(7,3),1)
    var rug:String=game.place_build("rug",Vector2i(6,3),0)
    var coop:String=game.place_build("coop",Vector2i(12,7),0)
    await process_frame
    await process_frame
    _check(w.building_nodes.has(bench) and w.building_nodes.has(rug) and w.building_nodes.has(coop),"real visual buildings created from saved state")
    _check(w.building_bodies.has(bench) and w.building_bodies.has(coop) and not w.building_bodies.has(rug),"solid furniture and coop collide, rug does not")
    var spr:Sprite2D=w.building_nodes[bench].get_child(0)
    _check(spr.texture.resource_path.ends_with("build_bench_v.png"),"rotated bench uses distinct authored sprite")
    game.add_chick(coop)
    game.add_chick(coop)
    await process_frame
    await process_frame
    _check(w.animal_sprites.has(coop) and w.animal_sprites[coop].size()==2,"two independent chick animation nodes instantiated")
    game.feed_coop(coop)
    game.sleep_day()
    game.feed_coop(coop)
    game.sleep_day()
    await process_frame
    await process_frame
    _check(w.animal_sprites[coop].size()==2 and game.coop_info(coop)["eggs"]==2,"grown flock visual nodes and daily egg state")
    _check(_assets(w),"no fallback textures on furnished and populated yard")
    game.remove_build(rug)
    await process_frame
    await process_frame
    _check(not w.building_nodes.has(rug) and w.building_nodes.has(coop),"demolished rug removed without harming coop")
    main.world.request_travel.emit("home")
    await process_frame
    await process_frame
    _check(game.current_map=="home" and game.buildings.has(coop),"return home preserves yard state")
    print("V05 VISUAL RESULT ",count-failures,"/",count," passed")
    quit(0 if failures==0 else 1)
