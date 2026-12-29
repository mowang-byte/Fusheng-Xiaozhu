extends Node
## Actual Main world E / B / Esc keyboard + GUI mouse coordinates, isolated test save.
var failures:=0
var passes:=0
func check(condition: bool,name: String) -> void:
	print("PASS " if condition else "FAIL ",name)
	if condition: passes+=1
	else: failures+=1

func key(code: int) -> void:
	var event:=InputEventKey.new()
	event.keycode=code
	event.physical_keycode=code
	event.pressed=true
	get_viewport().push_input(event,true)

func click(control: Control) -> void:
	var point: Vector2=control.get_global_rect().get_center()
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

func item_slot(id:String) -> int:
	for i in range(Game.inventory.size()):
		if str(Game.inventory[i].get("id",""))==id and int(Game.inventory[i].get("count",0))>0:
			return i
	return -1

func _ready() -> void:
	var main=load("res://scenes/main.tscn").instantiate()
	add_child(main)
	main.start_new(false,true)
	await get_tree().process_frame
	var hud=main.hud
	main.world.player.position=Vector2(307,182)
	Game.add_item("fiber",4)
	Game.add_item("wild_hide",2)
	key(KEY_E)
	await get_tree().process_frame
	check(hud.modal=="craft" and hud.craft_choices.size()==10 and Game.world_frozen,"E factory opens all ten recipes")
	if hud.craft_choices.size()!=10:
		get_tree().quit(1)
		return
	check(hud.craft_recipes[4].id=="wooden_blade" and hud.craft_recipes[5].id=="woven_vest","new equipment appended with old four recipes intact")
	click(hud.craft_choices[1])
	click(hud.craft_confirm)
	check(Game.item_count("rope")==1 and Game.item_count("fiber")==2,"craft rope via real UI")
	click(hud.craft_choices[4])
	check(hud.craft_output.text.contains("木剑") and hud.craft_materials[0].text.contains("木材") and hud.craft_materials[1].text.contains("草绳"),"wooden blade recipe displays materials and output")
	click(hud.craft_confirm)
	check(Game.item_count("wooden_blade")==1 and Game.item_count("wood")==1 and Game.item_count("rope")==0,"craft wooden blade via UI")
	click(hud.craft_choices[5])
	click(hud.craft_confirm)
	check(Game.item_count("woven_vest")==1 and Game.item_count("wild_hide")==0 and Game.item_count("fiber")==0,"craft woven vest via UI")
	click(hud.craft_confirm)
	check(Game.item_count("woven_vest")==1,"disabled repeated craft no duplicate")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	key(KEY_B)
	await get_tree().process_frame
	check(hud.modal=="bag" and hud.inventory_buttons.size()==24 and Game.world_frozen,"bag opens 24 slots and freezes")
	check(hud.equipment_stats.text.contains("攻击力 7") and hud.equipment_stats.text.contains("防护 0"),"base attack and armor visible")
	click(hud.inventory_buttons[item_slot("wooden_blade")])
	check(hud.inventory_use.text.contains("装备 木剑"),"select weapon offers equip")
	click(hud.inventory_use)
	check(Game.equipment.weapon=="wooden_blade" and Game.attack_power()==15 and Game.item_count("wooden_blade")==1,"weapon equipped without copying/consuming")
	check(hud.equipment_stats.text.contains("攻击力 15") and hud.equipment_labels.weapon.text.contains("木剑"),"equipment view refreshes attack")
	click(hud.equipment_slots.weapon)
	click(hud.inventory_use)
	check(Game.equipment.weapon=="" and Game.attack_power()==7 and Game.item_count("wooden_blade")==1,"equipment slot locates item; unequip retains inventory")
	click(hud.inventory_use)
	click(hud.inventory_buttons[item_slot("woven_vest")])
	click(hud.inventory_use)
	check(Game.equipment.armor=="woven_vest" and Game.armor_bonus()==3 and Game.item_count("woven_vest")==1,"armor equipped without copy")
	check(hud.equipment_stats.text.contains("防护 3"),"armor bonus visible")
	click(hud.equipment_slots.armor)
	click(hud.inventory_use)
	check(Game.equipment.armor=="" and Game.item_count("woven_vest")==1 and Game.armor_bonus()==0,"armor removed inventory preserved")
	click(hud.inventory_use)
	Game.add_item("spirit_herb",1)
	Game.health=80
	Game.changed.emit()
	click(hud.inventory_buttons[item_slot("spirit_herb")])
	check(hud.inventory_use.text.contains("使用 灵草"),"spirit herb consumable")
	click(hud.inventory_use)
	check(Game.item_count("spirit_herb")==0 and Game.health==95,"actual herb use restores 15")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(not Game.world_frozen and hud.modal.is_empty(),"Esc bag unfreezes")
	main.world.player.position=Vector2(618,123)
	key(KEY_E)
	await get_tree().process_frame
	await get_tree().process_frame
	check(Game.current_map=="village","E from home to village")
	main.world.player.position=Vector2(602,237)
	key(KEY_E)
	await get_tree().process_frame
	await get_tree().process_frame
	check(Game.current_map=="forest","E village to forest")
	if Game.current_map=="forest":
		hud=main.hud
		check(hud.map_button.text.contains("林地") and hud.forest_hint.visible and hud.controls_label.text.contains("空格"),"forest mapped HUD shows attack/loot controls")
		key(KEY_B)
		await get_tree().process_frame
		check(hud.modal=="bag" and Game.world_frozen and hud.equipment_stats.text.contains("攻击力 15") and hud.equipment_stats.text.contains("防护 3"),"forest bag retains gear and freezes")
		key(KEY_ESCAPE)
		await get_tree().process_frame
		main.world.player.position=Vector2(80,299)
		key(KEY_E)
		await get_tree().process_frame
		await get_tree().process_frame
		check(Game.current_map=="village" and not main.hud.forest_hint.visible,"E forest return hides forest hint")
	print("HUD_V04 passes=",passes," failures=",failures)
	get_tree().quit(1 if failures else 0)
