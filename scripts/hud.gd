extends CanvasLayer
## 宣纸竹简风 HUD：只读取共享 Game 状态，全部交易/物品逻辑由 Game 完成。
const OPENING_GUIDE=preload("res://scripts/opening_v15.gd")
const CX := 640
const CY := 360
const CREAM := Color("#fff9e9")
const INK := Color("#263e36")
const GOLD := Color("#aa4633")
const DIM := Color("#567166")
const SLOT_PATH := "res://assets/ui/"
var crop_button: Button
var crop_box: Panel
var crop_page: Control
var crop_tab: String = "calendar"
var crop_tabs: Dictionary = {}
var crop_rows: Dictionary = {}
var crop_labels: Dictionary = {}
var crop_field_selected:int=0
var crop_detail_seed:String="cabbage_seed"
var market_box: Panel
var market_page: Control
var market_tab: String="prices"
var market_tabs: Dictionary={}
var market_rows: Array[Dictionary]=[]
var market_labels: Dictionary={}
var market_buttons: Dictionary={}
var market_index:int=0
var market_selected:int=0
var market_qty:int=1
var market_buying:bool=false
var craft_page:int=0
var craft_pager:Label
var shop_page:int=0
var shop_pager:Label
var build_page:int=0
var build_pager:Label
var business_goods_page:int=0
var business_goods_pager:Label
var production_page_index:int=0
var production_pager:Label
var production_warehouse_rows:Dictionary={}
var social_box: Panel
var social_page: Control
var social_tab: String="people"
var social_tabs: Dictionary={}
var social_index:int=0
var social_pager:Label
var social_side_rows:Array[Dictionary]=[]
var social_detail_return:String="people"
var social_return_index:int=0
var npc_side_button: Button
var npc_schedule_label: Label
var side_box: Panel
var side_page: Control
var side_id: String=""
var side_owner: String=""
var side_interactive: bool=false
var side_choice: String=""
var side_stage_seen:int=-1
var side_page_index:int=0
var side_labels: Dictionary={}
var side_buttons: Dictionary={}
var side_choice_buttons:Dictionary={}
var region_hint:Panel
var region_hint_label:Label
var garden_button: Button
var garden_box: Panel
var garden_page: Control
var garden_tab: String="themes"
var garden_tabs: Dictionary={}
var garden_rows: Dictionary={}
var garden_labels: Dictionary={}
var garden_buttons: Dictionary={}
var garden_selected:String=""
var garden_from_visitor:bool=false
var build_filter_btn:Button
var build_filter:String="全部"
var build_categories:Array[String]=[]
var build_visible_ids:Array[int]=[]
var root: Control
var overlay: Control
var modal: String = ""
var task_body: Label
var task_toggle: Button
var quest_panel: Panel
var health_bar: ColorRect
var stamina_bar: ColorRect
var hunger_bar: ColorRect
var thirst_bar: ColorRect
var weather_icon: TextureRect
var weather_label: Label
var date_label: Label
var calendar_subtitle: Label
var festival_hint: Panel
var festival_hint_label: Label
var social_button: Button
var social_rows: Dictionary = {}
var social_detail_id: String = ""
var social_detail_label: Label
var festival_status_label: Label
var festival_description: Label
var festival_material: Label
var festival_reward: Label
var festival_reason: Label
var festival_join: Button
var clock_label: Label
var coins_label: Label
var hotbar_strip: Panel
var slot_buttons: Array[Button] = []
var slot_counts: Array[Label] = []
var status_label: Label
var notice_label: Label
var modal_notice: Label
var notice_timer: Timer
var selected_inventory: int = -1
var inventory_buttons: Array[Button] = []
var inventory_counts: Array[Label] = []
var inventory_desc: Label
var inventory_use: Button
var inventory_capacity: Label
const USABLE_ITEMS := ["bun","berry","veggie_soup","grilled_fish","berry_dish","herbal_wrap","spirit_herb"]
var equipment_icons: Dictionary = {}
var equipment_labels: Dictionary = {}
var equipment_stats: Label
var equipment_slots: Dictionary = {}
var craft_station: String = ""
var craft_recipes: Array[Dictionary] = []
var craft_selected: int = 0
var craft_choices: Array[Button] = []
var craft_detail: Label
var craft_materials: Array[Label] = []
var craft_material_icons: Array[TextureRect] = []
var craft_output_icon: TextureRect
var craft_output: Label
var craft_cost: Label
var craft_reason: Label
var craft_confirm: Button
var trade_item: String = "cabbage"
var trade_buy: bool = false
var trade_qty: int = 1
var trade_summary: Label
var trade_count: Label
var trade_available: Label
var trade_button: Button
var trade_choices: Array[Button] = []
var map_button: Button
var business_hint: Panel
var business_tab: String = "shop"
var business_box: Panel
var business_page: Control
var business_tabs: Dictionary = {}
var business_rows: Array[Dictionary] = []
var business_choices: Array[Button] = []
var business_selected: int = 0
var business_qty: int = 1
var business_state_label: Label
var business_open_button: Button
var business_cash_button: Button
var business_icon: TextureRect
var business_item: Label
var business_inventory: Label
var business_price: Label
var business_price_minus: Button
var business_price_plus: Button
var business_qty_label: Label
var business_deposit: Button
var business_withdraw: Button
var business_reason: Label
var production_rows: Array[Dictionary] = []
var production_choices: Array[Button] = []
var production_selected: int = 0
var production_detail: Label
var production_materials: Array[Label] = []
var production_queue_label: Label
var production_confirm: Button
var warehouse_labels: Dictionary = {}
var warehouse_one: Dictionary = {}
var warehouse_all: Dictionary = {}
var staff_status: Dictionary = {}
var staff_hire: Dictionary = {}
var staff_role_buttons: Dictionary = {}
var staff_pay: Dictionary = {}
var ledger_page: int = 0
var ledger_summary: Label
var ledger_lines: Array[Label] = []
var ledger_prev: Button
var ledger_next: Button
var ledger_pager: Label
var heading_font: Font
var progress_button: Button
var progress_box: Panel
var progress_page: Control
var progress_tab: String = "goals"
var progress_tabs: Dictionary = {}
var progress_labels: Dictionary = {}
var progress_rows: Array[Dictionary] = []
var progress_buttons: Dictionary = {}
var progress_index: int = 0
var progress_filter: String = "当前"
const PROGRESS_FILTERS:=["当前","全部","生存","农耕","安家","经营","人情","故事","探索","造园"]
var route_button: Button
var help_button: Button
var route_box: Panel
var route_nodes: Dictionary = {}
var route_links: Dictionary = {}
var route_selected: String = ""
var route_labels: Dictionary = {}
var help_box: Panel
var help_page: Control
var help_tabs: Dictionary = {}
var help_labels: Dictionary = {}
var help_tab: String = "start"
var story_button: Button
var shrine_hint: Panel
var story_box: Panel
var story_page: Control
var story_tab: String = "chapters"
var story_tabs: Dictionary = {}
var story_rows: Dictionary = {}
var story_labels: Dictionary = {}
var story_choice_buttons: Dictionary = {}
var story_choice_id: String = ""
var story_dialogue_id: String = ""
var story_confirmed: bool = false
var story_dialogue_data: Dictionary = {}
var story_confirm: Button
var encounter_current: String = ""
var encounter_confirm: Button
var estate_hint: Panel
var estate_box: Panel
var estate_page: Control
var estate_tab: String = "overview"
var estate_tabs: Dictionary = {}
var estate_rows: Dictionary = {}
var estate_labels: Dictionary = {}
var estate_buttons: Dictionary = {}
var estate_report_page: int = 0
var forest_hint: Panel
var yard_hint: Panel
var yard_hint_label: Label
var build_catalog: Array[Dictionary] = []
var build_selected: int = 0
var build_choices: Array[Button] = []
var build_icon: TextureRect
var build_name: Label
var build_desc: Label
var build_materials: Array[Label] = []
var build_material_icons: Array[TextureRect] = []
var build_geometry: Label
var build_reason: Label
var build_confirm: Button
var coop_current: String = ""
var coop_status: Label
var coop_animals: Array[Label] = []
var coop_animal_icons: Array[TextureRect] = []
var coop_available: Label
var coop_eggs: Label
var coop_add: Button
var coop_feed: Button
var coop_collect: Button
var coop_reason: Label
var controls_label: Label
var npc_current: String = ""
var npc_dialogue: String = ""
var npc_relation_label: Label
var npc_social_label: Label
var npc_social_reward: Button
var npc_gift_label: Label
var npc_gift_button: Button
var npc_quest_title: Label
var npc_quest_mats: Label
var npc_quest_reward: Label
var npc_quest_button: Button
var npc_shop_button: Button
var shop_buying: bool = true
var shop_selected: int = 0
var shop_qty: int = 1
var shop_rows: Array[Dictionary] = []
var shop_choices: Array[Button] = []
var shop_list_parent: Control
var shop_buy_button: Button
var shop_sell_button: Button
var shop_icon: TextureRect
var shop_title: Label
var shop_available: Label
var shop_detail: Label
var shop_count: Label
var shop_reason: Label
var shop_confirm: Button
var journal_labels: Array[Label] = []
var journal_first_sale: Label
var panel_tex: Texture2D
var slot_tex: Texture2D
var selected_tex: Texture2D
var opening_world: Node
var opening_panel: Panel
var opening_title: Label
var opening_body: Label
var menus_toggle: Button
var full_menu_override: bool = false
var icons: Dictionary = {}

func _ready() -> void:
	layer = 20
	root = Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel_tex = load("res://assets/v11_ui/paper_panel.png") as Texture2D
	slot_tex = load("res://assets/v11_ui/slot.png") as Texture2D
	selected_tex = load("res://assets/v11_ui/slot_selected.png") as Texture2D
	heading_font = load("res://assets/fonts/NotoSerifSC.otf") as Font
	_build_hud()
	Game.changed.connect(_refresh)
	Game.notice.connect(_on_notice)
	Game.loaded.connect(_refresh)
	Game.day_started.connect(_day_notice)
	_refresh()
	if Game.day == 1 and Game.minute == 360 and not bool(Game.progression_status().get("legacy",false)):
		_on_notice("归乡 · 从一口井水开始，慢慢安顿下来。")
	elif Game.day == 3 and Game.minute == 500 and not Game.first_sale_rewarded:
		_on_notice("先到成熟菜地 E 收白菜 → 货箱 E 出售；F1 帮助 · M 山河图")

func _exit_tree() -> void:
	# Main detaches/rebuilds the HUD during map transitions before queue-free.
	# Disconnect autoload callbacks immediately so detached timers cannot fire.
	if Game.changed.is_connected(_refresh):
		Game.changed.disconnect(_refresh)
	if Game.notice.is_connected(_on_notice):
		Game.notice.disconnect(_on_notice)
	if Game.loaded.is_connected(_refresh):
		Game.loaded.disconnect(_refresh)
	if Game.day_started.is_connected(_day_notice):
		Game.day_started.disconnect(_day_notice)

func attach_world(world: Node) -> void:
	opening_world = world
	if world.has_signal("request_trade"):
		world.connect("request_trade", open_trade)
	if world.has_signal("request_sleep"):
		world.connect("request_sleep", open_sleep)
	if world.has_signal("request_craft"):
		world.connect("request_craft", open_craft)
	if world.has_signal("request_npc"):
		world.connect("request_npc", open_npc)
	if world.has_signal("request_coop"):
		world.connect("request_coop",open_coop)
	if world.has_signal("request_business"):
		world.connect("request_business",open_business)
	if world.has_signal("request_festival"):
		world.connect("request_festival",open_festival)
	if world.has_signal("request_estate"):
		world.connect("request_estate",open_estate)
	if world.has_signal("request_story"):
		world.connect("request_story",open_story)
	if world.has_signal("request_encounter"):
		world.connect("request_encounter",open_encounter)
	if world.has_signal("request_progression"):
		world.connect("request_progression",_open_from_repair_post)
	if world.has_signal("request_market"):
		world.connect("request_market",open_market)
	if world.has_signal("request_village_shop"):
		world.connect("request_village_shop",open_village_shop)
	if world.has_signal("request_garden"):
		world.connect("request_garden",open_garden)
	if world.has_signal("request_garden_visitor"):
		world.connect("request_garden_visitor",open_garden_visitor)

func _open_from_repair_post()->void:
	var guide:=OPENING_GUIDE.choose(Game)
	open_progression("repair" if str(guide.get("id","")) in ["repair","meal","repair_later"] else "goals")

func has_modal() -> bool:
	return modal != ""

func close_modal() -> bool:
	if modal.is_empty():
		return false
	var return_to_npc: bool = modal == "shop" and not npc_current.is_empty()
	var return_to_social: bool = modal == "social_detail" or (modal=="sidequest" and not side_interactive)
	var return_from_sidequest:bool=modal=="sidequest" and side_interactive
	var social_return:String="sidequests" if modal=="sidequest" else social_detail_return
	_dismiss_modal()
	if return_to_npc or return_from_sidequest:
		_show_npc(npc_current)
	elif return_to_social:
		open_social(social_return)
		social_index=social_return_index
		_refresh_social()
	return true

func _dismiss_modal() -> void:
	if is_instance_valid(overlay):
		overlay.hide()
		overlay.queue_free()
	overlay = null
	modal = ""
	inventory_buttons.clear()
	inventory_counts.clear()
	equipment_icons.clear()
	equipment_labels.clear()
	equipment_slots.clear()
	trade_choices.clear()
	craft_choices.clear()
	craft_materials.clear()
	craft_material_icons.clear()
	craft_recipes.clear()
	shop_choices.clear()
	shop_rows.clear()
	journal_labels.clear()
	build_choices.clear()
	build_catalog.clear()
	build_materials.clear()
	build_material_icons.clear()
	coop_animals.clear()
	coop_animal_icons.clear()
	business_tabs.clear()
	business_choices.clear()
	production_choices.clear()
	production_materials.clear()
	production_warehouse_rows.clear()
	warehouse_labels.clear()
	warehouse_one.clear()
	warehouse_all.clear()
	staff_status.clear()
	staff_hire.clear()
	staff_role_buttons.clear()
	staff_pay.clear()
	ledger_lines.clear()
	social_rows.clear()
	social_tabs.clear()
	social_side_rows.clear()
	side_labels.clear()
	side_buttons.clear()
	side_choice_buttons.clear()
	side_stage_seen=-1
	garden_tabs.clear()
	garden_rows.clear()
	garden_labels.clear()
	garden_buttons.clear()
	estate_rows.clear()
	estate_tabs.clear()
	estate_labels.clear()
	estate_buttons.clear()
	story_rows.clear()
	story_labels.clear()
	story_tabs.clear()
	story_choice_buttons.clear()
	story_choice_id=""
	encounter_current=""
	route_nodes.clear()
	route_links.clear()
	route_labels.clear()
	help_tabs.clear()
	help_labels.clear()
	progress_tabs.clear()
	progress_labels.clear()
	progress_rows.clear()
	progress_buttons.clear()
	crop_tabs.clear()
	crop_rows.clear()
	crop_labels.clear()
	market_tabs.clear()
	market_rows.clear()
	market_labels.clear()
	market_buttons.clear()
	Game.set_frozen(false)
	get_viewport().set_input_as_handled()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
		var delta:int=1 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1
		var handled:bool=true
		match modal:
			"progression":
				if progress_tab=="goals":_progress_flip(delta)
				else:handled=false
			"craft":_craft_flip(delta)
			"shop":_shop_flip(delta)
			"build":_build_flip(delta)
			"business":
				if business_tab=="shop":_business_goods_flip(delta)
				elif business_tab=="production":_production_flip(delta)
				else:handled=false
			"market":_market_flip(delta)
			"social":_social_flip(delta)
			_:handled=false
		if handled:
			get_viewport().set_input_as_handled()
			return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var code: int = event.keycode
	if code==KEY_C or event.physical_keycode==KEY_C:
		if modal=="crops":close_modal()
		elif modal.is_empty() and not Game.world_frozen:open_crop_calendar()
		else:return
		get_viewport().set_input_as_handled()
		return
	if code==KEY_G or event.physical_keycode==KEY_G:
		if modal in ["progression","garden"]:close_modal()
		elif modal.is_empty() and not Game.world_frozen:open_progression()
		else:return
		get_viewport().set_input_as_handled()
		return
	if code==KEY_M or event.physical_keycode==KEY_M:
		if modal=="world_map":close_modal()
		elif modal.is_empty() and not Game.world_frozen:open_world_map()
		else:return
		get_viewport().set_input_as_handled()
		return
	if code==KEY_F1 or event.physical_keycode==KEY_F1:
		if modal=="help":close_modal()
		elif modal.is_empty() and not Game.world_frozen:open_help()
		else:return
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("story_journal") or code==KEY_N or event.physical_keycode==KEY_N:
		if modal=="story_journal":close_modal()
		elif modal.is_empty() and not Game.world_frozen:open_story_journal()
		else:return
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("social_book") or code==KEY_L or event.physical_keycode==KEY_L:
		if modal=="social" or modal=="social_detail":
			close_modal()
		elif modal.is_empty() and not Game.world_frozen:
			open_social()
		else:
			return
		get_viewport().set_input_as_handled()
		return
	if code == KEY_K or event.physical_keycode == KEY_K:
		if modal=="build":
			close_modal()
		elif modal.is_empty() and not Game.world_frozen:
			if Game.current_map == "yard": open_build()
			else: _on_notice("请先前往家园后院，再按 K 建造。")
		else:
			return
		get_viewport().set_input_as_handled()
		return
	if code == KEY_J:
		if modal == "journal":
			close_modal()
		elif modal.is_empty() and not Game.world_frozen:
			open_journal()
		else:
			return
		get_viewport().set_input_as_handled()
		return
	if code == KEY_B or code == KEY_8:
		if modal == "bag":
			close_modal()
		elif modal.is_empty() and not Game.world_frozen:
			open_bag()
		else:
			return
		get_viewport().set_input_as_handled()
	elif code >= KEY_1 and code <= KEY_7 and modal.is_empty() and not Game.world_frozen:
		Game.select_slot(code - KEY_1)
		get_viewport().set_input_as_handled()

func _texture(id: String) -> Texture2D:
	if icons.has(id):
		return icons[id]
	var path: String = SLOT_PATH + id + ".png"
	if not ResourceLoader.exists(path):path="res://assets/v12_ui/"+(id if id.begins_with("build_") else "item_"+id)+".png"
	if not ResourceLoader.exists(path):path="res://assets/v13_ui/item_"+id+".png"
	if not ResourceLoader.exists(path):path="res://assets/v14_ui/"+(id if id.begins_with("build_") else "item_"+id)+".png"
	if ResourceLoader.exists(path):
		var tex := load(path) as Texture2D
		icons[id] = tex
		return tex
	return null

func _panel_style() -> StyleBox:
	if panel_tex != null:
		var tex := StyleBoxTexture.new()
		tex.texture = panel_tex
		tex.texture_margin_left = 8.0
		tex.texture_margin_right = 8.0
		tex.texture_margin_top = 8.0
		tex.texture_margin_bottom = 8.0
		return tex
	return _flat(Color("#f6f0dc"), INK, 2, 3)

func _flat(fill: Color, border: Color, edge: int = 1, radius: int = 2) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(edge)
	style.set_corner_radius_all(mini(radius,2))
	style.shadow_color = Color("#243e3466")
	style.shadow_size = 0
	style.content_margin_top = 1
	style.content_margin_bottom = 1
	style.content_margin_left = 3
	style.content_margin_right = 3
	return style

func _slot_style(selected: bool) -> StyleBox:
	var texture: Texture2D = selected_tex if selected else slot_tex
	if texture:
		var style := StyleBoxTexture.new()
		style.texture = texture
		return style
	return _flat(Color("#e2e9d9"), GOLD if selected else INK, 3 if selected else 2, 2)

func _panel(parent: Node, rect: Rect2) -> Panel:
	var p := Panel.new()
	p.position = rect.position
	p.size = rect.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", _panel_style())
	parent.add_child(p)
	return p

