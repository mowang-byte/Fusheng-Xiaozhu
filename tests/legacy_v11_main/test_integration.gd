# V1.1 fixture copy; original remains unchanged. Explicit legacy state except live title new-start.
extends SceneTree
## Instantiates the actual game entry and routes keyboard/mouse events through
## Viewport input, GUI button signals, world interactions and Game autoload.
## Positions set by _place are test fixtures, not proof of walking a route.
## Real wall/water/bridge and walking tests send held WASD events for physics frames.
var app: Node
var game: Node
var world: Node2D
var hud: CanvasLayer
var failures := 0
var checks := 0
var original_path := ""
var log_notices: Array[String] = []

func _initialize() -> void:
    call_deferred("_run")

func _check(condition: bool, label: String) -> void:
    checks += 1
    print("PASS " + label) if condition else printerr("FAIL " + label)
    if not condition: failures += 1

func _frames(count: int = 1) -> void:
    for i in count:
        await process_frame

func _physics(count: int = 1) -> void:
    for i in count:
        await physics_frame
        await process_frame

func _key(code: int, down: bool) -> void:
    var ev := InputEventKey.new()
    ev.keycode=code
    ev.physical_keycode=code
    ev.pressed=down
    Input.parse_input_event(ev)
    Input.flush_buffered_events()

func _tap(code: int) -> void:
    _key(code,true)
    await _frames()
    _key(code,false)
    await _frames(2)

func _hold(code: int, frames: int) -> void:
    _key(code,true)
    await _physics(frames)
    _key(code,false)
    await _physics(2)

func _mouse(position: Vector2, pressed: bool) -> void:
    var motion := InputEventMouseMotion.new()
    motion.position=position
    motion.global_position=position
    root.push_input(motion, true)
    var click := InputEventMouseButton.new()
    click.button_index=MOUSE_BUTTON_LEFT
    click.position=position
    click.global_position=position
    click.pressed=pressed
    root.push_input(click,true)

func _click(position: Vector2) -> void:
    if DisplayServer.get_name() != "headless":
        root.warp_mouse(position)
        await _frames(2)
    _mouse(position,true)
    await _frames()
    _mouse(position,false)
    await _frames(2)

func _place(position: Vector2) -> void:
    world.player.position=position
    world.player.velocity=Vector2.ZERO
    await _physics(3)

func _find_button(parent: Node, label: String) -> Button:
    if parent is Button and parent.text==label: return parent
    for child in parent.get_children():
        var found := _find_button(child,label)
        if found != null: return found
    return null

func _button_click(button: Button) -> bool:
    if not is_instance_valid(button): return false
    # Position in viewport's 640x360 logical coordinates, not desktop pixels.
    await _click(button.get_global_rect().get_center())
    return true

func _cleanup() -> void:
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))

