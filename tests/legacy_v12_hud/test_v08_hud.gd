extends Node
## Actual Main/World E interactions and GUI pointer events. Inventory fixture
## only supplies materials; all state-changing estate operations use HUD clicks.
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
	await go(main,Vector2(618,123))
	check(Game.current_map=="village","real E from home to village")
	await go(main,Vector2(602,237))
	check(Game.current_map=="forest","real E from village to forest")
	await go(main,Vector2(514,253))
	check(Game.current_map=="estate","real E from forest to estate")
	if Game.current_map!="estate" or not is_instance_valid(main.hud):get_tree().quit(1);return
	var hud=main.hud
	check(hud.map_button.text.contains("山庄") and hud.estate_hint.visible,"estate HUD map and hint")
	await go(main,Vector2(320,177))
	check(hud.modal=="estate" and hud.estate_tab=="overview" and Game.world_frozen,"deed E opens management, frozen")
	if hud.modal!="estate":get_tree().quit(1);return
	check(hud.estate_buttons.upgrade.disabled and hud.estate_buttons.hire.disabled,"unowned and insufficient material disabled")
	var old_pos:Vector2=main.world.player.position
	key(KEY_B)
	key(KEY_E)
	await get_tree().process_frame
	check(hud.modal=="estate" and Game.world_frozen and main.world.player.position==old_pos,"B/E cannot penetrate frozen estate modal")
	var before:int=Game.coins
	click(hud.estate_buttons.upgrade)
	check(Game.coins==before and int(Game.estate.level)==0,"disabled buy unchanged")
	# Large but legal material stash, all actual construction occurs via clicks.
	Game.add_item("wood",35)
	Game.add_item("stone",30)
	Game.add_item("plank",9)
	Game.coins=600
	Game.changed.emit()
	check(not hud.estate_buttons.upgrade.disabled and hud.estate_labels.cost.text.contains("木材"),"real material counts enable purchase")
	click(hud.estate_buttons.upgrade)
	check(int(Game.estate.level)==1 and Game.coins==480,"purchase level 1 deducts 120")
	click(hud.estate_tabs.facilities)
	await get_tree().process_frame
	check(hud.estate_rows.size()==4 and hud.estate_rows.coop.button.disabled and hud.estate_rows.mill.button.disabled,"level 1 locks coop and mill")
	click(hud.estate_rows.farm.button)
	click(hud.estate_rows.lumber.button)
	check(bool(Game.estate.facilities.farm) and bool(Game.estate.facilities.lumber),"farm and lumber real construction")
	click(hud.estate_rows.lumber.button)
	check(not Game.estate.enabled.lumber,"facility disable")
	click(hud.estate_rows.lumber.button)
	check(Game.estate.enabled.lumber,"facility enable")
	click(hud.estate_tabs.overview)
	click(hud.estate_buttons.upgrade)
	click(hud.estate_buttons.upgrade)
	check(Game.estate.level==3 and hud.estate_buttons.upgrade.disabled,"real level 2→3 and max limit")
	click(hud.estate_buttons.hire)
	check(Game.estate.steward and hud.estate_buttons.hire.text.contains("解雇"),"hire steward through real UI")
	click(hud.estate_buttons.hire)
	check(not Game.estate.steward,"dismiss steward actual")
	click(hud.estate_buttons.hire)
	check(Game.estate.steward,"rehire actual")
	click(hud.estate_tabs.facilities)
	click(hud.estate_rows.coop.button)
	click(hud.estate_rows.mill.button)
	check(Game.estate.facilities.size()==4,"all four facilities completed through clicks")
	click(hud.estate_tabs.supplies)
	check(hud.estate_rows.feed.one.disabled,"no feed cannot deposit")
	Game.add_item("feed",5)
	Game.add_item("cabbage_seed",5)
	Game.add_item("wood",5)
	var held_wood:int=Game.item_count("wood")
	click(hud.estate_rows.feed.five)
	click(hud.estate_rows.feed.back_one)
	check(Game.estate.supplies.feed==4 and Game.item_count("feed")==1,"deposit five and withdraw one actual")
	click(hud.estate_rows.cabbage_seed.five)
	click(hud.estate_rows.wood.five)
	check(Game.estate.supplies.wood==5 and Game.item_count("wood")==held_wood-5,"deposit real wood transfers rather than copies")
	click(hud.estate_rows.wood.back_five)
	check(Game.estate.supplies.wood==0 and Game.item_count("wood")==held_wood,"withdraw five actual")
	click(hud.estate_rows.wood.five)
	click(hud.estate_tabs.warehouse)
	check(hud.estate_rows.egg.one.disabled and hud.estate_labels.route.text.contains("尚无"),"empty warehouse and no-store route shown")
	click(hud.estate_rows.egg.ship)
	check(Game.estate.auto_ship.egg and hud.estate_rows.egg.ship.text.contains("开启"),"auto ship toggled through UI")
	click(hud.estate_tabs.report)
	check(hud.estate_labels.title.text.contains("尚未日结"),"pre-production report empty")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(hud.modal.is_empty() and not Game.world_frozen,"Esc unfreezes estate panel")
	Game.sleep_day()
	Game.sleep_day()
	await get_tree().process_frame
	check(Game.estate.warehouse.egg>=2 and Game.estate.warehouse.wood>=2 and Game.estate.warehouse.plank>=1,"actual cross-day production and no-store fallback")
	await go(main,Vector2(320,177))
	click(hud.estate_tabs.warehouse)
	var held_egg:int=Game.item_count("egg")
	var stored_egg:int=Game.estate.warehouse.egg
	click(hud.estate_rows.egg.one)
	check(Game.item_count("egg")==held_egg+1 and Game.estate.warehouse.egg==stored_egg-1,"collect one actual")
	click(hud.estate_rows.egg.all)
	check(Game.item_count("egg")==held_egg+stored_egg and Game.estate.warehouse.egg==0,"collect all actual")
	click(hud.estate_tabs.report)
	check(not hud.estate_labels.title.text.contains("尚未") and not hud.estate_rows["0"].line.text.is_empty(),"last daily report visible")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(not Game.world_frozen,"close daily report")
	# Purchase the existing shop and verify previously toggled egg auto-ship
	# now delivers the next batch to the actual store inventory.
	await go(main,Vector2(80,299))
	check(Game.current_map=="forest","estate E return to forest")
	await go(main,Vector2(80,299))
	check(Game.current_map=="village","forest E return to village")
	await go(main,Vector2(318,151))
	check(Game.current_map=="shop","village E to shop")
	if Game.current_map=="shop":
		hud=main.hud
		await go(main,Vector2(214,184))
		click(hud.business_open_button)
		check(Game.business.owned,"shop purchased through management click")
		key(KEY_ESCAPE)
		await get_tree().process_frame
		var stock:int=Game.business.stock.egg
		Game.sleep_day()
		check(Game.business.stock.egg==stock+2 and Game.estate.warehouse.egg==0,"egg auto-ship transfers to actual owned shop on next day")
	print("HUD_V08 passes=%d failures=%d" % [passes,failures])
	get_tree().quit(0 if failures==0 else 1)
