extends SceneTree
## Real Godot viewport recording for private playtest evidence.
## Segment 1: normal title-created new survival, held WASD. Segment 2–3:
## deterministic visualization fixture (late garden funds/materials, actual map
## routes and actual building transactions; not claimed as natural playthrough).
var game:Node
var app:Node
var n:=0
var directory:=""
func _initialize()->void:call_deferred("_run")
func _frames(count:int)->void:
    for i in count:await process_frame
func _button(node:Node,label:String)->Button:
    if node is Button and node.text==label:return node
    for child in node.get_children():
        var result:=_button(child,label)
        if result:return result
    return null
func _hold_key(key:int,pressed:bool)->void:
    if key==0:return
    var event:=InputEventKey.new()
    event.physical_keycode=key;event.keycode=key;event.pressed=pressed
    Input.parse_input_event(event);Input.flush_buffered_events()
func _capture(seconds:float,key:int=0)->void:
    _hold_key(key,true)
    var until:=Time.get_ticks_msec()+int(seconds*1000)
    # Screen framebuffer is truly rendered by Godot; record frames in order.
    while Time.get_ticks_msec()<until:
        await process_frame
        await RenderingServer.frame_post_draw
        var img:=root.get_texture().get_image()
        if img.get_size()!=Vector2i(1280,720):img.resize(1280,720,Image.INTERPOLATE_NEAREST)
        img.save_png("%s/frame%05d.png"%[directory,n]);n+=1
        await create_timer(.075,true).timeout
    _hold_key(key,false)
    await _frames(3)
func _hop(map_id:String)->bool:
    app.world.request_travel.emit(map_id)
    for i in 12:await process_frame
    return game.current_map==map_id
func _run()->void:
    if DisplayServer.get_name()=="headless":quit(2);return
    directory=OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size()>0 else "/tmp/fusheng-motion"
    DirAccess.make_dir_recursive_absolute(directory)
    game=root.get_node("Game")
    game.save_path="user://motion-preview-%d.save"%OS.get_process_id()
    app=load("res://scenes/main.tscn").instantiate();root.add_child(app)
    root.size=Vector2i(1280,720)
    await _frames(5)
    # Actual title and user new game intro.
    await _capture(.9)
    _button(app.menu_root,"新游戏").pressed.emit();await _frames(3)
    _button(app.menu_root,"入院").pressed.emit();await _frames(8)
    if not game.active_game or game.day!=1 or game.coins!=8:quit(3);return
    await _capture(2.0,KEY_D)
    await _capture(1.2,KEY_S)
    # Use legal map transition signals for reproducible demonstration.
    if not await _hop("village") or not await _hop("tea_hills"):quit(4);return
    await _capture(2.4,KEY_W)
    await _capture(1.1,KEY_D)
    if not await _hop("village") or not await _hop("forest") or not await _hop("creek_valley"):quit(5);return
    app.world.player.position=Vector2(384,312);await _frames(6)
    await _capture(2.3,KEY_D)
    # Late garden visual fixture. Seed resources only for the filming scene.
    app.start_new(false,true);game.coins=2500
    for id in ["wood","stone","fiber","herb","lotus_root"]:
        game.add_item(id,70)
    game.day=12;game.refresh_calendar()
    if not await _hop("yard") or not game.expand_garden():quit(6);return
    await _frames(12)
    var layout=[["garden_arch",20,2],["stone_path",20,3],["pebble_path",21,3],["stepping_stone",21,4],["stone_lantern",22,4],
         ["tea_table",25,2],["bamboo_lattice",25,3],["bench",27,2],["flower_bed",24,4],
         ["viewing_pavilion",29,8],["lotus_basin",31,8],["stone_path",29,10],["flower_pot",31,10],
         ["garden_rock",23,9],["flower_bed",24,10],["willow_planter",21,10]]
    var built=0
    for row in layout:
        if not game.place_build(row[0],Vector2i(row[1],row[2])).is_empty():built+=1
    await _frames(8)
    app.world.player.position=Vector2(650,196);await _frames(8)
    game.minute=930;game.refresh_calendar()
    await _capture(3.2,KEY_D)
    app.world.player.position=Vector2(850,350);await _frames(8)
    game.minute=1200;game.refresh_calendar()
    await _capture(2.2,KEY_D)
    await root.get_node("Soundscape").shutdown_audio()
    print("ACTUAL_MOTION_CLIP frames=",n," actual garden placed=",built," expansion=",game.garden_expanded())
    quit(0 if n>=80 and built>=10 else 7)
