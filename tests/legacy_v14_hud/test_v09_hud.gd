extends Node
## V0.9 actual UI input chain. Fixture inventory and time only; progression
## always through real trade, quests, story, estate, encounters.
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

func _ready()->void:
	var main=load("res://scenes/main.tscn").instantiate()
	add_child(main)
	main.start_new(false,true)
	await get_tree().process_frame
	var hud=main.hud
	key(KEY_N)
	await get_tree().process_frame
	check(hud.modal=="story_journal" and Game.world_frozen and hud.story_rows.size()==3,"N story journal global read-only")
	click(hud.story_tabs.encounters)
	check(hud.story_rows.size()==3 and hud.story_labels.summary.text.contains("0 / 3"),"journal encounter tab three entries")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(not Game.world_frozen,"N journal Escape unfreezes")
	Game.add_item("cabbage",1)
	await go(main,Vector2(214,184))
	check(hud.modal=="trade","actual home E trade")
	click(hud.trade_button)
	check(Game.first_sale_rewarded,"first sale through real HUD")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,Vector2(618,123))
	check(Game.current_map=="village","home E village")
	hud=main.hud
	await go(main,main.world.npc_nodes["storyteller"].position)
	check(hud.modal=="story" and hud.story_choice_buttons.size()==2 and hud.story_confirm.disabled,"storyteller E with unmet conditions")
	if hud.modal!="story":get_tree().quit(1);return
	check(hud.story_choice_buttons.root_farmer.disabled,"no resident relation blocks story")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,main.world.npc_nodes["lu"].position)
	Game.add_item("wood",3)
	Game.add_item("stone",2)
	check(hud.modal=="npc" and hud.npc_current=="lu","actual resident dialogue")
	click(hud.npc_quest_button)
	click(hud.npc_quest_button)
	check(Game.quest_states.q_lu_wood=="complete","real quest accepted and completed")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,main.world.npc_nodes["storyteller"].position)
	check(not hud.story_choice_buttons.root_farmer.disabled,"first sale plus dialogue unlock chapter1")
	var coins:int=Game.coins
	click(hud.story_choice_buttons.explore_road)
	check(Game.story.chapter==0 and Game.coins==coins and not hud.story_confirm.disabled,"highlight branch without granting reward")
	click(hud.story_choice_buttons.root_farmer)
	var seeds:int=Game.item_count("cabbage_seed")
	click(hud.story_confirm)
	check(Game.story.chapter==1 and Game.coins==coins+20 and Game.item_count("cabbage_seed")==seeds+3 and hud.story_confirm.disabled,"chapter1 selected and confirmed exactly once")
	click(hud.story_confirm)
	check(Game.story.chapter==1 and Game.coins==coins+20,"duplicate click gives no reward")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,main.world.npc_nodes["storyteller"].position)
	check(hud.story_choice_buttons.neighbors.disabled,"chapter2 lacks store or relation10")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,Vector2(318,151))
	check(Game.current_map=="shop","village E shop")
	hud=main.hud
	await go(main,Vector2(214,184))
	click(hud.business_open_button)
	check(Game.business.owned,"actual purchase shop")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,Vector2(80,299))
	hud=main.hud
	await go(main,main.world.npc_nodes["storyteller"].position)
	check(hud.modal=="story" and not hud.story_choice_buttons.neighbors.disabled,"chapter2 unlocked by real quest+shop")
	var relation:int=Game.npc_relations.lin
	click(hud.story_choice_buttons.neighbors)
	click(hud.story_confirm)
	check(Game.story.chapter==2 and Game.npc_relations.lin==relation+3,"chapter2 confirms real all relation reward")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,main.world.npc_nodes["storyteller"].position)
	check(hud.modal=="story" and hud.story_choice_buttons.repair_ferry.disabled and hud.story_labels.requirements.text.contains("古渡祠"),"wrong location rejects chapter3 and gives destination")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,Vector2(602,237))
	check(Game.current_map=="forest","village E forest")
	await go(main,Vector2(514,253))
	check(Game.current_map=="estate","forest E estate")
	hud=main.hud
	Game.add_item("wood",5)
	Game.add_item("stone",4)
	await go(main,Vector2(320,177))
	click(hud.estate_buttons.upgrade)
	check(Game.estate.level==1,"actual estate purchase")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,Vector2(555,315))
	check(Game.current_map=="shrine" and Game.story.visited_shrine,"estate E shrine visited")
	if Game.current_map!="shrine" or not is_instance_valid(main.hud):get_tree().quit(1);return
	hud=main.hud
	check(hud.shrine_hint.visible and hud.map_button.text.contains("古渡祠"),"shrine HUD hints")
	await go(main,Vector2(320,177))
	check(hud.modal=="story" and not hud.story_choice_buttons.protect_mountains.disabled,"chapter3 at actual stone after estate")
	var herbs:int=Game.item_count("herb")
	click(hud.story_choice_buttons.protect_mountains)
	click(hud.story_confirm)
	check(Game.story.chapter==3 and Game.item_count("herb")==herbs+3 and hud.story_confirm.disabled,"chapter3 alternate ending real reward")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	key(KEY_N)
	await get_tree().process_frame
	check(hud.story_labels.summary.text.contains("3 / 3") and hud.story_rows.shrine.line.text.contains("守护山川"),"completed choices in read-only diary")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	Game.minute=780
	Game.changed.emit()
	await go(main,Vector2(145,179))
	check(hud.modal=="encounter" and hud.encounter_confirm.disabled and hud.story_labels.reason.text.contains("时段"),"spring E at wrong time cannot claim")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	Game.minute=480
	Game.stamina=70
	Game.thirst=50
	Game.changed.emit()
	await go(main,Vector2(145,179))
	check(hud.modal=="encounter" and not hud.encounter_confirm.disabled,"spring E during morning unlock")
	click(hud.encounter_confirm)
	check(Game.thirst==70 and Game.stamina==90 and hud.encounter_confirm.disabled,"spring rewards and disables")
	click(hud.encounter_confirm)
	check(Game.thirst==70 and Game.stamina==90,"spring no duplicate")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	Game.minute=780
	Game.changed.emit()
	await go(main,Vector2(478,179))
	check(hud.modal=="encounter" and not hud.encounter_confirm.disabled,"letter E afternoon")
	coins=Game.coins
	click(hud.encounter_confirm)
	check(Game.coins==coins+25 and hud.encounter_confirm.disabled,"letter reward once")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	Game.minute=1140
	Game.changed.emit()
	await get_tree().process_frame
	await go(main,Vector2(490,276))
	check(hud.modal=="encounter" and not hud.encounter_confirm.disabled,"traveler E evening")
	var buns:int=Game.item_count("bun")
	var spirit:int=Game.item_count("spirit_herb")
	click(hud.encounter_confirm)
	check(Game.item_count("bun")==buns-1 and Game.item_count("spirit_herb")==spirit+1 and hud.encounter_confirm.disabled,"traveler consumes bun and receives herb")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	key(KEY_N)
	await get_tree().process_frame
	click(hud.story_tabs.encounters)
	check(hud.story_labels.summary.text.contains("3 / 3"),"all three encounters recorded in journal")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,Vector2(80,315))
	check(Game.current_map=="estate" and not Game.world_frozen,"return from shrine clean modal lifecycle")
	print("HUD_V09 passes=%d failures=%d" % [passes,failures])
	get_tree().quit(0 if failures==0 else 1)
