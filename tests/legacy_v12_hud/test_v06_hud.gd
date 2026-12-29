extends Node
## Actual Main/World E and UI mouse input. Clock/ingredient fixtures isolate
## the management cycle; no user save is used.
var failures:=0
var passes:=0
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

func find_button(node:Node,word:String)->Button:
	for child in node.get_children():
		if child is Button and child.text==word:return child
		var found:=find_button(child,word)
		if found:return found
	return null

func row(rows:Array,id:String)->int:
	for i in range(rows.size()):
		if str(rows[i].get("id",""))==id:return i
	return -1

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
	check(Game.current_map=="village","E from home to village")
	await go(main,Vector2(318,151))
	check(Game.current_map=="shop","E village gate enters shop")
	if Game.current_map!="shop":get_tree().quit(1);return
	var hud=main.hud
	check(hud.map_button.text.contains("店铺") and hud.business_hint.visible,"shop HUD map and E hint")
	await go(main,Vector2(214,184))
	check(hud.modal=="business" and hud.business_tab=="shop" and hud.business_choices.size()==22 and Game.world_frozen,"E counter opens twenty-two goods and freezes")
	if hud.modal!="business":get_tree().quit(1);return
	var initial_minute:int=Game.minute
	Game.advance_minutes(10)
	check(Game.minute==initial_minute,"management freezes time")
	click(hud.business_open_button)
	check(Game.business.owned and Game.business.open and Game.coins==288,"purchase license once from actual UI")
	click(hud.business_open_button)
	check(not Game.business.open and Game.business.owned and Game.coins==288,"close business with no duplicate license cost")
	click(hud.business_open_button)
	check(Game.business.open and Game.coins==288,"resume business")
	click(hud.business_choices[row(hud.business_rows,"wood")])
	click(find_button(hud.business_page,"＋"))
	click(hud.business_deposit)
	check(Game.business.stock.wood==2 and Game.item_count("wood")==1,"deposit 2 wood in real UI")
	click(hud.business_price_plus)
	check(Game.business.prices.wood==6 and hud.business_price_plus.disabled,"price capped at configured upper bound")
	click(find_button(hud.business_page,"－"))
	click(hud.business_withdraw)
	check(Game.business.stock.wood==1 and Game.item_count("wood")==2,"withdraw 1 wood back into bag")
	click(hud.business_deposit)
	check(Game.business.stock.wood==2 and Game.item_count("wood")==1,"restock")
	click(hud.business_tabs.staff)
	await get_tree().process_frame
	check(hud.business_tab=="staff" and Game.world_frozen,"staff tab stays frozen")
	click(hud.staff_hire.afu)
	click(hud.staff_hire.aning)
	click(hud.staff_role_buttons.afu.sales)
	click(hud.staff_role_buttons.aning.production)
	check(Game.business.employees.afu.hired and Game.business.employees.aning.hired and Game.coins==233,"hire two employees and deduct correct costs")
	check(Game.business.employees.afu.role=="sales" and Game.business.employees.aning.role=="production","actual role buttons assign jobs")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,Vector2(467,184))
	check(hud.modal=="business" and hud.business_tab=="production","E workshop opens production tab")
	Game.add_item("wood",1)
	Game.add_item("herb",2)
	Game.add_item("egg",2)
	Game.add_item("fiber",1)
	for id in ["plank","dried_herb","egg_basket"]:
		click(hud.production_choices[row(hud.production_rows,id)])
		click(hud.production_confirm)
	check(Game.business.production.size()==3 and hud.production_confirm.disabled,"all three orders queued; fourth blocked")
	check(Game.item_count("wood")==0 and Game.item_count("herb")==0 and Game.item_count("egg")==0 and Game.item_count("fiber")==0,"production consumed exact ingredients")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(not Game.world_frozen and hud.modal.is_empty(),"Esc closes management")
	await go(main,Vector2(80,299))
	check(Game.current_map=="village","E return from shop to village")
	Game.minute=500
	Game.advance_minutes(40)
	check(Game.business.total_sales==0 and Game.business.production[0].remaining_hours==1,"high price skips 09:00; production works remotely")
	Game.advance_minutes(60)
	check(Game.business.total_sales==1 and Game.business.cash==6 and Game.business.warehouse.plank==1,"10:00 remote employee sale and first product")
	Game.advance_minutes(240)
	check(Game.business.total_sales==2 and Game.business.cash==12 and Game.business.warehouse.dried_herb==1 and Game.business.warehouse.egg_basket==1,"remote employees finish all stock and production")
	await go(main,Vector2(318,151))
	hud=main.hud
	await go(main,Vector2(467,184))
	for id in ["plank","dried_herb","egg_basket"]:
		click(hud.warehouse_all[id])
	check(Game.item_count("plank")==1 and Game.item_count("dried_herb")==1 and Game.item_count("egg_basket")==1,"actual warehouse buttons collect products")
	click(hud.business_tabs.shop)
	await get_tree().process_frame
	click(hud.business_cash_button)
	check(Game.business.cash==0 and Game.coins==245,"collect income 12 once")
	click(hud.business_cash_button)
	check(Game.coins==245,"disabled collection no duplicate")
	click(hud.business_tabs.ledger)
	await get_tree().process_frame
	check(hud.ledger_summary.text.contains("累计售出 2") and hud.ledger_summary.text.contains("待提取 0"),"ledger reflects sales and balance")
	check(hud.ledger_lines[0].text.contains("提取"),"ledger latest entry displayed")
	click(hud.ledger_next)
	check(hud.ledger_page==1,"ledger paginates recent records")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	Game.coins=0
	Game.sleep_day()
	Game.coins=20
	Game.changed.emit()
	await go(main,Vector2(348,245))
	check(hud.modal=="business" and hud.business_tab=="staff" and hud.staff_status.afu.text.contains("停工"),"E staff board shows unpaid status")
	click(hud.staff_pay.afu)
	check(Game.coins==15 and Game.business.employees.afu.paid_day==Game.day and hud.staff_pay.afu.disabled,"pay wage once in actual UI")
	click(hud.staff_pay.afu)
	check(Game.coins==15,"repeat pay prevented")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(not Game.world_frozen,"Esc unfreezes staff management")
	print("HUD_V06 passes=",passes," failures=",failures)
	get_tree().quit(1 if failures else 0)
