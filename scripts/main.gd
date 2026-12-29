extends Node
## Main entry, title menu and pause/navigation state.
## The scene children inherit a pausable mode; menus alone process while paused.
const FONT = preload("res://assets/fonts/NotoSansSC.otf")
const TITLE_FONT = preload("res://assets/fonts/NotoSerifSC.otf")
const SEAL = preload("res://assets/v11_ui/seal.png")
const PANEL_TEXTURE = preload("res://assets/v11_ui/paper_panel.png")
const SLOT_TEXTURE = preload("res://assets/v11_ui/slot.png")
const SLOT_GOLD = preload("res://assets/v11_ui/slot_selected.png")
const WORLD_SCRIPT = preload("res://scripts/world.gd")
const VILLAGE_SCRIPT_PATH = "res://scripts/village_world.gd"
const FOREST_SCRIPT_PATH = "res://scripts/forest_world.gd"
const YARD_SCRIPT_PATH = "res://scripts/yard_world.gd"
const SHOP_SCRIPT_PATH = "res://scripts/shop_world.gd"
const ESTATE_SCRIPT_PATH = "res://scripts/estate_world.gd"
const SHRINE_SCRIPT_PATH = "res://scripts/shrine_world.gd"
const TEA_HILLS_SCRIPT_PATH = "res://scripts/tea_hills_world.gd"
const CREEK_VALLEY_SCRIPT_PATH = "res://scripts/creek_valley_world.gd"
const SEASON_SCRIPT_PATH = "res://scripts/season_visual.gd"
const HUD_SCRIPT = preload("res://scripts/hud.gd")
const INK := Color("#263e36")
const CREAM := Color("#f6f1dd")
const WOOD := Color("#386f61")

var title_world: Node2D
var world: Node2D
var season_visual: Node
var hud: CanvasLayer
var menu_layer: CanvasLayer
var menu_root: Control
var pause_open: bool = false
var title_open: bool = false
var confirmation: VBoxContainer
var status_label: Label
var travel_pending: bool = false
var travel_epoch: int = 0
var respawn_pending: bool = false
var garden_rebuild_pending: bool = false
var quit_pending: bool = false
var subpage: String = ""
var subpage_root: ColorRect
var settings_status: Label
var settings_scale_buttons: Array[Button] = []
var settings_fullscreen_button: Button
var settings_music_slider: HSlider
var settings_effects_slider: HSlider
var settings_music_label: Label
var settings_effects_label: Label
var settings_music_mute: Button
var settings_effects_mute: Button
var settings_ambient_slider: HSlider
var settings_ambient_label: Label
var settings_ambient_mute: Button

