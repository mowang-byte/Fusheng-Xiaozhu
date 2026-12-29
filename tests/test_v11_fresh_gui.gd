extends SceneTree
## Instantiates the actual game entry and routes keyboard/mouse events through
## Viewport input, GUI button signals, world interactions and Game autoload.
## Positions set by _place are test fixtures, not proof of walking a route.
## V1.1 fresh entry: no resources/cash injected; positions only deterministic interaction fixtures.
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


func _snapshot(name:String) -> void:
    if DisplayServer.get_name()=="headless": return
    await _frames(4)
    var img:=root.get_texture().get_image()
    img.save_png("res://evidence/v11-integration/"+name+".png")

func _button_by_name(node:Node,name:String)->void:
    var b:=_find_button(node,name)
    _check(is_instance_valid(b) and not b.disabled,"button "+name)
    if b and not b.disabled: await _button_click(b)

func _at_e(pos:Vector2)->void:
    await _place(pos)
    await _tap(KEY_E)

func _field_click(idx:int)->void:
    var cell:Vector2i=world._field_cell(idx)
    var local_pos:Vector2=world.tiles.map_to_local(cell)
    await _place(local_pos+Vector2(0,20))
    await _click(world.get_global_transform_with_canvas()*local_pos)

func _night()->void:
    await _at_e(Vector2(123,178))
    _check(hud.modal=="sleep","real door opens sleep dialog")
    if hud.modal=="sleep":
        await _button_by_name(hud.overlay,"安心休息")
        await _physics(3)

func _run()->void:
    create_timer(60.0,true).timeout.connect(func():printerr("V11 fresh GUI timeout");quit(3))
    game=root.get_node("Game")
    game.save_path="user://v11-fresh-gui-%d.save"%OS.get_process_id()
    _cleanup()
    game.notice.connect(func(message:String):log_notices.append(message))
    root.size=Vector2i(640,360)
    app=load("res://scenes/main.tscn").instantiate();root.add_child(app)
    await _frames(4)
    await _snapshot("01-title")
    await _button_by_name(app.menu_root,"新游戏")
    await _snapshot("02-intro")
    await _button_by_name(app.menu_root,"入院")
    await _physics(4)
    world=app.world;hud=app.hud
    _check(game.day==1 and game.coins==8 and game.item_count("cabbage_seed")==2 and game.item_count("wood")==0,"live entry from zero material inventory")
    _check(str(world.house_sprite.texture.resource_path).contains("house_ruined"),"initial actual ruined house sprite")
    await _snapshot("03-first-morning")
    await _place(Vector2(435,245))
    await _tap(KEY_F)
    await _tap(KEY_E)
    _check(game.thirst>=99 and game.water==6,"F drink + E fill water through actual input")
    await _tap(KEY_G)
    _check(hud.modal=="progression" and game.world_frozen,"G actual growth ledger opens")
    if hud.modal=="progression":
        await _snapshot("04-growth-ledger")
        var found:=false
        for row in hud.progress_rows:
            if row.id=="water":
                await _button_click(row.claim);found=true;break
        _check(found and game.progression.claimed.has("water") and game.coins==10,"water reward real button claim")
        await _tap(KEY_ESCAPE)
    await _tap(KEY_4)
    await _field_click(0)
    await _field_click(1)
    _check(game.fields[0].stage=="seed" and game.fields[1].stage=="seed" and game.item_count("cabbage_seed")==0,"two seeds planted using real screen/camera click")
    await _tap(KEY_3)
    await _field_click(0)
    await _field_click(1)
    _check(game.fields[0].watered and game.fields[1].watered,"two fields watered using real screen/camera click")
    await _snapshot("05-seedlings")
    await _at_e(Vector2(274,144))
    await _at_e(Vector2(592,257))
    _check(game.item_count("wood")==2 and game.item_count("stone")==2,"wood and stone obtained from world interactions")
    await _night()
    _check(game.day==2 and game.fields[0].stage=="seedling","sleep day1 grows actual crop")
    await _at_e(Vector2(274,144))
    _check(game.item_count("wood")==4,"renewable wood from real day2 gathering")
    await _tap(KEY_G)
    if hud.modal=="progression":
        await _button_click(hud.progress_tabs["repair"])
        await _snapshot("06-repair-before")
        _check(not hud.progress_buttons.repair.disabled,"repair unlocked with actual earned materials")
        await _button_click(hud.progress_buttons.repair)
        _check(game.progression.home_level==1 and game.item_count("wood")==1 and game.item_count("stone")==0,"live repair consumes genuine wood+stone")
        await _tap(KEY_ESCAPE)
    else: _check(false,"growth ledger accessible on day2")
    _check(str(world.house_sprite.texture.resource_path).contains("house_repaired"),"real repair changes house sprite")
    await _place(Vector2(280,176))
    await _snapshot("07-repaired-house")
    await _tap(KEY_3)
    await _field_click(0)
    await _field_click(1)
    await _night()
    _check(game.day==3 and game.fields[0].stage=="mature","actual second night matures crop")
    await _at_e(Vector2(48,225))
    _check(game.item_count("cabbage")==1,"actual E harvest")
    await _at_e(Vector2(204,178))
    _check(hud.modal=="trade","real crate trade opens")
    if hud.modal=="trade":
        await _button_click(hud.trade_button)
        _check(game.first_sale_rewarded and game.item_count("cabbage")==0 and game.coins>=40,"actual first crop sale rewards")
        await _snapshot("08-first-sale")
        await _tap(KEY_ESCAPE)
    app.show_pause()
    await _frames(4)
    await _button_by_name(app.menu_root,"保存进度")
    _check(is_instance_valid(app.status_label) and app.status_label.text.contains("已保存"),"pause save button actually wrote data")
    var expected:Dictionary=game._state(game.player_position)
    var persisted:Dictionary=game._read_json(game.save_path)
    print("BEFORE TITLE day=",game.day," coins=",game.coins," sale=",game.first_sale_rewarded," home=",game.progression.home_level," persisted=",persisted.get("coins"),"/",persisted.get("first_sale_rewarded")," status=",app.status_label.text if is_instance_valid(app.status_label) else "<none>")
    app.show_title();await _frames(3)
    await _button_by_name(app.menu_root,"继续游戏")
    await _physics(3)
    print("AFTER CONTINUE day=",game.day," coins=",game.coins," sale=",game.first_sale_rewarded," home=",game.progression.home_level," title=",app.title_open," status=",app.status_label.text if is_instance_valid(app.status_label) else "<none>")
    _check(game.day==3 and game.progression.home_level==1 and game.first_sale_rewarded and game.coins==expected.coins,"title Continue exact fresh survival progress")
    _cleanup()
    print("RESULT V11 fresh GUI: ",checks-failures,"/",checks," passed")
    await root.get_node("Soundscape").shutdown_audio()
    quit(0 if failures==0 else 1)
