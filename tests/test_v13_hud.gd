extends Node
## V1.3 actual E resident/region/sidequest inputs. Natural tea story route has
## no injected money or inventory. Explicit late homestead fixture is separate.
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
	check(Game.day==1 and Game.coins==8 and not Game.progression_status().legacy,"normal new title survival entry")
	key(KEY_L)
	await get_tree().process_frame
	check(hud.modal=="social" and hud.social_rows.size()==7 and Game.world_frozen,"L seven scheduled residents")
	click(hud.social_pager.get_meta("next"))
	check(hud.social_rows.tea_master.card.visible and not hud.social_rows.lin.card.visible,"actual residents page 2")
	click(hud.social_rows.tea_master.button)
	check(hud.modal=="social_detail" and hud.social_detail_label.text.contains("茶山") and hud.social_detail_label.text.contains("好感"),"new tea resident relation and real location")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(hud.modal=="social" and hud.social_index==1,"Esc returns same resident page")
	click(hud.social_tabs.sidequests)
	check(hud.social_side_rows[0].id=="lin_shared_tea" and hud.social_pager.text.contains("8项"),"eight real sidequests in notebook")
	click(hud.social_side_rows[0].button)
	check(hud.modal=="sidequest" and not hud.side_interactive and hud.side_buttons.confirm.disabled,"global notebook read-only, cannot cross-location advance")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	key(KEY_ESCAPE)
	await get_tree().process_frame
	key(KEY_M)
	await get_tree().process_frame
	check(hud.route_nodes.size()==9 and hud.route_links.size()==8,"M nine maps eight true routes")
	click(hud.route_nodes.tea_hills.button)
	check(hud.route_labels.path.text.contains("村庄") and hud.route_labels.path.text.contains("茶山") and hud.route_labels.feature.text.contains("野茶"),"new tea route and actual resources")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await route_go(main,Vector2(618,96))
	check(Game.current_map=="village","actual E village")
	hud=main.hud
	await npc_go(main,"lin")
	check(hud.modal=="npc" and hud.npc_current=="lin" and hud.npc_schedule_label.text.contains("村庄"),"actual moving Lin E personality and schedule")
	click(hud.npc_side_button)
	check(hud.modal=="sidequest" and hud.side_interactive and not hud.side_buttons.confirm.disabled,"actual NPC sidequest step1 eligible")
	click(hud.side_buttons.confirm)
	check(Game.sidequest_status("lin_shared_tea").step==1 and hud.side_buttons.confirm.disabled,"step1 committed; next discovery requirement blocks")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(hud.modal=="npc","Esc actual sidequest returns NPC")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await route_go(main,Vector2(110,180))
	check(hud.modal=="shop" and hud.npc_current.is_empty(),"permanent village merchant E independent of moving Lin")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(hud.modal.is_empty(),"permanent shop Esc returns world not NPC")
	await route_go(main,Vector2(610,-85))
	check(Game.current_map=="tea_hills","real north road E enters tea hills")
	if Game.current_map!="tea_hills":get_tree().quit(1);return
	hud=main.hud
	check(hud.region_hint.visible and hud.map_button.text.contains("茶山"),"new map HUD hint")
	await route_go(main,Vector2(125,111))
	check(Game.sidequest_status("lin_shared_tea").current.requirement_lines.size()>0 and Game.region_discoveries("tea_hills")[0].discovered,"actual scenic discovery")
	await route_go(main,Vector2(205,237))
	var tea:int=Game.item_count("wild_tea")
	check(tea>=2 and Game.region_nodes("tea_hills")[0].gathered,"actual E wild tea collection")
	await route_go(main,Vector2(205,237))
	check(Game.item_count("wild_tea")==tea,"same day repeat gather rejected")
	await npc_go(main,"tea_master")
	check(hud.modal=="npc" and hud.npc_current=="tea_master","actual new tea master E")
	click(hud.npc_side_button)
	check(hud.modal=="sidequest" and hud.side_interactive and not hud.side_buttons.confirm.disabled,"tea master actual sidequest interaction")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await route_go(main,Vector2(320,530))
	check(Game.current_map=="village","tea hills actual return E")
	hud=main.hud
	await npc_go(main,"lin")
	click(hud.npc_side_button)
	check(not hud.side_buttons.confirm.disabled,"tea discovery and gathered inventory make step2 ready")
	var coins:int=Game.coins
	click(hud.side_buttons.confirm)
	check(Game.sidequest_status("lin_shared_tea").step==2 and Game.item_count("wild_tea")==tea-1 and Game.coins==coins+5,"step2 actual consumes and pays")
	check(hud.side_choice_buttons.neighbors.button.disabled==false and hud.side_buttons.confirm.disabled,"branch selection required")
	var seeds:int=Game.item_count("radish_seed")
	click(hud.side_choice_buttons.neighbors.button)
	check(Game.sidequest_status("lin_shared_tea").step==2 and Game.item_count("radish_seed")==seeds and not hud.side_buttons.confirm.disabled,"branch select alone no debit/reward")
	click(hud.side_buttons.confirm)
	var q:Dictionary=Game.sidequest_status("lin_shared_tea")
	check(q.complete and Game.item_count("radish_seed")==seeds+3 and Game.item_count("wild_tea")==tea-2 and q.history.back().choice_id=="neighbors","complete actual natural sidequest selected durable branch")
	click(hud.side_buttons.confirm)
	check(Game.item_count("radish_seed")==seeds+3 and hud.side_labels.history.text.contains("送给邻里尝鲜"),"completed choice visible no duplicate reward")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	key(KEY_ESCAPE)
	await get_tree().process_frame
	key(KEY_L)
	await get_tree().process_frame
	click(hud.social_tabs.sidequests)
	check(hud.social_side_rows[0].detail.text.contains("已完成"),"notebook records completed sidequest")
	click(hud.social_side_rows[0].button)
	check(hud.side_buttons.confirm.disabled and hud.side_labels.history.text.contains("送给邻里尝鲜"),"read-only durable choice recap")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	key(KEY_ESCAPE)
	await get_tree().process_frame
	var before:Dictionary=Game.npc_schedule("lin")
	Game.advance_minutes(400)
	await get_tree().process_frame
	var after:Dictionary=Game.npc_schedule("lin")
	check(before.position!=after.position or before.status!=after.status,"actual game clock changes resident routine")
	key(KEY_L)
	await get_tree().process_frame
	check(hud.social_rows.lin.body.text.contains(str(after.status)),"L schedule reads live core routine")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await route_go(main,Vector2(625,237))
	check(Game.current_map=="forest","village E forest")
	await route_go(main,Vector2(805,469))
	check(Game.current_map=="creek_valley","forest E creek valley")
	if Game.current_map!="creek_valley":get_tree().quit(1);return
	hud=main.hud
	await route_go(main,Vector2(166,475))
	check(Game.item_count("river_reed")>=2,"actual creek reed gather")
	await route_go(main,Vector2(482,311))
	var found:bool=false
	for d in Game.region_discoveries("creek_valley"):
		if str(d.id)=="creek_bridge":found=bool(d.discovered)
	check(found,"actual creek bridge discovery")
	await npc_go(main,"boatman")
	check(hud.modal=="npc" and hud.npc_current=="boatman","new boatman actual E")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	key(KEY_G)
	await get_tree().process_frame
	click(hud.progress_tabs.upgrade)
	check(hud.progress_rows.size()==2 and hud.progress_rows[0].button.disabled and hud.progress_rows[1].button.disabled,"upgrades actual home/day location locks")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await route_go(main,Vector2(320,530))
	check(Game.current_map=="forest","creek actual return E")
	# Explicit legacy upgrade materials fixture; the preceding natural story had
	# no injection and completed all steps through in-game E/click.
	main.start_new(false,true)
	await get_tree().process_frame
	hud=main.hud
	Game.day=5
	for row in Game.homestead_catalog():
		for id in row.materials:Game.add_item(str(id),int(row.materials[id]))
	Game.changed.emit()
	key(KEY_G)
	await get_tree().process_frame
	click(hud.progress_tabs.upgrade)
	check(not hud.progress_rows[0].button.disabled and not hud.progress_rows[1].button.disabled,"valid materials/day unlock actual upgrades")
	var cost:int=int(Game.homestead_catalog()[0].cost_coins)
	coins=Game.coins
	click(hud.progress_rows[0].button)
	check(Game.homestead_catalog()[0].current_level==1 and coins-Game.coins==cost,"actual tool investment deducts real balance")
	click(hud.progress_rows[1].button)
	check(Game.water_capacity()==9 and hud.slot_counts[2].text.contains("/9"),"reservoir actual capacity propagates hotbar")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(not Game.world_frozen,"all new panels Esc unfreezes")
	print("HUD_V13 passes=%d failures=%d" % [passes,failures])
	await Soundscape.shutdown_audio()
	get_tree().quit(0 if failures==0 else 1)