func _ready() -> void:
    # Configure after resource import; avoids editor first-scan missing font cache.
    ThemeDB.get_default_theme().default_font = FONT
    process_mode = Node.PROCESS_MODE_ALWAYS
    menu_layer = CanvasLayer.new()
    menu_layer.layer = 30
    add_child(menu_layer)
    Game.respawn_requested.connect(_queue_respawn)
    Game.garden_expanded_signal.connect(_queue_garden_rebuild)
    show_title()
    # Used for isolated screenshot/testing only. Normal launch always shows title.
    var args := OS.get_cmdline_user_args()
    if "--game" in args:
        start_new(false,not ("--fresh-test" in args))
        if "--fresh-test" in args:
            if Game.day==1 and Game.coins==8 and Game.item_count("cabbage_seed")==2 and not Game.progression["legacy"]:
                print("PACK_FRESH_SURVIVAL_READY")
            else:
                push_error("Packed fresh survival start mismatch")
        if Game.current_map != "home" or not is_instance_valid(world) or world.get_script().resource_path != "res://scripts/world.gd":
            push_error("Home command-line test could not enter home")
        else:
            print("PACK_HOME_READY")
        if "--village" in args or "--forest" in args or "--shop" in args or "--estate" in args or "--shrine" in args or "--tea_hills" in args or "--creek_valley" in args:
            _switch_map("village")
            if Game.current_map != "village" or not is_instance_valid(world) or world.get_script().resource_path != VILLAGE_SCRIPT_PATH:
                push_error("Village command-line test could not enter village")
            else:
                print("PACK_VILLAGE_READY")
        if "--forest" in args or "--estate" in args or "--shrine" in args or "--creek_valley" in args:
            _switch_map("forest")
            if Game.current_map != "forest" or not is_instance_valid(world) or world.get_script().resource_path != FOREST_SCRIPT_PATH:
                push_error("Forest command-line test could not enter forest")
            else:
                print("PACK_FOREST_READY")
        if "--yard" in args:
            if Game.current_map == "forest": _switch_map("village")
            if Game.current_map == "village": _switch_map("home")
            _switch_map("yard")
            if Game.current_map != "yard" or not is_instance_valid(world) or world.get_script().resource_path != YARD_SCRIPT_PATH:
                push_error("Yard command-line test could not enter yard")
            else:
                print("PACK_YARD_READY")
        if "--shop" in args:
            if Game.current_map == "forest": _switch_map("village")
            if Game.current_map == "yard": _switch_map("home")
            if Game.current_map == "home": _switch_map("village")
            _switch_map("shop")
            if Game.current_map != "shop" or not is_instance_valid(world) or world.get_script().resource_path != SHOP_SCRIPT_PATH:
                push_error("Shop command-line test could not enter shop")
            else:
                print("PACK_SHOP_READY")
        if "--estate" in args or "--shrine" in args:
            if Game.current_map == "shop": _switch_map("village")
            if Game.current_map == "yard": _switch_map("home")
            if Game.current_map == "home": _switch_map("village")
            if Game.current_map == "village": _switch_map("forest")
            _switch_map("estate")
            if Game.current_map != "estate" or not is_instance_valid(world) or world.get_script().resource_path != ESTATE_SCRIPT_PATH:
                push_error("Estate command-line test could not enter estate")
            else:
                print("PACK_ESTATE_READY")
        if "--shrine" in args:
            _switch_map("shrine")
            if Game.current_map != "shrine" or not is_instance_valid(world) or world.get_script().resource_path != SHRINE_SCRIPT_PATH or not Game.story["visited_shrine"]:
                push_error("Shrine command-line test could not enter shrine")
            else:
                print("PACK_SHRINE_READY")
        if "--tea_hills" in args:
            _switch_map("tea_hills")
            if Game.current_map != "tea_hills" or not is_instance_valid(world) or world.get_script().resource_path!=TEA_HILLS_SCRIPT_PATH:
                push_error("Tea Hills command-line route could not enter region")
            else:
                print("PACK_TEA_HILLS_READY")
        if "--creek_valley" in args:
            _switch_map("creek_valley")
            if Game.current_map != "creek_valley" or not is_instance_valid(world) or world.get_script().resource_path!=CREEK_VALLEY_SCRIPT_PATH:
                push_error("Creek Valley command-line route could not enter region")
            else:
                print("PACK_CREEK_VALLEY_READY")
        # PCK smoke option: test packaged dynamic rain/snow textures in each map,
        # including indoor suppression. Never writes a save.
        if "--rain-test" in args or "--snow-test" in args:
            Game.day = 7 if "--rain-test" in args else 91
            Game.refresh_calendar()
            if not is_instance_valid(season_visual) or (Game.current_map == "shop" and not season_visual.particle_sprites.is_empty()) or (Game.current_map != "shop" and season_visual.particle_sprites.is_empty()):
                push_error("Packaged weather visual not available")
            else:
                print("PACK_WEATHER_READY ", Game.current_map, " ", Game.weather_id)
        if "--garden-test" in args:
            # Explicit smoke fixture, never writes a save. Exercise the actual
            # Game purchase/rebuild path from a fresh yard view in the PCK.
            Game.day=12
            Game.refresh_calendar()
            Game.coins=1000
            Game.add_item("wood",8)
            Game.add_item("stone",6)
            var cash_before:=Game.coins
            var wood_before:=Game.item_count("wood")
            var stone_before:=Game.item_count("stone")
            if Game.current_map!="yard" or not Game.expand_garden():
                push_error("Packed garden expansion transaction failed")
            else:
                await get_tree().process_frame
                await get_tree().process_frame
                if Game.garden_expanded() and is_instance_valid(world) and bool(world.get("expanded")) and not Game.world_frozen and world.get("map_size")==Vector2i(36,20):
                    print("PACK_GARDEN_EXPANDED_READY")
                    if Game.coins==cash_before-420 and Game.item_count("wood")==wood_before-8 and Game.item_count("stone")==stone_before-6 and Game.garden_summary().buildable_cells==294:
                        print("PACK_GARDEN_ECONOMY_READY")
                    else:
                        push_error("Packed garden economy validation failed")
                else:
                    push_error("Packed expanded garden was not rebuilt")
        if not is_instance_valid(season_visual) or season_visual.weather_id != Game.weather_id:
            push_error("Season visual module not initialized")
        else:
            print("PACK_SEASON_READY ", Game.current_map, " ", season_visual.season_id, " ", season_visual.weather_id)
        if is_instance_valid(Soundscape.music_player) and Soundscape.music_player.stream != null and AudioServer.get_bus_index("Music")>=0 and AudioServer.get_bus_index("SFX")>=0 and AudioServer.get_bus_index("Ambient")>=0:
            print("PACK_AUDIO_READY")
        else:
            push_error("Packaged audio resources or buses missing")
        if Game.seed_catalog().size()>=6:
            print("PACK_CROP_READY")
        else:
            push_error("Packed crop catalog invalid")
        if MarketV12.validate_config(Game.market_cfg,Game.items) and Game.market_preview().size()>=12 and Game.market_contracts().size()>=12:
            print("PACK_MARKET_READY")
        else:
            push_error("Packed market data invalid")
        if HomesteadV13.validate_config(Game.homestead_cfg,Game.items) and Game.homestead_catalog().size()==2:
            print("PACK_HOMESTEAD_READY")
        else:
            push_error("Packed homestead config invalid")
        if Game.npc_schedules().size()>=7 and Game.sidequest_list().size()>=6 and Game.region_nodes("tea_hills").size()>=2 and Game.region_nodes("creek_valley").size()>=2:
            print("PACK_LIFE_READY")
        else:
            push_error("Packed life/region catalog invalid")
        if GardenV14.validate_config(Game.garden_cfg,Game.building_catalog,Game.items) and Game.garden_themes().size()>=6:
            print("PACK_GARDEN_READY")
        else:
            push_error("Packed garden theme config invalid")
        if "--night" in args:
            Game.minute = 22 * 60
            Game.changed.emit()
        if "--bag" in args:
            hud.open_bag.call_deferred()
        if "--trade" in args:
            hud.open_trade.call_deferred()

