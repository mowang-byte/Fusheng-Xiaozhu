extends Node
## V1.1 true survival entry and actual keyboard/pointer progression UI.
## Time advance invokes production game clock, no injected inventory.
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

func _ready()->void:
	var main=load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	var start:Button=button_text(main,"新游戏")
	check(start!=null,"title exposes new game")
	if start==null:get_tree().quit(1);return
	click(start)
	await get_tree().process_frame
	var enter:Button=button_text(main,"入院")
	check(enter!=null,"new game optional prologue")
	if enter==null:get_tree().quit(1);return
	click(enter)
	await get_tree().process_frame
	await get_tree().process_frame
	var hud=main.hud
	var s:Dictionary=Game.progression_status()
	check(not s.legacy and Game.day==1 and Game.coins==8 and Game.item_count("cabbage_seed")==2,"true survival start no rich fixture")
	check(hud.modal.is_empty() and not Game.world_frozen and hud.task_toggle.text.contains("求生"),"optional compact progression hint")
	check(hud._next_step_info().title.contains("井边"),"next goal actual drinking")
	key(KEY_G)
	await get_tree().process_frame
	check(hud.modal=="progression" and Game.world_frozen and hud.progress_rows.size()==3 and hud.progress_filter=="当前","G opens current three actionable goals")
	check(hud.progress_rows[0].id=="water" and hud.progress_rows[0].claim.disabled,"initial water objective unavailable")
	click(hud.progress_buttons.filter_next)
	check(hud.progress_filter=="全部" and hud.progress_labels.pager.text.contains("10页"),"all 30 goals paginated three per page")
	click(hud.progress_buttons.next)
	check(hud.progress_index==1 and hud.progress_rows[0].id=="plant","second page actual click")
	var wheel:=InputEventMouseButton.new()
	wheel.button_index=MOUSE_BUTTON_WHEEL_UP
	wheel.pressed=true
	wheel.position=Vector2(320,180)
	get_viewport().push_input(wheel,true)
	await get_tree().process_frame
	check(hud.progress_index==0,"actual wheel scroll changes objective page")
	click(hud.progress_buttons.filter_next)
	check(hud.progress_filter=="生存","track grouping actual button")
	click(hud.progress_tabs.repair)
	check(hud.progress_buttons.repair.disabled and hud.progress_labels.reason.text.contains("第2日"),"repair day lock and materials visible")
	check(hud.progress_buttons.meal.disabled and hud.progress_labels.meal_reason.text.contains("25"),"emergency food threshold")
	click(hud.progress_tabs.unlocks)
	check(hud.progress_rows.size()==3 and hud.progress_rows[0].detail.text.contains("第4日") and hud.progress_rows[1].detail.text.contains("第7日") and hud.progress_rows[2].detail.text.contains("第12日"),"all three genuine unlock gates")
	key(KEY_B)
	await get_tree().process_frame
	check(hud.modal=="progression","inventory input cannot replace frozen progression")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(hud.modal.is_empty() and not Game.world_frozen,"Esc restores gameplay")
	main.world.player.position=Vector2(435,235)
	key(KEY_F)
	await get_tree().process_frame
	check(Game.thirst==100,"true well F drinking")
	key(KEY_G)
	await get_tree().process_frame
	check(hud.progress_rows[0].id=="water" and not hud.progress_rows[0].claim.disabled,"water achievement actual claim enabled")
	click(hud.progress_buttons.filter_next)
	var before:int=Game.coins
	click(hud.progress_rows[0].claim)
	check(Game.coins==before+2 and hud.progress_rows[0].claim.disabled and hud.progress_rows[0].claim.text=="已领取","water reward actual once")
	click(hud.progress_rows[0].claim)
	check(Game.coins==before+2,"duplicate claim refused")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,Vector2(274,134))
	await go(main,Vector2(252,300))
	await go(main,Vector2(592,257))
	check(Game.item_count("wood")>=2 and Game.item_count("berry")>=1 and Game.item_count("stone")>=1,"actual resource gathering via E")
	key(KEY_B)
	await get_tree().process_frame
	check(hud.modal=="bag" and hud.inventory_capacity.text.contains("/24"),"new bag capacity feedback")
	click(hud.inventory_buttons[slot_of("berry")])
	var food:int=Game.hunger
	click(hud.inventory_use)
	check(Game.hunger>food and Game.progression_status().objectives[2].met,"actual food consumption goal")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	# Near the tilled field, real mouse and tool selection through camera transform.
	main.world.player.position=Vector2(48,183)
	await get_tree().process_frame
	await get_tree().process_frame
	key(KEY_4)
	world_click(main.world,Vector2(48,208))
	await get_tree().process_frame
	main.world.player.position=Vector2(80,183)
	await get_tree().process_frame
	world_click(main.world,Vector2(80,208))
	await get_tree().process_frame
	check(Game.progression_status().objectives[3].met,"real two seed plant objective through tool mouse")
	# Real well fill/field watering and door sleep to next day.
	await go(main,Vector2(435,235))
	check(Game.water==6,"real E fill can")
	main.world.player.position=Vector2(48,183)
	await get_tree().process_frame
	key(KEY_3)
	world_click(main.world,Vector2(48,208))
	await get_tree().process_frame
	check(bool(Game.fields[0].watered),"real watering with mouse")
	await go(main,Vector2(130,174))
	var sleep:=button_text(hud.overlay,"安心休息")
	check(hud.modal=="sleep" and sleep!=null,"actual door sleep UI")
	if sleep!=null:click(sleep)
	await get_tree().process_frame
	check(Game.day==2,"real sleep advances day2")
	await go(main,Vector2(274,134))
	await go(main,Vector2(592,257))
	await go(main,Vector2(252,156))
	check(hud.modal=="progression","real repair post E")
	if hud.modal!="progression":get_tree().quit(1);return
	click(hud.progress_tabs.repair)
	check(not hud.progress_buttons.repair.disabled,"gathered resources + day2 enables repair")
	var wood:int=Game.item_count("wood")
	click(hud.progress_buttons.repair)
	check(int(Game.progression_status().home_level)==1 and Game.item_count("wood")==wood-3 and hud.progress_labels.home.text.contains("遮风"),"actual repair deducts and raises house level")
	check(hud.progress_buttons.repair.disabled and hud.progress_labels.reason.text.contains("第4日"),"next repair stays locked by day")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	while Game.hunger>25 and Game.minute<1320:
		Game.advance_minutes(60)
	await get_tree().process_frame
	key(KEY_G)
	await get_tree().process_frame
	click(hud.progress_tabs.repair)
	var hunger:int=Game.hunger
	check(hunger<=25 and not hud.progress_buttons.meal.disabled,"actual game-clock hunger enables emergency meal")
	click(hud.progress_buttons.meal)
	check(Game.hunger==hunger+30 and hud.progress_buttons.meal.disabled,"emergency meal actual and once/day")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	key(KEY_F1)
	await get_tree().process_frame
	check(hud.modal=="help" and hud.help_labels.title.text.length()>0,"help uses live progression")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(not Game.world_frozen,"all modal lifecycle unfreezes")
	await go(main,Vector2(305,301))
	check(Game.current_map=="yard","real E yard route")
	hud=main.hud
	key(KEY_K)
	await get_tree().process_frame
	check(hud.modal=="build" and hud.build_confirm.disabled and hud.build_reason.text.contains("第4日"),"locked build menu displays real day gate")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,Vector2(80,299))
	await go(main,Vector2(618,123))
	await go(main,Vector2(318,151))
	check(Game.current_map=="shop","real E shop route")
	hud=main.hud
	await go(main,Vector2(214,184))
	check(hud.modal=="business" and hud.business_open_button.disabled and hud.business_reason.text.contains("第7日"),"locked shop displays actual day gate")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,Vector2(80,299))
	await go(main,Vector2(602,237))
	await go(main,Vector2(514,253))
	check(Game.current_map=="estate","real E estate route")
	hud=main.hud
	await go(main,Vector2(320,177))
	check(hud.modal=="estate" and hud.estate_buttons.upgrade.disabled and hud.estate_labels.cost.text.contains("第12日"),"locked estate displays actual day gate")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	print("HUD_V11 passes=%d failures=%d" % [passes,failures])
	await Soundscape.shutdown_audio()
	get_tree().quit(0 if failures==0 else 1)
