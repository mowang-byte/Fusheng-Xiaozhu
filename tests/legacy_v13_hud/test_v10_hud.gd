extends Node
## Actual Main / World E, M, F1 keyboard and pointer input. Navigation
## only, no virtual teleport or automatic task advancement.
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
	check(hud.modal.is_empty() and not Game.world_frozen,"new game no forced tutorial")
	check(hud.task_body.text.contains("成熟") and hud._next_step_info().title.contains("采收"),"initial guidance prioritizes existing mature crop")
	key(KEY_F1)
	await get_tree().process_frame
	check(hud.modal=="help" and hud.help_tab=="start" and Game.world_frozen,"real F1 opens optional guide and freezes")
	check(hud.help_labels.title.text.contains("采收") and hud.help_labels.body.text.contains("成熟"),"guide uses natural game state")
	key(KEY_M)
	await get_tree().process_frame
	check(hud.modal=="help","M cannot replace active help")
	click(hud.help_tabs.keys)
	check(hud.help_tab=="keys","keys tab actual click")
	click(hud.help_tabs.explore)
	check(hud.help_tab=="explore","all seven gameplay tips tab")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(hud.modal.is_empty() and not Game.world_frozen,"Esc closes help")
	key(KEY_M)
	await get_tree().process_frame
	check(hud.modal=="world_map" and hud.route_nodes.size()==9 and hud.route_links.size()==8 and Game.world_frozen,"M real map nine nodes eight real links")
	check(hud.route_nodes.home.marker.text.contains("当前"),"current marker home")
	var travel_path:Array[String]=hud._route_path("home","shrine")
	check(travel_path==["home","village","forest","estate","shrine"],"exact core route home to ancient ferry")
	click(hud.route_nodes.shrine.button)
	check(hud.route_selected=="shrine" and hud.route_labels.path.text.contains("村庄") and hud.route_labels.direction.text.contains("右上"),"click destination gives actual first road")
	check(Game.current_map=="home","destination click never teleports")
	click(hud.route_nodes.yard.button)
	check(hud.route_labels.direction.text.contains("南侧") and hud._route_path("home","yard").size()==2,"yard direct route")
	key(KEY_F1)
	await get_tree().process_frame
	check(hud.modal=="world_map","F1 cannot replace map")
	key(KEY_M)
	await get_tree().process_frame
	check(hud.modal.is_empty() and not Game.world_frozen,"M toggles map closed")
	# Actual harvest and transaction, not directly changing task flags.
	await go(main,Vector2(48,208))
	check(Game.item_count("cabbage")>0 and hud._next_step_info().title.contains("货箱"),"real harvest advances guide to trade")
	await go(main,Vector2(214,184))
	check(hud.modal=="trade","E trade")
	click(hud.trade_button)
	check(Game.first_sale_rewarded and hud._next_step_info().title.contains("结识"),"real first sale advances guide to resident")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,Vector2(618,123))
	check(Game.current_map=="village","actual E route village")
	hud=main.hud
	click(hud.route_button)
	await get_tree().process_frame
	check(hud.modal=="world_map" and hud.route_nodes.village.marker.text.contains("当前"),"real map button and current marker rebuild after travel")
	click(hud.route_nodes.shop.button)
	check(hud.route_labels.direction.text.contains("中央北侧") and hud.route_labels.path.text.contains("商铺"),"real shop adjacency and landmark")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,main.world.npc_nodes["lu"].position)
	check(hud.modal=="npc" and hud._next_step_info().title.contains("说书人"),"real resident conversation advances guidance")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	click(hud.help_button)
	await get_tree().process_frame
	check(hud.modal=="help" and hud.help_labels.body.text.contains("选择"),"actual help button dynamic story next step")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,main.world.npc_nodes["storyteller"].position)
	check(hud.modal=="story","actual E storyteller")
	click(hud.story_choice_buttons.root_farmer)
	click(hud.story_confirm)
	check(Game.story.chapter==1 and hud._next_step_info().title.contains("委托"),"real chapter one advances guide to NPC quest")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	key(KEY_N)
	await get_tree().process_frame
	check(hud.modal=="story_journal","old N preserved")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	key(KEY_J)
	await get_tree().process_frame
	check(hud.modal=="journal","old J preserved")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	key(KEY_L)
	await get_tree().process_frame
	check(hud.modal=="social","old L preserved")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	key(KEY_B)
	await get_tree().process_frame
	check(hud.modal=="bag","old B preserved")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(not Game.world_frozen,"all modal closing frees time")
	print("HUD_V10 passes=%d failures=%d" % [passes,failures])
	get_tree().quit(0 if failures==0 else 1)