func _input(event: InputEvent) -> void:
    if (title_open or pause_open) and event.is_action_pressed("help_book") and not (event is InputEventKey and event.echo):
        if subpage == "help": close_subpage()
        elif subpage.is_empty() and not is_instance_valid(confirmation): show_help()
        get_viewport().set_input_as_handled()
        return
    if not event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.echo):
        return
    if not subpage.is_empty():
        close_subpage()
        get_viewport().set_input_as_handled()
        return
    if title_open:
        if is_instance_valid(confirmation):
            _clear_confirmation()
            get_viewport().set_input_as_handled()
        return
    if is_instance_valid(confirmation):
        _clear_confirmation()
    elif pause_open:
        close_pause()
    elif is_instance_valid(hud) and hud.close_modal():
        pass
    elif is_instance_valid(world) and world.has_method("cancel_build") and world.cancel_build():
        pass
    else:
        show_pause()
    get_viewport().set_input_as_handled()

func _disconnect_game_signals(target: Node) -> void:
    # queue_free is deferred: detach autoload connections before replacing a map
    # so callbacks cannot operate on its detached timers or other child nodes.
    for definition in Game.get_signal_list():
        var signal_name: StringName = definition["name"]
        for connection in Game.get_signal_connection_list(signal_name):
            var callback: Callable = connection["callable"]
            if callback.is_valid() and callback.get_object() == target:
                Game.disconnect(signal_name, callback)

func _remove_game() -> void:
    travel_epoch += 1
    travel_pending = false
    respawn_pending = false
    garden_rebuild_pending = false
    if is_instance_valid(season_visual):
        _disconnect_game_signals(season_visual)
        season_visual.queue_free()
        remove_child(season_visual)
        season_visual = null
    if is_instance_valid(hud):
        _disconnect_game_signals(hud)
        hud.queue_free()
        remove_child(hud)
        hud = null
    if is_instance_valid(world):
        _disconnect_game_signals(world)
        world.queue_free()
        remove_child(world)
        world = null

func _remove_title_world() -> void:
    if is_instance_valid(title_world):
        _disconnect_game_signals(title_world)
        title_world.queue_free()
        remove_child(title_world)
        title_world = null

func _map_script(map_id: String) -> Script:
    if map_id == "home": return WORLD_SCRIPT
    var paths := {"village":VILLAGE_SCRIPT_PATH,"forest":FOREST_SCRIPT_PATH,"yard":YARD_SCRIPT_PATH,"shop":SHOP_SCRIPT_PATH,"estate":ESTATE_SCRIPT_PATH,"shrine":SHRINE_SCRIPT_PATH,"tea_hills":TEA_HILLS_SCRIPT_PATH,"creek_valley":CREEK_VALLEY_SCRIPT_PATH}
    var path: String = paths.get(map_id,"")
    if path.is_empty() or not ResourceLoader.exists(path): return null
    return load(path) as Script

func _make_game(prepared_script: Script = null) -> void:
    var script := prepared_script if prepared_script != null else _map_script(Game.current_map)
    if script == null or not script.can_instantiate():
        push_error("Invalid map scene: " + Game.current_map)
        return
    _remove_title_world()
    _remove_game()
    world = script.new()
    world.process_mode = Node.PROCESS_MODE_PAUSABLE
    add_child(world)
    if world.has_signal("request_travel"):
        world.connect("request_travel", _queue_travel)
    season_visual = load(SEASON_SCRIPT_PATH).new()
    season_visual.process_mode = Node.PROCESS_MODE_PAUSABLE
    add_child(season_visual)
    season_visual.configure(world, Game.current_map)
    hud = HUD_SCRIPT.new()
    hud.process_mode = Node.PROCESS_MODE_PAUSABLE
    add_child(hud)
    hud.attach_world(world)

