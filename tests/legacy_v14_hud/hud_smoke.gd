extends Node
## Isolated scene test for UI navigation and Game integration.
var failures := 0
func check(condition: bool, name: String) -> void:
	print("PASS " if condition else "FAIL ", name)
	if not condition:
		failures += 1

func key_press(code: int) -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.physical_keycode = code
	key.pressed = true
	get_viewport().push_input(key)
func _ready() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	main.start_new(true,true)
	await get_tree().process_frame
	var hud = main.hud
	check(hud.slot_buttons.size() == 8, "eight shortcut slots")
	check(Game.coins == 368 and hud.coins_label.text == "368", "initial HUD currency")
	check(hud.clock_label.text == Game.get_time_text(), "HUD clock")
	key_press(KEY_3)
	check(Game.selected_slot == 2, "number shortcut changes slot")
	key_press(KEY_B)
	check(hud.modal == "bag" and Game.world_frozen and hud.inventory_buttons.size() == 24, "backpack 24 slots and modal freeze")
	var minute = Game.minute
	Game.advance_minutes(10)
	check(Game.minute == minute, "clock cannot advance in backpack")
	check(not Game.fill_water(), "world action blocked in backpack")
	key_press(KEY_B)
	await get_tree().process_frame
	check(not Game.world_frozen and hud.modal.is_empty(), "backpack closes and unfreezes")
	Game.add_item("cabbage",1)
	main.world.request_trade.emit()
	check(hud.modal == "trade" and Game.world_frozen, "world trade signal freezes HUD")
	check(hud.trade_button.text.contains("12"), "trade shows price")
	hud._confirm_trade()
	check(Game.coins == 400, "sale plus first reward UI")
	hud._choose_trade("cabbage_seed",true)
	hud._confirm_trade()
	check(Game.coins == 396, "buy seed UI")
	hud.close_modal()
	await get_tree().process_frame
	main.world.request_sleep.emit()
	check(hud.modal == "sleep" and Game.world_frozen, "world sleep signal")
	hud.close_modal()
	await get_tree().process_frame
	check(Game.day == 3 and not Game.world_frozen, "sleep cancel preserves day")
	key_press(KEY_ESCAPE)
	check(Game.world_frozen, "pause freezes world")
	key_press(KEY_ESCAPE)
	check(not Game.world_frozen, "pause closes")
	print("HUD_SMOKE failures=",failures)
	get_tree().quit(1 if failures else 0)