func _label(parent: Node, caption: String, rect: Rect2, font_size: int = 12, color: Color = INK, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = caption
	l.position = rect.position
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	l.size = rect.size
	return l

func _icon(parent: Node, id: String, rect: Rect2) -> TextureRect:
	var icon := TextureRect.new()
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.texture = _texture(id)
	icon.position = rect.position
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(icon)
	icon.size = rect.size
	return icon

func _button(parent: Node, caption: String, rect: Rect2) -> Button:
	var b := Button.new()
	b.text = caption
	b.position = rect.position
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_color_override("font_color", INK)
	b.add_theme_color_override("font_hover_color", INK)
	b.add_theme_color_override("font_pressed_color", INK)
	b.add_theme_color_override("font_disabled_color", Color("#85968a"))
	b.add_theme_stylebox_override("normal", _flat(Color("#e5ebdb"), Color("#719383"), 1, 2))
	b.add_theme_stylebox_override("hover", _flat(CREAM, GOLD, 1, 2))
	b.add_theme_stylebox_override("pressed", _flat(Color("#b7cbb8"), INK, 1, 2))
	b.add_theme_stylebox_override("disabled", _flat(Color("#d7dbcd"), DIM, 1, 3))
	parent.add_child(b)
	b.size = rect.size
	return b

func _color_rect(parent: Node, rect: Rect2, color: Color) -> ColorRect:
	var c := ColorRect.new()
	c.position = rect.position
	c.size = rect.size
	c.color = color
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(c)
	return c

func _bar(parent: Node, caption: String, id: String, y: int, fill: Color) -> ColorRect:
	_icon(parent, id, Rect2(0, y, 13, 13))
	_color_rect(parent, Rect2(15,y+1,84,11), INK)
	_color_rect(parent, Rect2(16,y+2,82,9), Color("#a4b8a6"))
	_color_rect(parent, Rect2(17,y+3,80,7), Color("#24463c"))
	var foreground := _color_rect(parent, Rect2(17,y+3,80,7), fill)
	_color_rect(parent, Rect2(101,y,52,13), Color("#263e36dd"))
	var t := _label(parent, caption, Rect2(103,y-1,49,14),10,CREAM)
	t.name = id + "Value"
	t.add_theme_color_override("font_outline_color", INK)
	t.add_theme_constant_override("outline_size", 2)
	return foreground

func _count_badge(parent: Node, rect: Rect2) -> Label:
	var bg := _color_rect(parent, rect, Color("#263e36ee"))
	bg.visible = false
	return _label(bg, "", Rect2(1,-2,rect.size.x-2,rect.size.y+2),10,CREAM,HORIZONTAL_ALIGNMENT_CENTER)

func _build_hud() -> void:
	var stats := Control.new()
	stats.position = Vector2(53, 7)
	stats.size = Vector2(154,59)
	stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(stats)
	health_bar = _bar(stats, "健康", "heart", 0, Color("#df523a"))
	stamina_bar = _bar(stats, "体力", "energy", 14, Color("#62b747"))
	hunger_bar = _bar(stats, "饱腹", "food", 28, Color("#eeb647"))
	thirst_bar = _bar(stats, "水分", "thirst", 42, Color("#50b9e4"))
	_icon(root, "portrait", Rect2(4, 8, 47, 47))
	map_button = _button(root,"小院 · J任务簿",Rect2(211,5,102,22))
	map_button.add_theme_font_size_override("font_size",10)
	map_button.pressed.connect(open_journal)
	forest_hint = _panel(root, Rect2(211,31,113,23))
	_label(forest_hint,"空格攻击 · E 拾取",Rect2(4,2,105,19),10,INK,HORIZONTAL_ALIGNMENT_CENTER)
	forest_hint.hide()
	yard_hint = _panel(root, Rect2(211,31,113,23))
	yard_hint_label = _label(yard_hint,"K 建造目录",Rect2(4,2,105,19),10,INK,HORIZONTAL_ALIGNMENT_CENTER)
	yard_hint.hide()
	garden_button=_button(root,"造园簿",Rect2(328,31,84,22))
	garden_button.add_theme_font_size_override("font_size",10)
	garden_button.pressed.connect(open_garden)
	garden_button.hide()
	business_hint = _panel(root,Rect2(211,31,113,23))
	_label(business_hint,"E 经营管理",Rect2(4,2,105,19),10,INK,HORIZONTAL_ALIGNMENT_CENTER)
	business_hint.hide()
	estate_hint = _panel(root,Rect2(211,31,113,23))
	_label(estate_hint,"E 山庄管理",Rect2(4,2,105,19),10,INK,HORIZONTAL_ALIGNMENT_CENTER)
	estate_hint.hide()
	shrine_hint = _panel(root,Rect2(211,31,113,23))
	_label(shrine_hint,"E 古渡故事 / 奇遇",Rect2(4,2,105,19),10,INK,HORIZONTAL_ALIGNMENT_CENTER)
	shrine_hint.hide()
	region_hint = _panel(root,Rect2(211,31,142,23))
	region_hint_label=_label(region_hint,"E 探索与采集",Rect2(4,2,134,19),10,INK,HORIZONTAL_ALIGNMENT_CENTER)
	region_hint.hide()
	festival_hint = _panel(root,Rect2(211,31,113,23))
	festival_hint_label = _label(festival_hint,"E 公告栏",Rect2(4,2,105,19),10,INK,HORIZONTAL_ALIGNMENT_CENTER)
	festival_hint.hide()
	social_button = _button(root,"L 社交",Rect2(316,5,50,22))
	social_button.tooltip_text="L 社交册"
	social_button.add_theme_font_size_override("font_size",10)
	social_button.pressed.connect(open_social)
	story_button = _button(root,"N 日记",Rect2(369,5,50,22))
	story_button.tooltip_text="N 浮生日记"
	story_button.add_theme_font_size_override("font_size",10)
	story_button.pressed.connect(open_story_journal)
	route_button = _button(root,"M 山河图",Rect2(492,328,68,26))
	route_button.add_theme_font_size_override("font_size",10)
	route_button.pressed.connect(open_world_map)
	help_button = _button(root,"F1 帮助",Rect2(564,328,70,26))
	help_button.add_theme_font_size_override("font_size",10)
	help_button.pressed.connect(open_help)
	var calendar := _panel(root, Rect2(478, 4, 156, 33))
	weather_icon = _icon(calendar, "sun", Rect2(7, 6, 20, 20))
	weather_label = _label(calendar, "", Rect2(6,4,23,23),15,INK,HORIZONTAL_ALIGNMENT_CENTER)
	weather_label.visible = false
	date_label = _label(calendar, "", Rect2(31,-1,66,17), 12, INK, HORIZONTAL_ALIGNMENT_CENTER)
	calendar_subtitle = _label(calendar,"",Rect2(31,14,65,13),9,INK,HORIZONTAL_ALIGNMENT_CENTER)
	clock_label = _label(calendar, "", Rect2(94,3,57,25), 15, INK, HORIZONTAL_ALIGNMENT_CENTER)
	var money := _panel(root, Rect2(548, 38, 86, 25))
	_icon(money,"coin", Rect2(7,3,19,19))
	coins_label = _label(money, "", Rect2(28,1,48,23), 14, INK,HORIZONTAL_ALIGNMENT_RIGHT)
	quest_panel = _panel(root, Rect2(416, 37, 128, 27))
	task_toggle = _button(quest_panel, "＋ 第一笔买卖", Rect2(4,3,120,22))
	task_toggle.add_theme_font_size_override("font_size", 11)
	task_toggle.pressed.connect(_toggle_task)
	progress_button = _button(root,"G 目标",Rect2(422,5,54,22))
	progress_button.add_theme_font_size_override("font_size",10)
	progress_button.pressed.connect(open_progression)
	crop_button = _button(root,"C 农事历",Rect2(211,31,104,22))
	crop_button.add_theme_font_size_override("font_size",10)
	crop_button.pressed.connect(open_crop_calendar)
	task_body = _label(quest_panel, "", Rect2(8, 28, 132, 96), 10, INK)
	task_body.visible = false
	task_body.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	task_body.add_theme_constant_override("line_spacing",-2)
	var strip := _panel(root, Rect2(156, 316, 328, 42))
	hotbar_strip=strip
	for i in range(8):
		var b := _button(strip, "", Rect2(4+i*40, 2, 40, 38))
		b.tooltip_text = str(i+1)
		b.add_theme_stylebox_override("normal", _slot_style(false))
		b.add_theme_stylebox_override("hover", _slot_style(true))
		b.add_theme_stylebox_override("pressed", _slot_style(true))
		b.pressed.connect(_hotbar_clicked.bind(i))
		var hot_icon:=_icon(b,Game.hotbar[i],Rect2(8,2,25,25))
		hot_icon.name="HotbarItem"
		var key := _label(b,str(i+1),Rect2(3,1,10,10),8,INK)
		key.add_theme_color_override("font_outline_color",CREAM)
		key.add_theme_constant_override("outline_size",1)
		var count := _count_badge(b,Rect2(12,24,25,13))
		slot_buttons.append(b)
		slot_counts.append(count)
	status_label = _label(root,"",Rect2(164,298,312,17),11,CREAM,HORIZONTAL_ALIGNMENT_CENTER)
	status_label.add_theme_color_override("font_outline_color",INK)
	status_label.add_theme_constant_override("outline_size",2)
	notice_label = _label(root,"",Rect2(65,271,510,23),12,CREAM,HORIZONTAL_ALIGNMENT_CENTER)
	notice_label.add_theme_color_override("font_outline_color",INK)
	notice_label.add_theme_constant_override("outline_size",3)
	notice_timer = Timer.new()
	notice_timer.one_shot = true
	notice_timer.wait_time = 3.5
	notice_timer.timeout.connect(func():
		notice_label.text = ""
		if is_instance_valid(modal_notice):
			modal_notice.text = "")
	add_child(notice_timer)
	controls_label = _label(root, "WASD 移动 E 互动 F 喝水 B 背包", Rect2(5,343,150,14), 8, CREAM)
	controls_label.add_theme_constant_override("outline_size",2)
	opening_panel=_panel(root,Rect2(210,4,265,52))
	opening_panel.name="OpeningGuide"
	opening_title=_label(opening_panel,"",Rect2(9,3,247,20),13,INK)
	opening_title.add_theme_font_override("font",heading_font)
	opening_body=_label(opening_panel,"",Rect2(9,23,247,24),10,DIM)
	opening_body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	opening_panel.hide()
	menus_toggle=_button(root,"更多",Rect2(492,328,68,26))
	menus_toggle.name="OpeningMenusToggle"
	menus_toggle.add_theme_font_size_override("font_size",11)
	menus_toggle.tooltip_text="显示完整工具菜单；不改变游戏进度"
	menus_toggle.pressed.connect(func():
		full_menu_override=not full_menu_override
		_refresh())
	menus_toggle.hide()


func _toggle_task() -> void:
	task_body.visible = not task_body.visible
	quest_panel.position = Vector2(326,31) if task_body.visible else Vector2(416,37)
	quest_panel.size = Vector2(150,132) if task_body.visible else Vector2(128,27)
	task_toggle.size.x = 142 if task_body.visible else 120
	_refresh_progress_hint()

func _hotbar_clicked(i: int) -> void:
	if not modal.is_empty() or Game.world_frozen:
		return
	if i == 7:
		open_bag()
	else:
		Game.select_slot(i)

func _refresh() -> void:
	if not is_inside_tree() or not is_instance_valid(health_bar):
		return
	health_bar.size.x = 80.0 * clampf(float(Game.health)/100.0,0,1)
	stamina_bar.size.x = 80.0 * clampf(float(Game.stamina)/100.0,0,1)
	hunger_bar.size.x = 80.0 * clampf(float(Game.hunger)/100.0,0,1)
	thirst_bar.size.x = 80.0 * clampf(float(Game.thirst)/100.0,0,1)
	health_bar.get_parent().get_node("heartValue").text = "健康 %d" % Game.health
	stamina_bar.get_parent().get_node("energyValue").text = "体力 %d" % Game.stamina
	hunger_bar.get_parent().get_node("foodValue").text = "饱腹 %d" % Game.hunger
	thirst_bar.get_parent().get_node("thirstValue").text = "水分 %d" % Game.thirst
	var night: bool = Game.minute >= 18*60 or Game.minute < 6*60
	var calendar_info: Dictionary = Game.calendar_info()
	var weather: String = str(calendar_info.get("weather","sun"))
	var icon_id: String = ("moon" if night else "sun") if weather=="sun" else "weather_"+weather
	weather_icon.texture = _texture(icon_id)
	weather_label.text = str(calendar_info.get("weather_name","晴"))
	weather_label.visible = weather_icon.texture == null
	date_label.text = Game.get_date_text()
	calendar_subtitle.text = "%s · %d年" % [str(calendar_info.get("weather_name","晴")),int(calendar_info.get("year",1))]
	clock_label.text = Game.get_time_text()
	coins_label.text = str(Game.coins)
	var map_name: String = {"home":"小院","village":"村庄","forest":"林地","yard":"后院","shop":"店铺","estate":"山庄","shrine":"古渡祠","tea_hills":"茶山","creek_valley":"溪谷"}.get(Game.current_map,"小院")
	map_button.text = map_name + " · J任务簿"
	crop_button.visible=Game.current_map=="home"
	forest_hint.visible = Game.current_map == "forest"
	yard_hint.visible = Game.current_map == "yard"
	garden_button.visible=Game.current_map=="yard"
	business_hint.visible = Game.current_map == "shop"
	estate_hint.visible = Game.current_map == "estate"
	shrine_hint.visible = Game.current_map == "shrine"
	region_hint.visible=Game.current_map in ["tea_hills","creek_valley"]
	if region_hint.visible:
		var available:int=0
		for node in Game.region_nodes(Game.current_map):
			if not bool(node.get("gathered",false)):available+=1
		region_hint_label.text="E探索 · 今日未采%d处" % available
	festival_hint.visible = Game.current_map == "village"
	var festival: Dictionary = Game.festival_status()
	festival_hint_label.text = ("E "+str(festival.get("name","节会"))) if bool(festival.get("active",false)) else "E 公告栏 · 14日"
	match Game.current_map:
		"forest": controls_label.text = "WASD 移动 空格攻击 E 拾取"
		"yard": _refresh_build_hint()
		"shop","estate": controls_label.text = "WASD 移动 · E 管理 · J 任务簿"
		"village": controls_label.text = "WASD 移动 E 对话 N 日记"
		"shrine": controls_label.text = "WASD 移动 E 故事 N 日记"
		"tea_hills","creek_valley":controls_label.text="WASD · E 采集/发现 · M 山河图"
		_: controls_label.text = "WASD 移动 E 互动 F 喝水 B 背包"
	_refresh_progress_hint()
	_refresh_opening_guide()
	task_body.text = _next_step_compact()
	for i in range(slot_buttons.size()):
		var id: String = Game.hotbar[i]
		slot_buttons[i].get_node("HotbarItem").texture=_texture(id)
		slot_buttons[i].add_theme_stylebox_override("normal", _slot_style(Game.selected_slot == i))
		var n: int = Game.item_count(id)
		slot_counts[i].text = "%d/%d" % [Game.water,Game.water_capacity()] if id == "watering_can" else ("×%d" % n if i >= 3 and i <= 6 else "")
		slot_counts[i].get_parent().visible = not slot_counts[i].text.is_empty()
		slot_buttons[i].tooltip_text = Game.item_name(id) if id != "bag" else "背包（B / 8）"
	var selected: String = Game.selected_item()
	status_label.text = Game.item_name(selected) + (" · 水量 %d/%d" % [Game.water,Game.water_capacity()] if selected == "watering_can" else "")
	if modal == "bag":
		_refresh_inventory()
	elif modal == "trade":
		_refresh_trade()
	elif modal == "craft":
		_refresh_craft()
	elif modal == "npc":
		_refresh_npc()
	elif modal == "shop":
		_refresh_shop()
	elif modal == "journal":
		_refresh_journal()
	elif modal == "build":
		_refresh_build_catalog()
	elif modal == "coop":
		_refresh_coop()
	elif modal == "business":
		_refresh_business()
	elif modal == "estate":
		_refresh_estate()
	elif modal == "world_map":
		_refresh_route_map()
	elif modal == "help":
		_refresh_help()
	elif modal == "progression":
		_refresh_progression()
	elif modal == "garden":
		_refresh_garden()
	elif modal == "crops":
		_refresh_crop_calendar()
	elif modal == "market":
		_refresh_market()
	elif modal == "story_journal":
		_refresh_story_journal()
	elif modal == "story":
		_refresh_story_dialogue()
	elif modal == "encounter":
		_refresh_encounter()
	elif modal == "festival":
		_refresh_festival()
	elif modal == "social":
		_refresh_social()
	elif modal == "social_detail":
		_refresh_social_detail()
	elif modal == "sidequest":
		_refresh_sidequest()

func _refresh_opening_guide()->void:
	if not is_instance_valid(opening_panel):return
	var guide:Dictionary=OPENING_GUIDE.choose(Game)
	var quiet_home:bool=Game.current_map=="home" and Game.active_game and not bool(Game.progression.get("legacy",false))
	var simple:bool=quiet_home and not full_menu_override
	opening_panel.visible=simple
	menus_toggle.visible=quiet_home
	menus_toggle.text="简洁指引" if full_menu_override else "更多菜单"
	# Full mode keeps the existing main HUD unchanged; place toggle above
	# the route button, not over the hotbar.
	route_button.visible=not simple
	menus_toggle.position=Vector2(492,300) if quiet_home and full_menu_override else Vector2(492,328)
	map_button.visible=not simple
	social_button.visible=not simple
	story_button.visible=not simple
	progress_button.visible=not simple
	crop_button.visible=not simple and Game.current_map=="home"
	quest_panel.visible=not simple
	if simple:
		opening_title.text="归乡 · "+str(guide.title) if not guide.is_empty() else "小筑日常 · 自在浮生"
		opening_body.text=str(guide.body) if not guide.is_empty() else "今日可以种田、出门访友，或者悠闲度过。"
		controls_label.text="WASD 行走 · E 互动"
	# Hide empty advanced hotbar slots in quiet view. Tools and B always remain.
	var shown:int=0
	for i in slot_buttons.size():
		var item:String=Game.hotbar[i]
		var visible_slot:bool=not simple or i<4 or i==7 or Game.item_count(item)>0
		slot_buttons[i].visible=visible_slot
		if visible_slot:
			slot_buttons[i].position.x=4+shown*40
			shown+=1
	hotbar_strip.size.x=8+shown*40
	hotbar_strip.position.x=(CX-hotbar_strip.size.x)/2.0
	# Always retain F1 and all keyboard shortcuts. The guide is presentation only.
func _on_notice(message: String) -> void:
	if not is_inside_tree() or not is_instance_valid(notice_label) or not is_instance_valid(notice_timer) or not notice_timer.is_inside_tree():
		return
	notice_label.text = message
	if is_instance_valid(modal_notice):
		modal_notice.text = message
	notice_timer.start()

func _day_notice(day: int) -> void:
	var info:Dictionary=Game.calendar_info()
	_on_notice("%d年 · %s %02d日 · %s" % [int(info.get("year",1)),str(info.get("season_name","春")),int(info.get("day",day)),str(info.get("weather_name","晴"))])

func _open_modal(kind: String, panel_rect: Rect2, title: String) -> Panel:
	if not modal.is_empty() or Game.world_frozen:
		return null
	# Other menus also cancel a placement preview before freezing.
	if _build_active():
		opening_world.cancel_build()
	modal = kind
	Game.set_frozen(true)
	overlay = Control.new()
	overlay.position = Vector2.ZERO
	overlay.size = Vector2(CX,CY)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(overlay)
	overlay.gui_input.connect(func(_event): overlay.accept_event())
	var shade := ColorRect.new()
	shade.color = Color(0.07,0.15,0.12,0.52)
	shade.size = Vector2(CX,CY)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(shade)
	shade.gui_input.connect(func(_event): shade.accept_event())
	var box := _panel(overlay,panel_rect)
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	var seal:=_icon(box,"",Rect2(12,10,20,20))
	seal.texture=load("res://assets/v11_ui/seal.png") as Texture2D
	var heading:=_label(box,title,Rect2(38,6,panel_rect.size.x-78,31),18)
	if heading_font!=null:heading.add_theme_font_override("font",heading_font)
	var close := _button(box,"×",Rect2(panel_rect.size.x-36,8,25,24))
	close.pressed.connect(close_modal)
	modal_notice = _label(overlay, "", Rect2(50,0,540,18),11,CREAM,HORIZONTAL_ALIGNMENT_CENTER)
	modal_notice.add_theme_constant_override("outline_size",3)
	modal_notice.add_theme_color_override("font_outline_color",INK)
	return box

func open_bag() -> void:
	var box := _open_modal("bag",Rect2(74,35,492,290),"行囊 · 二十四格")
	if box == null:
		return
	selected_inventory = -1
	inventory_buttons.clear()
	inventory_counts.clear()
	equipment_icons.clear()
	equipment_labels.clear()
	equipment_slots.clear()
	for i in range(24):
		var b := _button(box,"",Rect2(15+(i%6)*45,43+int(i/6.0)*43,42,40))
		b.add_theme_stylebox_override("normal",_slot_style(false))
		b.add_theme_stylebox_override("hover",_slot_style(true))
		b.pressed.connect(_inventory_select.bind(i))
		var image := _icon(b,"",Rect2(6,2,30,30))
		image.name = "Item"
		var count := _count_badge(b,Rect2(17,25,22,12))
		inventory_buttons.append(b)
		inventory_counts.append(count)
	_color_rect(box,Rect2(288,41,1,170),Color("#9caf9e"))
	_label(box,"装备",Rect2(302,40,170,24),15)
	var equipment_index := 0
	for slot in ["weapon","armor"]:
		var y: int = 70+equipment_index*51
		var b := _button(box,"",Rect2(302,y,172,46))
		var icon := _icon(b,slot+"_slot",Rect2(7,5,35,35))
		equipment_icons[slot] = icon
		equipment_labels[slot] = _label(b,"",Rect2(50,5,116,36),12)
		equipment_slots[slot] = b
		b.pressed.connect(_equipment_slot_clicked.bind(slot))
		equipment_index+=1
	equipment_stats = _label(box,"",Rect2(302,178,170,35),12)
	inventory_desc = _label(box,"请选择一件物品",Rect2(16,219,456,28),11)
	inventory_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inventory_use = _button(box,"使用",Rect2(15,255,175,25))
	inventory_use.pressed.connect(_eat_selected)
	inventory_use.disabled = true
	inventory_capacity = _label(box,"",Rect2(194,255,120,25),11,INK,HORIZONTAL_ALIGNMENT_CENTER)
	var done := _button(box,"关闭（B / Esc）",Rect2(319,255,155,25))
	done.pressed.connect(close_modal)
	_refresh_inventory()

func _inventory_select(i: int) -> void:
	selected_inventory = i
	_refresh_inventory()

func _equipment_slot_clicked(slot: String) -> void:
	var equipped: String = str(Game.equipment.get(slot,""))
	if equipped.is_empty():
		inventory_desc.text = "此栏尚未装备，先在背包选择装备物品。"
		return
	for i in range(Game.inventory.size()):
		var item: Dictionary = Game.inventory[i]
		if str(item.get("id","")) == equipped and int(item.get("count",0))>0:
			_inventory_select(i)
			return
	inventory_desc.text = "装备引用不存在，请检查背包。"

func _equip_slot(id: String) -> String:
	var slot: String = str(Game.items.get(id,{}).get("equip_slot",""))
	return slot if slot in ["weapon","armor"] else ""

func _refresh_equipment() -> void:
	if not is_instance_valid(equipment_stats):
		return
	for slot in ["weapon","armor"]:
		var id: String = str(Game.equipment.get(slot,""))
		var caption: String = "武器" if slot=="weapon" else "护甲"
		equipment_icons[slot].texture = _texture(slot+"_slot" if id.is_empty() else id)
		equipment_labels[slot].text = caption + "\n" + ("未装备" if id.is_empty() else Game.item_name(id))
		equipment_slots[slot].add_theme_stylebox_override("normal",_flat(CREAM if not id.is_empty() else Color("#e5ebdb"),GOLD if not id.is_empty() else INK,2,3))
	equipment_stats.text = "攻击力 %d  ·  防护 %d" % [Game.attack_power(),Game.armor_bonus()]

func _refresh_inventory() -> void:
	if inventory_buttons.size() != 24:
		return
	for i in range(24):
		var item: Dictionary = Game.inventory[i] if i < Game.inventory.size() else {}
		var id: String = str(item.get("id",""))
		var amount: int = int(item.get("count",0))
		var b: Button = inventory_buttons[i]
		var image: TextureRect = b.get_node("Item")
		image.texture = _texture(id) if amount > 0 else null
		inventory_counts[i].text = str(amount) if amount > 0 else ""
		var slot: String = _equip_slot(id)
		var equipped: bool = not slot.is_empty() and str(Game.equipment.get(slot,""))==id
		if equipped:
			inventory_counts[i].text = "装备"
		inventory_counts[i].get_parent().visible = amount > 0
		b.tooltip_text = Game.item_name(id) if amount > 0 else "空格"
		b.add_theme_stylebox_override("normal",_slot_style(i==selected_inventory))
	var occupied:int=0
	for slot_item in Game.inventory:
		if int(slot_item.get("count",0))>0:occupied+=1
	if is_instance_valid(inventory_capacity):inventory_capacity.text="已用 %d/24格" % occupied
	inventory_desc.text = "选种子设到4号快捷栏；食品使用，装备栏可定位物品。"
	inventory_use.disabled = true
	inventory_use.text = "使用"
	if selected_inventory >= 0 and selected_inventory < Game.inventory.size():
		var item: Dictionary = Game.inventory[selected_inventory]
		var id: String = str(item.get("id",""))
		if int(item.get("count",0)) > 0:
			inventory_desc.text = "%s ×%d%s" % [Game.item_name(id),int(item.get("count",0)), _item_info(id)]
			var slot: String = _equip_slot(id)
			inventory_use.disabled = not _can_consume_item(id) and not _is_seed(id) and slot.is_empty()
			if _is_seed(id):
				inventory_use.text="设为4号种子"
			elif _can_consume_item(id):
				inventory_use.text = "使用 " + Game.item_name(id)
			elif not slot.is_empty():
				inventory_use.text = ("卸下 " if str(Game.equipment.get(slot,"")) == id else "装备 ") + Game.item_name(id)
		else:
			inventory_desc.text = "此格暂无物品"
	_refresh_equipment()

func _item_info(id: String) -> String:
	if id == "watering_can":
		return " · 水量 %d/%d" % [Game.water,Game.water_capacity()]
	var description: String = Game.item_description(id)
	return " · " + description if not description.is_empty() else ""

func _eat_selected() -> void:
	# Preserve the previous real UI test entry-point; equipment is a reference to
	# the selected inventory entry, not a second copy or inventory mutation.
	var id := ""
	if modal != "bag":
		return
	if selected_inventory >= 0 and selected_inventory < Game.inventory.size():
		id = str(Game.inventory[selected_inventory].get("id",""))
	var slot: String = _equip_slot(id)
	if not slot.is_empty():
		if str(Game.equipment.get(slot,"")) == id:
			Game.unequip(slot)
		else:
			Game.equip_item(id)
	elif _is_seed(id):
		Game.assign_seed(id)
	elif _can_consume_item(id):
		Game.consume(id)
	else:
		inventory_desc.text = "请点选食品、药品或装备。"
		return
	_refresh_inventory()

func open_trade() -> void:
	var box := _open_modal("trade",Rect2(144,53,352,255),"门边货箱 · 买卖")
	if box == null:
		return
	trade_qty = 1
	trade_buy = false
	trade_item = "cabbage"
	trade_choices.clear()
	var ids := ["cabbage","wood","cabbage_seed"]
	var names := ["卖 白菜","卖 木材","买 种子"]
	for i in range(3):
		var b := _button(box,"",Rect2(13+i*110,44,105,32))
		_icon(b, ids[i],Rect2(5,5,22,22))
		_label(b,names[i],Rect2(29,4,71,24),11,INK,HORIZONTAL_ALIGNMENT_CENTER)
		b.add_theme_font_size_override("font_size", 11)
		b.pressed.connect(_choose_trade.bind(ids[i],i==2))
		trade_choices.append(b)
	trade_available = _label(box,"",Rect2(18,82,316,22),12)
	trade_summary = _label(box,"",Rect2(18,108,316,25),15)
	var minus := _button(box,"－",Rect2(86,141,35,33))
	minus.pressed.connect(_change_qty.bind(-1))
	trade_count = _label(box,"1",Rect2(124,141,100,33),18,INK,HORIZONTAL_ALIGNMENT_CENTER)
	var plus := _button(box,"＋",Rect2(227,141,35,33))
	plus.pressed.connect(_change_qty.bind(1))
	_label(box,"首次出售白菜，额外奖励 20 文。",Rect2(18,177,316,20),11)
	trade_button = _button(box,"确认交易",Rect2(18,216,316,26))
	trade_button.pressed.connect(_confirm_trade)
	_refresh_trade()

func _choose_trade(id: String, buying: bool) -> void:
	trade_item = id
	trade_buy = buying
	trade_qty = 1
	_refresh_trade()

func _price() -> int:
	return maxi(1,Game.item_price(trade_item,trade_buy))

func _max_trade() -> int:
	return mini(99, int(Game.coins / _price())) if trade_buy else mini(99,Game.item_count(trade_item))

func _change_qty(delta: int) -> void:
	trade_qty = clampi(trade_qty + delta,1,maxi(1,_max_trade()))
	_refresh_trade()

func _refresh_trade() -> void:
	if not is_instance_valid(trade_button):
		return
	trade_qty = clampi(trade_qty,1,maxi(1,_max_trade()))
	trade_available.text = "现有铜钱：%d 文  ·  %s：%d" % [Game.coins,Game.item_name(trade_item),Game.item_count(trade_item)]
	trade_summary.text = "%s %s × %d    合计 %d 文" % ["买入" if trade_buy else "卖出", Game.item_name(trade_item),trade_qty,_price()*trade_qty]
	trade_count.text = str(trade_qty)
	trade_button.text = "确认买入 · %d 文" % (_price()*trade_qty) if trade_buy else "确认出售 · %d 文" % (_price()*trade_qty)
	trade_button.disabled = _max_trade() < trade_qty
	for i in range(trade_choices.size()):
		var on: int = 2 if trade_buy else (0 if trade_item=="cabbage" else 1)
		trade_choices[i].add_theme_stylebox_override("normal",_flat(CREAM if i == on else Color("#e5ebdb"),GOLD if i == on else INK,2,3))

func _confirm_trade() -> void:
	if trade_buy:
		Game.buy(trade_item,trade_qty)
	else:
		Game.sell(trade_item,trade_qty)
	_refresh_trade()

func open_sleep() -> void:
	var box := _open_modal("sleep",Rect2(145,91,350,178),"今宵歇息？")
	if box == null:
		return
	var state:Dictionary=Game.progression_status()
	var h:Dictionary=state.get("home_effects",{})
	var legacy:bool=bool(state.get("legacy",false))
	var prompt := _story_text(box,("今夜就让山风守着小屋。\n" if OPENING_GUIDE.active(Game) else "")+"当前住处：%s\n休息至明日清晨，体力至少%d、饱腹%d、水分%d、健康+%d。浇过水的作物成长，并自动保存。" % [str(state.get("home_name","")),100 if legacy else int(h.get("stamina_floor",0)),40 if legacy else int(h.get("hunger_floor",0)),40 if legacy else int(h.get("thirst_floor",0)),10 if legacy else int(h.get("heal",0))], Rect2(15,40,320,83),12)
	var cancel := _button(box,"再逛一会",Rect2(15,137,150,28))
	cancel.pressed.connect(close_modal)
	var yes := _button(box,"安心休息",Rect2(177,137,158,28))
	yes.pressed.connect(func():
		close_modal()
		Game.sleep_day())


func open_craft(station: String) -> void:
	if station != "craft" and station != "cook":
		return
	var title: String = "小筑工坊 · 制作" if station == "craft" else "温火灶台 · 烹饪"
	var box := _open_modal("craft", Rect2(92,42,456,276), title)
	if box == null:
		return
	craft_station = station
	craft_recipes = Game.recipe_list(station)
	craft_selected = 0
	craft_page=0
	craft_choices.clear()
	craft_materials.clear()
	craft_material_icons.clear()
	_label(box,"选择配方",Rect2(17,37,143,18),11)
	_label(box,"配方明细",Rect2(191,37,242,18),11)
	_color_rect(box,Rect2(176,39,1,196),Color("#9caf9e"))
	for i in range(craft_recipes.size()):
		var recipe: Dictionary = craft_recipes[i]
		var out: Dictionary = recipe.get("output", {})
		var compact: bool = true
		var row_step: int = 26
		var row_height: int = 24
		var b := _button(box,"",Rect2(14,59+(i%6)*row_step,153,row_height))
		_icon(b,str(out.get("id","")),Rect2(7,2,20,20) if compact else Rect2(7,5,27,27))
		_label(b,str(recipe.get("name","")),Rect2(35,0,113,24) if compact else Rect2(38,3,109,31),12 if compact else 13)
		b.pressed.connect(_select_recipe.bind(i))
		craft_choices.append(b)
	craft_pager=_make_pager(box,Rect2(14,218,153,21),_craft_flip)
	_apply_choice_page(craft_choices,craft_page,6,craft_pager)
	craft_detail = _label(box,"",Rect2(190,58,250,22),15)
	for i in range(3):
		var row_y: int = 86+i*29
		var icon := _icon(box,"",Rect2(191,row_y,24,24))
		var text := _label(box,"",Rect2(224,row_y,216,25),12)
		craft_material_icons.append(icon)
		craft_materials.append(text)
	craft_output_icon = _icon(box,"",Rect2(191,176,28,28))
	craft_output = _label(box,"",Rect2(224,176,216,27),13)
	craft_cost = _label(box,"",Rect2(190,208,250,24),12)
	craft_reason = _label(box,"",Rect2(190,232,250,17),10,INK)
	craft_confirm = _button(box,"",Rect2(190,250,250,22))
	craft_confirm.pressed.connect(_confirm_craft)
	var close := _button(box,"关闭（Esc）",Rect2(14,250,153,22))
	close.pressed.connect(close_modal)
	_refresh_craft()

func _select_recipe(index: int) -> void:
	if modal != "craft" or index < 0 or index >= craft_recipes.size():
		return
	craft_selected = index
	craft_page=int(index/6)
	_apply_choice_page(craft_choices,craft_page,6,craft_pager)
	_refresh_craft()

func _refresh_craft() -> void:
	if not is_instance_valid(craft_confirm):
		return
	if craft_recipes.is_empty() or craft_selected >= craft_recipes.size():
		craft_detail.text = "没有可用配方"
		craft_confirm.disabled = true
		return
	var recipe: Dictionary = craft_recipes[craft_selected]
	var id: String = str(recipe.get("id",""))
	var ingredients: Dictionary = recipe.get("ingredients",{})
	var output: Dictionary = recipe.get("output",{})
	var out_id: String = str(output.get("id",""))
	var out_count: int = int(output.get("count",0))
	craft_detail.text = str(recipe.get("name",id)) + " · 每次"
	var keys: Array = ingredients.keys()
	for i in range(craft_materials.size()):
		var show: bool = i < keys.size()
		craft_materials[i].visible = show
		craft_material_icons[i].visible = show
		if show:
			var material: String = str(keys[i])
			var required: int = int(ingredients[material])
			var held: int = Game.item_count(material)
			craft_material_icons[i].texture = _texture(material)
			craft_materials[i].text = "%s  需要 %d / 持有 %d" % [Game.item_name(material),required,held]
			craft_materials[i].add_theme_color_override("font_color", Color("#356e58") if held >= required else Color("#9b382c"))
	craft_output_icon.texture = _texture(out_id)
	craft_output.text = "产物 %s ×%d （已有 %d）" % [Game.item_name(out_id),out_count,Game.item_count(out_id)]
	var cost: int = int(recipe.get("stamina",0)) * (2 if Game.hunger == 0 or Game.thirst == 0 else 1)
	craft_cost.text = "消耗体力 %d · 当前 %d" % [cost,Game.stamina]
	var fail_reason: String = Game.craft_error(id)
	var can: bool = fail_reason.is_empty()
	craft_confirm.disabled = not can
	var verb: String = "烹饪" if craft_station == "cook" else "制作"
	craft_confirm.text = "确认%s · 1 次" % verb
	if can:
		craft_reason.text = "材料充足，确认后结算。"
	else:
		craft_reason.text = "暂不可用：" + fail_reason
	craft_reason.tooltip_text=craft_reason.text
	for i in range(craft_choices.size()):
		craft_choices[i].add_theme_stylebox_override("normal", _flat(CREAM if i == craft_selected else Color("#e5ebdb"), GOLD if i == craft_selected else INK,2,3))

func _confirm_craft() -> void:
	if modal != "craft" or craft_recipes.is_empty() or craft_selected >= craft_recipes.size():
		return
	var recipe_id: String = str(craft_recipes[craft_selected].get("id",""))
	if Game.can_craft(recipe_id):
		Game.craft(recipe_id)
	_refresh_craft()

# V0.3: residents, merchant and persistent task journal.
func _quest_state_name(state: String) -> String:
	match state:
		"active": return "进行中"
		"complete": return "已完成"
		_: return "可接取"

func _requirements_text(quest: Dictionary) -> String:
	var materials: Dictionary = quest.get("requirements",{})
	var bits: Array[String] = []
	for item in materials:
		bits.append("%s %d/%d" % [Game.item_name(str(item)), Game.item_count(str(item)), int(materials[item])])
	return "  ·  ".join(bits)

func open_npc(id: String) -> void:
	if not modal.is_empty() or Game.world_frozen or not Game.npcs.has(id):
		return
	npc_current = id
	npc_dialogue = Game.talk_to(id)
	_show_npc(id)

func _wrap_cjk(text: String, max_chars: int) -> String:
	# Godot Label's initial minimum can retain the unwrapped width. Hard-break
	# compact Chinese prose before layout so all dialogue stays inside the card.
	var lines: PackedStringArray = []
	for paragraph in text.split("\n"):
		var rest: String = paragraph
		while rest.length() > max_chars:
			var cut: int = max_chars
			for i in range(max_chars-1,maxi(max_chars-5,0),-1):
				if rest[i] in ["，","。","！","？","；","、"]:
					cut = i+1
					break
			lines.append(rest.substr(0,cut))
			rest = rest.substr(cut)
		lines.append(rest)
	return "\n".join(lines)

func _resident_portrait(parent:Node,id:String,rect:Rect2)->TextureRect:
	var portrait:=_icon(parent,"",rect)
	for path in ["res://assets/v13_actors/"+id+"_portrait.png","res://assets/v03_npcs/"+id+"_portrait.png","res://assets/v09_actors/"+id+"_portrait.png","res://assets/v13_ui/"+id+"_portrait.png"]:
		if ResourceLoader.exists(path):
			portrait.texture=load(path) as Texture2D
			break
	return portrait

func _clock_minute(minute:int)->String:
	return "%02d:%02d" % [int(posmod(minute,1440)/60),posmod(minute,60)]

func _schedule_text(id:String,include_next:bool=true)->String:
	var schedule:Dictionary=Game.npc_schedule(id)
	if schedule.is_empty():return "作息暂无"
	var map_id:String=str(schedule.get("map","village"))
	var local_status:String=str(schedule.get("status","日常活动"))
	if Game.current_map==map_id and is_instance_valid(opening_world):
		var nodes:Variant=opening_world.get("npc_nodes")
		if nodes is Dictionary and nodes.has(id):
			var person:Variant=nodes[id]
			if person is Node2D and person.position.distance_to(Vector2(schedule.get("position",Vector2.ZERO)))>12.0:
				local_status="正在前往"+local_status
	var label:String=str(ROUTE_NAMES.get(map_id,map_id))+" · "+local_status
	if include_next:
		var next_map:String=str(schedule.get("next_map",map_id))
		var when:int=int(schedule.get("next_minute",schedule.get("until_minute",0)))
		label+="；"+("次日 " if when<=Game.minute else "")+_clock_minute(when)+" "+str(ROUTE_NAMES.get(next_map,next_map))+" · "+str(schedule.get("next_status",""))
	return label

func _show_npc(id: String) -> void:
	if not Game.npcs.has(id):return
	var info:Dictionary=Game.npcs[id]
	var box:=_open_modal("npc",Rect2(57,18,526,324),str(info.get("name",id))+" · "+str(info.get("role","")))
	if box==null:return
	npc_current=id
	_resident_portrait(box,id,Rect2(14,42,64,64))
	_label(box,str(info.get("intro","")),Rect2(86,37,424,23),11,Color("#547265"))
	var dialogue:=_story_text(box,npc_dialogue,Rect2(86,60,424,65),12)
	npc_relation_label=_label(box,"",Rect2(8,109,78,22),12,INK,HORIZONTAL_ALIGNMENT_CENTER)
	npc_schedule_label=_story_text(box,"",Rect2(86,125,424,26),10,Color("#547265"))
	_icon(box,"gift",Rect2(15,154,21,21))
	npc_gift_label=_label(box,"",Rect2(42,149,353,27),11)
	npc_gift_button=_button(box,"赠礼",Rect2(413,149,97,26))
	npc_gift_button.pressed.connect(_gift_npc)
	npc_social_label=_label(box,"",Rect2(16,178,360,21),11)
	npc_social_reward=_button(box,"交情礼",Rect2(381,177,129,24))
	npc_social_reward.pressed.connect(_claim_npc_social)
	_color_rect(box,Rect2(15,205,495,1),Color("#a3b5a2"))
	npc_quest_title=_label(box,"",Rect2(16,207,493,23),14)
	var quest:Dictionary=Game.quest_for(id)
	var desc:=_story_text(box,str(quest.get("description","")),Rect2(16,230,493,26),11)
	npc_quest_mats=_label(box,"",Rect2(16,256,493,19),11)
	npc_quest_reward=_label(box,"",Rect2(16,275,493,15),10)
	npc_quest_button=_button(box,"",Rect2(16,293,151 if id=="lin" else 241,24))
	npc_quest_button.pressed.connect(_quest_action)
	npc_side_button=_button(box,"人物支线",Rect2(173 if id=="lin" else 264,293,158 if id=="lin" else 246,24))
	npc_side_button.pressed.connect(_npc_open_sidequest)
	npc_shop_button=null
	if id=="lin":
		npc_shop_button=_button(box,"进入杂货铺",Rect2(337,293,173,24))
		npc_shop_button.pressed.connect(open_shop)
	_refresh_npc()

func _refresh_npc() -> void:
	if not is_instance_valid(npc_gift_button) or not Game.npcs.has(npc_current):
		return
	var info: Dictionary = Game.npcs[npc_current]
	var liked: String = str(info.get("liked_item",""))
	var given: bool = bool(Game.npc_gifted.get(npc_current,false))
	var held: int = Game.item_count(liked)
	var social:Dictionary=Game.social_status(npc_current)
	npc_relation_label.text = "好感 %d/100" % int(social.get("relation",0))
	if is_instance_valid(npc_schedule_label):npc_schedule_label.text=_schedule_text(npc_current,true)
	var sidequests:Array=Game.sidequest_list(npc_current)
	var unfinished:int=0
	for item in sidequests:
		if not bool(item.get("complete",false)):unfinished+=1
	npc_side_button.text="人物支线 · %d/%d" % [sidequests.size()-unfinished,sidequests.size()]
	npc_side_button.disabled=sidequests.is_empty()
	var birthday:bool=bool(social.get("birthday_today",false))
	npc_gift_label.text = "喜爱 %s · 持有 %d · +%d好感" % [Game.item_name(liked),held,8 if birthday else 4]
	npc_social_label.text = "%s · 生日 %s%02d日%s" % [str(social.get("title","初识")),_season_cn(str(social.get("birthday_season","spring"))),int(social.get("birthday_day",1)),"（今日）" if birthday else ""]
	var threshold:int=int(social.get("next_threshold",0))
	npc_social_reward.text = "交情礼已领完" if threshold==0 else ("领取交情礼" if bool(social.get("can_claim",false)) else "%d好感交情礼" % threshold)
	if threshold>0:
		npc_social_label.text += " · " + _social_reward_text(social)
	npc_social_reward.disabled = not bool(social.get("can_claim",false))
	npc_gift_button.text = "今日已送" if given else ("赠送 ×1" if held>0 else "礼物不足")
	npc_gift_button.disabled = given or held<1
	var quest: Dictionary = Game.quest_for(npc_current)
	var quest_id: String = str(quest.get("id",""))
	if quest_id.is_empty():
		npc_quest_title.text = "人物小记 · "+str(info.get("role",""))
		npc_quest_mats.text = "喜好："+Game.item_name(liked)
		npc_quest_reward.text = "人物支线需在本人面前完成，选择将被永久记录。"
		npc_quest_button.text="无旧版委托"
		npc_quest_button.disabled = true
		return
	var state: String = str(Game.quest_states.get(quest_id,"available"))
	npc_quest_title.text = "委托 · "+str(quest.get("name",quest_id))+"  【"+_quest_state_name(state)+"】"
	npc_quest_mats.text = "材料（持有/需要）："+_requirements_text(quest)
	npc_quest_reward.text = "奖励 %d 文  ·  好感 +%d" % [int(quest.get("reward_coins",0)),int(quest.get("reward_relation",0))]
	if state=="available":
		npc_quest_button.text = "接取委托"
		npc_quest_button.disabled = false
	elif state=="active":
		var ready: bool = Game.can_complete_quest(quest_id)
		npc_quest_button.text = "提交材料" if ready else "材料不足"
		npc_quest_button.disabled = not ready
	else:
		npc_quest_button.text = "已完成 · 奖励已领取"
		npc_quest_button.disabled = true

func _gift_npc() -> void:
	if modal!="npc" or not Game.npcs.has(npc_current):
		return
	var liked: String = str(Game.npcs[npc_current].get("liked_item",""))
	Game.gift_to(npc_current,liked)
	_refresh_npc()

func _quest_action() -> void:
	if modal!="npc":
		return
	var quest: Dictionary = Game.quest_for(npc_current)
	var id: String = str(quest.get("id",""))
	match str(Game.quest_states.get(id,"available")):
		"available": Game.accept_quest(id)
		"active": Game.complete_quest(id)
	_refresh_npc()

func open_shop() -> void:
	if modal!="npc" or npc_current!="lin":
		return
	_dismiss_modal()
	_show_village_shop()

func open_village_shop()->void:
	if Game.current_map!="village" or not modal.is_empty() or Game.world_frozen:return
	npc_current=""
	_show_village_shop()

func _show_village_shop()->void:
	var box := _open_modal("shop",Rect2(86,33,468,293),"林婶杂货铺 · 买卖")
	if box == null:
		return
	shop_buying = true
	shop_selected = 0
	shop_page=0
	shop_qty = 1
	shop_buy_button = _button(box,"买入",Rect2(14,41,100,27))
	shop_sell_button = _button(box,"售出",Rect2(120,41,100,27))
	shop_buy_button.pressed.connect(_set_shop_page.bind(true))
	shop_sell_button.pressed.connect(_set_shop_page.bind(false))
	shop_list_parent = Control.new()
	shop_list_parent.position = Vector2(14,75)
	shop_list_parent.size = Vector2(206,176)
	shop_list_parent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(shop_list_parent)
	_color_rect(box,Rect2(229,42,1,238),Color("#a3b5a2"))
	shop_icon = _icon(box,"",Rect2(242,49,42,42))
	shop_title = _label(box,"",Rect2(289,50,164,29),15)
	shop_available = _label(box,"",Rect2(242,97,211,30),12)
	shop_detail = _label(box,"",Rect2(242,129,211,25),13)
	var minus := _button(box,"－",Rect2(244,162,43,32))
	minus.pressed.connect(_change_shop_qty.bind(-1))
	shop_count = _label(box,"1",Rect2(289,162,112,32),18,INK,HORIZONTAL_ALIGNMENT_CENTER)
	var plus := _button(box,"＋",Rect2(403,162,43,32))
	plus.pressed.connect(_change_shop_qty.bind(1))
	shop_reason = _label(box,"",Rect2(241,201,212,45),11)
	shop_reason.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	shop_confirm = _button(box,"",Rect2(241,253,212,28))
	shop_confirm.pressed.connect(_confirm_shop)
	shop_pager=_make_pager(box,Rect2(14,253,206,23),_shop_flip)
	_set_shop_page(true)

func _set_shop_page(buying: bool) -> void:
	if modal!="shop":
		return
	shop_buying = buying
	shop_selected = 0
	shop_page=0
	shop_qty = 1
	for child in shop_list_parent.get_children():
		shop_list_parent.remove_child(child)
		child.queue_free()
	shop_choices.clear()
	shop_rows = Game.shop_items(buying)
	for i in range(shop_rows.size()):
		var row: Dictionary = shop_rows[i]
		var b := _button(shop_list_parent,"",Rect2(0,(i%8)*22,206,21))
		_icon(b,str(row.get("id","")),Rect2(6,2,17,17))
		_label(b,str(row.get("name","")),Rect2(31,0,115,21),11)
		var price_label:=_label(b,"%d 文" % int(row.get("price",0)),Rect2(149,0,51,21),11,INK,HORIZONTAL_ALIGNMENT_RIGHT)
		price_label.name="ShopPrice"
		b.pressed.connect(_select_shop_item.bind(i))
		shop_choices.append(b)
	_apply_choice_page(shop_choices,shop_page,8,shop_pager)
	_refresh_shop()

func _select_shop_item(index: int) -> void:
	if modal!="shop" or index<0 or index>=shop_rows.size():
		return
	shop_selected = index
	shop_page=int(index/8)
	_apply_choice_page(shop_choices,shop_page,8,shop_pager)
	shop_qty = 1
	_refresh_shop()

func _change_shop_qty(delta: int) -> void:
	shop_qty = clampi(shop_qty+delta,1,99)
	_refresh_shop()

func _refresh_shop() -> void:
	if not is_instance_valid(shop_confirm) or shop_rows.is_empty() or shop_selected>=shop_rows.size():
		return
	var row: Dictionary = shop_rows[shop_selected]
	var id: String = str(row.get("id",""))
	var price: int = Game.shop_price(id,shop_buying)
	var held: int = Game.item_count(id)
	shop_qty = clampi(shop_qty,1,99)
	var total: int = price*shop_qty
	shop_icon.texture = _texture(id)
	shop_title.text = ("%s · %d 文" % [Game.item_name(id),price])
	shop_available.text = "现有铜钱：%d 文\n背包持有：%d" % [Game.coins,held]
	shop_detail.text = "%s ×%d · 合计 %d 文" % ["买入" if shop_buying else "售出",shop_qty,total]
	shop_count.text = str(shop_qty)
	shop_confirm.text = "确认%s · %d 文" % ["买入" if shop_buying else "出售",total]
	var problem: String = ""
	if price<=0:
		problem = "商品暂不可交易"
	elif shop_buying and Game.coins<total:
		problem = "铜钱不足，请减少数量。"
	elif shop_buying and not Game.can_add_item(id,shop_qty):
		problem = "背包空间不足，请先整理。"
	elif not shop_buying and held<shop_qty:
		problem = "出售数量超过库存。"
	shop_confirm.disabled = not problem.is_empty()
	shop_reason.text = problem if not problem.is_empty() else "数量 1–99。确认后立即结算。"
	shop_reason.add_theme_color_override("font_color",Color("#9b382c") if not problem.is_empty() else INK)
	for i in range(shop_choices.size()):
		shop_choices[i].get_node("ShopPrice").text="%d 文" % Game.shop_price(str(shop_rows[i].get("id","")),shop_buying)
		shop_choices[i].add_theme_stylebox_override("normal",_flat(CREAM if i==shop_selected else Color("#e5ebdb"),GOLD if i==shop_selected else INK,2,3))
	shop_buy_button.add_theme_stylebox_override("normal",_flat(CREAM if shop_buying else Color("#e5ebdb"),GOLD if shop_buying else INK,2,3))
	shop_sell_button.add_theme_stylebox_override("normal",_flat(CREAM if not shop_buying else Color("#e5ebdb"),GOLD if not shop_buying else INK,2,3))

func _confirm_shop() -> void:
	if modal!="shop" or shop_rows.is_empty() or shop_selected>=shop_rows.size() or shop_confirm.disabled:
		return
	var id: String = str(shop_rows[shop_selected].get("id",""))
	if shop_buying:
		Game.shop_buy(id,shop_qty)
	else:
		Game.shop_sell(id,shop_qty)
	_refresh_shop()

func open_journal() -> void:
	var box := _open_modal("journal",Rect2(80,38,480,284),"乡里任务簿")
	if box == null:
		return
	journal_labels.clear()
	# Fixed stable IDs keep the journal order independent from dictionary sorting.
	for i in range(3):
		var quest_id: String = ["q_lin_meal","q_lu_wood","q_yue_herb"][i]
		var row := _color_rect(box,Rect2(15,43+i*65,450,59),Color("#e9eee0"))
		var lab := _label(row,"",Rect2(7,3,436,53),12)
		lab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lab.set_meta("quest_id",quest_id)
		journal_labels.append(lab)
	journal_first_sale = _label(box,"",Rect2(19,242,442,27),12)
	_refresh_journal()

func _refresh_journal() -> void:
	if not is_instance_valid(journal_first_sale):
		return
	for label in journal_labels:
		var id: String = str(label.get_meta("quest_id",""))
		var quest: Dictionary = Game.quests.get(id,{})
		var state: String = str(Game.quest_states.get(id,"available"))
		var npc_id: String = str(quest.get("npc_id",""))
		var npc: Dictionary = Game.npcs.get(npc_id,{})
		label.text = "%s · %s 【%s】\n材料（持有/需要） %s\n奖励 %d 文 · %s好感 +%d" % [str(npc.get("name","")),str(quest.get("name",id)),_quest_state_name(state),_requirements_text(quest),int(quest.get("reward_coins",0)),str(npc.get("name","")),int(quest.get("reward_relation",0))]
	journal_first_sale.text = "家园 · 第一笔买卖   "+("已完成 · 已领取20文" if Game.first_sale_rewarded else "待完成 · 售出首棵白菜奖励20文")


# V0.5 — Yard building selection; exact coordinates/rotation validation are
# exclusively owned by the world and Game's transaction.
func _build_active() -> bool:
	return Game.current_map == "yard" and is_instance_valid(opening_world) and opening_world.has_method("cancel_build") and bool(opening_world.get("build_active"))

func _process(_delta: float) -> void:
	if Game.current_map=="yard" and is_instance_valid(yard_hint_label):
		_refresh_build_hint()

func _refresh_build_hint() -> void:
	if not is_instance_valid(yard_hint_label):
		return
	var active: bool = _build_active()
	yard_hint_label.text = "左键放置 · R旋转" if active else "K 建造目录"
	controls_label.text = "K换款 R旋转 X拆 Esc取消" if active else "WASD · E访客/鸡舍 · K建造 · G造园"

func open_build() -> void:
	if Game.current_map!="yard" or not is_instance_valid(opening_world) or not opening_world.has_method("begin_build"):
		_on_notice("请先前往家园后院，再按 K 建造。")
		return
	if _build_active():
		opening_world.cancel_build()
	var box := _open_modal("build",Rect2(91,34,458,291),"后院木作 · 建造目录")
	if box == null:
		return
	build_catalog = Game.build_catalog()
	build_selected = 0
	build_page=0
	build_filter="全部"
	build_categories=["全部"]
	for entry in build_catalog:
		var category:String=str(entry.get("category","装饰"))
		if not category in build_categories:build_categories.append(category)
	build_choices.clear()
	build_materials.clear()
	build_material_icons.clear()
	build_filter_btn=_button(box,"分类：全部 ‹›",Rect2(14,36,165,20))
	build_filter_btn.add_theme_font_size_override("font_size",10)
	build_filter_btn.pressed.connect(_build_cycle_filter)
	_label(box,"材料与占地",Rect2(199,37,246,19),11)
	_color_rect(box,Rect2(190,41,1,200),Color("#9caf9e"))
	for i in range(build_catalog.size()):
		var building: Dictionary = build_catalog[i]
		var kind: String = str(building.get("id",""))
		var b := _button(box,"",Rect2(14,58+(i%7)*25,165,23))
		_icon(b,"build_"+kind,Rect2(5,2,21,21))
		_label(b,str(building.get("name",kind)),Rect2(34,0,125,24),12)
		b.pressed.connect(_select_build.bind(i))
		build_choices.append(b)
	build_pager=_make_pager(box,Rect2(14,232,165,21),_build_flip)
	_apply_build_filter()
	build_icon = _icon(box,"",Rect2(201,61,37,37))
	build_name = _label(box,"",Rect2(245,63,199,28),15)
	build_desc = _label(box,"",Rect2(201,99,243,42),11)
	build_desc.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	build_desc.clip_text = true
	build_desc.size = Vector2(243,42)
	for i in range(3):
		var item_icon := _icon(box,"",Rect2(201,144+i*23,20,20))
		var line := _label(box,"",Rect2(228,143+i*23,213,22),12)
		build_material_icons.append(item_icon)
		build_materials.append(line)
	build_geometry = _label(box,"",Rect2(200,213,245,20),11)
	build_reason = _story_text(box,"",Rect2(199,234,246,27),10)
	build_confirm = _button(box,"进入放置模式",Rect2(201,262,243,24))
	build_confirm.pressed.connect(_confirm_build)
	var close := _button(box,"关闭（Esc）",Rect2(14,262,165,24))
	close.pressed.connect(close_modal)
	_refresh_build_catalog()

func _select_build(index: int) -> void:
	if modal!="build" or index<0 or index>=build_catalog.size():
		return
	build_selected = index
	var filtered_index:int=build_visible_ids.find(index)
	if filtered_index<0:
		build_filter="全部"
		_apply_build_filter()
		filtered_index=build_visible_ids.find(index)
	build_page=int(maxi(0,filtered_index)/7)
	_apply_build_filter()
	_refresh_build_catalog()

func _refresh_build_catalog() -> void:
	if not is_instance_valid(build_confirm) or build_catalog.is_empty() or build_selected>=build_catalog.size():
		return
	var entry: Dictionary = build_catalog[build_selected]
	var kind: String = str(entry.get("id",""))
	build_icon.texture = _texture("build_"+kind)
	build_name.text = str(entry.get("name",kind))
	build_desc.text = _wrap_cjk(str(entry.get("description","")),21)
	build_desc.size = Vector2(243,42)
	var cost: Dictionary = entry.get("cost",{})
	var keys: Array = cost.keys()
	var enough := true
	for i in range(build_materials.size()):
		var show: bool = i<keys.size()
		build_materials[i].visible = show
		build_material_icons[i].visible = show
		if show:
			var id: String = str(keys[i])
			var held: int = Game.item_count(id)
			var needed: int = int(cost[id])
			enough = enough and held>=needed
			build_material_icons[i].texture = _texture(id)
			build_materials[i].text = "%s  需要 %d / 持有 %d" % [Game.item_name(id),needed,held]
			build_materials[i].add_theme_color_override("font_color",Color("#356e58") if held>=needed else Color("#9b382c"))
	var footprint: Array = entry.get("size",[1,1])
	build_geometry.text = "占地 %d×%d 格 · %s" % [int(footprint[0]),int(footprint[1]),"R 可旋转" if bool(entry.get("rotate",false)) else "方向固定"]
	build_reason.text = ("鸡舍须在右下室外区。 " if kind=="coop" else "主路和入口受保护。 ") + ("材料充足，可进入放置。" if enough else "材料不足，预览仍可进入。")
	var lock:String=Game.progression_error("build")
	build_confirm.disabled=not lock.is_empty()
	if not lock.is_empty():build_reason.text=lock
	build_reason.add_theme_color_override("font_color",INK if enough and lock.is_empty() else Color("#9b382c"))
	for i in range(build_choices.size()):
		build_choices[i].add_theme_stylebox_override("normal",_flat(CREAM if i==build_selected else Color("#e5ebdb"),GOLD if i==build_selected else INK,2,3))

func _confirm_build() -> void:
	if modal!="build" or build_catalog.is_empty() or build_selected>=build_catalog.size() or not is_instance_valid(opening_world):
		return
	var kind: String = str(build_catalog[build_selected].get("id",""))
	_dismiss_modal()
	# The released mouse press belongs to the Button; close/hide it and mark
	# the event handled before allowing world input on subsequent presses.
	opening_world.begin_build(kind)
	_refresh_build_hint()

func open_coop(id: String) -> void:
	if Game.current_map!="yard" or Game.coop_info(id).is_empty():
		return
	var box := _open_modal("coop",Rect2(103,48,434,264),"小筑鸡舍 · 养殖")
	if box == null:
		return
	coop_current = id
	coop_animals.clear()
	coop_animal_icons.clear()
	coop_status = _label(box,"",Rect2(15,40,404,20),12)
	for i in range(2):
		var row := _color_rect(box,Rect2(15+i*205,66,199,69),Color("#e9eee0"))
		var icon := _icon(row,"chick",Rect2(8,13,38,38))
		coop_animal_icons.append(icon)
		var lab := _label(row,"",Rect2(54,5,140,59),12)
		lab.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		coop_animals.append(lab)
	_icon(box,"feed",Rect2(16,145,25,25))
	coop_available = _label(box,"",Rect2(45,143,208,28),12)
	_icon(box,"egg",Rect2(273,145,25,25))
	coop_eggs = _label(box,"",Rect2(305,143,113,28),12)
	_label(box,"林婶杂货铺：雏鸡 20 文 / 谷料 3 文；鸡蛋可售 6 文。",Rect2(16,175,402,20),11)
	coop_reason = _label(box,"",Rect2(16,201,402,23),11)
	coop_add = _button(box,"",Rect2(15,230,128,27))
	coop_add.pressed.connect(_add_chick)
	coop_feed = _button(box,"",Rect2(151,230,128,27))
	coop_feed.pressed.connect(_feed_coop)
	coop_collect = _button(box,"",Rect2(287,230,132,27))
	coop_collect.pressed.connect(_collect_eggs)
	_refresh_coop()

func _adult_chicken_texture() -> Texture2D:
	if icons.has("_adult_chicken"):
		return icons["_adult_chicken"]
	var sheet := load("res://assets/actors/chicken.png") as Texture2D
	var frame := AtlasTexture.new()
	frame.atlas = sheet
	frame.region = Rect2(0,0,32,32)
	icons["_adult_chicken"] = frame
	return frame

func _refresh_coop() -> void:
	if not is_instance_valid(coop_add):
		return
	var info: Dictionary = Game.coop_info(coop_current)
	if info.is_empty():
		coop_status.text = "鸡舍已不存在。"
		coop_add.disabled = true
		coop_feed.disabled = true
		coop_collect.disabled = true
		return
	var animals: Array = info.get("animals",[])
	var eggs: int = int(info.get("eggs",0))
	var hungry: int = 0
	var chicks: int = Game.item_count("chick")
	var feed: int = Game.item_count("feed")
	coop_status.text = "饲养 %d / 2  ·  喂过的雏鸡次日长大，成年鸡次日产蛋。" % animals.size()
	for i in range(2):
		var occupied: bool = i<animals.size()
		coop_animal_icons[i].visible = occupied
		if occupied:
			var animal: Dictionary = animals[i]
			var age: int = int(animal.get("age",0))
			var fed: bool = bool(animal.get("fed",false))
			if not fed:
				hungry+=1
			coop_animal_icons[i].texture = _texture("chick") if age==0 else _adult_chicken_texture()
			coop_animals[i].text = "鸡只 %d · %s\n成长：%s\n%s" % [i+1,"雏鸡" if age==0 else "成鸡","待长大" if age==0 else "已成年","今日已喂养" if fed else "今日待喂养"]
		else:
			coop_animals[i].text = "空位 %d\n可添加雏鸡" % (i+1)
	coop_available.text = "雏鸡 %d  ·  谷料 %d" % [chicks,feed]
	coop_eggs.text = "待领取鸡蛋 %d" % eggs
	coop_add.disabled = animals.size()>=2 or chicks<1
	coop_feed.disabled = hungry==0 or feed<hungry
	coop_collect.disabled = eggs<1 or not Game.can_add_item("egg",eggs)
	coop_add.text = "添加雏鸡 ×1"
	coop_feed.text = "喂养 ×%d 谷料" % hungry
	coop_collect.text = "领取鸡蛋 ×%d" % eggs
	var reasons: Array[String] = []
	if animals.size()>=2: reasons.append("鸡舍已满")
	elif chicks<1: reasons.append("没有雏鸡")
	if hungry>0 and feed<hungry: reasons.append("谷料不足")
	elif not animals.is_empty() and hungry==0: reasons.append("今日已喂")
	if eggs>0 and not Game.can_add_item("egg",eggs): reasons.append("背包不足，蛋仍保留")
	coop_reason.text = "  ·  ".join(reasons) if not reasons.is_empty() else "只消耗所需雏鸡 / 谷料；领取不会丢失鸡蛋。"

func _add_chick() -> void:
	if modal=="coop":
		Game.add_chick(coop_current)
		_refresh_coop()

func _feed_coop() -> void:
	if modal=="coop":
		Game.feed_coop(coop_current)
		_refresh_coop()

func _collect_eggs() -> void:
	if modal=="coop":
		Game.collect_eggs(coop_current)
		_refresh_coop()

# V0.6 — one management modal, four pages, all transactions remain Game-owned.
func open_business(tab: String = "shop") -> void:
	if Game.current_map!="shop":
		_on_notice("请先前往自己的店铺，再按 E 管理。")
		return
	if not tab in ["shop","production","staff","ledger"]:
		tab = "shop"
	business_box = _open_modal("business",Rect2(54,20,532,319),"小筑商铺 · 经营坊")
	if business_box==null:
		return
	business_tabs.clear()
	var ids := ["shop","production","staff","ledger"]
	var names := ["营业 / 库存","生产工坊","员工雇佣","收支账本"]
	for i in range(4):
		var button := _button(business_box,names[i],Rect2(14+i*126,41,120,28))
		button.pressed.connect(_business_switch.bind(ids[i]))
		business_tabs[ids[i]] = button
	business_selected = 0
	business_goods_page=0
	business_qty = 1
	production_selected = 0
	production_page_index=0
	ledger_page = 0
	_business_switch(tab)

func _business_switch(tab:String) -> void:
	if modal!="business" or not is_instance_valid(business_box) or not business_tabs.has(tab):
		return
	business_tab=tab
	if is_instance_valid(business_page) and business_page.get_parent()==business_box:
		business_page.hide()
		business_box.remove_child(business_page)
		business_page.queue_free()
	business_page=Control.new()
	business_page.position=Vector2(14,77)
	business_page.size=Vector2(504,230)
	business_page.mouse_filter=Control.MOUSE_FILTER_IGNORE
	business_box.add_child(business_page)
	for id in business_tabs:
		var chosen: bool = str(id)==tab
		business_tabs[id].add_theme_stylebox_override("normal",_flat(CREAM if chosen else Color("#e5ebdb"),GOLD if chosen else INK,2,3))
	match tab:
		"shop": _build_business_shop()
		"production": _build_business_production()
		"staff": _build_business_staff()
		"ledger": _build_business_ledger()
	_refresh_business()

func _refresh_business() -> void:
	if not is_instance_valid(business_page):
		return
	match business_tab:
		"shop": _refresh_business_shop()
		"production": _refresh_business_production()
		"staff": _refresh_business_staff()
		"ledger": _refresh_business_ledger()

func _build_business_shop() -> void:
	business_rows=Game.business_catalog()
	business_selected=clampi(business_selected,0,maxi(0,business_rows.size()-1))
	business_choices.clear()
	_label(business_page,"商品 · 店存 / 售价",Rect2(3,0,220,18),10)
	for i in range(business_rows.size()):
		var row:Dictionary=business_rows[i]
		var id:String=str(row.get("id",""))
		var button:=_button(business_page,"",Rect2(0,19+(i%10)*18,220,17))
		_icon(button,id,Rect2(4,1,15,15))
		_label(button,str(row.get("name","")),Rect2(25,0,106,17),10)
		var amount:=_label(button,"",Rect2(135,0,80,17),10,INK,HORIZONTAL_ALIGNMENT_RIGHT)
		amount.name="Amount"
		button.pressed.connect(_business_select.bind(i))
		business_choices.append(button)
	business_goods_page=int(business_selected/10)
	business_goods_pager=_make_pager(business_page,Rect2(0,201,220,22),_business_goods_flip)
	_apply_choice_page(business_choices,business_goods_page,10,business_goods_pager)
	_color_rect(business_page,Rect2(229,0,1,223),Color("#9caf9e"))
	business_state_label=_label(business_page,"",Rect2(239,0,265,20),12)
	business_open_button=_button(business_page,"",Rect2(239,23,129,24))
	business_open_button.pressed.connect(_business_open_or_toggle)
	business_cash_button=_button(business_page,"",Rect2(375,23,129,24))
	business_cash_button.pressed.connect(_business_collect)
	business_icon=_icon(business_page,"",Rect2(239,50,32,32))
	business_item=_label(business_page,"",Rect2(276,50,228,18),12)
	business_inventory=_label(business_page,"",Rect2(276,68,228,21),11)
	business_price_minus=_button(business_page,"－1文",Rect2(239,92,56,25))
	business_price_minus.pressed.connect(_business_adjust_price.bind(-1))
	business_price=_label(business_page,"",Rect2(298,91,146,27),11,INK,HORIZONTAL_ALIGNMENT_CENTER)
	business_price_plus=_button(business_page,"＋1文",Rect2(448,92,56,25))
	business_price_plus.pressed.connect(_business_adjust_price.bind(1))
	var minus:=_button(business_page,"－",Rect2(239,123,44,26))
	minus.pressed.connect(_business_adjust_qty.bind(-1))
	business_qty_label=_label(business_page,"1",Rect2(289,123,165,26),13,INK,HORIZONTAL_ALIGNMENT_CENTER)
	var plus:=_button(business_page,"＋",Rect2(460,123,44,26))
	plus.pressed.connect(_business_adjust_qty.bind(1))
	business_deposit=_button(business_page,"",Rect2(239,157,129,29))
	business_deposit.pressed.connect(_business_transfer.bind(true))
	business_withdraw=_button(business_page,"",Rect2(375,157,129,29))
	business_withdraw.pressed.connect(_business_transfer.bind(false))
	business_reason=_label(business_page,"",Rect2(239,192,265,31),10)
	business_reason.autowrap_mode=TextServer.AUTOWRAP_ARBITRARY
	business_reason.clip_text=true

func _business_select(index:int) -> void:
	if modal!="business" or business_tab!="shop" or index<0 or index>=business_rows.size(): return
	business_selected=index
	business_goods_page=int(index/10)
	_apply_choice_page(business_choices,business_goods_page,10,business_goods_pager)
	business_qty=1
	_refresh_business_shop()

func _business_entry() -> Dictionary:
	return business_rows[business_selected] if business_selected>=0 and business_selected<business_rows.size() else {}

func _refresh_business_shop() -> void:
	if not is_instance_valid(business_deposit):return
	business_rows=Game.business_catalog()
	var state:Dictionary=Game.business_snapshot()
	var owned:bool=bool(state.get("owned",false))
	var opened:bool=bool(state.get("open",false))
	var cash:int=int(state.get("cash",0))
	var license:int=int(Game.business_cfg.get("purchase_cost",80))
	business_state_label.text=("%s · 钱袋 %d文" % ["营业中" if opened else ("已歇业" if owned else "尚未开业"),Game.coins])
	business_open_button.text=("结束营业" if opened else "恢复营业") if owned else "开业 · %d文" % license
	var lock:String=Game.progression_error("shop") if not owned else ""
	business_open_button.disabled=not owned and (Game.coins<license or not lock.is_empty())
	business_cash_button.text="提取 %d文" % cash
	business_cash_button.disabled=not owned or cash<=0
	for i in range(mini(business_choices.size(),business_rows.size())):
		var row:Dictionary=business_rows[i]
		business_choices[i].get_node("Amount").text="%d件 · %d文" % [int(row.get("count",0)),int(row.get("price",0))]
		business_choices[i].add_theme_stylebox_override("normal",_flat(CREAM if i==business_selected else Color("#e5ebdb"),GOLD if i==business_selected else INK,1,2))
	var entry:Dictionary=_business_entry()
	if entry.is_empty():return
	var id:String=str(entry.get("id",""))
	var price:int=int(entry.get("price",0))
	var price_range:Vector2i=Game.business_price_range(id)
	var count:int=int(entry.get("count",0))
	var held:int=Game.item_count(id)
	business_icon.texture=_texture(id)
	business_item.text=Game.item_name(id)
	business_inventory.text="背包 %d件 · 店存 %d件" % [held,count]
	business_price.text="%d文（%d–%d）" % [price,price_range.x,price_range.y]
	business_price_minus.disabled=not owned or price<=price_range.x
	business_price_plus.disabled=not owned or price>=price_range.y
	business_qty_label.text="数量 %d" % business_qty
	business_deposit.text="上架 ×%d" % business_qty
	business_withdraw.text="取回 ×%d" % business_qty
	business_deposit.disabled=not owned or held<business_qty
	business_withdraw.disabled=not owned or count<business_qty or not Game.can_add_item(id,business_qty)
	if not owned:
		business_reason.text=lock if not lock.is_empty() else "先购开业执照，方可管理库存。"
	elif held<business_qty and count<business_qty:
		business_reason.text="数量不足，可减少数量或取得商品。"
	elif count>=business_qty and not Game.can_add_item(id,business_qty):
		business_reason.text="背包空间不足，取回不会丢失商品。"
	else:
		business_reason.text="09–18点整点销售；高于基价只在偶数整点成交。"

func _business_open_or_toggle() -> void:
	if modal!="business" or business_tab!="shop":return
	var state:Dictionary=Game.business_snapshot()
	if bool(state.get("owned",false)):
		Game.set_shop_open(not bool(state.get("open",false)))
	else:
		Game.open_business()
	_refresh_business_shop()

func _business_collect() -> void:
	if modal=="business" and business_tab=="shop":
		Game.collect_business_cash()
		_refresh_business_shop()

func _business_adjust_price(delta:int) -> void:
	if modal!="business" or business_tab!="shop":return
	var entry:Dictionary=_business_entry()
	if not entry.is_empty():
		Game.set_business_price(str(entry.get("id","")),int(entry.get("price",0))+delta)
	_refresh_business_shop()

func _business_adjust_qty(delta:int) -> void:
	if modal=="business" and business_tab=="shop":
		business_qty=clampi(business_qty+delta,1,99)
		_refresh_business_shop()

func _business_transfer(depositing:bool) -> void:
	if modal!="business" or business_tab!="shop":return
	var entry:Dictionary=_business_entry()
	if entry.is_empty():return
	var id:String=str(entry.get("id",""))
	if depositing:Game.deposit_stock(id,business_qty)
	else:Game.withdraw_stock(id,business_qty)
	_refresh_business_shop()

func _build_business_production() -> void:
	production_rows=Game.production_catalog()
	production_selected=clampi(production_selected,0,maxi(0,production_rows.size()-1))
	production_choices.clear()
	production_materials.clear()
	production_warehouse_rows.clear()
	warehouse_labels.clear()
	warehouse_one.clear()
	warehouse_all.clear()
	_label(business_page,"选配方 · 排队生产",Rect2(2,0,240,18),11)
	_label(business_page,"在制订单（最多三单）",Rect2(263,0,241,18),11)
	_color_rect(business_page,Rect2(250,1,1,223),Color("#9caf9e"))
	for i in range(production_rows.size()):
		var recipe:Dictionary=production_rows[i]
		var output:Dictionary=recipe.get("output",{})
		var button:=_button(business_page,"",Rect2(0,20+(i%3)*27,239,24))
		_icon(button,str(output.get("id","")),Rect2(5,3,21,21))
		_label(button,str(recipe.get("name","")),Rect2(32,0,199,27),12)
		button.pressed.connect(_production_select.bind(i))
		production_choices.append(button)
	production_page_index=int(production_selected/3)
	production_pager=_make_pager(business_page,Rect2(0,101,239,22),_production_flip)
	_apply_choice_page(production_choices,production_page_index,3,production_pager)
	production_detail=_label(business_page,"",Rect2(2,124,235,21),12)
	for i in range(2):
		production_materials.append(_label(business_page,"",Rect2(3,145+i*20,233,19),11))
	production_confirm=_button(business_page,"加入生产队列",Rect2(0,193,239,29))
	production_confirm.pressed.connect(_queue_product)
	production_queue_label=_label(business_page,"",Rect2(263,19,240,77),12)
	production_queue_label.autowrap_mode=TextServer.AUTOWRAP_ARBITRARY
	production_queue_label.clip_text=true
	_label(business_page,"仓储 · 已完成产品",Rect2(263,101,241,19),11)
	for i in range(production_rows.size()):
		var recipe:Dictionary=production_rows[i]
		var output:Dictionary=recipe.get("output",{})
		var id:String=str(output.get("id",""))
		var y:int=123+(i%3)*32
		var stock_icon:=_icon(business_page,id,Rect2(263,y+3,24,24))
		warehouse_labels[id]=_label(business_page,"",Rect2(291,y,103,29),11)
		warehouse_one[id]=_button(business_page,"领1",Rect2(397,y,43,27))
		warehouse_one[id].pressed.connect(_collect_product.bind(id,false))
		warehouse_all[id]=_button(business_page,"全取",Rect2(443,y,61,27))
		warehouse_all[id].pressed.connect(_collect_product.bind(id,true))
		production_warehouse_rows[id]={"icon":stock_icon,"label":warehouse_labels[id],"one":warehouse_one[id],"all":warehouse_all[id],"page":int(i/3)}
	_refresh_production_page()

func _production_select(index:int)->void:
	if modal!="business" or business_tab!="production" or index<0 or index>=production_rows.size():return
	production_selected=index
	production_page_index=int(index/3)
	_refresh_production_page()
	_refresh_business_production()

func _refresh_business_production()->void:
	if not is_instance_valid(production_confirm):return
	var state:Dictionary=Game.business_snapshot()
	var owned:bool=bool(state.get("owned",false))
	var queue:Array=state.get("production",[])
	var stock:Dictionary=state.get("warehouse",{})
	if production_rows.is_empty():return
	var recipe:Dictionary=production_rows[production_selected]
	var id:String=str(recipe.get("id",""))
	var output:Dictionary=recipe.get("output",{})
	var requirements:Dictionary=recipe.get("ingredients",{})
	var keys:Array=requirements.keys()
	var enough:=true
	production_detail.text="%s ×%d · 需%d小时" % [Game.item_name(str(output.get("id",""))),int(output.get("count",1)),int(recipe.get("hours",2))]
	for i in range(production_materials.size()):
		var show:bool=i<keys.size()
		production_materials[i].visible=show
		if show:
			var item:String=str(keys[i])
			var held:int=Game.item_count(item)
			var need:int=int(requirements[item])
			enough=enough and held>=need
			production_materials[i].text="%s 需要%d / 持有%d" % [Game.item_name(item),need,held]
			production_materials[i].add_theme_color_override("font_color",Color("#356e58") if held>=need else Color("#9b382c"))
	production_confirm.disabled=not owned or queue.size()>=3 or not enough
	production_confirm.text="先开业" if not owned else ("队列已满" if queue.size()>=3 else "材料不足" if not enough else "加入生产队列")
	for i in range(production_choices.size()):
		production_choices[i].add_theme_stylebox_override("normal",_flat(CREAM if i==production_selected else Color("#e5ebdb"),GOLD if i==production_selected else INK,2,3))
	var queue_text:Array[String]=[]
	for order in queue:
		var recipe_id:String=str(order.get("recipe_id",""))
		var recipe_name:=recipe_id
		for row in production_rows:
			if str(row.get("id",""))==recipe_id:recipe_name=str(row.get("name",recipe_id))
		queue_text.append("%d. %s · 剩%d小时" % [queue_text.size()+1,recipe_name,int(order.get("remaining_hours",0))])
	production_queue_label.text="\n".join(queue_text) if not queue_text.is_empty() else "暂无订单。09–18点加工。"
	production_queue_label.size=Vector2(240,77)
	for product in warehouse_labels:
		var amount:int=int(stock.get(product,0))
		warehouse_labels[product].text="%s ×%d" % [Game.item_name(str(product)),amount]
		warehouse_one[product].disabled=not owned or amount<1 or not Game.can_add_item(str(product),1)
		warehouse_all[product].disabled=not owned or amount<1 or not Game.can_add_item(str(product),amount)

func _queue_product()->void:
	if modal=="business" and business_tab=="production" and not production_rows.is_empty():
		Game.queue_production(str(production_rows[production_selected].get("id","")))
		_refresh_business_production()

func _collect_product(id:String,all:bool)->void:
	if modal=="business" and business_tab=="production":
		var state:Dictionary=Game.business_snapshot()
		var amount:int=int(state.get("warehouse",{}).get(id,0)) if all else 1
		Game.collect_product(id,amount)
		_refresh_business_production()

func _build_business_staff()->void:
	staff_status.clear()
	staff_hire.clear()
	staff_pay.clear()
	staff_role_buttons.clear()
	var catalog:Array[Dictionary]=Game.staff_catalog()
	for i in range(catalog.size()):
		var info:Dictionary=catalog[i]
		var id:String=str(info.get("id",""))
		var card:=_color_rect(business_page,Rect2(i*257,0,247,224),Color("#e9eee0"))
		var portrait:=_icon(card,"staff",Rect2(12,9,53,53))
		var path:String="res://assets/v06_actors/"+id+"_portrait.png"
		if ResourceLoader.exists(path):portrait.texture=load(path) as Texture2D
		_label(card,str(info.get("name","")),Rect2(74,9,160,22),15)
		_label(card,"招募 %d文 · 工资%d文/日" % [int(info.get("hire_cost",0)),int(info.get("wage",0))],Rect2(74,33,160,25),10)
		var desc:=_label(card,_wrap_cjk(str(info.get("description","")),21),Rect2(12,66,225,34),11)
		desc.autowrap_mode=TextServer.AUTOWRAP_ARBITRARY
		desc.clip_text=true
		desc.size=Vector2(225,34)
		staff_status[id]=_label(card,"",Rect2(12,103,225,34),12)
		var role_buttons:Dictionary={}
		var role_ids:=["idle","sales","production"]
		var role_names:=["待命","销售","生产"]
		for j in range(3):
			var b:=_button(card,role_names[j],Rect2(12+j*77,144,73,27))
			b.pressed.connect(_assign_staff.bind(id,role_ids[j]))
			role_buttons[role_ids[j]]=b
		staff_role_buttons[id]=role_buttons
		staff_hire[id]=_button(card,"招募",Rect2(12,181,108,28))
		staff_hire[id].pressed.connect(_hire_staff.bind(id))
		staff_pay[id]=_button(card,"补工资",Rect2(128,181,107,28))
		staff_pay[id].pressed.connect(_pay_staff.bind(id))

func _refresh_business_staff()->void:
	if staff_status.is_empty():return
	var state:Dictionary=Game.business_snapshot()
	var owned:bool=bool(state.get("owned",false))
	for info in Game.staff_catalog():
		var id:String=str(info.get("id",""))
		var employee:Dictionary=state.get("employees",{}).get(id,{})
		var hired:bool=bool(employee.get("hired",false))
		var role:String=str(employee.get("role","idle"))
		var paid:bool=int(employee.get("paid_day",0))==Game.day
		var salary:int=int(info.get("wage",0))
		var cost:int=int(info.get("hire_cost",0))
		var role_text:String={"idle":"待命","sales":"销售","production":"生产"}.get(role,"待命")
		staff_status[id].text=("未雇佣 · 先开店再招募" if not owned else "未雇佣") if not hired else ("岗位："+role_text+"\n"+("今日工资已付" if paid else ("待命不扣工资" if role=="idle" else "今日未付工资 · 停工")))
		staff_hire[id].disabled=not owned or hired or Game.coins<cost
		staff_hire[id].text="已招募" if hired else ("费用不足" if Game.coins<cost else "招募%d文" % cost)
		staff_pay[id].disabled=not owned or not hired or paid or Game.coins<salary
		staff_pay[id].text="今日已付" if paid and hired else ("铜钱不足" if hired and Game.coins<salary else "补缴%d文" % salary)
		var buttons:Dictionary=staff_role_buttons[id]
		for key_id in buttons:
			buttons[key_id].disabled=not owned or not hired or str(key_id)==role
			buttons[key_id].add_theme_stylebox_override("normal",_flat(CREAM if str(key_id)==role and hired else Color("#e5ebdb"),GOLD if str(key_id)==role and hired else INK,2,3))

func _hire_staff(id:String)->void:
	if modal=="business" and business_tab=="staff":
		Game.hire_employee(id)
		_refresh_business_staff()
func _assign_staff(id:String,role:String)->void:
	if modal=="business" and business_tab=="staff":
		Game.assign_employee(id,role)
		_refresh_business_staff()
func _pay_staff(id:String)->void:
	if modal=="business" and business_tab=="staff":
		Game.pay_employee(id)
		_refresh_business_staff()

func _build_business_ledger()->void:
	ledger_lines.clear()
	ledger_summary=_label(business_page,"",Rect2(2,0,500,22),13)
	for i in range(7):
		var row:=_color_rect(business_page,Rect2(0,28+i*25,504,23),Color("#e9eee0") if i%2==0 else Color("#e5ebdb"))
		var lab:=_label(row,"",Rect2(5,0,495,23),10)
		lab.clip_text=true
		lab.size=Vector2(495,23)
		ledger_lines.append(lab)
	ledger_prev=_button(business_page,"上一页",Rect2(0,207,116,23))
	ledger_prev.pressed.connect(_ledger_move.bind(-1))
	ledger_next=_button(business_page,"下一页",Rect2(388,207,116,23))
	ledger_next.pressed.connect(_ledger_move.bind(1))
	ledger_pager=_label(business_page,"",Rect2(123,207,258,23),11,INK,HORIZONTAL_ALIGNMENT_CENTER)

func _ledger_move(delta:int)->void:
	if modal=="business" and business_tab=="ledger":
		ledger_page+=delta
		_refresh_business_ledger()

func _refresh_business_ledger()->void:
	if not is_instance_valid(ledger_summary):return
	var state:Dictionary=Game.business_snapshot()
	var entries:Array=state.get("ledger",[]).duplicate(true)
	entries.reverse()
	ledger_summary.text="累计售出 %d 件 · 店内待提取 %d 文 · 钱袋 %d 文" % [int(state.get("total_sales",0)),int(state.get("cash",0)),Game.coins]
	var pages:int=maxi(1,ceili(float(entries.size())/7.0))
	ledger_page=clampi(ledger_page,0,pages-1)
	for i in range(ledger_lines.size()):
		var index:int=ledger_page*7+i
		if index>=entries.size():
			ledger_lines[i].text="暂无记录" if entries.is_empty() and i==0 else ""
			continue
		var e:Dictionary=entries[index]
		var minute:int=int(e.get("minute",0))
		var amount:int=int(e.get("amount",0))
		var cash_text:String="" if amount==0 else " · %s%d文" % ["+" if amount>0 else "",amount]
		ledger_lines[i].text="%s %02d:%02d  %s%s" % [_ledger_date(int(e.get("day",1))),minute/60,minute%60,str(e.get("message","")),cash_text]
	ledger_pager.text="%d / %d 页 · 最近%d条" % [ledger_page+1,pages,entries.size()]
	ledger_prev.disabled=ledger_page==0
	ledger_next.disabled=ledger_page>=pages-1

# V0.7 — calendar/festival/social UI, with reward claims only from local NPC.
func _ledger_date(absolute_day:int)->String:
	var zero:int=maxi(1,absolute_day)-1
	var year:int=floori(float(zero)/112.0)+1
	var season_index:int=floori(float(zero%112)/28.0)
	var seasonal_day:int=zero%28+1
	var prefix:String="%d年" % year if year>1 else ""
	return prefix + "%s%02d" % [["春","夏","秋","冬"][season_index],seasonal_day]

func _season_cn(id:String)->String:
	return {"spring":"春","summer":"夏","autumn":"秋","winter":"冬"}.get(id,id)

func _social_reward_text(status:Dictionary)->String:
	var threshold:int=int(status.get("next_threshold",0))
	if threshold==0:return "交情礼已全部领取"
	var reward_id:String=str(status.get("reward_id",""))
	var reward:String="%d文" % int(status.get("reward_coins",0)) if reward_id.is_empty() else "%s×%d" % [Game.item_name(reward_id),int(status.get("reward_count",0))]
	return "%d好感 · %s" % [threshold,reward]

func _claim_npc_social()->void:
	if modal=="npc" and not npc_current.is_empty():
		Game.claim_social_reward(npc_current)
		_refresh_npc()

const RESIDENT_IDS_V13=["lin","lu","yue","storyteller","tea_master","boatman","herbalist"]

func _resident_name(id:String)->String:
	var schedule:Dictionary=Game.npc_schedule(id)
	return str(Game.npcs.get(id,{}).get("name",schedule.get("name",id)))

func open_social(tab:String="people")->void:
	var info:Dictionary=Game.calendar_info()
	social_box=_open_modal("social",Rect2(43,18,554,324),"人情簿 · 第%d年" % int(info.get("year",1)))
	if social_box==null:return
	social_tabs.clear()
	var ids:=["people","sidequests"]
	for i in range(2):
		var b:=_button(social_box,["七位乡邻","人物支线"][i],Rect2(14+i*264,40,262,27))
		b.pressed.connect(_social_switch.bind(ids[i]))
		social_tabs[ids[i]]=b
	_social_switch(tab if tab in ids else "people")

func _social_switch(tab:String)->void:
	if modal!="social" or not social_tabs.has(tab):return
	social_tab=tab
	social_index=0
	if is_instance_valid(social_page) and social_page.get_parent()==social_box:
		social_box.remove_child(social_page)
		social_page.queue_free()
	social_page=Control.new()
	social_page.position=Vector2(14,74)
	social_page.size=Vector2(526,239)
	social_page.mouse_filter=Control.MOUSE_FILTER_IGNORE
	social_box.add_child(social_page)
	social_rows.clear()
	social_side_rows.clear()
	for id in social_tabs:
		social_tabs[id].add_theme_stylebox_override("normal",_flat(CREAM if id==tab else Color("#e5ebdb"),GOLD if id==tab else Color("#719383"),1,2))
	if tab=="people":
		for i in range(RESIDENT_IDS_V13.size()):
			var id:String=RESIDENT_IDS_V13[i]
			var card:=_color_rect(social_page,Rect2(0,(i%4)*50,526,48),Color("#e9eee0"))
			_resident_portrait(card,id,Rect2(5,3,42,42))
			var name:=_label(card,"",Rect2(55,0,380,23),13)
			var body:=_label(card,"",Rect2(55,23,380,23),10)
			var details:=_button(card,"详情",Rect2(440,10,81,28))
			details.pressed.connect(_open_social_detail.bind(id))
			social_rows[id]={"name":name,"body":body,"button":details,"card":card,"page":int(i/4)}
		social_pager=_make_pager(social_page,Rect2(0,205,526,25),_social_flip)
	else:
		for i in range(3):
			var card:=_color_rect(social_page,Rect2(0,i*64,526,61),Color("#e9eee0"))
			var icon:=_icon(card,"",Rect2(5,9,42,42))
			var title:=_label(card,"",Rect2(55,0,374,23),13)
			var detail:=_label(card,"",Rect2(55,23,374,18),11)
			var body:=_label(card,"",Rect2(55,41,374,18),10)
			var b:=_button(card,"查看",Rect2(440,18,81,28))
			b.pressed.connect(_social_view_sidequest.bind(i))
			social_side_rows.append({"icon":icon,"title":title,"detail":detail,"body":body,"button":b,"id":""})
		social_pager=_make_pager(social_page,Rect2(0,205,526,25),_social_flip)
	_refresh_social()

func _social_flip(delta:int)->void:
	if modal!="social":return
	var count:int=RESIDENT_IDS_V13.size() if social_tab=="people" else Game.sidequest_list().size()
	var size:int=4 if social_tab=="people" else 3
	social_index=clampi(social_index+delta,0,maxi(0,ceili(float(count)/size)-1))
	_refresh_social()

func _social_pager_update(count:int,size:int)->void:
	var pages:int=maxi(1,ceili(float(count)/size))
	social_index=clampi(social_index,0,pages-1)
	social_pager.text="%d/%d 页 · 共%d项 · 滚轮翻页" % [social_index+1,pages,count]
	social_pager.get_meta("prev").disabled=social_index<=0
	social_pager.get_meta("next").disabled=social_index>=pages-1

func _refresh_social()->void:
	if not is_instance_valid(social_pager) or social_tabs.is_empty():return
	if social_tab=="people":
		_social_pager_update(RESIDENT_IDS_V13.size(),4)
		for id in social_rows:
			var row:Dictionary=social_rows[id]
			var status:Dictionary=Game.social_status(str(id)) if Game.npcs.has(id) else {}
			row.card.visible=int(row.page)==social_index
			row.name.text="%s · %s · 好感 %d/100" % [_resident_name(id),str(status.get("title","初识")),int(status.get("relation",0))] if not status.is_empty() else _resident_name(id)+" · 主线故事"
			row.body.text=_schedule_text(str(id),true)
	else:
		var sidequests:Array=Game.sidequest_list()
		_social_pager_update(sidequests.size(),3)
		for i in range(social_side_rows.size()):
			var row:Dictionary=social_side_rows[i]
			var ix:int=social_index*3+i
			if ix>=sidequests.size():
				row.id=""
				row.title.text=""
				row.detail.text=""
				row.body.text=""
				row.button.disabled=true
				row.icon.texture=null
				continue
			var q:Dictionary=sidequests[ix]
			var owner:String=str(q.get("npc_id",""))
			var current:Dictionary=q.get("current",{})
			row.id=str(q.get("id",""))
			row.title.text="%s · %s" % [_resident_name(owner),str(q.get("name",""))]
			row.detail.text="已完成 · %d/%d步" % [int(q.get("step",0)),int(q.get("total_steps",0))] if bool(q.get("complete",false)) else "%d/%d步 · %s" % [int(q.get("step",0))+1,int(q.get("total_steps",0)),str(current.get("name",""))]
			row.body.text="选择已留存" if bool(q.get("complete",false)) else "请找到本人 · "+_schedule_text(owner,false)
			row.button.disabled=false
			row.icon.texture=null
			for path in ["res://assets/v13_actors/"+owner+"_portrait.png","res://assets/v03_npcs/"+owner+"_portrait.png","res://assets/v13_ui/"+owner+"_portrait.png"]:
				if ResourceLoader.exists(path):row.icon.texture=load(path) as Texture2D;break

func _open_social_detail(id:String)->void:
	if modal!="social" or not id in RESIDENT_IDS_V13:return
	social_detail_return="people"
	social_return_index=social_index
	_dismiss_modal()
	var info:Dictionary=Game.npcs.get(id,{})
	var box:=_open_modal("social_detail",Rect2(87,29,466,302),_resident_name(id)+" · 人物小记")
	if box==null:return
	social_detail_id=id
	_resident_portrait(box,id,Rect2(15,44,64,64))
	_story_text(box,str(info.get("intro","村里的说书人，聆听浮生日记主线。")),Rect2(88,40,360,36),11)
	social_detail_label=_story_text(box,"",Rect2(88,78,360,135),12)
	var note:=_story_text(box,"作息会随时辰与天气变动；请到本人面前按 E，日记内不可赠礼或交付。",Rect2(15,223,436,37),11)
	var back:=_button(box,"返回人情簿（Esc）",Rect2(15,268,436,25))
	back.pressed.connect(close_modal)
	_refresh_social_detail()

func _refresh_social_detail()->void:
	if not is_instance_valid(social_detail_label) or social_detail_id.is_empty():return
	var id:String=social_detail_id
	if not Game.npcs.has(id):
		social_detail_label.text="说书人 · 主线故事\n现时："+_schedule_text(id,true)+"\nN 浮生日记记录主线选择。"
		return
	var s:Dictionary=Game.social_status(id)
	var info:Dictionary=Game.npcs.get(id,{})
	var loved:String=str(info.get("liked_item",""))
	var preference:String=str(info.get("preference_hint",""))
	var sidequests:Array=Game.sidequest_list(id)
	var completed:int=0
	for q in sidequests:
		if bool(q.get("complete",false)):completed+=1
	social_detail_label.text="%s · 好感 %d/100\n生日 %s%02d日%s · 喜爱%s\n%s\n%s\n现时：%s\n人物支线 %d/%d" % [str(s.get("title","初识")),int(s.get("relation",0)),_season_cn(str(s.get("birthday_season","spring"))),int(s.get("birthday_day",1)),"（今日）" if bool(s.get("birthday_today",false)) else "",Game.item_name(loved),_social_reward_text(s),preference if not preference.is_empty() else "交情礼需在本人面前领取",_schedule_text(id,true),completed,sidequests.size()]

func open_festival()->void:
	if Game.current_map!="village":
		_on_notice("请前往村庄公告栏查看节会。")
		return
	var info:Dictionary=Game.festival_status()
	var box:=_open_modal("festival",Rect2(108,48,424,264),"乡里节会 · "+str(info.get("name","活动日历")))
	if box==null:return
	_icon(box,"festival",Rect2(16,43,45,45))
	festival_status_label=_label(box,"",Rect2(70,40,339,24),13)
	festival_description=_label(box,_wrap_cjk(str(info.get("description","")),27),Rect2(70,66,339,48),12)
	festival_description.autowrap_mode=TextServer.AUTOWRAP_ARBITRARY
	festival_description.clip_text=true
	festival_description.size=Vector2(339,48)
	_color_rect(box,Rect2(16,120,392,1),Color("#a3b5a2"))
	festival_material=_label(box,"",Rect2(16,128,392,29),13)
	festival_reward=_label(box,"",Rect2(16,164,392,25),12)
	festival_reason=_label(box,"",Rect2(16,197,392,23),11)
	festival_join=_button(box,"参加",Rect2(16,230,392,28))
	festival_join.pressed.connect(_join_festival)
	_refresh_festival()

func _refresh_festival()->void:
	if not is_instance_valid(festival_join):return
	var status:Dictionary=Game.festival_status()
	var season:String=_season_cn(str(status.get("season","spring")))
	var active:bool=bool(status.get("active",false))
	var claimed:bool=bool(status.get("claimed",false))
	var enough:bool=Game.can_join_festival()
	festival_status_label.text="第%d年 · %s%02d日举行 · 今日%s%02d日" % [int(status.get("year",1)),season,int(status.get("day",14)),season,int(status.get("current_day",3))]
	var materials:Dictionary=status.get("requirements",{})
	var bits:Array[String]=[]
	for id in materials:
		bits.append("%s 持有%d / 需%d" % [Game.item_name(str(id)),Game.item_count(str(id)),int(materials[id])])
	festival_material.text="参与材料："+ "、".join(bits)
	festival_reward.text="节会奖励：%d 文 · 全体居民好感 +%d" % [int(status.get("reward_coins",0)),int(status.get("reward_relation",0))]
	festival_reason.text="每年仅可参与一次。" if enough else ("本年活动已参加，奖励已领取。" if claimed else "今日不是活动日，请于本季14日再来。" if not active else "材料不足，准备好道具后再来。")
	festival_join.disabled=not enough
	festival_join.text="确认参加节会 · 领取奖励" if enough else ("本年已参加" if claimed else "活动未到" if not active else "材料不足")

func _join_festival()->void:
	if modal=="festival":
		Game.join_festival()
		_refresh_festival()

# V0.8 — estate management, all actual transactions are delegated to Game.
func open_estate(tab:String="overview")->void:
	if Game.current_map!="estate":
		_on_notice("请前往山庄地契台，再按 E 管理。")
		return
	var ids:=["overview","facilities","supplies","warehouse","report"]
	if not tab in ids:tab="overview"
	estate_box=_open_modal("estate",Rect2(43,18,554,324),"山庄 · 百业管理")
	if estate_box==null:return
	estate_tabs.clear()
	var names:=["地契 / 管事","产业设施","原料仓","成品 / 发货","日结簿"]
	for i in range(ids.size()):
		var button:=_button(estate_box,names[i],Rect2(13+i*106,41,102,27))
		button.add_theme_font_size_override("font_size",12)
		button.pressed.connect(_estate_switch.bind(ids[i]))
		estate_tabs[ids[i]]=button
	estate_report_page=0
	_estate_switch(tab)

func _estate_switch(tab:String)->void:
	if modal!="estate" or not estate_tabs.has(tab):return
	estate_tab=tab
	if is_instance_valid(estate_page) and estate_page.get_parent()==estate_box:
		estate_box.remove_child(estate_page)
		estate_page.queue_free()
	estate_rows.clear()
	estate_labels.clear()
	estate_buttons.clear()
	estate_page=Control.new()
	estate_page.position=Vector2(14,75)
	estate_page.size=Vector2(526,237)
	estate_page.mouse_filter=Control.MOUSE_FILTER_IGNORE
	estate_box.add_child(estate_page)
	for id in estate_tabs:
		estate_tabs[id].add_theme_stylebox_override("normal",_flat(CREAM if id==tab else Color("#e5ebdb"),GOLD if id==tab else INK,2,3))
	match tab:
		"overview":_estate_build_overview()
		"facilities":_estate_build_facilities()
		"supplies":_estate_build_supplies()
		"warehouse":_estate_build_warehouse()
		"report":_estate_build_report()
	_refresh_estate()

func _estate_icon(parent:Node,id:String,rect:Rect2)->TextureRect:
	var result:=_icon(parent,"",rect)
	var path:="res://assets/v08_ui/"+id+".png"
	if ResourceLoader.exists(path):result.texture=load(path) as Texture2D
	return result

func _estate_button(parent:Node,caption:String,rect:Rect2,callback:Callable)->Button:
	var b:=_button(parent,caption,rect)
	b.add_theme_font_size_override("font_size",11)
	b.pressed.connect(callback)
	return b

func _estate_cost_text(cost:Dictionary)->String:
	var entries:Array[String]=[]
	for id in cost:
		entries.append("%s %d/%d" % [Game.item_name(str(id)),Game.item_count(str(id)),int(cost[id])])
	return "、".join(entries) if not entries.is_empty() else "无需物品"

func _estate_has_cost(cost:Dictionary)->bool:
	for id in cost:
		if Game.item_count(str(id))<int(cost[id]):return false
	return true

func _estate_build_overview()->void:
	_estate_icon(estate_page,"estate_deed",Rect2(5,6,42,42))
	estate_labels["level"]=_label(estate_page,"",Rect2(56,0,459,25),16)
	estate_labels["cost"]=_label(estate_page,"",Rect2(56,27,459,25),12)
	estate_labels["coins"]=_label(estate_page,"",Rect2(56,52,459,22),12)
	estate_buttons["upgrade"]=_estate_button(estate_page,"购置 / 升级",Rect2(332,77,184,27),_estate_purchase)
	_label(estate_page,"持有 / 需要 · 资金与材料一次结算",Rect2(5,76,320,26),11)
	_color_rect(estate_page,Rect2(0,112,526,1),Color("#a3b5a2"))
	var portrait:=_estate_icon(estate_page,"steward",Rect2(7,121,57,57))
	var path:="res://assets/v08_actors/zhou_portrait.png"
	if ResourceLoader.exists(path):portrait.texture=load(path) as Texture2D
	estate_labels["steward"]=_label(estate_page,"",Rect2(77,117,250,25),15)
	estate_labels["wage"]=_label(estate_page,"",Rect2(77,143,250,22),12)
	estate_buttons["hire"]=_estate_button(estate_page,"雇佣",Rect2(332,128,184,29),_estate_hire)
	_label(estate_page,"管事有薪且设施开启时，歇息跨日自动生产。",Rect2(77,165,438,22),11)
	estate_labels["totals"]=_label(estate_page,"",Rect2(7,194,508,22),12)
	_label(estate_page,"原料和成品独立于背包；资金不足时山庄停产，不欠薪。",Rect2(7,216,508,20),11)

func _estate_refresh_overview(s:Dictionary)->void:
	var level:int=int(s.get("level",0))
	var cfg:Dictionary=Game.estate_config
	var levels:Dictionary=cfg.get("levels",{})
	var next:Dictionary=levels.get(str(level+1),{})
	var cost:Dictionary=next.get("cost",{})
	var required:Dictionary=cost.get("items",{})
	var coins:int=int(cost.get("coins",0))
	estate_labels.level.text="山庄等级：%d / 3" % level if level>0 else "未购置山庄 · 立契建业"
	estate_labels.cost.text="下一级材料： "+_estate_cost_text(required) if level<3 else "山庄已升至最高等级。"
	estate_labels.cost.add_theme_color_override("font_color",INK if _estate_has_cost(required) else Color("#953f2f"))
	estate_labels.coins.text="所需铜钱 %d 文 · 持有 %d 文" % [coins,Game.coins] if level<3 else "持有铜钱 %d 文" % Game.coins
	estate_buttons.upgrade.text="购置山庄 · %d文" % coins if level==0 else ("升至%d级 · %d文" % [level+1,coins] if level<3 else "已达最高级")
	var lock:String=Game.progression_error("estate") if level==0 else ""
	estate_buttons.upgrade.disabled=level>=3 or Game.coins<coins or not _estate_has_cost(required) or not lock.is_empty()
	if not lock.is_empty():estate_labels.cost.text=lock
	var hired:bool=bool(s.get("steward",false))
	var staff:Dictionary=cfg.get("steward",{})
	var hire:int=int(staff.get("hire_cost",40))
	var wage:int=int(staff.get("wage",8))
	estate_labels.steward.text="管事 · %s（%s）" % [str(staff.get("name","老周")),"已雇佣" if hired else "未雇佣"]
	estate_labels.wage.text="日薪 %d 文 · %s" % [wage,"铜钱充足" if Game.coins>=wage else "资金不足，停工"]
	estate_buttons.hire.text="解雇管事" if hired else "雇佣管事 · %d文" % hire
	estate_buttons.hire.disabled=level==0 or (not hired and Game.coins<hire)
	var cap:Dictionary=s.get("capacity",{})
	estate_labels.totals.text="设施 %d/4  ·  原料 %d/%d  ·  成品 %d/%d" % [s.get("facilities",{}).size(),int(s.get("supply_total",0)),int(cap.get("supplies",50)),int(s.get("warehouse_total",0)),int(cap.get("warehouse",40))]

func _estate_purchase()->void:
	if modal!="estate":return
	if int(Game.estate_summary().get("level",0))==0:Game.buy_estate()
	else:Game.upgrade_estate()
	_refresh_estate()

func _estate_hire()->void:
	if modal!="estate":return
	if bool(Game.estate_summary().get("steward",false)):Game.dismiss_estate_steward()
	else:Game.hire_estate_steward()
	_refresh_estate()

func _estate_build_facilities()->void:
	estate_labels["title"]=_label(estate_page,"",Rect2(4,0,518,23),12)
	var cfg:Dictionary=Game.estate_config.get("facilities",{})
	for i in range(4):
		var id:String=["farm","lumber","coop","mill"][i]
		var f:Dictionary=cfg.get(id,{})
		var row:=_color_rect(estate_page,Rect2(0,25+i*52,526,49),Color("#edf0e3"))
		_estate_icon(row,id,Rect2(5,8,32,32))
		var name:=_label(row,str(f.get("name",id)),Rect2(44,0,125,22),13)
		var inputs:Dictionary=f.get("inputs",{})
		var output:Dictionary=f.get("output",{})
		var items:Array[String]=[]
		for material in inputs:items.append(Game.item_name(str(material))+"×"+str(int(inputs[material])))
		var chain:String=(" / ".join(items)+" → " if not items.is_empty() else "自产 → ")+Game.item_name(str(output.get("id","")))+"×"+str(int(output.get("count",0)))
		if id=="farm":chain="种子×2 播种 · 下次日结收白菜×2"
		_label(row,chain,Rect2(44,22,252,23),11)
		var cost:=_label(row,"",Rect2(177,0,239,22),11)
		var b:=_estate_button(row,"建造",Rect2(419,11,102,27),_estate_facility.bind(id))
		estate_rows[id]={"name":name,"cost":cost,"button":b}

func _estate_refresh_facilities(s:Dictionary)->void:
	var level:int=int(s.get("level",0))
	var cfg:Dictionary=Game.estate_config.get("facilities",{})
	var built:Dictionary=s.get("facilities",{})
	var enabled:Dictionary=s.get("enabled",{})
	estate_labels.title.text="当前%d级  ·  每日结算需已雇佣管事，且设施开启。" % level
	for id in estate_rows:
		var f:Dictionary=cfg.get(id,{})
		var row:Dictionary=estate_rows[id]
		var req:int=int(f.get("level",1))
		var cost:Dictionary=f.get("cost",{})
		var owned:bool=bool(built.get(id,false))
		var active:bool=bool(enabled.get(id,false))
		row.cost.text=("已建成 · "+("运行中" if active else "已停用")) if owned else "%d级 · %s" % [req,_estate_cost_text(cost)]
		if id=="farm" and owned:row.cost.text+=(" · 已播种" if bool(s.get("farm_planted",false)) else " · 待播种")
		row.button.text=("停用" if active else "启用") if owned else "建造"
		row.button.disabled=not owned and (level<req or not _estate_has_cost(cost))

func _estate_facility(id:String)->void:
	if modal!="estate":return
	var s:Dictionary=Game.estate_summary()
	if bool(s.get("facilities",{}).get(id,false)):
		Game.set_estate_enabled(id,not bool(s.get("enabled",{}).get(id,false)))
	else:Game.build_estate_facility(id)
	_refresh_estate()

func _estate_build_supplies()->void:
	estate_labels["title"]=_label(estate_page,"",Rect2(4,1,518,27),14)
	_label(estate_page,"投放原料与领回原料都从独立库存实时扣增。",Rect2(4,31,518,23),11)
	for i in range(3):
		var id:String=["cabbage_seed","feed","wood"][i]
		var row:=_color_rect(estate_page,Rect2(0,60+i*53,526,49),Color("#edf0e3"))
		_icon(row,id,Rect2(5,8,32,32))
		_label(row,Game.item_name(id),Rect2(44,1,117,23),13)
		var info:=_label(row,"",Rect2(44,23,218,23),11)
		var one:=_estate_button(row,"投入1",Rect2(229,11,70,28),_estate_supply.bind(id,1,true))
		var five:=_estate_button(row,"投入5",Rect2(303,11,70,28),_estate_supply.bind(id,5,true))
		var back_one:=_estate_button(row,"领回1",Rect2(377,11,70,28),_estate_supply.bind(id,1,false))
		var back_five:=_estate_button(row,"领回5",Rect2(451,11,70,28),_estate_supply.bind(id,5,false))
		estate_rows[id]={"info":info,"one":one,"five":five,"back_one":back_one,"back_five":back_five}
	_label(estate_page,"白菜种子 → 田地；饲料 → 鸡舍；木材 → 磨坊。",Rect2(4,218,518,20),11)

func _estate_refresh_supplies(s:Dictionary)->void:
	var count:int=int(s.get("supply_total",0))
	var capacity:int=int(s.get("capacity",{}).get("supplies",50))
	var owned:bool=int(s.get("level",0))>0
	estate_labels.title.text="原料仓 %d / %d  ·  持有/仓内数量" % [count,capacity]
	for id in estate_rows:
		var row:Dictionary=estate_rows[id]
		var held:int=Game.item_count(str(id))
		var stored:int=int(s.get("supplies",{}).get(id,0))
		row.info.text="背包 %d · 仓内 %d" % [held,stored]
		row.one.disabled=not owned or held<1 or capacity-count<1
		row.five.disabled=not owned or held<5 or capacity-count<5
		row.back_one.disabled=not owned or stored<1 or not Game.can_add_item(str(id),1)
		row.back_five.disabled=not owned or stored<5 or not Game.can_add_item(str(id),5)

func _estate_supply(id:String,amount:int,deposit:bool)->void:
	if modal!="estate":return
	if deposit:Game.deposit_estate(id,amount)
	else:Game.withdraw_estate_supply(id,amount)
	_refresh_estate()

func _estate_build_warehouse()->void:
	estate_labels["title"]=_label(estate_page,"",Rect2(4,0,518,24),13)
	for i in range(4):
		var id:String=["cabbage","wood","egg","plank"][i]
		var row:=_color_rect(estate_page,Rect2(0,27+i*44,526,41),Color("#edf0e3"))
		_icon(row,id,Rect2(5,5,30,30))
		_label(row,Game.item_name(id),Rect2(44,0,118,23),13)
		var info:=_label(row,"",Rect2(44,20,160,19),10)
		var one:=_estate_button(row,"领1",Rect2(195,7,58,27),_estate_collect.bind(id,1))
		var all:=_estate_button(row,"全部领回",Rect2(257,7,88,27),_estate_collect.bind(id,0))
		var ship:=_estate_button(row,"自动发货",Rect2(350,7,171,27),_estate_ship.bind(id))
		estate_rows[id]={"info":info,"one":one,"all":all,"ship":ship}
	estate_labels["route"]=_label(estate_page,"",Rect2(4,206,518,30),11)

func _estate_refresh_warehouse(s:Dictionary)->void:
	var owned:bool=int(s.get("level",0))>0
	var shop_owned:bool=bool(s.get("shop_owned",false))
	var cap:Dictionary=s.get("capacity",{})
	estate_labels.title.text="成品仓 %d / %d  ·  店铺自动收货 %d / %d" % [int(s.get("warehouse_total",0)),int(cap.get("warehouse",40)),int(s.get("shop_stock_total",0)),int(cap.get("shop_auto_ship",100))]
	estate_labels.route.text="已拥有店铺：自动发货优先进入店仓，满仓回落成品仓。" if shop_owned else "尚无自营店铺：自动发货设置保留，全部产物先入成品仓。"
	for id in estate_rows:
		var row:Dictionary=estate_rows[id]
		var stored:int=int(s.get("warehouse",{}).get(id,0))
		var on:bool=bool(s.get("auto_ship",{}).get(id,false))
		row.info.text="仓内 %d · 背包 %d" % [stored,Game.item_count(str(id))]
		row.one.disabled=not owned or stored==0 or not Game.can_add_item(str(id),1)
		row.all.disabled=not owned or stored==0 or not Game.can_add_item(str(id),stored)
		row.ship.text="自动发货：开启" if on else "自动发货：关闭"
		row.ship.disabled=not owned

func _estate_collect(id:String,amount:int)->void:
	if modal!="estate":return
	var s:Dictionary=Game.estate_summary()
	if amount==0:amount=int(s.get("warehouse",{}).get(id,0))
	if amount>0:Game.collect_estate(id,amount)
	_refresh_estate()

func _estate_ship(id:String)->void:
	if modal!="estate":return
	var old:bool=bool(Game.estate_summary().get("auto_ship",{}).get(id,false))
	Game.set_estate_auto_ship(id,not old)
	_refresh_estate()

func _estate_build_report()->void:
	estate_labels["title"]=_label(estate_page,"",Rect2(4,0,518,23),13)
	for i in range(7):
		var row:=_color_rect(estate_page,Rect2(0,25+i*25,526,24),Color("#edf0e3") if i%2==0 else Color("#e1eadc"))
		var line:=_label(row,"",Rect2(7,0,512,24),11)
		estate_rows[str(i)]={"line":line}
	estate_buttons["prev"]=_estate_button(estate_page,"上一页",Rect2(0,208,100,27),_estate_report_flip.bind(-1))
	estate_buttons["next"]=_estate_button(estate_page,"下一页",Rect2(426,208,100,27),_estate_report_flip.bind(1))
	estate_labels["pager"]=_label(estate_page,"",Rect2(103,208,320,27),11,INK,HORIZONTAL_ALIGNMENT_CENTER)

func _estate_refresh_report(s:Dictionary)->void:
	var day:int=int(s.get("last_day",0))
	var report:Array=s.get("last_report",[])
	var pages:int=maxi(1,ceili(float(report.size())/7.0))
	estate_report_page=clampi(estate_report_page,0,pages-1)
	estate_labels.title.text="最近一次日结："+_ledger_date(day) if day>0 else "尚未日结 · 歇息后查看山庄产出"
	for i in range(7):
		var offset:int=estate_report_page*7+i
		estate_rows[str(i)].line.text=str(report[offset]) if offset<report.size() else ("暂无日结记录" if i==0 and report.is_empty() else "")
	estate_labels.pager.text="%d / %d 页 · 共%d条" % [estate_report_page+1,pages,report.size()]
	estate_buttons.prev.disabled=estate_report_page==0
	estate_buttons.next.disabled=estate_report_page>=pages-1

func _estate_report_flip(delta:int)->void:
	estate_report_page+=delta
	_refresh_estate()

func _refresh_estate()->void:
	if modal!="estate" or estate_tabs.is_empty() or not is_instance_valid(estate_page) or not estate_page.is_inside_tree():return
	var s:Dictionary=Game.estate_summary()
	match estate_tab:
		"overview":_estate_refresh_overview(s)
		"facilities":_estate_refresh_facilities(s)
		"supplies":_estate_refresh_supplies(s)
		"warehouse":_estate_refresh_warehouse(s)
		"report":_estate_refresh_report(s)

# V0.9 — playable story and one-time encounters, N journal is strictly read-only.
func _story_icon(parent:Node,id:String,rect:Rect2,portrait:bool=false)->TextureRect:
	var result:=_icon(parent,"",rect)
	var path:=("res://assets/v09_actors/" if portrait else "res://assets/v09_ui/")+id+".png"
	if ResourceLoader.exists(path):result.texture=load(path) as Texture2D
	return result

func _story_location(id:String)->String:
	return {"village":"村庄 · 说书人","shrine":"古渡祠 · 祠堂石碑"}.get(id,"古渡祠")

func _story_text(parent:Node,caption:String,rect:Rect2,font_size:int=12,color:Color=INK)->Label:
	var label:=_label(parent,caption,rect,font_size,color)
	label.autowrap_mode=TextServer.AUTOWRAP_ARBITRARY
	label.clip_text=true
	label.size=rect.size
	label.add_theme_constant_override("line_spacing",-2)
	return label

func _story_lines(values:Variant,joiner:String=" · ")->String:
	var lines:Array[String]=[]
	if values is Array or values is PackedStringArray:
		for value in values:lines.append(str(value))
	return joiner.join(lines)

func _story_reward(reward:Dictionary)->String:
	var bits:Array[String]=[]
	for id in reward.get("items",{}):bits.append("%s×%d" % [Game.item_name(str(id)),int(reward.items[id])])
	for field in ["coins","relation_all","thirst","stamina"]:
		var amount:int=int(reward.get(field,0))
		if amount>0:
			bits.append({"coins":"铜钱","relation_all":"全体好感","thirst":"水分","stamina":"体力"}[field]+" +%d" % amount)
	return " · ".join(bits)

func _story_goal(id:String)->String:
	match id:
		"returning":return "完成首次白菜出售，任意居民好感至少1。"
		"village":return "完成一项居民委托；拥有商铺或任一居民好感至少10。"
		"shrine":return "到访古渡祠，购置至少1级山庄，完成前两章。"
	return ""

func open_story_journal(tab:String="chapters")->void:
	story_box=_open_modal("story_journal",Rect2(43,18,554,324),"浮生日记 · 山川人事")
	if story_box==null:return
	story_tabs.clear()
	var ids:=["chapters","encounters"]
	for i in range(2):
		var button:=_button(story_box,["三章故事","古渡奇遇"][i],Rect2(14+i*263,40,260,27))
		button.pressed.connect(_story_journal_switch.bind(ids[i]))
		story_tabs[ids[i]]=button
	_story_journal_switch(tab if tab in ids else "chapters")

func _story_journal_switch(tab:String)->void:
	if modal!="story_journal" or not story_tabs.has(tab):return
	story_tab=tab
	if is_instance_valid(story_page) and story_page.get_parent()==story_box:
		story_box.remove_child(story_page)
		story_page.queue_free()
	story_page=Control.new()
	story_page.position=Vector2(14,74)
	story_page.size=Vector2(526,239)
	story_page.mouse_filter=Control.MOUSE_FILTER_IGNORE
	story_box.add_child(story_page)
	story_rows.clear()
	story_labels.clear()
	for id in story_tabs:
		story_tabs[id].add_theme_stylebox_override("normal",_flat(CREAM if id==tab else Color("#e5ebdb"),GOLD if id==tab else INK,2,3))
	story_labels["summary"]=_label(story_page,"",Rect2(4,0,518,22),12)
	for i in range(3):
		var row:=_color_rect(story_page,Rect2(0,24+i*66,526,63),Color("#edf0e3"))
		var id:String=["returning","village","shrine"][i] if tab=="chapters" else ["spring_water","forgotten_letter","traveler"][i]
		_story_icon(row,["chapters","storybook","choices"][i] if tab=="chapters" else id,Rect2(7,13,34,34))
		var title:=_label(row,"",Rect2(48,0,467,25),14)
		var line:=_story_text(row,"",Rect2(48,25,467,36),11)
		story_rows[id]={"title":title,"line":line}
	_label(story_page,"日记仅供查看。请亲自前往对应地点按 E 触发。",Rect2(4,222,518,18),11)
	_refresh_story_journal()

func _refresh_story_journal()->void:
	if modal!="story_journal" or story_tabs.is_empty() or not story_labels.has("summary"):return
	var status:Dictionary=Game.story_status()
	var done:int=int(status.get("chapter",0))
	if story_tab=="chapters":
		story_labels.summary.text="故事进度：%d / %d  ·  %s" % [done,int(status.get("chapter_total",3)),"终章已完成" if bool(status.get("complete",false)) else "亲历故事，保留每次选择"]
		var chapters:Array=Game.story_config.get("chapters",[])
		var selected:Array=status.get("completed_choices",[])
		for i in range(chapters.size()):
			var chapter:Dictionary=chapters[i]
			var id:String=str(chapter.get("id",""))
			if not story_rows.has(id):continue
			var row:Dictionary=story_rows[id]
			var label:String="已完成" if i<done else ("进行中" if i==done else "未开启")
			row.title.text="%d. %s  ·  %s  ·  %s" % [i+1,str(chapter.get("name","")),label,_story_location(str(chapter.get("map","")))]
			if i<done:
				var picked:Dictionary={}
				for choice in selected:
					if str(choice.get("chapter_id",""))==id:picked=choice
				var description:String=str(picked.get("ending",""))
				if description.is_empty():description=str(picked.get("description",""))
				row.line.text="已选：%s · %s" % [str(picked.get("choice_name","")),description]
			elif i==done:
				row.line.text=_story_lines(status.get("requirement_lines",[]))
			else:
				row.line.text=_story_goal(id)
	else:
		var total:int=0
		for id in story_rows:
			var state:Dictionary=Game.encounter_status(str(id))
			var row:Dictionary=story_rows[id]
			var claimed:bool=bool(state.get("claimed",false))
			if claimed:total+=1
			row.title.text="%s · %s · %s" % [str(state.get("name",id)),str(state.get("time_text","")),"已完成" if claimed else "未领取"]
			var details:String=_story_lines(state.get("requirement_lines",[]))
			var reward:String=_story_lines(state.get("reward_lines",[]))
			if reward.is_empty():reward=_story_reward(state.get("reward",{}))
			row.line.text=str(state.get("completion_text","已完成")) if claimed else (details if not details.is_empty() else "无需材料或剧情前置")+"\n奖励："+reward
		story_labels.summary.text="古渡祠奇遇：%d / 3 · 每项只能领取一次" % total

func open_story()->void:
	if not Game.current_map in ["village","shrine"]:
		_on_notice("请到村庄说书人或古渡祠石碑阅读故事。")
		return
	story_box=_open_modal("story",Rect2(43,18,554,324),"浮生故事")
	if story_box==null:return
	story_labels.clear()
	story_choice_buttons.clear()
	story_choice_id=""
	story_confirmed=false
	story_dialogue_data=Game.story_status()
	story_dialogue_id=str(story_dialogue_data.get("current_id",""))
	var portrait:bool=Game.current_map=="village"
	_story_icon(story_box,"storyteller_portrait" if portrait else "storybook",Rect2(14,43,64,64),portrait)
	story_labels["title"]=_label(story_box,"",Rect2(84,35,454,26),16)
	story_labels["description"]=_story_text(story_box,"",Rect2(84,61,454,60),12)
	story_labels["requirements"]=_story_text(story_box,"",Rect2(14,123,526,40),11)
	var choices:Array=story_dialogue_data.get("choices",[])
	for i in range(choices.size()):
		var choice:Dictionary=choices[i]
		var id:String=str(choice.get("id",""))
		var row:=_color_rect(story_box,Rect2(14,165+i*56,526,53),Color("#edf0e3"))
		var title:=_label(row,str(choice.get("name","")),Rect2(8,-1,385,21),14)
		var reward:String=_story_lines(choice.get("reward_lines",[]))
		if reward.is_empty():reward=_story_reward(choice.get("reward",{}))
		_label(row,str(choice.get("description","")),Rect2(8,18,395,16),11)
		_label(row,"奖励："+reward,Rect2(8,34,395,16),11,Color("#547265"))
		var button:=_button(row,"选择",Rect2(410,12,108,29))
		button.pressed.connect(_story_select.bind(id))
		story_choice_buttons[id]=button
	if bool(story_dialogue_data.get("complete",false)):
		var log:Array=story_dialogue_data.get("completed_choices",[])
		for i in range(log.size()):
			var entry:Dictionary=log[i]
			var row:=_color_rect(story_box,Rect2(14,165+i*36,526,33),Color("#edf0e3"))
			_story_icon(row,"chapters",Rect2(6,3,27,27))
			_label(row,"%d. %s · %s" % [i+1,str(entry.get("chapter_name","")),str(entry.get("choice_name",""))],Rect2(41,1,477,31),13)
	story_confirm=_button(story_box,"确认所选分支",Rect2(14,279,526,28))
	story_confirm.pressed.connect(_confirm_story)
	_refresh_story_dialogue()

func _story_choice_entry(id:String)->Dictionary:
	for c in story_dialogue_data.get("choices",[]):
		if str(c.get("id",""))==id:return c
	return {}

func _story_select(id:String)->void:
	if modal!="story" or not story_choice_buttons.has(id) or story_choice_buttons[id].disabled:return
	story_choice_id=id
	_refresh_story_dialogue()

func _refresh_story_dialogue()->void:
	if modal!="story" or not story_labels.has("title") or not is_instance_valid(story_confirm):return
	var current:Dictionary=Game.story_status()
	var complete:bool=bool(story_dialogue_data.get("complete",false))
	var at_location:bool=bool(current.get("at_location",false))
	var same:bool=str(current.get("current_id",""))==story_dialogue_id
	var meets:bool=bool(current.get("requirements_met",false))
	story_labels.title.text=("三章已完成 · 浮生归处" if complete else "第%d章 · %s" % [int(story_dialogue_data.get("chapter",0))+1,str(story_dialogue_data.get("current_name",""))])
	story_labels.description.text=str(story_dialogue_data.get("description",""))
	story_labels.requirements.text="当前目标：" + _story_lines(current.get("requirement_lines",[])) if same and not complete else "N 日记可查看已选剧情、结局与奇遇。"
	if not at_location and not complete and same:
		var chapters:Array=Game.story_config.get("chapters",[])
		var idx:int=int(story_dialogue_data.get("chapter",0))
		if idx<chapters.size():story_labels.requirements.text="请前往："+_story_location(str(chapters[idx].get("map","")))+"。此处只能查看。\n"+_story_lines(current.get("requirement_lines",[]))
	if story_confirmed:
		var picked:Dictionary=_story_choice_entry(story_choice_id)
		story_labels.requirements.text="已记入日记："+str(picked.get("name",""))+"。奖励已领取；"+("N 日记可回顾结局。" if bool(current.get("complete",false)) else "再次对话继续故事。")
		if not str(picked.get("ending","")).is_empty():story_labels.description.text=str(picked.get("ending",""))
	var selected_available:bool=false
	var current_choices:Array=current.get("choices",[])
	for id in story_choice_buttons:
		var available:bool=false
		var capacity:String=""
		for c in current_choices:
			if str(c.get("id",""))==id:
				available=bool(c.get("can_choose",true))
				capacity=str(c.get("capacity_error",""))
		var b:Button=story_choice_buttons[id]
		b.disabled=complete or story_confirmed or not same or not at_location or not meets or not available
		b.text="已选择" if story_choice_id==id else ("已结算" if story_confirmed else ("背包不足" if not capacity.is_empty() and meets and at_location else ("条件未满" if b.disabled else "选择")))
		b.add_theme_stylebox_override("normal",_flat(CREAM if story_choice_id==id else Color("#e5ebdb"),GOLD if story_choice_id==id else INK,2,3))
		if story_choice_id==id:selected_available=not b.disabled
	story_confirm.disabled=not selected_available
	story_confirm.text="已完成 · 选择永久记录" if story_confirmed else ("确认："+str(_story_choice_entry(story_choice_id).get("name","")) if selected_available else ("请选择一个分支，确认后方结算" if not complete else "全篇已完结 · N 日记回顾"))

func _confirm_story()->void:
	if modal!="story" or story_confirmed or story_choice_id.is_empty() or story_confirm.disabled:return
	if Game.choose_story(story_choice_id):
		story_confirmed=true
	_refresh_story_dialogue()

func open_encounter(id:String)->void:
	if not Game.story_config.get("encounters",{}).has(id):return
	if Game.current_map!="shrine":
		_on_notice("请亲自前往古渡祠探访奇遇。")
		return
	var state:Dictionary=Game.encounter_status(id)
	story_box=_open_modal("encounter",Rect2(100,35,440,292),"古渡奇遇 · "+str(state.get("name","")))
	if story_box==null:return
	encounter_current=id
	story_labels.clear()
	_story_icon(story_box,"traveler_portrait" if id=="traveler" else id,Rect2(16,43,60,60),id=="traveler")
	story_labels["time"]=_label(story_box,"",Rect2(86,40,338,25),13)
	story_labels["description"]=_story_text(story_box,"",Rect2(86,68,338,59),12)
	_color_rect(story_box,Rect2(16,130,408,1),Color("#a3b5a2"))
	story_labels["requirements"]=_story_text(story_box,"",Rect2(16,136,408,44),12)
	story_labels["reward"]=_story_text(story_box,"",Rect2(16,182,408,38),12)
	story_labels["reason"]=_story_text(story_box,"",Rect2(16,220,408,30),11)
	encounter_confirm=_button(story_box,"确认奇遇",Rect2(16,254,408,28))
	encounter_confirm.pressed.connect(_confirm_encounter)
	_refresh_encounter()

func _refresh_encounter()->void:
	if modal!="encounter" or not story_labels.has("time") or not is_instance_valid(encounter_confirm):return
	var state:Dictionary=Game.encounter_status(encounter_current)
	var claimed:bool=bool(state.get("claimed",false))
	var can:bool=bool(state.get("can_resolve",false))
	story_labels.time.text="出现时段："+str(state.get("time_text",""))
	story_labels.description.text=str(state.get("completion_text","已完成")) if claimed else str(state.get("description",""))
	var conditions:String=_story_lines(state.get("requirement_lines",[]))
	story_labels.requirements.text="条件："+(conditions if not conditions.is_empty() else "无需材料或剧情前置")
	var reward:String=_story_lines(state.get("reward_lines",[]))
	if reward.is_empty():reward=_story_reward(state.get("reward",{}))
	story_labels.reward.text="奖励："+reward
	story_labels.reason.text="奇遇已完成，奖励不再重复发放。" if claimed else ("确认后结算材料与奖励，仅此一次。" if can else ("当前不是活动时段，请稍后再来。" if not bool(state.get("in_time_window",false)) else "条件未满足或背包空间不足。"))
	encounter_confirm.disabled=not can
	encounter_confirm.text="已经完成 · 不再重复" if claimed else ("确认 · 完成奇遇" if can else "暂不可完成")

func _confirm_encounter()->void:
	if modal=="encounter" and not encounter_confirm.disabled:
		Game.resolve_encounter(encounter_current)
		_refresh_encounter()

# V1.0 — route map and optional field guide. No travel or progress mutation.
const ROUTE_NAMES={"home":"家园","village":"村庄","forest":"林地","yard":"后院","shop":"商铺","estate":"山庄","shrine":"古渡祠","tea_hills":"茶山","creek_valley":"溪谷"}
const ROUTE_LAYOUT={"home":Vector2(0,0),"village":Vector2(1,0),"forest":Vector2(2,0),"estate":Vector2(3,0),"shrine":Vector2(4,0),"yard":Vector2(0,1),"shop":Vector2(1,1),"tea_hills":Vector2(2,1),"creek_valley":Vector2(3,1)}
const ROUTE_HINTS={
	"home/village":"家园右上路牌（东侧）",
	"home/yard":"家园南侧路牌（农田下方）",
	"village/home":"村庄左下返家路牌",
	"village/forest":"村庄右侧林地路牌",
	"village/shop":"村庄中央北侧商铺路牌",
	"forest/village":"林地左下返村路牌",
	"forest/estate":"林地右下山庄路牌",
	"yard/home":"后院左下返家路牌",
	"shop/village":"商铺左下出口",
	"estate/forest":"山庄左下返林地路牌",
	"estate/shrine":"山庄右下古渡祠路牌",
	"shrine/estate":"古渡祠左下返山庄路牌",
	"village/tea_hills":"村庄北面新山道（北门路牌）",
	"tea_hills/village":"茶山南边返村石径",
	"forest/creek_valley":"林地东南新溪谷路牌",
	"creek_valley/forest":"溪谷南边返林地木牌"
}
const ROUTE_FEATURES={
	"home":"庄稼、井水、货箱、工坊、灶台；E 门口休息并保存。",
	"village":"居民委托、杂货铺、说书人；东南旧集市有行情订货牌。",
	"forest":"采集与战斗；空格攻击、E 拾取，先备装备食物。",
	"yard":"K 建造、R 旋转、X 拆除；E 造园牌或G造园簿看主题/扩地/访客。",
	"shop":"柜台 E 开店经营；工坊生产、员工、账本。",
	"estate":"地契台 E 购地升级、兴建产业；管事跨日生产、自动发货。",
	"shrine":"祠碑终章与三项时段奇遇；N 浮生日记查看条件。",
	"tea_hills":"山茶、竹纤维、石材与山茶景点；E 采集每日恢复。",
	"creek_valley":"芦苇、鱼、山药草与溪谷景点；E 采集每日恢复。"
}

func _route_path(start:String,target:String)->Array[String]:
	if not Game.MAP_SPAWNS.has(start) or not Game.MAP_SPAWNS.has(target):return []
	var queue:Array[String]=[start]
	var parents:Dictionary={start:""}
	while not queue.is_empty():
		var current:String=queue.pop_front()
		if current==target:
			var path:Array[String]=[]
			while not current.is_empty():
				path.push_front(current)
				current=str(parents[current])
			return path
		for next in Game.MAP_SPAWNS[current]:
			if not parents.has(next):
				parents[next]=current
				queue.append(str(next))
	return []

func _route_path_text(path:Array[String])->String:
	var names:Array[String]=[]
	for id in path:names.append(str(ROUTE_NAMES.get(id,id)))
	return " → ".join(names)

func _route_icon(parent:Node,id:String,rect:Rect2)->TextureRect:
	var image:=_icon(parent,"",rect)
	var path:="res://assets/v10_ui/"+id+".png"
	if not ResourceLoader.exists(path):path="res://assets/v13_ui/"+id+".png"
	if ResourceLoader.exists(path):image.texture=load(path) as Texture2D
	return image

func open_world_map()->void:
	route_box=_open_modal("world_map",Rect2(43,18,554,324),"山河图 · 九方水土")
	if route_box==null:return
	route_nodes.clear()
	route_links.clear()
	route_labels.clear()
	route_selected=Game.current_map
	route_labels["summary"]=_label(route_box,"",Rect2(14,35,526,24),12)
	# Draw exactly the six reciprocal links in the current core adjacency graph.
	# Lines are separate rectangles, not a background map image.
	for start in ROUTE_LAYOUT:
		for target in Game.MAP_SPAWNS.get(start,{}):
			if not ROUTE_LAYOUT.has(target):continue
			var edge:String=str(start)+"/"+str(target)
			if route_links.has(str(target)+"/"+str(start)):continue
			var a:Vector2=ROUTE_LAYOUT[start]
			var b:Vector2=ROUTE_LAYOUT[target]
			var p:=Vector2(14+a.x*106+47,65+a.y*80+32)
			var q:=Vector2(14+b.x*106+47,65+b.y*80+32)
			var line:=Line2D.new()
			line.width=3.0
			line.default_color=Color("#819a8a")
			line.add_point(p)
			line.add_point(q)
			route_box.add_child(line)
			route_links[edge]=line
	for id in ROUTE_LAYOUT:
		var pos:Vector2=ROUTE_LAYOUT[id]
		var node:=_button(route_box,"",Rect2(14+pos.x*106,65+pos.y*80,94,65))
		node.pressed.connect(_route_select.bind(str(id)))
		_route_icon(node,str(id),Rect2(33,3,28,28))
		_label(node,str(ROUTE_NAMES[id]),Rect2(3,29,88,20),12,INK,HORIZONTAL_ALIGNMENT_CENTER)
		var marker:=_label(node,"",Rect2(3,47,88,14),9,INK,HORIZONTAL_ALIGNMENT_CENTER)
		route_nodes[id]={"button":node,"marker":marker}
	route_labels["path"]=_label(route_box,"",Rect2(14,211,526,26),13)
	route_labels["direction"]=_story_text(route_box,"",Rect2(14,236,526,24),12)
	route_labels["feature"]=_story_text(route_box,"",Rect2(14,260,526,37),11)
	_label(route_box,"点击目的地看路线；不能传送，请沿地图路牌按 E。",Rect2(14,299,526,18),10)
	_refresh_route_map()

func _route_select(id:String)->void:
	if modal!="world_map" or not route_nodes.has(id):return
	route_selected=id
	_refresh_route_map()

func _refresh_route_map()->void:
	if modal!="world_map" or route_nodes.is_empty() or not route_labels.has("summary"):return
	var current:String=Game.current_map
	var path:Array[String]=_route_path(current,route_selected)
	route_labels.summary.text="当前位置：%s  ·  朱框为当前位置，红线为所选路径" % str(ROUTE_NAMES.get(current,current))
	route_labels.path.text="路线："+_route_path_text(path)
	route_labels.direction.text="已在这里；可以查看其他地点。" if path.size()<=1 else "下一步："+str(ROUTE_HINTS.get(path[0]+"/"+path[1],"沿路牌前往"))+"，按 E → "+str(ROUTE_NAMES.get(path[1],path[1]))
	route_labels.feature.text=str(ROUTE_FEATURES.get(route_selected,""))
	if route_selected in ["tea_hills","creek_valley"]:
		var resources:Array[String]=[]
		var ready:int=0
		for entry in Game.region_nodes(route_selected):
			var harvested:bool=bool(entry.get("gathered",false))
			resources.append(str(entry.get("name",""))+("（已采）" if harvested else ""))
			if not harvested:ready+=1
		var discoveries:Array=Game.region_discoveries(route_selected)
		var discovered:int=0
		for entry in discoveries:
			if bool(entry.get("discovered",false)):discovered+=1
		route_labels.feature.text="物产："+ "、".join(resources)+"\n今日未采%d处 · 景点%d/%d；E实地探索。" % [ready,discovered,discoveries.size()]
	for id in route_nodes:
		var row:Dictionary=route_nodes[id]
		var here:bool=id==current
		var selected:bool=id==route_selected
		row.marker.text="● 当前" if here else ("已选目的地" if selected else "")
		row.button.add_theme_stylebox_override("normal",_flat(CREAM if here or selected else Color("#e5ebdb"),GOLD if here else (Color("#487d6b") if selected else INK),3 if here or selected else 2,3))
	for edge in route_links:
		var nodes:PackedStringArray=str(edge).split("/")
		var active:bool=false
		for i in range(1,path.size()):
			if (path[i-1]==nodes[0] and path[i]==nodes[1]) or (path[i-1]==nodes[1] and path[i]==nodes[0]):active=true
		route_links[edge].default_color=Color("#a74334") if active else Color("#819a8a")

# Determine a real next goal from persistent game progress; never change it.
func _next_step_info()->Dictionary:
	var opening:Dictionary=OPENING_GUIDE.choose(Game)
	if not opening.is_empty():return opening
	var growth:Dictionary=Game.progression_status()
	if not bool(growth.get("legacy",false)):
		var survival:Dictionary=_survival_next(growth)
		if not survival.is_empty():return survival
	if not Game.first_sale_rewarded:
		if Game.current_map!="home":
			return {"title":"先返家园完成第一笔买卖","body":"M 山河图选择家园，按指示沿路牌 E 回家。","target":"home"}
		if Game.item_count("cabbage")>0:return {"title":"前往家门旁货箱出售白菜","body":"货箱附近按 E，选择卖白菜，确认交易领取首次奖励。","target":"home"}
		for field in Game.fields:
			if str(field.get("stage",""))=="mature":
				return {"title":"先采收已成熟的白菜","body":"走近成熟菜田按 E 收菜，再到门边货箱按 E 出售。","target":"home"}
		return {"title":"种植并浇灌白菜","body":"1 锄头开地、4 种子播种、井边 E 装水、3 水壶浇地；门口 E 休息。","target":"home"}
	var state:Dictionary=Game.story_status()
	var chapter:int=int(state.get("chapter",0))
	if chapter==0:
		var relation:int=0
		for value in Game.npc_relations.values():relation=maxi(relation,int(value))
		if relation<1:return {"title":"去村庄结识一位居民","body":"家园右上路牌 E 去村庄，找居民对话，再去说书人。","target":"village"}
		return {"title":"找村庄说书人 · 归田初识","body":"完成第一笔买卖及居民对话后，按 E 听故事，选择并确认分支。","target":"village"}
	if chapter==1:
		if bool(state.get("requirements_met",false)):return {"title":"找说书人 · 市井烟火","body":"前往村庄说书人 E，选择并确认第二章。","target":"village"}
		var done:bool=false
		for value in Game.quest_states.values():
			if str(value)=="complete":done=true
		if not done:return {"title":"完成一项居民委托","body":"到村庄与居民 E 对话，接取委托；J 任务簿查看所需物品。","target":"village"}
		return {"title":"经营商铺或提升居民好感","body":"村庄北侧去商铺 E 开业（80文），或与居民交谈赠礼至好感10。","target":"shop"}
	if chapter==2:
		if int(Game.estate.get("level",0))<1:
			return {"title":"购置山庄 · 准备终章","body":"村庄→林地→山庄，地契台 E；需120文、木材5、石头4。","target":"estate"}
		return {"title":"前往古渡祠 · 古渡遗愿","body":"山庄右下路牌 E 去古渡祠，祠堂石碑 E，确认终章分支。","target":"shrine"}
	for id in ["spring_water","forgotten_letter","traveler"]:
		if not bool(Game.story.get("encounters",{}).get(id,false)):
			var state_e:Dictionary=Game.encounter_status(id)
			return {"title":"探索古渡祠 · "+str(state_e.get("name","奇遇")),"body":"出现时段 "+str(state_e.get("time_text",""))+"；到达对应泉边、石亭或旅者处按 E。","target":"shrine"}
	return {"title":"故事已完结，自由经营","body":"N 回顾故事、M 探索七图；经营商铺、建设家园、体验四季节会。","target":Game.current_map}

func _next_step_compact()->String:
	var goal:Dictionary=_next_step_info()
	return str(goal.title)+"\n"+str(goal.body)

func open_help(tab:String="start")->void:
	help_box=_open_modal("help",Rect2(43,18,554,324),"行旅手册 · 自在浮生")
	if help_box==null:return
	help_tabs.clear()
	var ids:=["start","keys","explore"]
	for i in range(3):
		var b:=_button(help_box,["当前指引","操作按键","九图玩法"][i],Rect2(14+i*176,40,172,27))
		b.pressed.connect(_help_switch.bind(ids[i]))
		help_tabs[ids[i]]=b
	_help_switch(tab if tab in ids else "start")

func _help_switch(tab:String)->void:
	if modal!="help" or not help_tabs.has(tab):return
	help_tab=tab
	if is_instance_valid(help_page) and help_page.get_parent()==help_box:
		help_box.remove_child(help_page)
		help_page.queue_free()
	help_page=Control.new()
	help_page.position=Vector2(14,74)
	help_page.size=Vector2(526,237)
	help_page.mouse_filter=Control.MOUSE_FILTER_IGNORE
	help_box.add_child(help_page)
	help_labels.clear()
	for id in help_tabs:help_tabs[id].add_theme_stylebox_override("normal",_flat(CREAM if id==tab else Color("#e5ebdb"),GOLD if id==tab else INK,2,3))
	match tab:
		"start":
			var card:=_color_rect(help_page,Rect2(0,0,526,100),Color("#edf0e3"))
			help_labels["title"]=_label(card,"",Rect2(9,1,508,27),16)
			help_labels["body"]=_story_text(card,"",Rect2(9,30,508,37),12)
			help_labels["route"]=_story_text(card,"",Rect2(9,68,508,27),11,Color("#386f61"))
			_label(help_page,"田园初步",Rect2(4,105,518,23),14)
			_label(help_page,"① "+("旧档可采成熟白菜；货箱 E 出售。" if bool(Game.progression_status().get("legacy",false)) else "新局先播种两块白菜、采野果及石材，保住饱腹。"),Rect2(4,130,518,21),11)
			_label(help_page,"② 1 锄头、4 自选种子、3 水壶，左键田地；C 农事历。",Rect2(4,153,518,21),11)
			_label(help_page,"③ 井边 F 喝水，B 背包吃包子；家门口 E 休息恢复并存档。",Rect2(4,176,518,21),11)
			_label(help_page,"④ G 看成长/造园 · J 委托 · N 故事 · M 路线；自由选择。",Rect2(4,199,518,21),11)
		"keys":
			var keys:= [
				["W A S D","移动角色（走到目标旁边再按 E）"],
				["E / F","附近交互、收菜、拾取、路牌 / 井边喝水"],
				["1–7 / 左键","切换快捷工具 / 对准地块或使用工具"],
				["B / 8","背包 · 使用食品药品、装备与卸下"],
				["G / J / L / N","成长目标 / 任务簿 / 社交册 / 浮生日记"],
				["M / C / F1","山河图 / 农事历 / 行旅手册"],
				["空格","林地攻击；E 拾取战利品"],
				["K / R / X","后院建造目录 / 旋转 / 拆除；G 造园簿"],
				["Esc","关当前弹窗或退出建造；无弹窗时暂停"]
			]
			for i in range(keys.size()):
				var row:=_color_rect(help_page,Rect2(0,i*25,526,24),Color("#edf0e3") if i%2==0 else Color("#e1eadc"))
				_label(row,keys[i][0],Rect2(8,0,120,24),12)
				_label(row,keys[i][1],Rect2(135,0,382,24),11)
		"explore":
			for i in range(9):
				var id:String=["home","village","forest","yard","shop","estate","shrine","tea_hills","creek_valley"][i]
				var row:=_color_rect(help_page,Rect2(0,i*26,526,25),Color("#edf0e3"))
				_route_icon(row,id,Rect2(4,2,21,21))
				_label(row,ROUTE_NAMES[id],Rect2(32,0,78,25),12)
				_label(row,ROUTE_FEATURES[id],Rect2(111,0,410,25),10)
	_refresh_help()

func _refresh_help()->void:
	if modal!="help" or help_tabs.is_empty() or help_tab!="start" or not help_labels.has("title"):return
	var goal:Dictionary=_next_step_info()
	help_labels.title.text=str(goal.title)
	help_labels.body.text=str(goal.body)
	var path:Array[String]=_route_path(Game.current_map,str(goal.target))
	help_labels.route.text="你已在目标地图；靠近标记按 E。" if path.size()<=1 else "路线："+_route_path_text(path)+" · 第一段："+str(ROUTE_HINTS.get(path[0]+"/"+path[1],"沿路牌前往"))

# V1.1 — organic survival/repair goals and independent optional sandbox tracks.
# All progress/rewards come from Game; HUD never changes metrics.
func _refresh_progress_hint()->void:
	if not is_instance_valid(progress_button):return
	var growth:Dictionary=Game.progression_status()
	var phase:String=str(growth.get("phase","生活"))
	if phase.length()>6:phase="自由经营"
	task_toggle.text=("－ " if task_body.visible else "＋ ")+("生活指引" if bool(growth.get("legacy",false)) else "%s %d/%d" % [phase,int(growth.get("completed_count",0)),int(growth.get("total",0))])
	progress_button.text="G 目标"
	progress_button.tooltip_text="已完成%d项 · 已领奖%d项" % [int(growth.get("completed_count",0)),int(growth.get("claimed_count",0))]

func _survival_next(s:Dictionary)->Dictionary:
	var home_level:int=int(s.get("home_level",0))
	var goals:Array=s.get("objectives",[])
	if Game.thirst<=30:return {"title":"先补充水分","body":"家园水井旁按 F 喝水。若在外地，用 M 查返回路线。","target":"home"}
	if Game.hunger<=25:
		return {"title":"先解决饱腹","body":"B 背包吃食物；若无食物，家园修缮牌 E 或 G→修缮喝救急粥（每天一次）。","target":"home"}
	# Early survival milestones are concrete, immediately reachable.
	var hints:Dictionary={
		"water":["井边喝一口水","走到家园水井旁按 F 饮水；E 装水用于浇田。"],
		"gather":["采集野外资源","走近野果、草药、竹纤维、石材或枯木按 E 采集三次。"],
		"meal":["吃一份食物","采野果后按 B 选择并使用；无食物且饱腹≤25可回家喝救急粥。"],
		"plant":["播下两畦白菜","4 选白菜种，左键耕地播种。井边 E 装壶，3 左键浇水。"]
	}
	for goal in goals:
		var id:String=str(goal.get("id",""))
		if bool(goal.get("can_claim",false)) and id in ["water","gather","meal","plant","shelter","harvest","trade","warm_home","homestead"]:
			return {"title":"领取目标奖励 · "+str(goal.get("name","")),"body":"G 成长目标，选择已达成的阶段领取奖励。","target":Game.current_map}
		if hints.has(id) and not bool(goal.get("met",false)) and home_level==0:
			return {"title":hints[id][0],"body":hints[id][1],"target":"home"}
	if home_level<3:
		var repair:Dictionary=s.get("next_repair",{})
		if bool(repair.get("can_repair",false)):
			return {"title":"修缮住处 · "+str(repair.get("name","")),"body":"家园修缮牌附近 E 或 G→修缮，确认扣除材料并改善休息。","target":"home"}
		# Water early crops instead of telling the player to skip days for a lock.
		for f in Game.fields:
			if str(f.get("stage","")) in ["seed","seedling"] and not bool(f.get("watered",false)):
				return {"title":"给新苗浇水","body":"井边 E 装壶，3 选水壶后左键浇苗；家门 E 休息推进生长。","target":"home"}
		for f in Game.fields:
			if str(f.get("stage",""))=="mature":
				return {"title":"采收成熟白菜","body":"走近菜地按 E 收菜，再去门边货箱 E 出售。","target":"home"}
		if Game.item_count("cabbage")>0:return {"title":"出售白菜，积攒修缮资金","body":"家园货箱附近按 E，确认出售白菜。","target":"home"}
		var day_need:int=int(repair.get("min_day",0))
		var needs:String=_estate_cost_text(repair.get("cost",{}))
		return {"title":"准备修缮 · "+str(repair.get("name","")),"body":"第%d日起 · %s · %d文。可采集、种田、做委托或休息等待。" % [day_need,needs,int(repair.get("coins",0))],"target":"home"}
	# Once established, deliberately offer sandbox branches rather than forcing story.
	return {"title":"安家完成 · 自选成长道路","body":"G 造园簿可自由设计庭院、解锁空间布局与访客；也可经营、故事或探索。","target":Game.current_map}

func open_progression(tab:String="goals")->void:
	progress_box=_open_modal("progression",Rect2(43,18,554,324),"起居簿 · 生计与安家")
	if progress_box==null:return
	progress_tabs.clear()
	var ids:=["goals","repair","upgrade","unlocks","garden"]
	for i in range(5):
		var button:=_button(progress_box,["成长目标","修缮起居","实用升级","产业探索","造园簿"][i],Rect2(14+i*106,40,102,27))
		button.add_theme_font_size_override("font_size",12)
		button.pressed.connect(_progress_switch.bind(ids[i]))
		progress_tabs[ids[i]]=button
	progress_index=0
	progress_filter="当前"
	_progress_switch(tab if tab in ids else "goals")

func _progress_switch(tab:String)->void:
	if modal!="progression" or not progress_tabs.has(tab):return
	if tab=="garden":
		_dismiss_modal()
		open_garden()
		return
	progress_tab=tab
	if is_instance_valid(progress_page) and progress_page.get_parent()==progress_box:
		progress_box.remove_child(progress_page)
		progress_page.queue_free()
	progress_page=Control.new()
	progress_page.position=Vector2(14,74)
	progress_page.size=Vector2(526,238)
	progress_page.mouse_filter=Control.MOUSE_FILTER_IGNORE
	progress_box.add_child(progress_page)
	progress_labels.clear()
	progress_buttons.clear()
	progress_rows.clear()
	for id in progress_tabs:
		progress_tabs[id].add_theme_stylebox_override("normal",_flat(CREAM if id==tab else Color("#e5ebdb"),GOLD if id==tab else Color("#719383"),1,2))
	match tab:
		"goals":_progress_build_goals()
		"repair":_progress_build_repair()
		"upgrade":_progress_build_upgrade()
		"unlocks":_progress_build_unlocks()
	_refresh_progression()

func _progress_build_goals()->void:
	progress_labels["summary"]=_label(progress_page,"",Rect2(3,0,359,22),11)
	progress_buttons["filter_prev"]=_button(progress_page,"‹",Rect2(363,0,30,22))
	progress_buttons.filter_prev.pressed.connect(_progress_filter_flip.bind(-1))
	progress_labels["filter"]=_label(progress_page,"",Rect2(395,0,98,22),11,INK,HORIZONTAL_ALIGNMENT_CENTER)
	progress_buttons["filter_next"]=_button(progress_page,"›",Rect2(496,0,30,22))
	progress_buttons.filter_next.pressed.connect(_progress_filter_flip.bind(1))
	for i in range(3):
		var row:=_color_rect(progress_page,Rect2(0,27+i*58,526,56),Color("#edf0e3") if i%2==0 else Color("#e1eadc"))
		var title:=_label(row,"",Rect2(7,0,398,22),13)
		var detail:=_label(row,"",Rect2(7,19,398,18),11)
		var reward:=_label(row,"",Rect2(7,36,398,18),10,Color("#547265"))
		var claim:=_button(row,"领取",Rect2(411,14,108,29))
		claim.add_theme_font_size_override("font_size",11)
		claim.pressed.connect(_claim_growth.bind(i))
		progress_rows.append({"title":title,"detail":detail,"reward":reward,"claim":claim,"id":""})
	progress_buttons["prev"]=_button(progress_page,"上一页",Rect2(0,208,110,27))
	progress_buttons.prev.pressed.connect(_progress_flip.bind(-1))
	progress_buttons["next"]=_button(progress_page,"下一页",Rect2(416,208,110,27))
	progress_buttons.next.pressed.connect(_progress_flip.bind(1))
	progress_labels["pager"]=_label(progress_page,"",Rect2(114,208,298,27),11,INK,HORIZONTAL_ALIGNMENT_CENTER)

func _filtered_goals(s:Dictionary)->Array[Dictionary]:
	var all:Array=s.get("objectives",[])
	var goals:Array[Dictionary]=[]
	if progress_filter=="当前":
		# At most three immediately relevant milestones. Claims come first,
		# then unfinished goals in authored progression order.
		for goal in all:
			if bool(goal.get("can_claim",false)):goals.append(goal)
			if goals.size()==3:return goals
		for goal in all:
			if not bool(goal.get("claimed",false)) and not bool(goal.get("can_claim",false)):goals.append(goal)
			if goals.size()==3:return goals
	else:
		for goal in all:
			if progress_filter=="全部" or str(goal.get("track",""))==progress_filter:goals.append(goal)
	return goals

func _progress_filter_flip(delta:int)->void:
	if modal!="progression" or progress_tab!="goals":return
	var index:int=PROGRESS_FILTERS.find(progress_filter)
	progress_filter=PROGRESS_FILTERS[posmod(index+delta,PROGRESS_FILTERS.size())]
	progress_index=0
	_refresh_progression()

func _progress_refresh_goals(s:Dictionary)->void:
	var goals:Array[Dictionary]=_filtered_goals(s)
	var length:int=goals.size()
	var pages:int=maxi(1,ceili(float(length)/3.0))
	progress_index=clampi(progress_index,0,pages-1)
	progress_labels.summary.text="%s · 第%d日 · 达成 %d/%d · 已领%d" % [str(s.get("phase","")),int(s.get("days_survived",Game.day)),int(s.get("completed_count",0)),int(s.get("total",0)),int(s.get("claimed_count",0))]
	progress_labels.filter.text="分类："+progress_filter
	for i in range(progress_rows.size()):
		var row:Dictionary=progress_rows[i]
		var ix:int=progress_index*3+i
		if ix>=length:
			row.id=""
			row.title.text="本分类暂无目标" if i==0 else ""
			row.detail.text=""
			row.reward.text=""
			row.claim.disabled=true
			row.claim.text="—"
			continue
		var goal:Dictionary=goals[ix]
		row.id=str(goal.get("id",""))
		row.title.text="%s · %s    %s" % [str(goal.get("track","")),str(goal.get("name","")),str(goal.get("progress",""))]
		var reward:String=_story_lines(goal.get("reward_lines",[]))
		row.detail.text=str(goal.get("description",""))
		row.reward.text="奖励："+reward
		row.claim.tooltip_text=str(goal.get("description",""))+" 奖励："+reward
		if bool(goal.get("claimed",false)):row.claim.text="已领取"
		elif bool(goal.get("can_claim",false)):row.claim.text="领取"
		elif bool(goal.get("met",false)):row.claim.text="背包不足"
		else:row.claim.text="未达成"
		row.claim.disabled=not bool(goal.get("can_claim",false))
		row.title.add_theme_color_override("font_color",Color("#386f61") if bool(goal.get("met",false)) else INK)
		row.claim.add_theme_stylebox_override("normal",_flat(CREAM if bool(goal.get("can_claim",false)) else Color("#e5ebdb"),GOLD if bool(goal.get("can_claim",false)) else Color("#719383"),1,2))
	progress_buttons.prev.disabled=progress_index==0
	progress_buttons.next.disabled=progress_index>=pages-1
	progress_labels.pager.text="%d / %d页 · 滚轮翻页 · ‹ › 切换分类" % [progress_index+1,pages]

func _progress_flip(delta:int)->void:
	if modal!="progression":return
	progress_index+=delta
	_refresh_progression()

func _claim_growth(i:int)->void:
	if modal!="progression" or progress_tab!="goals" or i>=progress_rows.size():return
	var row:Dictionary=progress_rows[i]
	if not str(row.id).is_empty() and not row.claim.disabled:Game.claim_goal(str(row.id))
	_refresh_progression()

func _progress_build_repair()->void:
	var panel:=_color_rect(progress_page,Rect2(0,0,526,133),Color("#edf0e3"))
	progress_labels["home"]=_label(panel,"",Rect2(9,0,508,25),16)
	progress_labels["effect"]=_label(panel,"",Rect2(9,26,508,20),11)
	progress_labels["repair_title"]=_label(panel,"",Rect2(9,48,508,24),13)
	progress_labels["repair_detail"]=_story_text(panel,"",Rect2(9,70,508,30),11)
	progress_labels["materials"]=_label(panel,"",Rect2(9,101,340,22),11)
	progress_buttons["repair"]=_button(panel,"确认修缮",Rect2(373,98,147,29))
	progress_buttons.repair.pressed.connect(_confirm_home_repair)
	progress_labels["reason"]=_label(progress_page,"",Rect2(4,134,518,21),11)
	_color_rect(progress_page,Rect2(0,157,526,1),Color("#9caf9e"))
	progress_labels["meal"]=_label(progress_page,"",Rect2(5,160,369,25),13)
	_label(progress_page,"救急粥：每日一次，仅饱腹≤25且在家园；不花铜钱。",Rect2(5,186,514,22),11)
	progress_labels["meal_reason"]=_label(progress_page,"",Rect2(5,209,363,22),11)
	progress_buttons["meal"]=_button(progress_page,"喝救急粥",Rect2(373,161,147,28))
	progress_buttons.meal.pressed.connect(_confirm_emergency_meal)

func _progress_refresh_repair(s:Dictionary)->void:
	var level:int=int(s.get("home_level",0))
	var h:Dictionary=s.get("home_effects",{})
	var r:Dictionary=s.get("next_repair",{})
	progress_labels.home.text="住处：%s · %d/3级" % [str(s.get("home_name","")),level]
	var legacy:bool=bool(s.get("legacy",false))
	progress_labels.effect.text="休息：体力至少%d · 饱腹%d · 水分%d · 健康+%d" % [100 if legacy else int(h.get("stamina_floor",0)),40 if legacy else int(h.get("hunger_floor",0)),40 if legacy else int(h.get("thirst_floor",0)),10 if legacy else int(h.get("heal",0))]
	progress_labels.repair_title.text="下一步：%s%s" % [str(r.get("name","")),(" · 第%d日起" % int(r.get("min_day",0))) if level<3 else ""]
	progress_labels.repair_detail.text=str(r.get("description",""))
	progress_labels.materials.text="材料（持有/需）：%s · 文 %d/%d" % [_estate_cost_text(r.get("cost",{})),Game.coins,int(r.get("coins",0))] if level<3 else "所有修缮已完成。"
	var can:bool=bool(r.get("can_repair",false))
	progress_buttons.repair.disabled=not can
	progress_buttons.repair.text="确认修缮" if level<3 else "已安家"
	progress_labels.reason.text="材料充足，确认后扣除；改善此后休息。" if can else str(r.get("error",""))
	progress_labels.reason.add_theme_color_override("font_color",Color("#386f61") if can else Color("#a74334"))
	progress_labels.meal.text="饱腹 %d/100 · 救急粥 +30饱腹" % Game.hunger
	progress_buttons.meal.disabled=not bool(s.get("can_emergency_meal",false))
	progress_labels.meal_reason.text="水分+10，体力+10" if not progress_buttons.meal.disabled else str(s.get("meal_error",""))

func _confirm_home_repair()->void:
	if modal=="progression" and progress_tab=="repair" and not progress_buttons.repair.disabled:
		Game.repair_home()
		_refresh_progression()

func _confirm_emergency_meal()->void:
	if modal=="progression" and progress_tab=="repair" and not progress_buttons.meal.disabled:
		Game.emergency_meal()
		_refresh_progression()

func _progress_build_unlocks()->void:
	progress_labels["summary"]=_label(progress_page,"各条道路与剧情相互独立，可按自己的节奏经营。",Rect2(4,0,518,24),12)
	var ids:=["build","shop","estate"]
	for i in range(ids.size()):
		var id:String=ids[i]
		var row:=_color_rect(progress_page,Rect2(0,26+i*50,526,47),Color("#edf0e3"))
		_route_icon(row,["yard","shop","estate"][i],Rect2(6,6,34,34))
		var title:=_label(row,["后院造园","商铺经营","山庄产业"][i],Rect2(49,0,470,22),14)
		var body:=_label(row,"",Rect2(49,22,470,22),11)
		progress_rows.append({"id":id,"title":title,"detail":body})
	progress_labels["explore"]=_label(progress_page,"",Rect2(4,180,518,25),12)
	_label(progress_page,"探索桃花溪畔、旧集水井、林间瀑布；N 看故事，M 看路线。",Rect2(4,207,518,23),11)

func _progress_refresh_unlocks(s:Dictionary)->void:
	var locks:Dictionary=s.get("locks",{})
	for row in progress_rows:
		var reason:String=str(locks.get(row.id,""))
		row.detail.text="已解锁 · 亲自前往该地图开始经营。" if reason.is_empty() else reason
		row.detail.add_theme_color_override("font_color",Color("#386f61") if reason.is_empty() else Color("#a74334"))
	progress_labels.explore.text="探索发现：%d / 3 · 古渡三段奇遇可在浮生日记追踪" % s.get("discovered",[]).size()

func _refresh_progression()->void:
	if modal!="progression" or progress_tabs.is_empty() or not is_instance_valid(progress_page):return
	var s:Dictionary=Game.progression_status()
	match progress_tab:
		"goals":_progress_refresh_goals(s)
		"repair":_progress_refresh_repair(s)
		"upgrade":_progress_refresh_upgrade()
		"unlocks":_progress_refresh_unlocks(s)

# V1.2 — selectable crop seeds and actual per-field calendar.
func _is_seed(id:String)->bool:
	for crop in Game.seed_catalog():
		if str(crop.get("seed_id",""))==id:return true
	return false

func _can_consume_item(id:String)->bool:
	return not Game.items.get(id,{}).get("effects",{}).is_empty()

func open_crop_calendar(tab:String="calendar")->void:
	crop_box=_open_modal("crops",Rect2(43,18,554,324),"农事历 · 四时耕种")
	if crop_box==null:return
	crop_tabs.clear()
	var ids:=["calendar","fields"]
	for i in range(2):
		var b:=_button(crop_box,["作物与种子","十二畦田"][i],Rect2(14+i*264,40,262,27))
		b.pressed.connect(_crop_switch.bind(ids[i]))
		crop_tabs[ids[i]]=b
	crop_field_selected=0
	crop_detail_seed="cabbage_seed"
	_crop_switch(tab if tab in ids else "calendar")

func _crop_switch(tab:String)->void:
	if modal!="crops" or not crop_tabs.has(tab):return
	crop_tab=tab
	if is_instance_valid(crop_page) and crop_page.get_parent()==crop_box:
		crop_box.remove_child(crop_page)
		crop_page.queue_free()
	crop_page=Control.new()
	crop_page.position=Vector2(14,74)
	crop_page.size=Vector2(526,240)
	crop_page.mouse_filter=Control.MOUSE_FILTER_IGNORE
	crop_box.add_child(crop_page)
	crop_rows.clear()
	crop_labels.clear()
	for id in crop_tabs:crop_tabs[id].add_theme_stylebox_override("normal",_flat(CREAM if id==tab else Color("#e5ebdb"),GOLD if id==tab else Color("#719383"),1,2))
	crop_labels["summary"]=_label(crop_page,"",Rect2(4,0,518,23),12)
	if tab=="calendar":
		var catalog:Array=Game.seed_catalog()
		for i in range(catalog.size()):
			var crop:Dictionary=catalog[i]
			var id:String=str(crop.get("seed_id",""))
			var row:=_color_rect(crop_page,Rect2(0,24+i*34,526,32),Color("#edf0e3") if i%2==0 else Color("#e1eadc"))
			_icon(row,id,Rect2(5,3,26,26))
			var name:=_label(row,"",Rect2(37,0,160,16),12)
			var details:=_label(row,"",Rect2(37,15,280,16),10)
			var detail_button:=_button(row,"详情",Rect2(320,3,58,26))
			detail_button.add_theme_font_size_override("font_size",10)
			detail_button.pressed.connect(_crop_detail_select.bind(id))
			var choose:=_button(row,"设为4号",Rect2(382,3,139,26))
			choose.add_theme_font_size_override("font_size",11)
			choose.pressed.connect(_crop_assign.bind(id))
			crop_rows[id]={"name":name,"details":details,"button":choose,"detail_button":detail_button}
		crop_labels["details"]=_label(crop_page,"",Rect2(4,228,518,16),10)
	else:
		for i in range(12):
			var b:=_button(crop_page,"",Rect2(0+(i%4)*132,26+int(i/4)*42,128,39))
			var icon:=_icon(b,"",Rect2(4,6,26,26))
			var name:=_label(b,"",Rect2(32,0,92,20),11)
			var state:=_label(b,"",Rect2(32,19,92,18),10)
			b.pressed.connect(_crop_field_select.bind(i))
			crop_rows[str(i)]={"button":b,"icon":icon,"name":name,"state":state}
		crop_labels["field_detail"]=_story_text(crop_page,"",Rect2(4,155,518,48),12)
		_label(crop_page,"这里只查看田地；请亲自回家播种、浇水与采收。",Rect2(4,212,518,22),11)
	_refresh_crop_calendar()

func _crop_assign(seed_id:String)->void:
	if modal!="crops":return
	crop_detail_seed=seed_id
	Game.assign_seed(seed_id)
	_refresh_crop_calendar()

func _crop_detail_select(seed_id:String)->void:
	crop_detail_seed=seed_id
	_refresh_crop_calendar()

func _crop_field_select(index:int)->void:
	if modal!="crops":return
	crop_field_selected=clampi(index,0,11)
	_refresh_crop_calendar()

func _refresh_crop_calendar()->void:
	if modal!="crops" or crop_tabs.is_empty() or not crop_labels.has("summary"):return
	if crop_tab=="calendar":
		crop_labels.summary.text="今季：%s · 4号种子：%s" % [str(Game.calendar_info().get("season_name","")),Game.item_name(str(Game.hotbar[3]))]
		for crop in Game.seed_catalog():
			var id:String=str(crop.get("seed_id",""))
			if not crop_rows.has(id):continue
			var row:Dictionary=crop_rows[id]
			var count:int=Game.item_count(id)
			var can:bool=bool(crop.get("can_plant",false))
			row.name.text="%s · 持有%d" % [str(crop.get("name",id)),count]
			row.details.text="%s · %d日 · 收%d · 每日水%d · %d文/种" % [str(crop.get("season_names","")),int(crop.get("growth_days",0)),int(crop.get("yield",0)),int(crop.get("water_cost",1)),int(crop.get("price",0))]
			row.details.add_theme_color_override("font_color",Color("#386f61") if can else Color("#a74334"))
			row.button.disabled=count<=0
			row.button.text="已设为4号" if str(Game.hotbar[3])==id else ("设为4号" if can else "设为4号（非当季）")
			row.button.tooltip_text=str(crop.get("description",""))
			if id==crop_detail_seed:crop_labels.details.text="用途："+str(crop.get("description",""))
	else:
		crop_labels.summary.text="家园田地 · 选一格看作物进度与当季条件"
		var stage_names={"wild":"荒地","tilled":"待播种","seed":"种子","seedling":"幼苗","mature":"可采收"}
		for i in range(12):
			var f:Dictionary=Game.field_info(i)
			var row:Dictionary=crop_rows[str(i)]
			var name:String=str(f.get("name",""))
			var stage:String=str(f.get("stage","wild"))
			var crop_id:String=str(f.get("crop_id",""))
			row.icon.texture=_texture(str(f.get("harvest_id",""))) if not crop_id.is_empty() else _texture("hoe")
			row.name.text="%02d %s" % [i+1,name if not name.is_empty() else stage_names.get(stage,stage)]
			row.state.text=str(stage_names.get(stage,stage)) + (" · 已浇" if bool(f.get("watered",false)) else "")
			row.button.add_theme_stylebox_override("normal",_flat(CREAM if i==crop_field_selected else Color("#e5ebdb"),GOLD if i==crop_field_selected else Color("#719383"),1,2))
		var f:Dictionary=Game.field_info(crop_field_selected)
		var name:String=str(f.get("name",""))
		if str(f.get("stage","")) in ["wild","tilled"]:
			crop_labels.field_detail.text="田畦 %d · %s。选1号锄头开垦，4号种子播种。" % [crop_field_selected+1,str(stage_names.get(f.get("stage"),""))]
		else:
			crop_labels.field_detail.text="田畦 %d · %s · 成长 %d/%d 日 · %s · 每日水%d\n%s" % [crop_field_selected+1,name,int(f.get("growth_days",0)),int(f.get("days_required",0)),str(f.get("season_names","")),int(f.get("water_cost",1)),"已成熟可采收" if str(f.get("stage",""))=="mature" else ("当季可生长" if bool(f.get("can_grow",true)) else "非当季暂停成长，不损失作物")]

# Reusable compact list paging. Keep all entries addressable for legacy
# workflows and only render/receive clicks on the selected page.
func _make_pager(parent:Node,rect:Rect2,callback:Callable)->Label:
	var prev:=_button(parent,"‹",Rect2(rect.position,Vector2(30,rect.size.y)))
	prev.pressed.connect(callback.bind(-1))
	var next:=_button(parent,"›",Rect2(rect.position+Vector2(rect.size.x-30,0),Vector2(30,rect.size.y)))
	next.pressed.connect(callback.bind(1))
	var label:=_label(parent,"",Rect2(rect.position+Vector2(32,0),Vector2(rect.size.x-64,rect.size.y)),10,INK,HORIZONTAL_ALIGNMENT_CENTER)
	label.set_meta("prev",prev)
	label.set_meta("next",next)
	return label

func _apply_choice_page(choices:Array[Button],page:int,size:int,pager:Label)->void:
	var pages:int=maxi(1,ceili(float(choices.size())/size))
	for i in range(choices.size()):
		choices[i].visible=int(i/size)==page
	if is_instance_valid(pager):
		pager.text="%d/%d · 共%d" % [page+1,pages,choices.size()]
		pager.get_meta("prev").disabled=page<=0
		pager.get_meta("next").disabled=page>=pages-1

func _craft_flip(delta:int)->void:
	if modal!="craft":return
	var page:int=clampi(craft_page+delta,0,maxi(0,ceili(float(craft_choices.size())/6.0)-1))
	if page==craft_page:return
	_select_recipe(page*6)

func _shop_flip(delta:int)->void:
	if modal!="shop":return
	var page:int=clampi(shop_page+delta,0,maxi(0,ceili(float(shop_choices.size())/8.0)-1))
	if page==shop_page:return
	_select_shop_item(page*8)

func _build_flip(delta:int)->void:
	if modal!="build":return
	var page:int=clampi(build_page+delta,0,maxi(0,ceili(float(build_visible_ids.size())/7.0)-1))
	if page==build_page or build_visible_ids.is_empty():return
	_select_build(build_visible_ids[page*7])

func _business_goods_flip(delta:int)->void:
	if modal!="business" or business_tab!="shop":return
	var page:int=clampi(business_goods_page+delta,0,maxi(0,ceili(float(business_choices.size())/10.0)-1))
	if page==business_goods_page:return
	_business_select(page*10)

func _production_flip(delta:int)->void:
	if modal!="business" or business_tab!="production":return
	var page:int=clampi(production_page_index+delta,0,maxi(0,ceili(float(production_choices.size())/3.0)-1))
	if page==production_page_index:return
	_production_select(page*3)

func _refresh_production_page()->void:
	_apply_choice_page(production_choices,production_page_index,3,production_pager)
	for id in production_warehouse_rows:
		var row:Dictionary=production_warehouse_rows[id]
		var shown:bool=int(row.page)==production_page_index
		for key in ["icon","label","one","all"]:row[key].visible=shown

# V1.2 — independent village market board, real sale quotes and rotating orders.
func open_market(tab:String="prices")->void:
	if Game.current_map!="village":
		_on_notice("请前往村庄旧集市的订货牌。")
		return
	market_box=_open_modal("market",Rect2(43,18,554,324),"乡里市集 · 行情与订货")
	if market_box==null:return
	market_tabs.clear()
	var ids:=["prices","contracts"]
	for i in range(2):
		var b:=_button(market_box,["今日行情 · 出售","每周订货"][i],Rect2(14+i*264,40,262,27))
		b.pressed.connect(_market_switch.bind(ids[i]))
		market_tabs[ids[i]]=b
	_market_switch(tab if tab in ids else "prices")

func _market_switch(tab:String)->void:
	if modal!="market" or not market_tabs.has(tab):return
	market_tab=tab
	market_index=0
	market_selected=0
	market_qty=1
	if is_instance_valid(market_page) and market_page.get_parent()==market_box:
		market_box.remove_child(market_page)
		market_page.queue_free()
	market_page=Control.new()
	market_page.position=Vector2(14,74)
	market_page.size=Vector2(526,240)
	market_page.mouse_filter=Control.MOUSE_FILTER_IGNORE
	market_box.add_child(market_page)
	market_rows.clear()
	market_labels.clear()
	market_buttons.clear()
	for id in market_tabs:market_tabs[id].add_theme_stylebox_override("normal",_flat(CREAM if id==tab else Color("#e5ebdb"),GOLD if id==tab else Color("#719383"),1,2))
	if tab=="prices":_market_build_prices()
	else:_market_build_contracts()
	_refresh_market()

func _market_build_prices()->void:
	market_labels["summary"]=_label(market_page,"",Rect2(4,0,518,22),12)
	_color_rect(market_page,Rect2(229,24,1,184),Color("#9caf9e"))
	for i in range(6):
		var button:=_button(market_page,"",Rect2(0,26+i*29,220,27))
		var icon:=_icon(button,"",Rect2(4,3,21,21))
		var title:=_label(button,"",Rect2(30,0,115,27),11)
		var price:=_label(button,"",Rect2(147,0,68,27),11,INK,HORIZONTAL_ALIGNMENT_RIGHT)
		button.pressed.connect(_market_select.bind(i))
		market_rows.append({"button":button,"icon":icon,"title":title,"price":price,"id":""})
	market_labels["pager"]=_make_pager(market_page,Rect2(0,207,220,24),_market_flip)
	market_labels["name"]=_label(market_page,"",Rect2(240,23,278,25),16)
	market_labels["trend"]=_label(market_page,"",Rect2(240,50,278,21),12)
	market_labels["supply"]=_label(market_page,"",Rect2(240,72,278,21),11)
	var graph:=_color_rect(market_page,Rect2(240,94,278,42),Color("#edf0e3"))
	var line:=Line2D.new()
	line.default_color=Color("#386f61")
	line.width=1.6
	line.antialiased=true
	graph.add_child(line)
	market_labels["graph"]=graph
	market_labels["history_line"]=line
	market_labels["history"]=_label(graph,"",Rect2(4,23,270,18),9,Color("#547265"))
	market_buttons["minus"]=_button(market_page,"－",Rect2(240,140,45,26))
	market_buttons.minus.pressed.connect(_market_change_qty.bind(-1))
	market_labels["quantity"]=_label(market_page,"",Rect2(289,140,176,26),12,INK,HORIZONTAL_ALIGNMENT_CENTER)
	market_buttons["plus"]=_button(market_page,"＋",Rect2(473,140,45,26))
	market_buttons.plus.pressed.connect(_market_change_qty.bind(1))
	market_labels["quote"]=_label(market_page,"",Rect2(240,171,278,21),12)
	market_buttons["sell"]=_button(market_page,"确认出售",Rect2(240,202,278,29))
	market_buttons.sell.pressed.connect(_market_sell)

func _market_build_contracts()->void:
	market_labels["summary"]=_label(market_page,"",Rect2(4,0,518,23),12)
	for i in range(3):
		var row:=_color_rect(market_page,Rect2(0,26+i*58,526,56),Color("#edf0e3") if i%2==0 else Color("#e1eadc"))
		var icon:=_icon(row,"",Rect2(5,12,30,30))
		var title:=_label(row,"",Rect2(40,0,371,22),13)
		var detail:=_label(row,"",Rect2(40,19,371,18),11)
		var reason:=_label(row,"",Rect2(40,36,371,18),10,Color("#547265"))
		var button:=_button(row,"交付",Rect2(412,14,109,29))
		button.pressed.connect(_market_deliver.bind(i))
		market_rows.append({"icon":icon,"title":title,"detail":detail,"reason":reason,"button":button,"id":""})
	market_labels["pager"]=_make_pager(market_page,Rect2(0,207,526,25),_market_flip)

func _market_flip(delta:int)->void:
	if modal!="market":return
	var count:int=Game.market_preview().size() if market_tab=="prices" else Game.market_contracts().size()
	var size:int=6 if market_tab=="prices" else 3
	var result:int=clampi(market_index+delta,0,maxi(0,ceili(float(count)/size)-1))
	if result==market_index:return
	market_index=result
	market_selected=0
	market_qty=1
	_refresh_market()

func _market_select(index:int)->void:
	if modal!="market" or market_tab!="prices":return
	market_selected=clampi(index,0,market_rows.size()-1)
	market_qty=1
	_refresh_market()

func _market_change_qty(delta:int)->void:
	if modal!="market" or market_tab!="prices":return
	market_qty=clampi(market_qty+delta,1,99)
	_refresh_market()

func _market_update_pager(count:int,page_size:int)->void:
	var pages:int=maxi(1,ceili(float(count)/page_size))
	var pager:Label=market_labels.pager
	market_index=clampi(market_index,0,pages-1)
	pager.text="%d/%d 页 · 共%d项" % [market_index+1,pages,count]
	pager.get_meta("prev").disabled=market_index<=0
	pager.get_meta("next").disabled=market_index>=pages-1

func _market_refresh_prices()->void:
	var goods:Array[Dictionary]=Game.market_preview()
	if goods.is_empty():return
	_market_update_pager(goods.size(),6)
	market_labels.summary.text="第%d日 · 实际市价随季节/供应变化 · 钱袋 %d文" % [Game.day,Game.coins]
	for i in range(market_rows.size()):
		var row:Dictionary=market_rows[i]
		var ix:int=market_index*6+i
		var show:bool=ix<goods.size()
		row.button.visible=show
		if not show:row.id="";continue
		var item:Dictionary=goods[ix]
		row.id=str(item.get("id",""))
		row.icon.texture=_texture(row.id)
		row.title.text=str(item.get("name",""))
		row.price.text="%d文" % int(item.get("price",0))
		row.button.add_theme_stylebox_override("normal",_flat(CREAM if i==market_selected else Color("#e5ebdb"),GOLD if i==market_selected else Color("#719383"),1,2))
	market_selected=clampi(market_selected,0,mini(5,goods.size()-1-market_index*6))
	var selected:Dictionary=goods[market_index*6+market_selected]
	var id:String=str(selected.get("id",""))
	var price:int=Game.shop_price(id,false)
	var held:int=Game.item_count(id)
	var trend:int=int(selected.get("trend",0))
	market_labels.name.text="%s · %d文/件" % [Game.item_name(id),price]
	market_labels.trend.text="基价 %d文 · 较昨日 %s" % [int(selected.get("base_price",0)),"+%d" % trend if trend>0 else str(trend)]
	market_labels.trend.add_theme_color_override("font_color",Color("#a74334") if trend>0 else Color("#386f61") if trend<0 else INK)
	market_labels.supply.text="供应 %d · 当日需求 %d · 今日已售%d" % [int(selected.get("supply",0)),int(selected.get("demand",0)),int(selected.get("sold_today",0))]
	var points:PackedVector2Array=[]
	var history:Array=selected.get("history",[])
	var low:int=price
	var high:int=price
	for entry in history:
		low=mini(low,int(entry.get("price",price)))
		high=maxi(high,int(entry.get("price",price)))
	for i in range(history.size()):
		var x:float=5.0+float(i)*268.0/maxi(1,history.size()-1)
		var y:float=11.0 if high==low else 20.0-16.0*float(int(history[i].get("price",price))-low)/float(high-low)
		points.append(Vector2(x,y))
	if points.size()==1:points.append(Vector2(273,11))
	market_labels.history_line.points=points
	market_labels.history.text="%d日行情 · %d–%d文" % [history.size(),low,high]
	market_labels.quantity.text="数量 %d · 持有 %d" % [market_qty,held]
	market_labels.quote.text="当前报价：%d文" % (price*market_qty) if held>=market_qty else "库存不足：%d/%d" % [held,market_qty]
	market_buttons.sell.text="确认出售 · %d文" % (price*market_qty)
	market_buttons.sell.disabled=Game.current_map!="village" or held<market_qty or price<=0

func _market_sell()->void:
	if modal!="market" or market_tab!="prices" or market_buttons.sell.disabled:return
	var row:Dictionary=market_rows[market_selected]
	var id:String=str(row.get("id",""))
	if not id.is_empty():Game.shop_sell(id,market_qty)
	_refresh_market()

func _market_refresh_contracts()->void:
	var contracts:Array[Dictionary]=Game.market_contracts()
	_market_update_pager(contracts.size(),3)
	var rep:int=0
	var active:int=0
	var delivered:int=0
	for c in contracts:
		rep=int(c.get("reputation",0))
		if bool(c.get("active",false)):active+=1
		if bool(c.get("claimed",false)):delivered+=1
	market_labels.summary.text="市集信誉 %d · 本周 %d/%d已交付 · 轮换目录 %d种" % [rep,delivered,active,contracts.size()]
	for i in range(market_rows.size()):
		var row:Dictionary=market_rows[i]
		var ix:int=market_index*3+i
		if ix>=contracts.size():
			row.id=""
			for k in ["icon","title","detail","reason","button"]:row[k].visible=false
			continue
		for k in ["icon","title","detail","reason","button"]:row[k].visible=true
		var c:Dictionary=contracts[ix]
		row.id=str(c.get("contract_id",""))
		var id:String=str(c.get("item_id",""))
		var owned:int=int(c.get("owned",0))
		var qty:int=int(c.get("quantity",0))
		var active_now:bool=bool(c.get("active",false))
		var claimed:bool=bool(c.get("claimed",false))
		var available:bool=bool(c.get("available",false)) and Game.current_map=="village"
		row.icon.texture=_texture(id)
		row.title.text="%s · %s" % [str(c.get("title","")), "本周" if active_now else "待轮换"]
		row.detail.text="%s %d/%d · %d文 · 信誉+%d" % [Game.item_name(id),owned,qty,int(c.get("payout",0)),int(c.get("rep_reward",0))]
		var reason:String=str(c.get("reason",""))
		row.reason.text=("第%d日截止 · %s" % [int(c.get("deadline",0)),"可交付" if available else reason]) if active_now else "未轮换 · 第%d日起 · 信誉%d" % [int(c.get("min_day",1)),int(c.get("rep_required",0))]
		row.reason.add_theme_color_override("font_color",Color("#386f61") if available or claimed else Color("#a74334"))
		row.button.text="已交付" if claimed else ("交付 · %d文" % int(c.get("payout",0)) if available else "未达条件")
		row.button.disabled=not available
		row.button.tooltip_text=str(c.get("description",""))+" · "+reason

func _market_deliver(index:int)->void:
	if modal!="market" or market_tab!="contracts" or index>=market_rows.size():return
	var row:Dictionary=market_rows[index]
	if not row.button.disabled and not str(row.id).is_empty():Game.deliver_market_contract(str(row.id))
	_refresh_market()

func _refresh_market()->void:
	if modal!="market" or market_tabs.is_empty() or not market_labels.has("summary"):return
	if market_tab=="prices":_market_refresh_prices()
	else:_market_refresh_contracts()

# V1.3 — context-bound side stories: global notebook is read-only, actual NPC
# interaction permits commit. No cross-location task delivery via UI.
func _npc_open_sidequest()->void:
	if modal!="npc" or npc_current.is_empty():return
	var quests:Array=Game.sidequest_list(npc_current)
	if quests.is_empty():return
	var picked:Dictionary=quests[0]
	for q in quests:
		if not bool(q.get("complete",false)):picked=q;break
	var owner:String=npc_current
	_dismiss_modal()
	_open_sidequest(str(picked.get("id","")),owner,true)

func _social_view_sidequest(index:int)->void:
	if modal!="social" or social_tab!="sidequests" or index>=social_side_rows.size():return
	var id:String=str(social_side_rows[index].id)
	if id.is_empty():return
	var quest:Dictionary=Game.sidequest_status(id)
	social_return_index=social_index
	_dismiss_modal()
	_open_sidequest(id,str(quest.get("npc_id","")),false)

func _side_history(q:Dictionary)->String:
	var bits:Array[String]=[]
	var config:Dictionary={}
	for candidate in Game.sidequest_cfg.get("quests",[]):
		if str(candidate.get("id",""))==str(q.get("id","")):config=candidate;break
	for entry in q.get("history",[]):
		var name:String=str(entry.get("step_id",""))
		for step in config.get("steps",[]):
			if str(step.get("id",""))!=name:continue
			name=str(step.get("name",name))
			for choice in step.get("choices",[]):
				if str(choice.get("id",""))==str(entry.get("choice_id","")):name=str(choice.get("name",name));break
			break
		bits.append(name)
	return " → ".join(bits)

func _open_sidequest(id:String,owner:String,interactive:bool)->void:
	if Game.sidequest_status(id).is_empty():return
	side_box=_open_modal("sidequest",Rect2(43,18,554,324),"人物支线 · 故事与选择")
	if side_box==null:return
	side_id=id
	side_owner=owner
	side_interactive=interactive
	side_choice=""
	side_stage_seen=-1
	var quests:Array=Game.sidequest_list(owner) if interactive else Game.sidequest_list()
	side_page_index=0
	for i in range(quests.size()):
		if str(quests[i].get("id",""))==id:side_page_index=i;break
	_build_sidequest_page()
	_refresh_sidequest()

func _side_flip(delta:int)->void:
	if modal!="sidequest":return
	var quests:Array=Game.sidequest_list(side_owner) if side_interactive else Game.sidequest_list()
	var next:int=clampi(side_page_index+delta,0,maxi(0,quests.size()-1))
	if next==side_page_index:return
	side_page_index=next
	side_id=str(quests[next].get("id",""))
	if not side_interactive:side_owner=str(quests[next].get("npc_id",""))
	side_choice=""
	side_stage_seen=-1
	_build_sidequest_page()
	_refresh_sidequest()

func _build_sidequest_page()->void:
	if modal!="sidequest" or not is_instance_valid(side_box):return
	if is_instance_valid(side_page) and side_page.get_parent()==side_box:
		side_box.remove_child(side_page)
		side_page.queue_free()
	side_page=Control.new()
	side_page.position=Vector2(14,40)
	side_page.size=Vector2(526,274)
	side_page.mouse_filter=Control.MOUSE_FILTER_IGNORE
	side_box.add_child(side_page)
	side_labels.clear()
	side_buttons.clear()
	side_choice_buttons.clear()
	var q:Dictionary=Game.sidequest_status(side_id)
	var current:Dictionary=q.get("current",{})
	side_stage_seen=int(q.get("step",0))
	side_labels["title"]=_label(side_page,"",Rect2(3,0,354,26),15)
	side_labels["pager"]=_make_pager(side_page,Rect2(366,1,160,25),_side_flip)
	side_labels["step"]=_label(side_page,"",Rect2(3,27,520,22),12,Color("#386f61"))
	side_labels["description"]=_story_text(side_page,"",Rect2(3,50,520,42),12)
	side_labels["requirements"]=_story_text(side_page,"",Rect2(3,93,520,29),11)
	var choices:Array=current.get("choices",[])
	for i in range(choices.size()):
		var c:Dictionary=choices[i]
		var row:=_color_rect(side_page,Rect2(0,124+i*54,526,52),Color("#edf0e3"))
		var title:=_label(row,str(c.get("name","")),Rect2(6,0,406,21),13)
		_story_text(row,str(c.get("description","")),Rect2(6,20,405,16),10)
		var detail:=_label(row,"",Rect2(6,35,405,16),10)
		var b:=_button(row,"选择",Rect2(419,12,101,29))
		var choice_id:String=str(c.get("id",""))
		b.pressed.connect(_side_select.bind(choice_id))
		side_choice_buttons[choice_id]={"button":b,"detail":detail}
	if choices.is_empty():
		side_labels["reward"]=_story_text(side_page,"",Rect2(3,126,520,43),12)
		side_labels["hint"]=_story_text(side_page,"",Rect2(3,174,520,49),11,Color("#a74334"))
	side_labels["history"]=_story_text(side_page,"",Rect2(3,230,520,22),10,Color("#547265"))
	side_buttons["confirm"]=_button(side_page,"确认",Rect2(0,253,526,25))
	side_buttons.confirm.pressed.connect(_confirm_sidequest)

func _side_select(id:String)->void:
	if modal!="sidequest" or not side_interactive or not side_choice_buttons.has(id) or side_choice_buttons[id].button.disabled:return
	side_choice=id
	_refresh_sidequest()

func _refresh_sidequest()->void:
	if modal!="sidequest" or not is_instance_valid(side_page) or not side_labels.has("title"):return
	var q:Dictionary=Game.sidequest_status(side_id)
	var current:Dictionary=q.get("current",{})
	if int(q.get("step",0))!=side_stage_seen:
		side_choice=""
		_build_sidequest_page()
	var total:int=int(q.get("total_steps",0))
	var step:int=int(q.get("step",0))
	var complete:bool=bool(q.get("complete",false))
	var options:Array=current.get("choices",[])
	side_labels.title.text=str(q.get("name",""))
	side_labels.step.text="已完成 · %d/%d步 · %s" % [step,total,_resident_name(str(q.get("npc_id","")))] if complete else "%d/%d步 · %s · %s" % [step+1,total,str(current.get("name","")),_resident_name(str(q.get("npc_id","")))]
	side_labels.description.text=str(q.get("description","")) if complete else str(current.get("description",""))
	var lines:String=_story_lines(current.get("requirement_lines",[]))
	side_labels.requirements.text="全部步骤已达成，所作选择永久记录。" if complete else ("条件："+lines if not lines.is_empty() else "条件：与本人交谈并确认。")
	var history:String=_side_history(q)
	side_labels.history.text="已走过："+history if not history.is_empty() else "每一步与选择只结算一次。"
	var count:int=Game.sidequest_list(side_owner).size() if side_interactive else Game.sidequest_list().size()
	side_labels.pager.text="%d/%d · 共%d" % [side_page_index+1,count,count]
	side_labels.pager.get_meta("prev").disabled=side_page_index<=0
	side_labels.pager.get_meta("next").disabled=side_page_index>=count-1
	var ready:bool=side_interactive and bool(q.get("can_advance",false)) and not complete
	var chosen:bool=options.is_empty()
	for c in options:
		var id:String=str(c.get("id",""))
		if not side_choice_buttons.has(id):continue
		var row:Dictionary=side_choice_buttons[id]
		var can:bool=side_interactive and bool(c.get("can_choose",false))
		var reward:String=_story_lines(c.get("reward_lines",[]))
		var req:String=_story_lines(c.get("requirement_lines",[]))
		var material:Array[String]=[]
		for k in c.get("items",{}):material.append("%s %d/%d" % [Game.item_name(str(k)),Game.item_count(str(k)),int(c.items[k])])
		var detail:String="材料："+"、".join(material)+" · 奖："+reward if not material.is_empty() else "奖励："+reward
		row.detail.text=detail
		row.button.tooltip_text=req+" · "+reward+" · "+str(c.get("error",""))
		row.button.text="仅查看" if not side_interactive else ("已选择" if side_choice==id else ("选择" if can else "未满足"))
		row.button.disabled=not can
		row.button.add_theme_stylebox_override("normal",_flat(CREAM if side_choice==id else Color("#e5ebdb"),GOLD if side_choice==id else Color("#719383"),1,2))
		if side_choice==id:chosen=can
	if side_labels.has("reward"):
		side_labels.reward.text="已选记录："+history if complete else "奖励："+_story_lines(current.get("reward_lines",[]))
		side_labels.hint.text=("可在日记中回顾，不会再次领取。" if complete else ("到本人面前 E 才能实际推进。" if not side_interactive else ("确认后扣除材料并取得奖励。" if ready else str(q.get("error","条件未满足")))))
	side_buttons.confirm.disabled=not ready or not chosen
	side_buttons.confirm.text="已完结 · 选择留存" if complete else ("仅查看 · 请前往本人处 E" if not side_interactive else ("确认选择并交付" if not options.is_empty() and chosen else ("请选择一个分支" if not options.is_empty() else ("确认推进本步" if ready else "暂不可推进："+str(q.get("error","条件未满足"))))))

func _confirm_sidequest()->void:
	if modal!="sidequest" or not side_interactive or side_buttons.confirm.disabled:return
	Game.advance_sidequest(side_id,side_choice)
	_refresh_sidequest()

func _progress_build_upgrade()->void:
	progress_labels["summary"]=_label(progress_page,"实用升级 · 必须回家确认，投入用于永久改善生活。",Rect2(4,0,518,24),12)
	for i in range(2):
		var row:=_color_rect(progress_page,Rect2(0,26+i*104,526,100),Color("#edf0e3"))
		var icon:=_icon(row,"hoe" if i==0 else "watering_can",Rect2(6,9,40,40))
		var title:=_label(row,"",Rect2(53,1,465,24),15)
		var benefit:=_story_text(row,"",Rect2(53,25,465,24),11)
		var cost:=_label(row,"",Rect2(7,54,511,20),11)
		var reason:=_label(row,"",Rect2(7,76,354,22),10)
		var btn:=_button(row,"确认",Rect2(370,73,151,24))
		btn.pressed.connect(_confirm_upgrade.bind(i))
		progress_rows.append({"title":title,"benefit":benefit,"cost":cost,"reason":reason,"button":btn,"id":""})

func _progress_refresh_upgrade()->void:
	var catalog:Array=Game.homestead_catalog()
	for i in range(progress_rows.size()):
		if i>=catalog.size():continue
		var item:Dictionary=catalog[i]
		var row:Dictionary=progress_rows[i]
		var level:int=int(item.get("current_level",0))
		var maximum:int=int(item.get("max_level",2))
		var avail:bool=bool(item.get("available",false)) and Game.current_map=="home"
		row.id=str(item.get("upgrade_id",""))
		row.title.text="%s · %d/%d阶" % [str(item.get("name","")),level,maximum]
		row.benefit.text="当前："+str(item.get("current_benefit",""))+" · 下阶："+str(item.get("benefits",""))
		row.cost.text="材料："+_estate_cost_text(item.get("materials",{}))+" · 文 %d/%d" % [Game.coins,int(item.get("cost_coins",0))]
		var reason:String=str(item.get("reason",""))
		row.reason.text="已达最高阶" if level>=maximum else ("回家后可操作" if Game.current_map!="home" else ("条件充足，确认升级" if avail else reason))
		row.reason.add_theme_color_override("font_color",Color("#386f61") if avail else Color("#a74334"))
		row.button.text="升级 · %d文" % int(item.get("cost_coins",0)) if level<maximum else "已满阶"
		row.button.disabled=not avail

func _confirm_upgrade(i:int)->void:
	if modal=="progression" and progress_tab=="upgrade" and i<progress_rows.size():
		var row:Dictionary=progress_rows[i]
		if not row.button.disabled and not str(row.id).is_empty():Game.upgrade_homestead(str(row.id))
		_refresh_progression()

# V1.4 — category selection preserves all existing global build IDs and the
# original list ordering; page only visible choices in the selected category.
func _apply_build_filter()->void:
	build_visible_ids.clear()
	for i in range(build_catalog.size()):
		if build_filter=="全部" or str(build_catalog[i].get("category","装饰"))==build_filter:
			build_visible_ids.append(i)
	for b in build_choices:b.hide()
	var pages:int=maxi(1,ceili(float(build_visible_ids.size())/7.0))
	build_page=clampi(build_page,0,pages-1)
	for i in range(build_page*7,mini(build_page*7+7,build_visible_ids.size())):
		var b:Button=build_choices[build_visible_ids[i]]
		b.position=Vector2(14,58+(i%7)*25)
		b.show()
	if is_instance_valid(build_pager):
		build_pager.text="%d/%d · 共%d" % [build_page+1,pages,build_visible_ids.size()]
		build_pager.get_meta("prev").disabled=build_page<=0
		build_pager.get_meta("next").disabled=build_page>=pages-1
	if is_instance_valid(build_filter_btn):build_filter_btn.text="分类："+build_filter+" ‹›"

func _build_cycle_filter()->void:
	if modal!="build" or build_categories.is_empty():return
	build_filter=build_categories[posmod(build_categories.find(build_filter)+1,build_categories.size())]
	build_page=0
	_apply_build_filter()
	if not build_visible_ids.is_empty():_select_build(build_visible_ids[0])

# V1.4 — Garden notebook, genuine spatial evaluation/expansion and timed visits.
func open_garden(tab:String="themes")->void:
	_garden_open(tab,false)

func open_garden_visitor()->void:
	if Game.current_map!="yard":return
	_garden_open("visitors",true)

func _garden_open(tab:String,from_visitor:bool)->void:
	garden_box=_open_modal("garden",Rect2(43,18,554,324),"造园簿 · 一园一景")
	if garden_box==null:return
	garden_from_visitor=from_visitor
	garden_tabs.clear()
	var ids:=["themes","expansion","visitors"]
	for i in range(3):
		var b:=_button(garden_box,["布局主题","修整扩地","访客赏园"][i],Rect2(14+i*176,40,172,27))
		b.pressed.connect(_garden_switch.bind(ids[i]))
		garden_tabs[ids[i]]=b
	var themes:Array=Game.garden_themes()
	garden_selected=str(themes[0].get("id","")) if not themes.is_empty() else ""
	var visit:Dictionary=Game.garden_visitor_status()
	if from_visitor and not str(visit.get("theme_id","")).is_empty():garden_selected=str(visit.get("theme_id",""))
	_garden_switch(tab if tab in ids else "themes")

func _garden_switch(tab:String)->void:
	if modal!="garden" or not garden_tabs.has(tab):return
	garden_tab=tab
	if is_instance_valid(garden_page) and garden_page.get_parent()==garden_box:
		garden_box.remove_child(garden_page)
		garden_page.queue_free()
	garden_page=Control.new()
	garden_page.position=Vector2(14,74)
	garden_page.size=Vector2(526,238)
	garden_page.mouse_filter=Control.MOUSE_FILTER_IGNORE
	garden_box.add_child(garden_page)
	garden_rows.clear()
	garden_labels.clear()
	garden_buttons.clear()
	for id in garden_tabs:garden_tabs[id].add_theme_stylebox_override("normal",_flat(CREAM if id==tab else Color("#e5ebdb"),GOLD if id==tab else Color("#719383"),1,2))
	match tab:
		"themes":_garden_build_themes()
		"expansion":_garden_build_expansion()
		"visitors":_garden_build_visitors()
	_refresh_garden()

func _garden_theme_rows()->void:
	var themes:Array=Game.garden_themes()
	for i in range(themes.size()):
		var t:Dictionary=themes[i]
		var id:String=str(t.get("id",""))
		var b:=_button(garden_page,"",Rect2(0,29+i*29,211,27))
		var icon:=_icon(b,"",Rect2(5,3,21,21))
		# Each theme can supply an explicit independent visual icon later. Use
		# matching facility image if the data describes one; no fake reward icon.
		icon.texture=_texture(str(t.get("icon",{"moon_path":"build_moon_gate","tea_retreat":"build_tea_table","lotus_view":"build_viewing_pavilion","rock_flower":"build_garden_rock","lantern_walk":"build_hanging_lantern","bamboo_courtyard":"build_bamboo_lattice"}.get(id,"garden_theme_seal"))))
		var name:=_label(b,str(t.get("name",t.get("title",""))),Rect2(31,0,117,27),11)
		var state:=_label(b,"",Rect2(150,0,55,27),10,INK,HORIZONTAL_ALIGNMENT_RIGHT)
		b.pressed.connect(_garden_select.bind(id))
		garden_rows[id]={"button":b,"state":state,"name":name}
	_color_rect(garden_page,Rect2(219,28,1,204),Color("#9caf9e"))

func _garden_build_themes()->void:
	garden_labels["summary"]=_label(garden_page,"",Rect2(4,0,518,24),12)
	_garden_theme_rows()
	garden_labels["title"]=_label(garden_page,"",Rect2(229,25,291,25),15)
	garden_labels["description"]=_story_text(garden_page,"",Rect2(229,51,291,40),11)
	for i in range(4):
		garden_labels["condition_"+str(i)]=_story_text(garden_page,"",Rect2(229,94+i*23,291,23),11)
	garden_labels["reward"]=_story_text(garden_page,"",Rect2(229,187,291,23),10,Color("#547265"))
	garden_buttons["claim"]=_button(garden_page,"领取主题落款",Rect2(229,210,291,27))
	garden_buttons.claim.pressed.connect(_garden_claim_theme)
	_label(garden_page,"K 放置设施；相邻/靠近条件实时核验。",Rect2(1,208,211,24),9)

func _garden_build_expansion()->void:
	garden_labels["summary"]=_label(garden_page,"",Rect2(4,0,518,25),14)
	# Schematic only: depicts actual current and purchasable allocation, not a
	# teleport/minimap or fake placement state.
	var west:=_color_rect(garden_page,Rect2(4,34,240,77),Color("#e1eadc"))
	var east:=_color_rect(garden_page,Rect2(250,34,272,77),Color("#edf0e3"))
	garden_labels["west"]=_label(west,"原庭院 · 西园",Rect2(5,5,230,29),14,INK,HORIZONTAL_ALIGNMENT_CENTER)
	_label(west,"14×8 格 · 既有设施保留",Rect2(5,40,230,25),11,INK,HORIZONTAL_ALIGNMENT_CENTER)
	garden_labels["east"]=_label(east,"",Rect2(5,4,262,30),14,INK,HORIZONTAL_ALIGNMENT_CENTER)
	garden_labels["east_detail"]=_label(east,"",Rect2(5,39,262,25),11,INK,HORIZONTAL_ALIGNMENT_CENTER)
	garden_labels["description"]=_story_text(garden_page,"东园实际新增可建地格，留有通行主路；旧屋与已建物件不受影响。",Rect2(4,118,518,36),11)
	garden_labels["materials"]=_label(garden_page,"",Rect2(4,158,518,23),12)
	garden_labels["reason"]=_label(garden_page,"",Rect2(4,184,518,21),11)
	garden_buttons["expand"]=_button(garden_page,"确认修整扩地",Rect2(4,209,518,28))
	garden_buttons.expand.pressed.connect(_garden_expand)

func _garden_build_visitors()->void:
	garden_labels["summary"]=_label(garden_page,"",Rect2(4,0,518,24),12)
	_garden_theme_rows()
	garden_labels["visitor_portrait"]=_icon(garden_page,"",Rect2(229,25,28,28))
	garden_labels["visitor_title"]=_label(garden_page,"",Rect2(262,25,258,25),15)
	garden_labels["visitor_info"]=_story_text(garden_page,"",Rect2(229,54,291,65),12)
	garden_labels["visitor_reward"]=_story_text(garden_page,"",Rect2(229,122,291,38),11,Color("#547265"))
	garden_labels["visitor_reason"]=_story_text(garden_page,"",Rect2(229,162,291,38),11,Color("#a74334"))
	garden_buttons["invite"]=_button(garden_page,"邀请赏园",Rect2(229,205,143,29))
	garden_buttons.invite.pressed.connect(_garden_invite)
	garden_buttons["visitor_claim"]=_button(garden_page,"领取回礼",Rect2(378,205,142,29))
	garden_buttons.visitor_claim.pressed.connect(_garden_claim_visitor)
	_label(garden_page,"选择符合布局要求的主题再邀请。",Rect2(1,208,211,24),9)

func _garden_select(id:String)->void:
	if modal!="garden" or not garden_rows.has(id):return
	garden_selected=id
	_refresh_garden()

func _garden_refresh_rows(themes:Array)->void:
	for t in themes:
		var id:String=str(t.get("id",""))
		if not garden_rows.has(id):continue
		var row:Dictionary=garden_rows[id]
		var qualifies:bool=bool(t.get("qualifies",false))
		var claimed:bool=bool(t.get("claimed",false))
		var met:int=0
		for c in t.get("conditions",[]):
			if bool(c.get("met",false)):met+=1
		row.state.text="已领" if claimed else ("达成" if qualifies else "%d/%d" % [met,t.get("conditions",[]).size()])
		row.state.add_theme_color_override("font_color",Color("#386f61") if qualifies or claimed else INK)
		row.button.add_theme_stylebox_override("normal",_flat(CREAM if id==garden_selected else Color("#e5ebdb"),GOLD if id==garden_selected else Color("#719383"),1,2))

func _garden_refresh_themes()->void:
	var themes:Array=Game.garden_themes()
	var qualified:int=0
	var claimed:int=0
	for t in themes:
		if bool(t.get("qualifies",false)):qualified+=1
		if bool(t.get("claimed",false)):claimed+=1
	garden_labels.summary.text="布局主题 · 当前达成%d/%d · 落款已领%d · 自由造园" % [qualified,themes.size(),claimed]
	_garden_refresh_rows(themes)
	var t:Dictionary=Game.garden_theme_status(garden_selected)
	if t.is_empty():return
	garden_labels.title.text=str(t.get("title",t.get("name","")))
	garden_labels.description.text=str(t.get("description",""))
	var condition_lines:Array=t.get("condition_lines",[])
	var conditions:Array=t.get("conditions",[])
	for i in range(4):
		var l:Label=garden_labels["condition_"+str(i)]
		if i<condition_lines.size():
			l.text=str(condition_lines[i])
			l.add_theme_color_override("font_color",Color("#386f61") if i<conditions.size() and bool(conditions[i].get("met",false)) else Color("#a74334"))
		else:l.text=""
	garden_labels.reward.text="落款回礼："+_story_lines(t.get("reward_lines",[]))
	var can:bool=Game.current_map=="yard" and bool(t.get("can_claim",false))
	var already:bool=bool(t.get("claimed",false))
	garden_buttons.claim.disabled=not can
	garden_buttons.claim.text="已领取 · 不重复" if already else ("确认领取主题回礼" if can else ("布局未达成" if not bool(t.get("qualifies",false)) else ("请回后院领取" if Game.current_map!="yard" else "暂不可领取")))
	garden_buttons.claim.tooltip_text=str(t.get("error",""))

func _garden_refresh_expansion()->void:
	var s:Dictionary=Game.garden_summary()
	var quote:Dictionary=s.get("expansion",s)
	var expanded:bool=bool(s.get("expanded",quote.get("expanded",false)))
	garden_labels.summary.text="庭院修整 · 当前可建%d格 · %s" % [int(s.get("buildable_cells",98)),"两园均已拥有" if expanded else "东园待修整"]
	garden_labels.east.text="东园 · 已开放" if expanded else "东园 · 待修整"
	garden_labels.east_detail.text="14×16格 · 新增196可建格" if expanded else "14×16格 · +196可建格"
	var cost:Dictionary=quote.get("materials",{})
	var copper:int=int(quote.get("cost_coins",0))
	garden_labels.description.text=str(quote.get("description","东园实际新增可建地格。"))+" 第%d日起、家园%d级。" % [int(quote.get("min_day",12)),int(quote.get("required_home_level",2))] if not expanded else "东园已经开放。主路保留、旧设施不变，可返回场景实际建造。"
	garden_labels.materials.text="材料："+_estate_cost_text(cost)+" · 铜钱 %d/%d文" % [Game.coins,copper] if not expanded else "扩地已完成，原有建筑完整保留。"
	var available:bool=bool(quote.get("can_expand",quote.get("available",quote.get("ok",false)))) and Game.current_map=="yard" and not expanded
	garden_labels.reason.text="符合条件，可确认修整" if available else ("已修整" if expanded else "请到后院造园牌操作" if Game.current_map!="yard" else str(quote.get("error",quote.get("reason","条件未满足"))))
	garden_labels.reason.add_theme_color_override("font_color",Color("#386f61") if available or expanded else Color("#a74334"))
	garden_buttons.expand.disabled=not available
	garden_buttons.expand.text="已开放东园" if expanded else "确认扩地 · %d文" % copper

func _garden_refresh_visitors()->void:
	var themes:Array=Game.garden_themes()
	_garden_refresh_rows(themes)
	var visit:Dictionary=Game.garden_visitor_status()
	var theme:Dictionary=Game.garden_theme_status(garden_selected)
	var active:bool=bool(visit.get("active",false))
	var present:bool=bool(visit.get("present",false))
	var claimed:bool=bool(visit.get("claimed",false))
	var qualified:bool=bool(theme.get("qualifies",false))
	var next:int=int(visit.get("next_invite_day",1))
	var today:int=Game.day
	var visit_day:int=int(visit.get("visit_day",0))
	var booked:bool=not str(visit.get("theme_id","")).is_empty() and (today<visit_day or (today==visit_day and Game.minute<int(visit.get("end_minute",1080))))
	garden_labels.summary.text="邀请后次日赏园 · 每7日一次 · 下次可邀第%d日" % next
	var portrait_path:String="res://assets/v14_ui/garden_theme_seal.png"
	if booked:
		var npc_id:String=str(visit.get("npc_id",""))
		var candidate:String="res://assets/v13_actors/"+npc_id+"_portrait.png"
		portrait_path=candidate if ResourceLoader.exists(candidate) else "res://assets/v14_actors/garden_visitor_portrait.png"
	if ResourceLoader.exists(portrait_path):garden_labels.visitor_portrait.texture=load(portrait_path) as Texture2D
	if booked:
		garden_labels.visitor_title.text=str(visit.get("name","访客"))+" · "+("回礼已领" if claimed else "正在赏园" if present else "已约时日")
		var scheduled:Dictionary=Game.garden_theme_status(str(visit.get("theme_id","")))
		garden_labels.visitor_info.text="主题："+str(scheduled.get("name",""))+"\n第%d日 %s–%s\n%s" % [int(visit.get("visit_day",0)),_clock_minute(int(visit.get("start_minute",540))),_clock_minute(int(visit.get("end_minute",1080))-1),("来客在此赏园，确认后领取回礼。" if garden_from_visitor else "在后院找到来访者按 E。") if present else "请在约定时段保持主题布局。"]
		garden_labels.visitor_reward.text="回礼："+_story_lines(visit.get("reward_lines",[]))
	else:
		garden_labels.visitor_title.text="邀请赏园 · "+str(theme.get("name",""))
		garden_labels.visitor_info.text="选一个真实满足条件的主题，访客次日09:00–17:59到后院。\n布局不合适会影响赏园。"
		garden_labels.visitor_reward.text="赏园回礼以当次实际访客状态为准。"
	var invite_ok:bool=bool(theme.get("can_invite",false)) and Game.current_map=="yard"
	garden_buttons.invite.disabled=not invite_ok
	garden_buttons.invite.text="邀请明日赏园" if invite_ok else "暂不可邀"
	garden_buttons.invite.tooltip_text=str(theme.get("invite_error",""))
	var can_claim:bool=bool(visit.get("can_claim",false)) and present and garden_from_visitor and Game.current_map=="yard"
	garden_buttons.visitor_claim.disabled=not can_claim
	garden_buttons.visitor_claim.text="已领取" if claimed else ("确认回礼" if can_claim else "访客处 E")
	garden_labels.visitor_reason.text=("请亲自与访客 E 交谈领取。" if present and not garden_from_visitor else str(visit.get("reason",""))) if booked else ("确认后次日来访，回礼需当面领取。" if invite_ok else str(theme.get("invite_error","当前暂无法邀请")))
	garden_labels.visitor_reason.add_theme_color_override("font_color",Color("#386f61") if invite_ok or can_claim or booked and (today<visit_day or present) else Color("#a74334"))

func _garden_claim_theme()->void:
	if modal=="garden" and garden_tab=="themes" and not garden_buttons.claim.disabled:
		Game.claim_garden_theme(garden_selected)
		_refresh_garden()

func _garden_expand()->void:
	if modal=="garden" and garden_tab=="expansion" and not garden_buttons.expand.disabled:
		Game.expand_garden()
		_refresh_garden()

func _garden_invite()->void:
	if modal=="garden" and garden_tab=="visitors" and not garden_buttons.invite.disabled:
		Game.invite_garden_visitor(garden_selected)
		_refresh_garden()

func _garden_claim_visitor()->void:
	if modal=="garden" and garden_tab=="visitors" and garden_from_visitor and not garden_buttons.visitor_claim.disabled:
		Game.claim_garden_visitor()
		_refresh_garden()

func _refresh_garden()->void:
	if modal!="garden" or garden_tabs.is_empty() or not is_instance_valid(garden_page):return
	match garden_tab:
		"themes":_garden_refresh_themes()
		"expansion":_garden_refresh_expansion()
		"visitors":_garden_refresh_visitors()