func _queue_travel(map_id: String) -> void:
    if travel_pending or respawn_pending or garden_rebuild_pending or title_open or pause_open or Game.world_frozen: return
    if is_instance_valid(hud) and hud.has_modal(): return
    travel_pending = true
    _switch_map.call_deferred(map_id, travel_epoch)

func _switch_map(map_id: String, expected_epoch: int = -1) -> void:
    if expected_epoch != -1 and expected_epoch != travel_epoch: return
    travel_pending = false
    if respawn_pending or garden_rebuild_pending or title_open or pause_open or Game.world_frozen or not Game.active_game: return
    if is_instance_valid(hud) and hud.has_modal(): return
    var prepared_script := _map_script(map_id)
    if prepared_script == null or not prepared_script.can_instantiate():
        Game.notice.emit("目标地图暂不可用")
        return
    if not Game.travel_to(map_id): return
    # No frame runs on the outgoing map after the new spawn position is committed.
    # Recreate view state only; the autoload retains the gameplay state.
    _make_game(prepared_script)
    _enter_game()
    Game.notice.emit({"home":"已回到家园","village":"已到村庄","forest":"已进入林地，空格攻击","yard":"已到后院，K 建造","shop":"已到店铺，E 柜台经营","estate":"已到山庄，E 地契台管理","shrine":"已到古渡祠，E 石碑或奇遇","tea_hills":"已到茶山，探索山间风物","creek_valley":"已到溪谷，沿水路探索"}.get(Game.current_map,"已切换地图"))

func _queue_garden_rebuild()->void:
    if garden_rebuild_pending or title_open or not Game.active_game or Game.current_map!="yard":return
    garden_rebuild_pending=true
    travel_pending=false
    # Expansion is a committed Game transaction, often while a modal freezes
    # time. Retire the outgoing view safely and keep the exact player coordinate.
    Game.set_frozen(true)
    if is_instance_valid(world):world.process_mode=Node.PROCESS_MODE_DISABLED
    if is_instance_valid(hud):hud.process_mode=Node.PROCESS_MODE_DISABLED
    if is_instance_valid(season_visual):season_visual.process_mode=Node.PROCESS_MODE_DISABLED
    _rebuild_expanded_yard.call_deferred(travel_epoch,Game.player_position)

func _rebuild_expanded_yard(expected_epoch:int,position:Vector2)->void:
    if expected_epoch!=travel_epoch or not garden_rebuild_pending or not Game.active_game or Game.current_map!="yard":return
    Game.player_position=position
    _make_game()
    _enter_game()
    Game.notice.emit("东园已开放，沿庭院东侧通道前往新地块。")

func _queue_respawn() -> void:
    if respawn_pending or title_open or not Game.active_game: return
    respawn_pending = true
    travel_pending = false
    # Core already committed the next day and home spawn. Disable outgoing
    # physics/AI now; snapshot the committed coordinate in case the active
    # enemy callback writes an old position before this deferred call runs.
    if is_instance_valid(world):
        world.process_mode = Node.PROCESS_MODE_DISABLED
    if is_instance_valid(hud):
        hud.process_mode = Node.PROCESS_MODE_DISABLED
    if is_instance_valid(season_visual):
        season_visual.process_mode = Node.PROCESS_MODE_DISABLED
    _respawn_home.call_deferred(travel_epoch, Game.player_position)

func _respawn_home(expected_epoch: int, spawn: Vector2) -> void:
    if expected_epoch != travel_epoch or not respawn_pending or not Game.active_game: return
    if Game.current_map != "home":
        respawn_pending = false
        return
    Game.player_position = spawn
    _make_game()
    _enter_game()
    Game.notice.emit("昏倒后已回到家园，物品保留。")

func start_new(persist_start: bool = true, legacy_start: bool = false) -> void:
    _remove_title_world()
    _remove_game()
    Game.new_game(legacy_start)
    _make_game()
    _enter_game()
    if persist_start and not Game.save_game():
        Game.notice.emit("新档未能保存，请在暂停菜单重试")

func resume_game() -> void:
    var detail: Array[String] = []
    var capture := func(message: String): detail.append(message)
    Game.notice.connect(capture)
    var ok := Game.load_game()
    Game.notice.disconnect(capture)
    if not ok:
        _status(detail.back() if not detail.is_empty() else "无法读取有效存档。可以重新开始。")
        return
    _make_game()
    _enter_game()
    for message in detail:
        Game.notice.emit(message)

