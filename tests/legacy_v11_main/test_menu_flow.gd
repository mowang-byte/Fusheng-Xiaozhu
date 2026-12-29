# V1.1 fixture copy; original remains unchanged. Explicit legacy state except live title new-start.
extends SceneTree
var checks := 0
var errors := 0
var game: Node
var main: Node

func _initialize() -> void:
    call_deferred("_run")

func _check(cond: bool, label: String) -> void:
    checks += 1
    if cond: print("PASS ", label)
    else: 
        errors += 1
        printerr("FAIL ", label)

func _button(node: Node, label: String) -> Button:
    if node is Button and node.text == label:
        return node
    for child in node.get_children():
        var found := _button(child, label)
        if found: return found
    return null

func _press(label: String) -> void:
    var btn := _button(main.menu_root,label)
    _check(btn!=null and not btn.disabled, "menu action "+label)
    if btn and not btn.disabled: btn.pressed.emit()

func _cleanup() -> void:
    for suffix in ["", ".bak", ".tmp", ".bak.tmp"]:
        var path: String = game.save_path + suffix
        if FileAccess.file_exists(path):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _run() -> void:
    game = root.get_node("Game")
    var previous: String = game.save_path
    game.save_path = "user://menu-smoke-%d.save" % OS.get_process_id()
    _cleanup()
    main = load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    _check(main.title_open and not game.active_game, "title opens with frozen inactive world")
    var continue_btn := _button(main.menu_root,"继续游戏")
    _check(continue_btn != null and continue_btn.disabled, "continue disabled without save")
    _press("新游戏")
    await process_frame
    _press("跳过序章")
    _check(not main.title_open and game.active_game and game.coins==8 and game.minute==360,"new game entered at correct initial state")
    _check(game.has_save(),"new game persisted")
    main.show_pause()
    _check(main.pause_open and paused and game.world_frozen,"pause freezes clock and world")
    game.coins = 400
    _press("保存进度")
    _check(game.has_save(),"save menu writes valid file")
    game.coins = 451
    _press("读取存档")
    _check(is_instance_valid(main.confirmation),"load asks for confirmation")
    _press("确定")
    _check(not paused and game.coins==400 and game.active_game,"load reconstructs world and saved value")
    main.show_pause()
    _press("继续游戏")
    _check(not paused and not main.pause_open and not game.world_frozen,"continue resumes")
    main.show_pause()
    _press("返回标题")
    _press("确定")
    _check(main.title_open and not game.active_game,"return title stops game")
    _press("新游戏")
    _check(is_instance_valid(main.confirmation),"overwrite warning is shown")
    _press("取消")
    _check(main.title_open and game.has_save(),"cancel keeps existing saved progress")
    await process_frame
    _press("继续游戏")
    _check(game.active_game and game.coins==400,"continue loads existing save")
    main.show_title()
    _cleanup()
    game.save_path = previous
    print("MENU_SMOKE ",checks-errors,"/",checks)
    quit(0 if errors==0 else 1)
