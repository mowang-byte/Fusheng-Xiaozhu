# V0.2 UI regression retained; intentional six-recipe V0.4 expansion only.
extends Node
## Tests the real Main scene through World keys and UI mouse events.
var failures := 0
var passes := 0

func check(condition: bool, name: String) -> void:
	print("PASS " if condition else "FAIL ", name)
	if condition: passes += 1
	else: failures += 1

func key(code: int) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	get_viewport().push_input(event, true)

func click(control: Control) -> void:
	var point: Vector2 = control.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = point
	motion.global_position = point
	get_viewport().push_input(motion, true)
	for down in [true,false]:
		var event := InputEventMouseButton.new()
		event.position = point
		event.global_position = point
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		get_viewport().push_input(event, true)

func _slot(id: String) -> int:
	for i in range(Game.inventory.size()):
		if str(Game.inventory[i].get("id","")) == id and int(Game.inventory[i].get("count",0))>0:
			return i
	return -1

func _ready() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	main.start_new(false,true)
	await get_tree().process_frame
	var hud = main.hud
	check(hud.thirst_bar.size.x==80.0 and hud.thirst_bar.get_parent().get_node("thirstValue").text=="水分 100", "initial fourth thirst HUD")
	Game.thirst=60
	Game.changed.emit()
	main.world.player.position=Vector2(435,260)
	key(KEY_F)
	check(Game.thirst==95 and hud.thirst_bar.get_parent().get_node("thirstValue").text=="水分 95", "F near井 updates thirst HUD")
	main.world.player.position=Vector2(307,182)
	key(KEY_E)
	await get_tree().process_frame
	check(hud.modal=="craft" and hud.craft_station=="craft" and hud.craft_choices.size()==6 and Game.world_frozen, "E near工坊 opens six recipes (V0.4 expanded from four) and freezes")
	if hud.modal!="craft":
		get_tree().quit(1)
		return
	check(hud.craft_output.text.contains("柴火") and hud.craft_materials[0].text.contains("持有 3"), "recipe materials and yield displayed")
	var minute: int=Game.minute
	Game.advance_minutes(10)
	check(Game.minute==minute, "time stays frozen in craft panel")
	var wood: int=Game.item_count("wood")
	var stamina: int=Game.stamina
	click(hud.craft_choices[1])
	check(hud.craft_confirm.disabled and hud.craft_reason.text.contains("缺少"), "unavailable recipe disabled and explains reason")
	click(hud.craft_confirm)
	check(Game.item_count("wood")==wood and Game.stamina==stamina, "disabled button causes no loss")
	click(hud.craft_choices[0])
	click(hud.craft_confirm)
	check(Game.item_count("wood")==wood-1 and Game.item_count("firewood")==2 and Game.stamina==stamina-2, "actual mouse confirmation consumes wood creates firewood")
	check(hud.craft_output.text.contains("已有 2"), "craft output refreshes")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(not Game.world_frozen and hud.modal.is_empty(), "Esc closes craft without pause")
	main.world.player.position=Vector2(383,153)
	key(KEY_E)
	await get_tree().process_frame
	check(hud.modal=="craft" and hud.craft_station=="cook" and hud.craft_choices.size()==3 and Game.world_frozen, "E near灶台 opens cook recipes")
	if hud.craft_station!="cook":
		get_tree().quit(1)
		return
	click(hud.craft_confirm)
	check(Game.item_count("fish")==0 and Game.item_count("firewood")==1 and Game.item_count("grilled_fish")==1, "actual mouse cooking confirmation")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	key(KEY_B)
	await get_tree().process_frame
	check(hud.modal=="bag" and Game.world_frozen, "B opens backpack")
	var grilled_slot:=_slot("grilled_fish")
	if grilled_slot<0:
		get_tree().quit(1)
		return
	click(hud.inventory_buttons[grilled_slot])
	check(not hud.inventory_use.disabled and hud.inventory_use.text.contains("烤鱼"), "general use selects cooked fish")
	click(hud.inventory_use)
	check(Game.item_count("grilled_fish")==0 and Game.hunger==100 and Game.stamina==100, "actual backpack use restores attributes")
	for id in ["berry","veggie_soup","berry_dish","herbal_wrap","bun"]:
		if Game.item_count(id)==0: Game.add_item(id,1)
		var old_count: int=Game.item_count(id)
		Game.health=40
		Game.hunger=40
		Game.thirst=40
		Game.stamina=40
		Game.changed.emit()
		click(hud.inventory_buttons[_slot(id)])
		click(hud.inventory_use)
		check(Game.item_count(id)==old_count-1,"backpack consumes "+id)
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(not Game.world_frozen and hud.modal.is_empty(), "Esc closes bag")
	print("HUD_V02 passes=",passes," failures=",failures)
	get_tree().quit(1 if failures else 0)