func _enter_game() -> void:
    _clear_menu()
    title_open = false
    pause_open = false
    get_tree().paused = false
    Game.active_game = true
    Game.set_frozen(false)

func _clear_menu() -> void:
    close_subpage()
    if is_instance_valid(menu_root):
        menu_root.queue_free()
        menu_layer.remove_child(menu_root)
    menu_root = null
    confirmation = null
    status_label = null

func _clear_confirmation() -> void:
    if is_instance_valid(confirmation):
        confirmation.get_parent().get_parent().queue_free()
        confirmation = null

func _status(text: String) -> void:
    if is_instance_valid(status_label):
        status_label.text = text

func show_title() -> void:
    _remove_title_world()
    _remove_game()
    get_tree().paused = false
    Game.active_game = false
    Game.set_frozen(true)
    _clear_menu()
    title_open = true
    pause_open = false
    # Render the actual independent courtyard objects as the title backdrop. No screenshot or concept art is baked into gameplay.
    title_world = WORLD_SCRIPT.new()
    title_world.process_mode = Node.PROCESS_MODE_DISABLED
    add_child(title_world)
    _menu_background(true)
    var card := _panel(Vector2(24, 24), Vector2(278, 306))
    var box := _column(card, 17)
    box.add_theme_constant_override("separation", 5)
    var title := _text("浮生小筑", 39, INK)
    title.add_theme_font_override("font",TITLE_FONT)
    box.add_child(title)
    box.add_child(_text("一园 · 四时 · 山水", 15, WOOD))
    var seal := TextureRect.new()
    seal.texture = SEAL
    seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _place(card,seal,Rect2(240,56,24,24))
    box.add_child(_divider())
    box.add_child(_button("新游戏", _request_new))
    var continue_btn := _button("继续游戏", resume_game)
    continue_btn.disabled = not Game.has_save()
    box.add_child(continue_btn)
    var extras := HBoxContainer.new()
    extras.add_theme_constant_override("separation", 6)
    box.add_child(extras)
    var settings_btn := _button("设置", show_settings)
    settings_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    extras.add_child(settings_btn)
    var help_btn := _button("玩法帮助", show_help)
    help_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    extras.add_child(help_btn)
    box.add_child(_button("退出", _quit_game))
    status_label = _text("WASD 行走 · E 互动 · Esc 暂停\n不必急着完成一切，慢慢来。", 11, INK)
    box.add_child(status_label)
    var footer := _text("V1.5  ·  山野归乡 · 一屋四时", 10, Color("#f3dfba"))
    footer.position = Vector2(0, 331)
    footer.size = Vector2(640, 16)
    menu_root.add_child(footer)

func _quit_game() -> void:
    if quit_pending:return
    quit_pending=true
    await Soundscape.shutdown_audio()
    get_tree().quit()

func _request_new() -> void:
    if Game.has_save():
        _confirm("开始新游戏将覆盖现有进度（含旧版存档），确定吗？", show_intro)
    else:
        show_intro()

func show_intro()->void:
    var panel := _open_subpage("intro","序 · 归乡")
    if panel==null:return
    var lines := [
        "远山初青，你沿着旧石径回到故乡。",
        "门扉吱呀一声，屋檐下积着去年的落叶。",
        "行囊里只有八文钱、几件旧农具和两颗种子。",
        "没有人催你赶路，也没有人规定你该成为什么样。",
        "先在井边喝口水，给自己找一处安身的地方。",
        "往后这一屋四时，便由你自己慢慢写。"
    ]
    for i in lines.size():
        var line:=_text(lines[i],15,INK)
        line.add_theme_font_override("font",TITLE_FONT)
        _place(panel,line,Rect2(18,61+30*i,432,27))
    _place(panel,_button("入院",func():start_new()),Rect2(20,255,208,34))
    _place(panel,_button("跳过序章",func():start_new()),Rect2(240,255,208,34))

