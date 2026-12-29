extends Node
## V1.4 actual garden E/G/K/button/mouse input. Normal new title check first,
## explicit later legacy fixture funds a real paid expansion and buildings.
var passes:=0
var failures:=0
func check(condition:bool,label:String)->void:
	print("PASS " if condition else "FAIL ",label)
	if condition:passes+=1
	else:failures+=1
func key(code:int)->void:
	var e:=InputEventKey.new()
	e.keycode=code
	e.physical_keycode=code
	e.pressed=true
	get_viewport().push_input(e,true)
func click(control:Control)->void:
	var point:Vector2=control.get_global_rect().get_center()
	var motion:=InputEventMouseMotion.new()
	motion.position=point
	motion.global_position=point
	get_viewport().push_input(motion,true)
	for down in [true,false]:
		var e:=InputEventMouseButton.new()
		e.position=point
		e.global_position=point
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=down
		get_viewport().push_input(e,true)
func go(main:Node,where:Vector2)->void:
	main.world.player.position=where
	key(KEY_E)
	await get_tree().process_frame
	await get_tree().process_frame

func button_text(node:Node,caption:String)->Button:
	if node is Button and node.text==caption:return node
	for child in node.get_children():
		var found:Button=button_text(child,caption)
		if found!=null:return found
	return null

func world_click(world:Node,point:Vector2)->void:
	var p:Vector2=world.get_global_transform_with_canvas()*point
	var motion:=InputEventMouseMotion.new()
	motion.position=p
	motion.global_position=p
	get_viewport().push_input(motion,true)
	for down in [true,false]:
		var e:=InputEventMouseButton.new()
		e.position=p
		e.global_position=p
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=down
		get_viewport().push_input(e,true)

func slot_of(id:String)->int:
	for i in range(Game.inventory.size()):
		if str(Game.inventory[i].get("id",""))==id:return i
	return -1

func row_index(rows:Array,id:String)->int:
	for i in range(rows.size()):
		if str(rows[i].get("id",""))==id:return i
	return -1

func tool_at(main:Node,code:int,point:Vector2)->void:
	main.world.player.position=point+Vector2(0,-25)
	await get_tree().process_frame
	await get_tree().process_frame
	key(code)
	world_click(main.world,point)
	await get_tree().process_frame

func sleep_ui(main:Node)->void:
	await go(main,Vector2(130,174))
	var b:Button=button_text(main.hud.overlay,"安心休息")
	if b!=null:click(b)
	await get_tree().process_frame
	await get_tree().process_frame

func npc_go(main:Node,id:String)->void:
	var npc:Node2D=main.world.npc_nodes[id]
	await go(main,npc.position)

func route_go(main:Node,where:Vector2)->void:
	main.world.player.position=where
	await get_tree().process_frame
	key(KEY_E)
	await get_tree().process_frame
	await get_tree().process_frame

func facility_index(hud:Node,kind:String)->int:
	for i in range(hud.build_catalog.size()):
		if str(hud.build_catalog[i].id)==kind:return i
	return -1

func place_real(main:Node,kind:String,cell:Vector2i)->bool:
	var hud:Node=main.hud
	key(KEY_K)
	await get_tree().process_frame
	if hud.modal!="build":return false
	var ix:int=facility_index(hud,kind)
	if ix<0:return false
	while not hud.build_choices[ix].visible and not hud.build_pager.get_meta("next").disabled:
		click(hud.build_pager.get_meta("next"))
		await get_tree().process_frame
	if not hud.build_choices[ix].visible:return false
	click(hud.build_choices[ix])
	click(hud.build_confirm)
	await get_tree().process_frame
	if not main.world.build_active:return false
	var p:=Vector2(cell*32)+Vector2(16,16)
	main.world.player.position=p+Vector2(0,86)
	await get_tree().process_frame
	await get_tree().process_frame
	var before:int=Game.buildings.size()
	world_click(main.world,p)
	await get_tree().process_frame
	await get_tree().process_frame
	var ok:bool=Game.buildings.size()==before+1 and not Game.find_building(cell).is_empty()
	key(KEY_ESCAPE)
	await get_tree().process_frame
	return ok

