extends SceneTree
## Actual Godot/OpenGL window capture; fixtures position the player and prepare
## gear, then the combat screenshot sends a real SPACE event through ForestWorld.
var main: Node
var game: Node
var captures:=0
var output_dir:String
func _initialize()->void: call_deferred("_run")
func _capture(name:String)->void:
    await process_frame
    await process_frame
    await RenderingServer.frame_post_draw
    var img:=root.get_texture().get_image()
    if img==null or img.is_empty(): printerr("ERROR missing Godot viewport");return
    var err:=img.save_png(output_dir.path_join(name+".png"))
    print("CAPTURE ",name," viewport ",img.get_size()," window ",DisplayServer.window_get_size()," status ",err)
    if err==OK: captures+=1
    if OS.has_feature("linux") and FileAccess.file_exists("/usr/bin/import"):
        var out:Array=[]
        var handle:=DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE)
        var status:=OS.execute("/usr/bin/import",["-window",str(handle),output_dir.path_join(name+"-window.png")],out,true)
        print("WINDOW_CAPTURE ",name," status ",status)
func _key(code:int)->void:
    var down:=InputEventKey.new()
    down.keycode=code
    down.physical_keycode=code
    down.pressed=true
    root.push_input(down,true)
func _run()->void:
    output_dir=ProjectSettings.globalize_path("res://evidence")
    DirAccess.make_dir_recursive_absolute(output_dir)
    game=root.get_node("Game")
    game.save_path="user://capture-v04-%d.save"%OS.get_process_id()
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    await _capture("00-title")
    main.start_new(false)
    await process_frame
    game.gather("fiber")
    game.craft("rope")
    main.hud.open_craft("craft")
    for i in main.hud.craft_recipes.size():
        if main.hud.craft_recipes[i].get("id","")=="wooden_blade": main.hud._select_recipe(i)
    await _capture("01-equipment-crafting")
    main.hud.craft_confirm.pressed.emit()
    main.hud.close_modal()
    if not game.equip_item("wooden_blade"): printerr("ERROR gear fixture failed");quit(1);return
    await process_frame
    main.hud.open_bag()
    for i in game.inventory.size():
        if game.inventory[i].get("id","")=="wooden_blade": main.hud._inventory_select(i)
    await _capture("02-equipment-bag")
    main.hud.close_modal()
    await process_frame
    main.world.request_travel.emit("village")
    await process_frame
    await process_frame
    main.world.request_travel.emit("forest")
    await process_frame
    await process_frame
    if game.current_map!="forest": printerr("ERROR forest not entered");quit(1);return
    await create_timer(3.6).timeout
    await _capture("03-forest")
    # Visual fixtures put the player in melee reach. Actual state change follows
    # the production forest Space event, not a painted health indicator.
    var enemy: CharacterBody2D=main.world.enemy_bodies["boar"]
    main.world.player.position=enemy.position+Vector2(-32,0)
    await physics_frame
    var before_hp: int=game.enemy_hp["boar"]
    _key(KEY_SPACE)
    await process_frame
    print("Combat actual Space HP ",before_hp," -> ",game.enemy_hp["boar"])
    if game.enemy_hp["boar"]>=before_hp: printerr("ERROR actual Space attack not applied");quit(1);return
    await _capture("04-combat")
    main.world.player.position=Vector2(80,289)
    await physics_frame
    game.minute=1320
    game.changed.emit()
    await create_timer(.5).timeout
    await _capture("05-forest-night")
    game.minute=500
    game.changed.emit()
    DisplayServer.window_set_position(Vector2i(0,0))
    DisplayServer.window_set_size(Vector2i(1920,1080))
    DisplayServer.window_set_position(Vector2i(0,0))
    await create_timer(.9).timeout
    await _capture("06-forest-1920x1080")
    print("CAPTURES ",captures,"/7")
    quit(0 if captures==7 else 1)