func _run() -> void:
    create_timer(30.0,true).timeout.connect(func(): printerr("Integration timeout"); quit(3))
    game=root.get_node_or_null("Game")
    if game==null:
        printerr("Missing Game autoload");quit(2);return
    original_path=game.save_path
    game.save_path="user://integration-test-%d.save"%OS.get_process_id()
    _cleanup()
    game.notice.connect(func(message:String):log_notices.append(message))
    root.size=Vector2i(640,360)
    app=load("res://scenes/main.tscn").instantiate()
    root.add_child(app)
    await _frames(3)
    _check(app.title_open and not game.active_game,"main scene opens actual title, time stopped")
    app.start_new(false,true)
    await _physics(3)
    world=app.world;hud=app.hud
    if not is_instance_valid(world) or not is_instance_valid(hud):
        printerr("Missing world or HUD");quit(2);return
    _check(not app.title_open and game.active_game and world.player is CharacterBody2D and world.tiles is TileMapLayer,"new game builds actual world")
    _check(hud.clock_label.text.contains("08:20") and hud.coins_label.text.contains("368") and hud.slot_buttons.size()==8,"HUD reflects initial state and 8 toolbar buttons")

    # Movement fixtures: isolated open space, below main wall, left of water/bridge.
    await _place(Vector2(300,210))
    var before: Vector2=world.player.position
    await _hold(KEY_D,20)
    _check(world.player.position.x>before.x+10,"held physical D moves real player")
    before=world.player.position
    await _hold(KEY_S,15)
    _check(world.player.position.y>before.y+8,"held physical S moves real player")
    before=world.player.position
    await _hold(KEY_A,15)
    _check(world.player.position.x<before.x-8,"held physical A moves real player left")
    before=world.player.position
    await _hold(KEY_W,15)
    _check(world.player.position.y<before.y-8,"held physical W moves real player up")
    await _place(Vector2(130,175))
    await _hold(KEY_W,50)
    print("wall position ",world.player.position)
    _check(world.player.position.y>147 and world.player.position.y<175,"actual wall collider blocks upward motion")
    await _place(Vector2(455,180))
    await _hold(KEY_D,75)
    print("water position ",world.player.position)
    _check(world.player.position.x<480 and world.player.position.x>455,"actual river collider blocks rightward motion")
    await _place(Vector2(455,124))
    await _hold(KEY_D,100)
    print("bridge position ",world.player.position)
    _check(world.player.position.x>577,"actual bridge allows crossing creek")
    before=world.player.position
    await _hold(KEY_A,100)
    _check(world.player.position.x<480 and world.player.position.x<before.x,"actual bridge allows return crossing")

    await _tap(KEY_3)
    _check(game.selected_slot==2,"physical 3 selects watering can through HUD")
    await _place(Vector2(435,245))
    await _tap(KEY_E)
    _check(game.water==6 and hud.slot_counts[2].text.contains("6"),"physical E well interaction fills water and refreshes HUD")
    await _place(Vector2(65,248))
    # Cell 4 at (48,240); close enough for left click.
    await _click(world.get_global_transform_with_canvas()*Vector2(48,240))
    print("watering state: water ",game.water,", stage ",game.fields[4])
    _check(game.fields[4]["watered"] and game.water==5 and game.stamina==98,"mouse click on seedling waters via real world input")
    await _click(world.get_global_transform_with_canvas()*Vector2(48,240))
    _check(game.water==5 and game.stamina==98,"repeated world click does not consume")
    await _tap(KEY_B)
    _check(hud.modal=="bag" and hud.inventory_buttons.size()==24 and game.world_frozen,"physical B opens real 24-slot inventory")
    var frozen_pos:Vector2=world.player.position
    var frozen_minute:int=game.minute
    await _hold(KEY_W,12)
    game._process(7.0)
    _check(world.player.position.distance_to(frozen_pos)<0.05 and game.minute==frozen_minute,"bag freezes movement and time")
    var bag_notice_count:=log_notices.size()
    await _click(world.get_global_transform_with_canvas()*Vector2(80,240))
    _check(game.water==5 and not game.fields[5]["watered"] and log_notices.size()==bag_notice_count,"bag overlay blocks world click")
    await _tap(KEY_ESCAPE)
    _check(not hud.has_modal() and not app.pause_open and not game.world_frozen,"Esc closes bag instead of opening pause")

    await _place(Vector2(48,225))
    await _tap(KEY_E)
    _check(game.item_count("cabbage")==1 and not world.crop_sprites[0].visible,"E harvest removes actual visible crop and adds inventory")
    await _place(Vector2(204,178))
    await _tap(KEY_E)
    _check(hud.modal=="trade" and game.world_frozen,"E at crate opens real trade UI via world signal")
    if hud.modal=="trade":
        _check(hud.trade_summary.text.contains("12") and not hud.trade_button.disabled,"trade shows quantity and price before confirmation")
        await _button_click(hud.trade_button)
        _check(game.coins==400 and game.first_sale_rewarded and hud.coins_label.text.contains("400"),"click actual trade confirm sells cabbage and refreshes HUD")
        await _button_click(hud.trade_choices[2])
        _check(hud.trade_summary.text.contains("4") and hud.trade_buy,"click buy seeds updates displayed price")
        await _button_click(hud.trade_button)
        _check(game.coins==396 and game.item_count("cabbage_seed")==6,"click buy confirmation spends exactly 4")
        # Click actual close button; underlying world position is far from it anyway,
        # then inspect that this release did not produce a world interaction notice.
        var close_button := _find_button(hud.overlay,"×")
        var state_before:Dictionary=game._state(game.player_position).duplicate(true)
        var notice_before:=log_notices.size()
        await _button_click(close_button)
        _check(not hud.has_modal() and not game.world_frozen,"click close trade window exits modal")
        _check(game.water==state_before["water"] and game.coins==state_before["coins"] and log_notices.size()==notice_before,"close click does not dispatch world action / distance notice")
    else:
        _check(false,"trade unavailable: price, purchase, close tests skipped")

    await _place(Vector2(123,178))
    await _tap(KEY_E)
    _check(hud.modal=="sleep" and game.world_frozen,"E at door opens sleep confirmation")
    if hud.modal=="sleep":
        var day_before:int=game.day
        await _button_click(_find_button(hud.overlay,"安心休息"))
        print("sleep state: day ",game.day,", minute ",game.minute,", plot ",game.fields[4])
        _check(game.day==day_before+1 and game.minute==360 and game.fields[4]["stage"]=="mature" and game.has_save(),"actual confirm sleep advances once, grows crop and autosaves")
    else:
        _check(false,"sleep confirmation unavailable")
    await _tap(KEY_ESCAPE)
    _check(app.pause_open and paused and game.world_frozen,"Esc opens pause menu and freezes tree")
    await _tap(KEY_ESCAPE)
    _check(not app.pause_open and not paused and not game.world_frozen,"Esc closes pause and unfreezes")
    app.show_title()
    await _frames(3)
    _check(app.title_open and not game.active_game,"return title removes live world and stops simulation")
    app.resume_game()
    await _physics(3)
    _check(not app.title_open and app.world.player.position.distance_to(game.player_position)<.1 and app.hud.clock_label.text.contains("06:00"),"resume actual saved scene restores player and HUD")
    _cleanup()
    game.save_path=original_path
    print("RESULT ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