func show_pause() -> void:
    if title_open or pause_open or not is_instance_valid(world): return
    if is_instance_valid(hud) and hud.has_modal(): return
    _clear_menu()
    pause_open = true
    Game.set_frozen(true)
    get_tree().paused = true
    _menu_background(false)
    var card := _panel(Vector2(172, 27), Vector2(296, 306))
    var box := _column(card, 17)
    box.add_theme_constant_override("separation", 5)
    var pause_title := _text("小憩", 28, INK)
    pause_title.add_theme_font_override("font",TITLE_FONT)
    box.add_child(pause_title)
    box.add_child(_text(Game.get_date_text() + "  " + Game.get_time_text() + {"home":"  ·  家园","village":"  ·  村庄","forest":"  ·  林地","yard":"  ·  后院","shop":"  ·  店铺","estate":"  ·  山庄","shrine":"  ·  古渡祠","tea_hills":"  ·  茶山","creek_valley":"  ·  溪谷"}.get(Game.current_map, "") + "  ·  V1.5", 13, INK))
    box.add_child(_button("继续游戏", close_pause))
    box.add_child(_button("保存进度", func():
        _status("已保存当前进度" if Game.save_game() else "保存失败，请稍后重试")
    ))
    var load_btn := _button("读取存档", func():
        _confirm("读取存档将丢弃未保存进度，确定吗？", resume_game)
    )
    load_btn.disabled = not Game.has_save()
    box.add_child(load_btn)
    var extras := HBoxContainer.new()
    extras.add_theme_constant_override("separation", 6)
    box.add_child(extras)
    var settings_btn := _button("设置", show_settings)
    settings_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    extras.add_child(settings_btn)
    var help_btn := _button("玩法帮助", show_help)
    help_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    extras.add_child(help_btn)
    box.add_child(_button("返回标题", func():
        _confirm("返回标题前请确认已保存进度。", show_title)
    ))
    status_label = _text("Esc 返回", 11, INK)
    box.add_child(status_label)

func close_pause() -> void:
    if not pause_open: return
    if not subpage.is_empty():
        close_subpage()
        return
    _clear_menu()
    pause_open = false
    Game.set_frozen(false)
    get_tree().paused = false

func close_subpage() -> void:
    if is_instance_valid(subpage_root):
        subpage_root.queue_free()
        if subpage_root.get_parent()!=null:subpage_root.get_parent().remove_child(subpage_root)
    subpage_root=null
    subpage=""
    settings_status=null
    settings_scale_buttons.clear()

func _open_subpage(page:String, title:String) -> Panel:
    if not (title_open or pause_open) or not is_instance_valid(menu_root) or is_instance_valid(confirmation):return null
    close_subpage()
    get_viewport().gui_release_focus()
    subpage=page
    subpage_root=ColorRect.new()
    subpage_root.color=Color(0.08,0.06,0.035,0.62)
    subpage_root.size=Vector2(640,360)
    subpage_root.mouse_filter=Control.MOUSE_FILTER_STOP
    menu_root.add_child(subpage_root)
    var panel:=Panel.new()
    panel.position=Vector2(86,24)
    panel.size=Vector2(468,312)
    panel.add_theme_stylebox_override("panel",_wood_style(PANEL_TEXTURE,9.0))
    subpage_root.add_child(panel)
    var heading := _text(title,24,INK)
    heading.add_theme_font_override("font",TITLE_FONT)
    _place(panel,heading,Rect2(20,10,428,35))
    return panel

func _place(parent:Control,control:Control,rect:Rect2)->void:
    control.position=rect.position
    control.size=rect.size
    parent.add_child(control)

func _settings_label(panel:Control,title:String,rect:Rect2)->Label:
    var label:=_text(title,13,INK)
    _place(panel,label,rect)
    return label

func _settings_result(ok:bool)->void:
    _refresh_settings_controls()
    if is_instance_valid(settings_status):
        settings_status.text="已保存设置 · 不影响游戏存档" if ok else "设置已应用，但写入失败，请重试"

func _refresh_settings_controls()->void:
    if subpage!="settings":return
    for i in settings_scale_buttons.size():
        var b:=settings_scale_buttons[i]
        b.set_pressed_no_signal(Settings.scale==i+1)
    settings_fullscreen_button.text="切换为窗口" if Settings.fullscreen else "切换为全屏"
    settings_music_slider.set_value_no_signal(Settings.music_percent)
    settings_effects_slider.set_value_no_signal(Settings.effects_percent)
    settings_ambient_slider.set_value_no_signal(Settings.ambient_percent)
    settings_music_label.text="%d%%"%Settings.music_percent
    settings_effects_label.text="%d%%"%Settings.effects_percent
    settings_ambient_label.text="%d%%"%Settings.ambient_percent
    settings_music_mute.text="已静音" if Settings.music_muted else "静音"
    settings_effects_mute.text="已静音" if Settings.effects_muted else "静音"
    settings_ambient_mute.text="已静音" if Settings.ambient_muted else "静音"
    settings_music_mute.set_pressed_no_signal(Settings.music_muted)
    settings_effects_mute.set_pressed_no_signal(Settings.effects_muted)
    settings_ambient_mute.set_pressed_no_signal(Settings.ambient_muted)

func _make_slider(panel:Control,rect:Rect2)->HSlider:
    var slider:=HSlider.new()
    slider.min_value=0
    slider.max_value=100
    slider.step=1
    var line:=StyleBoxFlat.new()
    line.bg_color=Color("#c3cfbd")
    line.set_border_width_all(1)
    line.border_color=INK
    line.content_margin_top=4
    line.content_margin_bottom=4
    var fill:=StyleBoxFlat.new()
    fill.bg_color=Color("#386f61")
    fill.content_margin_top=4
    fill.content_margin_bottom=4
    slider.add_theme_stylebox_override("slider",line)
    slider.add_theme_stylebox_override("grabber_area",fill)
    slider.add_theme_stylebox_override("grabber_area_highlight",fill)
    _place(panel,slider,rect)
    return slider

