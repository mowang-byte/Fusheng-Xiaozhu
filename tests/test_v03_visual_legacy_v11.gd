extends SceneTree
## Runtime visual resource checks on actual Main/World nodes, including map switch.
var count:=0
var failures:=0
func _initialize() -> void: call_deferred("_run")
func _check(ok:bool,label:String) -> void:
    count+=1
    print(("PASS " if ok else "FAIL ")+label)
    if not ok: failures+=1
func _assets(world:Node)->bool:
    var all_present:=true
    for path in world._textures:
        if not ResourceLoader.exists(path):
            print("MISSING ",path)
            all_present=false
    return all_present
func _run()->void:
    var game:=root.get_node("Game")
    var main:Node=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    main.start_new(false,true)
    await process_frame
    _check(_assets(main.world),"home uses no fallback textures including exit sign")
    main.world.request_travel.emit("village")
    await process_frame
    await process_frame
    var world:Node=main.world
    _check(game.current_map=="village" and world.tiles is TileMapLayer,"actual Main entered separate village tile map")
    _check(_assets(world),"all village runtime textures exist")
    _check(world.sorted.y_sort_enabled and world.player is CharacterBody2D,"village foot-sort and physical player")
    var npc_valid:=true
    for id in ["lin","lu","yue"]:
        if not world.npc_sprites.has(id) or not ResourceLoader.exists("res://assets/v03_npcs/"+id+"_portrait.png"):
            npc_valid=false
            continue
        var sprite:AnimatedSprite2D=world.npc_sprites[id]
        if sprite.sprite_frames.get_frame_count(sprite.animation)<2:
            npc_valid=false
    _check(npc_valid,"3 independent NPC sprites with idle frames and portraits")
    _check(root.get_camera_2d()!=null and root.get_camera_2d().get_parent()==world.player,"village active camera is attached to player")
    game.minute=1320
    game.changed.emit()
    _check(world.night.color.v<1 and world.lamp_glows[0].modulate.a>0.5,"village night tint and lantern lights")
    main.world.request_travel.emit("home")
    await process_frame
    await process_frame
    _check(game.current_map=="home" and _assets(main.world),"return home recreates original art without fallbacks")
    print("V03 VISUAL RESULT ",count-failures,"/",count," passed")
    quit(0 if failures==0 else 1)
