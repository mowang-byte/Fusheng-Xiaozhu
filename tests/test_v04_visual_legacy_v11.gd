extends SceneTree
## Scene resources and actual state-driven visuals; gameplay input and collisions
## are covered by the dedicated world/hud tests.
var count:=0
var failures:=0
func _initialize()->void: call_deferred("_run")
func _check(ok:bool,label:String)->void:
    count+=1
    print(("PASS " if ok else "FAIL ")+label)
    if not ok:failures+=1
func _assets(w:Node)->bool:
    var all:=true
    for p in w._textures:
        if not ResourceLoader.exists(p):
            print("MISSING ",p); all=false
    return all
func _run()->void:
    var game:=root.get_node("Game")
    game.save_path="user://visual-v04-%d.save"%OS.get_process_id()
    var main:Node=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    main.start_new(false,true)
    await process_frame
    _check(_assets(main.world),"home art still valid")
    main.world.request_travel.emit("village")
    await process_frame
    await process_frame
    _check(_assets(main.world),"village art including new trail sign valid")
    main.world.request_travel.emit("forest")
    await process_frame
    await process_frame
    var w:Node=main.world
    _check(game.current_map=="forest" and w.tiles is TileMapLayer and w.sorted.y_sort_enabled,"actual forest TileMapLayer and foot sorting")
    _check(_assets(w),"all forest textures have actual independent resources (no fallback)")
    var good:=true
    for id in ["boar","spirit"]:
        var spr:AnimatedSprite2D=w.enemy_sprites[id]
        if spr.sprite_frames.get_frame_count("idle")<2 or spr.sprite_frames.get_frame_count("walk")<2:good=false
    _check(good,"2 independent fantasy enemy sprites, idle/walk frames")
    _check(root.get_camera_2d()!=null and root.get_camera_2d().get_parent()==w.player,"forest camera follows player's CharacterBody")
    _check(w.enemy_bars["boar"].value==35 and w.enemy_bars["spirit"].value==28,"actual health bars initialized")
    game.enemy_hp["boar"]=20
    game.changed.emit()
    _check(w.enemy_bars["boar"].value==20,"actual bar follows core HP")
    game.enemy_hp["boar"]=0
    game.pending_loot["boar"]=2
    game.changed.emit()
    await process_frame
    _check(not w.enemy_bodies["boar"].visible and w.loot_sprites["boar"].visible,"defeated enemy hides and pending loot bag appears")
    game.pending_loot["boar"]=0
    game.changed.emit()
    _check(not w.loot_sprites["boar"].visible,"empty bag hides on state change")
    game.minute=1320
    game.changed.emit()
    _check(w.night.color.v<1,"real forest night tint")
    print("V04 VISUAL RESULT ",count-failures,"/",count," passed")
    quit(0 if failures==0 else 1)
