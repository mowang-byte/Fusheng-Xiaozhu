# V1.1 fixture copy; original remains unchanged. Explicit legacy state except live title new-start.
extends SceneTree
## Real instantiated world: animated sprite resources, pets, lights, camera and
## loadable assets. Explicit positions set test fixtures; no screenshot synthesis.
var game: Node
var main: Node
var world: Node
var count := 0
var failures := 0
func _initialize() -> void:
    call_deferred("_run")
func _check(ok: bool, label: String) -> void:
    count += 1
    print(("PASS " if ok else "FAIL ") + label)
    if not ok: failures += 1
func _frames(n: int) -> void:
    for i in n: await physics_frame
func _run() -> void:
    game = root.get_node("Game")
    game.save_path = "user://ambience-test-%d.save" % OS.get_process_id()
    main = load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    main.start_new(false,true)
    world = main.world
    await _frames(3)
    var sprites: SpriteFrames = world.player_sprite.sprite_frames
    var animation_ok := true
    for direction in ["down","up","left","right"]:
        for action in ["idle","walk","tool"]:
            var a: String = action+"_"+direction
            var c := 2 if action=="idle" else (4 if action=="walk" else 3)
            if not sprites.has_animation(a) or sprites.get_frame_count(a)<c:
                animation_ok = false
    _check(animation_ok,"four-direction 2 idle / 4 walk / 3 tool frames")
    var cat_before: Vector2 = world.cat.position
    # Actual E event near initial cat.
    var e := InputEventKey.new()
    e.keycode=KEY_E
    e.physical_keycode=KEY_E
    e.pressed=true
    Input.parse_input_event(e)
    Input.flush_buffered_events()
    await _frames(2)
    e=InputEventKey.new()
    e.keycode=KEY_E
    e.physical_keycode=KEY_E
    Input.parse_input_event(e)
    Input.flush_buffered_events()
    _check(world.cat_follow>0,"E interaction enables pet follow")
    Input.action_press("move_down")
    await _frames(24)
    Input.action_release("move_down")
    _check(world.cat.position.distance_to(cat_before)>2,"cat follows moving player")
    _check(world.chickens.size()==3 and world.chicken_sprites[0].sprite_frames.has_animation("peck_left"),"chickens have independent peck animation")
    _check(root.get_camera_2d()!=null and root.get_camera_2d().get_parent()==world.player,"active camera follows player")
    var day_color: Color = world.night.color
    game.minute=1320
    game.changed.emit()
    _check(world.night.color.v < day_color.v and world.lamp_glows[0].modulate.a>0.5,"night tint and lantern glow activate")
    game.minute=420
    game.changed.emit()
    _check(world.night.color.is_equal_approx(Color.WHITE) and world.lamp_glows[0].modulate.a==0,"morning resets tint and lantern")
    var good := true
    for path in world._textures.keys():
        if not ResourceLoader.exists(path):
            good = false
            printerr("MISSING ",path)
    _check(good,"no fallback textures used by courtyard")
    _check(world.sorted.y_sort_enabled,"foot-level Y sorting enabled")
    print("AMBIENCE RESULT ",count-failures,"/",count," passed")
    quit(0 if failures==0 else 1)
