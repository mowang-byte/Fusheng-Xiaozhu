extends SceneTree
var game:Node
var main:Node
var checks:=0
var fails:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:fails+=1;printerr("FAIL ",label)
func _button(node:Node,label:String)->Button:
    if node is Button and node.text==label:return node
    for child in node.get_children():
        var b:=_button(child,label)
        if b:return b
    return null
func _click(node:Node,label:String)->bool:
    var b:=_button(node,label)
    if not b or b.disabled:return false
    b.pressed.emit();await process_frame;return true
func _hop(id:String)->void:
    main.world.emit_signal("request_travel",id)
    await process_frame;await process_frame
func _settle()->void:
    for i in range(3):
        await physics_frame;await process_frame
func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://v14-main-garden-%d.save"%OS.get_process_id()
    main=load("res://scenes/main.tscn").instantiate();root.add_child(main)
    _check(ProjectSettings.get_setting("application/config/version")=="1.4.0" and main.title_open,"V1.4 title metadata actual")
    _check(await _click(main.menu_root,"新游戏") and main.subpage=="intro","actual first user intro")
    _check(await _click(main.subpage_root,"入院") and game.day==1 and game.coins==8 and not game.progression.legacy and not game.garden_expanded(),"normal survival start no grants")
    # Explicit late-game fixture for runtime expanded rebuild/position lifecycle.
    main.start_new(false,true)
    while game.day<12:game.sleep_day()
    game.coins=1000
    game.add_item("wood",40);game.add_item("stone",40);game.add_item("fiber",15)
    await _hop("yard")
    _check(main.world.map_size==Vector2i(20,12) and not main.world.expanded,"old actual yard map unchanged")
    var old_item:String=game.place_build("bench",Vector2i(4,2))
    _check(not old_item.is_empty(),"actual old area build")
    main.world.player.position=Vector2(225,260)
    main.world.player.velocity=Vector2.ZERO
    await _settle()
    var coordinate:Vector2=game.player_position
    var old_world:Node=main.world
    var old_hud:Node=main.hud
    main.hud.open_garden("expansion")
    _check(main.hud.modal=="garden" and game.world_frozen and not main.hud.garden_buttons.expand.disabled,"actual expansion modal ready")
    var before_money:int=game.coins
    main.hud.garden_buttons.expand.pressed.emit()
    await _settle()
    _check(game.garden_expanded() and main.world.expanded and main.world.map_size==Vector2i(36,20) and game.coins==before_money-420,"actual GUI button purchase/rebuild east yard")
    _check(not is_instance_valid(old_world) and not is_instance_valid(old_hud) and not game.world_frozen and not main.hud.has_modal(),"deferred rebuild retires views/closes modal/unfreezes")
    _check(game.player_position.distance_to(coordinate)<1 and game.buildings.has(old_item) and main.world.camera.limit_right==1152 and main.world.camera.limit_bottom==640,"old position/building retained and expanded camera limits")
    var placed:=true
    for row in [["garden_arch",20,2],["stone_path",20,3],["pebble_path",21,3],["stepping_stone",21,4],["stone_lantern",22,4]]:
        placed=placed and not game.place_build(row[0],Vector2i(row[1],row[2])).is_empty()
    _check(placed and game.garden_theme_status("moon_path").qualifies,"actual expanded-area spatial theme")
    _check(game.claim_garden_theme("moon_path") and game.invite_garden_visitor("moon_path"),"actual expanded-area claim and scheduled visitor")
    main.world.player.position=Vector2(730,400);main.world.player.velocity=Vector2.ZERO
    await _settle()
    coordinate=game.player_position
    main.show_pause()
    var save:=_button(main.menu_root,"保存进度")
    if save:save.pressed.emit()
    var raw:=FileAccess.get_file_as_string(game.save_path)
    var before:Dictionary=game.garden.duplicate(true)
    main.show_title();await process_frame
    _check(await _click(main.menu_root,"继续游戏") and game.current_map=="yard" and main.world.expanded and main.world.map_size==Vector2i(36,20),"title continue rebuilds actual expanded yard")
    _check(game.player_position.distance_to(coordinate)<1 and game.garden==before and FileAccess.get_file_as_string(game.save_path)==raw and not game.world_frozen,"expanded coordinates/state/bytes exact continue")
    await _hop("home")
    _check(game.current_map=="home","yard travel remains")
    await _hop("yard")
    _check(main.world.expanded and game.garden==before and game.garden_theme_status("moon_path").qualifies,"reenter garden retains expanded layout and visitor")
    main.show_title()
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
    print("V1.4 MAIN GARDEN ",checks-fails,"/",checks)
    quit(0 if fails==0 else 1)