func demolish_real(main:Node,cell:Vector2i)->void:
	var p:=Vector2(cell*32)+Vector2(16,16)
	main.world.player.position=p+Vector2(0,86)
	await get_tree().process_frame
	var input_p:Vector2=main.world.get_global_transform_with_canvas()*p
	var motion:=InputEventMouseMotion.new()
	motion.position=input_p
	motion.global_position=input_p
	get_viewport().push_input(motion,true)
	key(KEY_X)
	await get_tree().process_frame
	await get_tree().process_frame

func _ready()->void:
	var main=load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	var start:Button=button_text(main,"新游戏")
	if start==null:get_tree().quit(1);return
	click(start)
	await get_tree().process_frame
	var enter:Button=button_text(main,"入院")
	if enter==null:get_tree().quit(1);return
	click(enter)
	await get_tree().process_frame
	await get_tree().process_frame
	var hud=main.hud
	check(Game.day==1 and Game.coins==8 and not Game.progression_status().legacy,"normal title survival unchanged")
	key(KEY_G)
	await get_tree().process_frame
	click(hud.progress_tabs.garden)
	check(hud.modal=="garden" and hud.garden_rows.size()==6 and Game.world_frozen,"G garden notebook six spatial themes")
	check(hud.garden_buttons.claim.disabled,"new game cannot fake theme reward")
	click(hud.garden_tabs.expansion)
	check(hud.garden_buttons.expand.disabled and not Game.garden_expanded(),"early expansion clearly locked")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await route_go(main,Vector2(305,301))
	check(Game.current_map=="yard","actual E backyard")
	hud=main.hud
	await route_go(main,Vector2(110,165))
	check(hud.modal=="garden","actual E garden board")
	click(hud.garden_tabs.expansion)
	check(hud.garden_labels.reason.text.contains("第12日") and hud.garden_labels.materials.text.contains("420"),"early board shows actual day and cost")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	# Explicit costly late-game fixture: legacy house level3, day12 and ample
	# resources. All purchases/builds/rewards below still executed via real UI.
	main.start_new(false,true)
	await get_tree().process_frame
	Game.day=12
	Game.coins=1000
	for pair in [["wood",35],["stone",35],["fiber",15]]:
		Game.add_item(pair[0],pair[1])
	Game.changed.emit()
	await route_go(main,Vector2(305,301))
	hud=main.hud
	await route_go(main,Vector2(110,165))
	click(hud.garden_tabs.expansion)
	check(not hud.garden_buttons.expand.disabled,"late fixture actual expansion eligible")
	var coins:int=Game.coins
	var wood:int=Game.item_count("wood")
	var stone:int=Game.item_count("stone")
	click(hud.garden_buttons.expand)
	for i in range(6):await get_tree().process_frame
	check(Game.garden_expanded() and Game.garden_summary().buildable_cells==294 and Game.coins==coins-420 and Game.item_count("wood")==wood-8 and Game.item_count("stone")==stone-6,"actual expansion deducts and creates real 294 buildable cells")
	hud=main.hud
	check(main.world.expanded and not Game.world_frozen and hud.modal.is_empty(),"Main rebuild expanded yard, modal lifecycle clean")
	key(KEY_K)
	await get_tree().process_frame
	check(hud.build_choices.size()==21 and hud.build_visible_ids.size()==21,"21 facility choices, full catalog")
	click(hud.build_filter_btn)
	check(hud.build_filter!="全部" and hud.build_visible_ids.size()<21,"actual category filtering")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(await place_real(main,"garden_arch",Vector2i(20,2)),"actual new garden arch east placement")
	check(await place_real(main,"stone_path",Vector2i(20,3)),"actual first path cell")
	check(await place_real(main,"stone_path",Vector2i(21,3)),"actual second path cell")
	check(await place_real(main,"stone_path",Vector2i(21,4)),"actual curved third path cell")
	check(await place_real(main,"stone_lantern",Vector2i(27,4)),"actual distant stone lantern")
	await route_go(main,Vector2(110,165))
	click(hud.garden_rows.moon_path.button)
	var theme:Dictionary=Game.garden_theme_status("moon_path")
	check(not theme.qualifies and hud.garden_buttons.claim.disabled,"count alone cannot satisfy relative layout")
	check(bool(theme.conditions[0].met) and bool(theme.conditions[1].met) and not bool(theme.conditions[2].met),"actual anchor/path met but distant lantern relation fails")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await demolish_real(main,Vector2i(27,4))
	check(Game.find_building(Vector2i(27,4)).is_empty(),"actual X removes distant lantern")
	check(await place_real(main,"stone_lantern",Vector2i(22,4)),"actual lantern adjacent to curved path")
	await route_go(main,Vector2(110,165))
	click(hud.garden_rows.moon_path.button)
	check(Game.garden_theme_status("moon_path").qualifies and not hud.garden_buttons.claim.disabled,"relative layout now qualifies in actual garden")
	var fiber:int=Game.item_count("fiber")
	stone=Game.item_count("stone")
	click(hud.garden_buttons.claim)
	check(Game.garden_theme_status("moon_path").claimed and Game.item_count("fiber")==fiber+1 and Game.item_count("stone")==stone+2 and hud.garden_buttons.claim.disabled,"actual one-time theme materials reward")
	click(hud.garden_buttons.claim)
	check(Game.item_count("stone")==stone+2,"theme duplicate claim blocked")
	click(hud.garden_tabs.visitors)
	click(hud.garden_rows.moon_path.button)
	check(not hud.garden_buttons.invite.disabled,"qualified theme enables real invite")
	click(hud.garden_buttons.invite)
	var visit:Dictionary=Game.garden_visitor_status()
	check(visit.visit_day==Game.day+1 and hud.garden_buttons.invite.disabled and hud.garden_labels.visitor_info.text.contains("第13日"),"invite scheduled next day, cooldown visible, no immediate reward")
	check(hud.garden_buttons.visitor_claim.disabled,"cannot claim before actual E visitor")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await route_go(main,Vector2(80,315))
	check(Game.current_map=="home","actual return home")
	await go(main,Vector2(130,174))
	var sleep:Button=button_text(main.hud.overlay,"安心休息")
	if sleep!=null:click(sleep)
	await get_tree().process_frame
	check(Game.day==13,"actual sleep advances visit day")
	await route_go(main,Vector2(305,301))
	hud=main.hud
	check(Game.current_map=="yard" and not Game.garden_visitor_status().present,"visitor absent before 09")
	Game.advance_minutes(180)
	await get_tree().process_frame
	await get_tree().process_frame
	check(Game.garden_visitor_status().present,"actual clock arrival")
	await route_go(main,Vector2(610,190))
	check(hud.modal=="garden" and hud.garden_tab=="visitors" and hud.garden_from_visitor and not hud.garden_buttons.visitor_claim.disabled,"actual visitor E opens eligible claim")
	wood=Game.item_count("wood")
	click(hud.garden_buttons.visitor_claim)
	check(Game.garden_visitor_status().claimed and Game.item_count("wood")==wood+1 and hud.garden_buttons.visitor_claim.disabled,"actual visitor item reward once")
	click(hud.garden_buttons.visitor_claim)
	check(Game.item_count("wood")==wood+1,"visitor duplicate reward blocked")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await demolish_real(main,Vector2i(22,4))
	check(not Game.garden_theme_status("moon_path").qualifies and Game.garden_theme_status("moon_path").claimed,"remove arrangement breaks qualification but retains payout")
	check(await place_real(main,"stone_lantern",Vector2i(22,4)),"actual rebuild arrangement")
	check(Game.garden_theme_status("moon_path").qualifies and Game.garden_theme_status("moon_path").claimed and not Game.garden_theme_status("moon_path").can_claim,"rebuild cannot farm theme rewards")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	var save:Button=button_text(main,"保存进度")
	check(save!=null,"actual pause shows save")
	if save!=null:click(save)
	await get_tree().process_frame
	check(Game.has_save(),"actual GUI save created")
	main.show_title()
	await get_tree().process_frame
	var continue_btn:Button=button_text(main,"继续游戏")
	check(continue_btn!=null and not continue_btn.disabled,"title continue actual")
	if continue_btn!=null:click(continue_btn)
	await get_tree().process_frame
	await get_tree().process_frame
	check(Game.garden_expanded() and Game.garden_theme_status("moon_path").claimed and Game.garden_visitor_status().claimed and Game.buildings.size()==5,"reload retains east yard, theme, visitor and spatial buildings")
	print("HUD_V14 passes=%d failures=%d" % [passes,failures])
	await Soundscape.shutdown_audio()
	get_tree().quit(0 if failures==0 else 1)
