extends Node
## Actual Main + World E/K/R/X/B/Esc keyboard and GUI/yard mouse input.
var passes:=0
var failures:=0
func check(condition:bool,label:String)->void:
	print("PASS " if condition else "FAIL ",label)
	if condition: passes+=1
	else: failures+=1

func key(code:int)->void:
	var event:=InputEventKey.new()
	event.keycode=code
	event.physical_keycode=code
	event.pressed=true
	get_viewport().push_input(event,true)

func aim(point:Vector2)->void:
	var motion:=InputEventMouseMotion.new()
	motion.position=point
	motion.global_position=point
	get_viewport().push_input(motion,true)

func click_point(point:Vector2)->void:
	aim(point)
	for down in [true,false]:
		var event:=InputEventMouseButton.new()
		event.position=point
		event.global_position=point
		event.button_index=MOUSE_BUTTON_LEFT
		event.pressed=down
		get_viewport().push_input(event,true)

func click(control:Control)->void:
	click_point(control.get_global_rect().get_center())

func find_button(node:Node,word:String)->Button:
	for child in node.get_children():
		if child is Button and child.text==word:return child
		var found:=find_button(child,word)
		if found:return found
	return null

func row_index(rows:Array,id:String)->int:
	for i in range(rows.size()):
		if str(rows[i].get("id",""))==id:return i
	return -1

func go(main:Node,point:Vector2)->void:
	main.world.player.position=point
	key(KEY_E)
	await get_tree().process_frame
	await get_tree().process_frame

func _ready()->void:
	var main=load("res://scenes/main.tscn").instantiate()
	add_child(main)
	main.start_new(false,true)
	await get_tree().process_frame
	var hud=main.hud
	key(KEY_K)
	check(hud.modal.is_empty() and hud.notice_label.text.contains("后院"),"K outside yard shows guidance")
	await go(main,Vector2(618,123))
	check(Game.current_map=="village","E home to village")
	if Game.current_map!="village": get_tree().quit(1);return
	hud=main.hud
	await go(main,main.world.npc_nodes["lin"].position)
	click(hud.npc_shop_button)
	await get_tree().process_frame
	check(hud.modal=="shop" and hud.shop_choices.size()==13,"merchant purchase 13 rows")
	click(hud.shop_choices[row_index(hud.shop_rows,"chick")])
	click(find_button(hud.overlay,"＋"))
	click(hud.shop_confirm)
	check(Game.item_count("chick")==2 and Game.coins==328,"buy two chicks for 40")
	click(hud.shop_choices[row_index(hud.shop_rows,"feed")])
	for i in range(3):click(find_button(hud.overlay,"＋"))
	click(hud.shop_confirm)
	check(Game.item_count("feed")==4 and Game.coins==316,"buy four feed for 12")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,Vector2(80,299))
	check(Game.current_map=="home","village to home")
	await go(main,Vector2(305,287))
	check(Game.current_map=="yard","E home sign to yard")
	if Game.current_map!="yard": get_tree().quit(1);return
	hud=main.hud
	Game.add_item("wood",7)
	Game.add_item("stone",4)
	check(hud.map_button.text.contains("后院") and hud.yard_hint.visible,"yard HUD map and K hint")
	key(KEY_K)
	await get_tree().process_frame
	check(hud.modal=="build" and hud.build_choices.size()==21 and Game.world_frozen,"K opens twenty-one building choices and freezes")
	var before: int=Game.buildings.size()
	click(hud.build_choices[row_index(hud.build_catalog,"fence")])
	check(hud.build_geometry.text.contains("1×1") and hud.build_geometry.text.contains("可旋转"),"fence shows footprint and rotation")
	click(hud.build_confirm)
	await get_tree().process_frame
	check(hud.modal.is_empty() and main.world.build_active and not Game.world_frozen and Game.buildings.size()==before,"choose enters preview only, no click through")
	key(KEY_R)
	click_point(Vector2(240,112))
	await get_tree().process_frame
	check(Game.buildings.size()==before+1 and int(Game.buildings.values()[0].rotation)==1,"R/actual click places rotated fence")
	click_point(Vector2(240,208))
	await get_tree().process_frame
	check(Game.buildings.size()==before+1,"protected main road blocked")
	key(KEY_K)
	await get_tree().process_frame
	check(hud.modal=="build" and not main.world.build_active,"K reselect cancels old preview")
	click(hud.build_choices[row_index(hud.build_catalog,"coop")])
	check(hud.build_geometry.text.contains("2×2") and hud.build_reason.text.contains("室外"),"coop 2×2 and outdoor requirement shown")
	click(hud.build_confirm)
	await get_tree().process_frame
	click_point(Vector2(368,240))
	await get_tree().process_frame
	var coop_id:String=Game.find_building(Vector2i(11,7))
	check(not coop_id.is_empty() and not Game.coop_info(coop_id).is_empty(),"actual click places coop")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(not main.world.build_active,"Esc exits construction")
	if coop_id.is_empty(): get_tree().quit(1);return
	main.world.player.position=Vector2(352,225)
	key(KEY_E)
	await get_tree().process_frame
	check(hud.modal=="coop" and Game.world_frozen,"E near coop opens modal")
	if hud.modal!="coop": get_tree().quit(1);return
	click(hud.coop_add)
	click(hud.coop_add)
	check(Game.coop_info(coop_id).animals.size()==2 and Game.item_count("chick")==0 and hud.coop_add.disabled,"add two chicks, capacity blocked")
	click(hud.coop_feed)
	check(Game.item_count("feed")==2 and hud.coop_feed.disabled and Game.coop_info(coop_id).animals.all(func(a):return a.fed),"feed all chicks once")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	# Advance only through the production day-settlement API, in isolated test save.
	Game.sleep_day()
	await get_tree().process_frame
	main.world.player.position=Vector2(352,225)
	key(KEY_E)
	await get_tree().process_frame
	check(hud.modal=="coop" and Game.coop_info(coop_id).eggs==0 and hud.coop_animals[0].text.contains("成鸡"),"day one chicks mature without egg")
	click(hud.coop_feed)
	check(Game.item_count("feed")==0,"feed adult chickens")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	Game.sleep_day()
	await get_tree().process_frame
	main.world.player.position=Vector2(352,225)
	key(KEY_E)
	await get_tree().process_frame
	check(hud.modal=="coop" and hud.coop_eggs.text.contains("2") and not hud.coop_collect.disabled,"day two eggs ready")
	click(hud.coop_collect)
	check(Game.item_count("egg")==2 and Game.coop_info(coop_id).eggs==0 and hud.coop_collect.disabled,"click collect uses atomic inventory")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,Vector2(80,299))
	check(Game.current_map=="home","E yard back home")
	await go(main,Vector2(618,123))
	await go(main,main.world.npc_nodes["lin"].position)
	hud=main.hud
	click(hud.npc_shop_button)
	await get_tree().process_frame
	click(hud.shop_sell_button)
	check(hud.shop_choices.size()==26 and row_index(hud.shop_rows,"egg")>=0,"merchant sell page twenty-six rows includes egg")
	click(hud.shop_choices[row_index(hud.shop_rows,"egg")])
	click(find_button(hud.overlay,"＋"))
	click(hud.shop_confirm)
	check(Game.item_count("egg")==0 and Game.coins==328,"sell two eggs for 12")
	print("HUD_V05 passes=",passes," failures=",failures)
	get_tree().quit(1 if failures else 0)
