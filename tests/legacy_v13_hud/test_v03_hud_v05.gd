# V0.3 UI regression unchanged except V0.5 shop counts expand to eight.
extends Node
## Actual Main, World keyboard interactions, and GUI mouse coordinates.
var failures:=0
var passes:=0
func check(condition: bool, name: String) -> void:
	print("PASS " if condition else "FAIL ", name)
	if condition: passes+=1
	else: failures+=1

func key(code: int) -> void:
	var event:=InputEventKey.new()
	event.keycode=code
	event.physical_keycode=code
	event.pressed=true
	get_viewport().push_input(event,true)

func click_point(point: Vector2) -> void:
	var motion:=InputEventMouseMotion.new()
	motion.position=point
	motion.global_position=point
	get_viewport().push_input(motion,true)
	for down in [true,false]:
		var event:=InputEventMouseButton.new()
		event.position=point
		event.global_position=point
		event.button_index=MOUSE_BUTTON_LEFT
		event.pressed=down
		get_viewport().push_input(event,true)

func click(control: Control) -> void:
	click_point(control.get_global_rect().get_center())

func find_button(node: Node, word: String) -> Button:
	for child in node.get_children():
		if child is Button and child.text==word:
			return child
		var match_btn:=find_button(child,word)
		if match_btn:
			return match_btn
	return null

func _ready() -> void:
	var main=load("res://scenes/main.tscn").instantiate()
	add_child(main)
	main.start_new(false,true)
	await get_tree().process_frame
	var hud=main.hud
	key(KEY_J)
	await get_tree().process_frame
	check(hud.modal=="journal" and Game.world_frozen and hud.journal_labels.size()==3,"J home journal opens three quests")
	check(hud.journal_first_sale.text.contains("第一笔买卖"),"journal includes original goal")
	var tick:int=Game.minute
	Game.advance_minutes(10)
	check(Game.minute==tick,"journal freezes clock")
	key(KEY_J)
	await get_tree().process_frame
	check(not Game.world_frozen and hud.modal.is_empty(),"J closes journal")
	main.world.player.position=Vector2(618,123)
	key(KEY_E)
	await get_tree().process_frame
	await get_tree().process_frame
	check(Game.current_map=="village","E travels actual home gate to village")
	if Game.current_map!="village":
		get_tree().quit(1)
		return
	hud=main.hud
	check(hud.map_button.text.contains("村庄"),"new HUD shows village location")
	main.world.player.position=main.world.npc_nodes["lin"].position
	key(KEY_E)
	await get_tree().process_frame
	check(hud.modal=="npc" and hud.npc_current=="lin" and Game.world_frozen and Game.npc_relations.lin==1,"E speaks to 林婶 and freezes")
	if hud.modal!="npc":
		get_tree().quit(1)
		return
	check(hud.npc_gift_button.disabled,"missing liked gift disabled")
	Game.add_item("cabbage",2)
	click(hud.npc_gift_button)
	check(Game.npc_relations.lin==5 and Game.item_count("cabbage")==1 and hud.npc_gift_button.disabled,"click gift consumes one cabbage and daily limit")
	click(hud.npc_gift_button)
	check(Game.npc_relations.lin==5 and Game.item_count("cabbage")==1,"repeat gift causes no loss")
	click(hud.npc_quest_button)
	check(Game.quest_states.q_lin_meal=="active" and hud.npc_quest_button.disabled,"accept quest and insufficient materials")
	Game.add_item("grilled_fish",1)
	click(hud.npc_quest_button)
	check(Game.quest_states.q_lin_meal=="complete" and Game.coins==398 and Game.npc_relations.lin==10 and Game.item_count("grilled_fish")==0,"submit meal reward once")
	click(hud.npc_quest_button)
	check(Game.coins==398,"completed quest button no duplicate reward")
	click(hud.npc_shop_button)
	await get_tree().process_frame
	check(hud.modal=="shop" and Game.world_frozen and hud.shop_choices.size()==13,"merchant opens purchase list")
	var plus:=find_button(hud.overlay,"＋")
	click(plus)
	check(hud.shop_qty==2 and hud.shop_confirm.text.contains("8"),"shop quantity and total cost")
	click(hud.shop_confirm)
	check(Game.item_count("cabbage_seed")==7 and Game.coins==390,"real shop buy 2 seeds")
	click(hud.shop_sell_button)
	await get_tree().process_frame
	check(not hud.shop_buying and hud.shop_choices.size()==26,"sell page displays twenty-six items (V1.3 expansion)")
	click(find_button(hud.overlay,"＋"))
	check(hud.shop_confirm.disabled and hud.shop_reason.text.contains("库存"),"sell exceeds held quantity blocked")
	click(hud.shop_confirm)
	check(Game.item_count("cabbage")==1 and Game.coins==390,"disabled sell no loss")
	click(find_button(hud.overlay,"－"))
	click(hud.shop_confirm)
	check(Game.item_count("cabbage")==0 and Game.coins==422 and Game.first_sale_rewarded,"merchant sell cabbage includes first sale reward")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(hud.modal=="npc" and Game.world_frozen and Game.npc_relations.lin==10,"Esc shop returns NPC without unfreezing or re-talking")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(hud.modal.is_empty() and not Game.world_frozen,"Esc NPC back to world")
	main.world.player.position=main.world.npc_nodes["lu"].position
	key(KEY_E)
	await get_tree().process_frame
	check(hud.npc_current=="lu" and hud.modal=="npc" and Game.npc_relations.lu==1,"E interacts with 陆木匠")
	click(hud.npc_gift_button)
	check(Game.npc_relations.lu==5,"wood gift raises affection")
	click(hud.npc_quest_button)
	Game.add_item("wood",1)
	Game.add_item("stone",2)
	click(hud.npc_quest_button)
	check(Game.quest_states.q_lu_wood=="complete" and Game.coins==446,"carpenter quest consumes materials and awards 24")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	main.world.player.position=main.world.npc_nodes["yue"].position
	key(KEY_E)
	await get_tree().process_frame
	check(hud.npc_current=="yue" and hud.modal=="npc" and Game.npc_relations.yue==1,"E interacts with 阿月")
	Game.add_item("herb",3)
	click(hud.npc_gift_button)
	click(hud.npc_quest_button)
	click(hud.npc_quest_button)
	check(Game.quest_states.q_yue_herb=="complete" and Game.coins==466 and Game.item_count("herb")==0,"herbalist gift and quest completed")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	key(KEY_J)
	await get_tree().process_frame
	check(hud.modal=="journal" and hud.journal_labels.all(func(l): return l.text.contains("已完成")) and hud.journal_first_sale.text.contains("已完成"),"J village journal reflects all persistent quests")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	main.world.player.position=Vector2(80,299)
	key(KEY_E)
	await get_tree().process_frame
	await get_tree().process_frame
	check(Game.current_map=="home" and main.hud.map_button.text.contains("小院"),"E village gate returns home and rebuilds HUD")
	print("HUD_V03 passes=",passes," failures=",failures)
	get_tree().quit(1 if failures else 0)