func show_settings()->void:
    var panel:=_open_subpage("settings","设 置")
    if panel==null:return
    _settings_label(panel,"窗口大小 · 最近邻整数缩放",Rect2(16,48,436,23))
    settings_scale_buttons.clear()
    var sizes:=["1× 640×360","2× 1280×720","3× 1920×1080"]
    for i in range(3):
        var factor:=i+1
        var b:=_button(sizes[i],func():_settings_result(Settings.set_window(factor,false)))
        b.toggle_mode=true
        b.add_theme_font_size_override("font_size",12)
        _place(panel,b,Rect2(20+i*143,74,135,32))
        settings_scale_buttons.append(b)
    settings_fullscreen_button=_button("切换为全屏",func():_settings_result(Settings.set_window(Settings.scale,not Settings.fullscreen)))
    _place(panel,settings_fullscreen_button,Rect2(130,107,208,30))
    _settings_label(panel,"音乐",Rect2(18,143,63,25))
    settings_music_slider=_make_slider(panel,Rect2(88,143,214,25))
    settings_music_slider.name="MusicVolume"
    settings_music_label=_settings_label(panel,"",Rect2(306,143,53,25))
    settings_music_mute=_button("静音",func():_settings_result(Settings.set_audio("Music",Settings.music_percent,not Settings.music_muted)))
    settings_music_mute.toggle_mode=true
    _place(panel,settings_music_mute,Rect2(365,141,83,28))
    _settings_label(panel,"音效",Rect2(18,177,63,25))
    settings_effects_slider=_make_slider(panel,Rect2(88,177,214,25))
    settings_effects_slider.name="EffectsVolume"
    settings_effects_label=_settings_label(panel,"",Rect2(306,177,53,25))
    settings_effects_mute=_button("静音",func():_settings_result(Settings.set_audio("SFX",Settings.effects_percent,not Settings.effects_muted)))
    settings_effects_mute.toggle_mode=true
    _place(panel,settings_effects_mute,Rect2(365,175,83,28))
    _settings_label(panel,"环境",Rect2(18,211,63,25))
    settings_ambient_slider=_make_slider(panel,Rect2(88,211,214,25))
    settings_ambient_slider.name="AmbientVolume"
    settings_ambient_label=_settings_label(panel,"",Rect2(306,211,53,25))
    settings_ambient_mute=_button("静音",func():_settings_result(Settings.set_audio("Ambient",Settings.ambient_percent,not Settings.ambient_muted)))
    settings_ambient_mute.toggle_mode=true
    _place(panel,settings_ambient_mute,Rect2(365,209,83,28))
    settings_ambient_slider.value_changed.connect(func(value:float):_settings_result(Settings.set_audio("Ambient",int(value),Settings.ambient_muted)))
    settings_music_slider.value_changed.connect(func(value:float):_settings_result(Settings.set_audio("Music",int(value),Settings.music_muted)))
    settings_effects_slider.value_changed.connect(func(value:float):_settings_result(Settings.set_audio("SFX",int(value),Settings.effects_muted)))
    _place(panel,_button("恢复默认",func():_settings_result(Settings.reset_defaults())),Rect2(20,246,208,30))
    _place(panel,_button("返回",close_subpage),Rect2(240,246,208,30))
    settings_status=_settings_label(panel,"自动保存 · Esc 返回",Rect2(16,282,436,18))
    settings_status.add_theme_font_size_override("font_size",11)
    _refresh_settings_controls()

func show_help()->void:
    var panel:=_open_subpage("help","初 入 浮 生")
    if panel==null:return
    var lines:= [
        "WASD 行走 · E 互动/收获 · F 井饮 · 1–7 选快捷栏",
        "鼠标左键使用工具 · B/8 背包及装备 · 空格 林地攻击",
        "先饮井水、播种浇水；C 农历查看作物与种季。",
        "家园通村庄与后院；G 成长页查看修缮和解锁。",
        "村庄通茶山；林地通溪谷与山庄，山庄通古渡祠。",
        "G 成长 · J 任务簿 · N 日记 · L 社交 · M 山河图",
        "后院 K 建造 · R 旋转 · X 拆除 · Esc 暂停或关闭面板",
        "暂停菜单可保存进度。旧档继续，不强制教程。"
    ]
    for i in lines.size():
        _place(panel,_text(lines[i],13,INK),Rect2(10,54+26*i,448,24))
    _place(panel,_button("返回",close_subpage),Rect2(130,271,208,30))

func _menu_background(title: bool) -> void:
    menu_root = Control.new()
    menu_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    menu_root.mouse_filter = Control.MOUSE_FILTER_STOP
    menu_layer.add_child(menu_root)
    var backdrop := ColorRect.new()
    backdrop.size = Vector2(640, 360)
    backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
    backdrop.color = Color("#294638") if title else Color(0.08, 0.07, 0.04, 0.62)
    menu_root.add_child(backdrop)
    if title:
        backdrop.color = Color(0.08, 0.13, 0.10, 0.17)
        var frame := Control.new()
        frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
        frame.size = Vector2(640, 360)
        frame.draw.connect(func():
            frame.draw_rect(Rect2(7,7,626,346),Color("#263e36"),false,3.0)
            frame.draw_rect(Rect2(10,10,620,340),Color("#f6f1dd"),false,1.0)
            for p in [Vector2(404,48),Vector2(444,76),Vector2(592,116),Vector2(466,291)]:
                frame.draw_rect(Rect2(p,Vector2(3,4)),Color("#efabc0"))
                frame.draw_rect(Rect2(p+Vector2(2,-2),Vector2(2,3)),Color("#fbe2de"))
        )
        menu_root.add_child(frame)

func _wood_style(tex: Texture2D, margin: float, tint: Color = Color.WHITE) -> StyleBoxTexture:
    var s := StyleBoxTexture.new()
    s.texture = tex
    s.modulate_color = tint
    for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
        s.set_texture_margin(side,margin)
        s.set_content_margin(side,4.0)
    return s


func _panel(at: Vector2, sz: Vector2) -> Panel:
    var panel := Panel.new()
    panel.position = at
    panel.size = sz
    panel.add_theme_stylebox_override("panel", _wood_style(PANEL_TEXTURE, 9.0))
    menu_root.add_child(panel)
    return panel

func _column(panel: Panel, margin: int) -> VBoxContainer:
    var box := VBoxContainer.new()
    box.position = Vector2(margin, margin)
    box.size = panel.size - Vector2(margin*2, margin*2)
    box.add_theme_constant_override("separation", 7)
    panel.add_child(box)
    return box

func _text(value: String, font_size: int, color: Color) -> Label:
    var label := Label.new()
    label.text = value
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    label.add_theme_font_override("font", FONT)
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_color", color)
    return label

func _button(value: String, action: Callable) -> Button:
    var b := Button.new()
    b.text = value
    b.custom_minimum_size = Vector2(0, 30)
    b.add_theme_font_override("font", FONT)
    b.add_theme_font_size_override("font_size", 15)
    b.add_theme_color_override("font_color", INK)
    b.add_theme_color_override("font_hover_color", INK)
    b.add_theme_color_override("font_pressed_color", INK)
    b.add_theme_color_override("font_focus_color", INK)
    b.add_theme_color_override("font_disabled_color", Color("#7b8a80"))
    b.add_theme_stylebox_override("normal", _wood_style(SLOT_TEXTURE, 7.0))
    b.add_theme_stylebox_override("hover", _wood_style(SLOT_GOLD, 7.0))
    b.add_theme_stylebox_override("pressed", _wood_style(SLOT_GOLD, 7.0, Color("#d1e3d2")))
    b.add_theme_stylebox_override("disabled", _wood_style(SLOT_TEXTURE, 7.0, Color("#bdc6b8")))
    b.pressed.connect(action)
    return b

func _divider() -> ColorRect:
    var line := ColorRect.new()
    line.custom_minimum_size = Vector2(0, 2)
    line.color = Color("#9bb4a2")
    return line

func _confirm(message: String, action: Callable) -> void:
    if is_instance_valid(confirmation): return
    var veil := ColorRect.new()
    veil.color = Color(0, 0, 0, 0.45)
    veil.size = Vector2(640, 360)
    veil.mouse_filter = Control.MOUSE_FILTER_STOP
    menu_root.add_child(veil)
    var panel := Panel.new()
    panel.position = Vector2(150, 115)
    panel.size = Vector2(340, 130)
    panel.add_theme_stylebox_override("panel", _wood_style(PANEL_TEXTURE, 9.0))
    veil.add_child(panel)
    confirmation = _column(panel, 14)
    # Store wrapper in the tree and remove the whole veil on cancel.
    var label := _text(message, 13, INK)
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    label.custom_minimum_size = Vector2(0, 42)
    confirmation.add_child(label)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 8)
    confirmation.add_child(row)
    var no := _button("取消", func(): veil.queue_free(); confirmation = null)
    no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    var yes := _button("确定", func(): veil.queue_free(); confirmation = null; action.call())
    yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.add_child(no)
    row.add_child(yes)
