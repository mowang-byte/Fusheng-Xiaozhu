extends Node
## V1.2 actual survival farm→market GUI. Resources are purchased/gathered and
## harvested, no injected inventory until the explicitly marked legacy paging fixture.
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

func _ready()->void:
	var main=load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	var start:Button=button_text(main,"新游戏")
	if start==null:get_tree().quit(1);return
	click(start)
	await get_tree().process_frame
	click(button_text(main,"入院"))
	await get_tree().process_frame
	await get_tree().process_frame
	var hud=main.hud
	check(Game.day==1 and Game.coins==8 and not Game.progression_status().legacy,"normal V1.2 survival title entry")
	main.world.player.position=Vector2(435,235)
	key(KEY_F)
	await get_tree().process_frame
	key(KEY_G)
	await get_tree().process_frame
	check(hud.progress_rows[0].id=="water" and not hud.progress_rows[0].claim.disabled,"water goal real")
	click(hud.progress_rows[0].claim)
	check(Game.coins==10,"water reward provides natural seed funds")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,Vector2(196,272))
	await go(main,Vector2(252,300))
	await go(main,Vector2(618,123))
	check(Game.current_map=="village","real E home to village")
	hud=main.hud
	await go(main,main.world.npc_nodes["lin"].position)
	check(hud.modal=="npc" and hud.npc_current=="lin","real E Lin merchant")
	click(hud.npc_shop_button)
	check(hud.shop_choices.size()==13 and hud.shop_page==0,"13 buy choices, paginated")
	click(hud.shop_pager.get_meta("next"))
	var rad_index:int=row_index(hud.shop_rows,"radish_seed")
	check(rad_index>=8 and hud.shop_choices[rad_index].visible,"next page exposes radish seeds")
	click(hud.shop_choices[rad_index])
	var plus:Button=button_text(hud.overlay,"＋")
	click(plus)
	click(plus)
	check(hud.shop_qty==3 and hud.shop_detail.text.contains("9 文"),"three seeds actual quote 9")
	click(hud.shop_confirm)
	check(Game.item_count("radish_seed")==3 and Game.coins==1,"real seed purchase from earned funds")
	click(hud.shop_sell_button)
	check(hud.shop_choices.size()==26,"26 sell choices")
	click(hud.shop_pager.get_meta("next"))
	check(hud.shop_page==1 and hud.shop_choices[8].visible and not hud.shop_choices[0].visible,"sell list real paging no clipped rows")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,Vector2(80,299))
	check(Game.current_map=="home","real E return farm")
	hud=main.hud
	key(KEY_B)
	await get_tree().process_frame
	var slot:int=slot_of("radish_seed")
	click(hud.inventory_buttons[slot])
	check(hud.inventory_use.text.contains("4号"),"bag seed assignment not edible")
	click(hud.inventory_use)
	check(Game.hotbar[3]=="radish_seed" and Game.item_count("radish_seed")==3,"assign seed no inventory consumption")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	for p in [Vector2(48,208),Vector2(80,208),Vector2(112,208)]:
		await tool_at(main,KEY_4,p)
	check(Game.field_info(0).crop_id=="radish" and Game.field_info(1).crop_id=="radish" and Game.field_info(2).crop_id=="radish" and Game.item_count("radish_seed")==0,"three real mouse radish plantings")
	key(KEY_C)
	await get_tree().process_frame
	check(hud.modal=="crops" and hud.crop_rows.size()==6 and hud.crop_rows.rice_seed.button.disabled,"C six crop calendar")
	click(hud.crop_rows.cabbage_seed.button)
	check(Game.hotbar[3]=="cabbage_seed" and Game.item_count("cabbage_seed")==2,"calendar assign cabbage without consuming")
	click(hud.crop_tabs.fields)
	check(hud.crop_rows.size()==12,"field detail 12 plots")
	click(hud.crop_rows["0"].button)
	check(hud.crop_labels.field_detail.text.contains("白萝卜") and hud.crop_labels.field_detail.text.contains("0/1"),"field actual crop and growth progress")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await tool_at(main,KEY_4,Vector2(144,208))
	check(Game.field_info(3).crop_id=="cabbage","second crop real mouse planting")
	await go(main,Vector2(435,235))
	for p in [Vector2(48,208),Vector2(80,208),Vector2(112,208),Vector2(144,208)]:
		await tool_at(main,KEY_3,p)
	check(Game.field_info(0).watered and Game.field_info(3).watered,"all planted crops really watered")
	await sleep_ui(main)
	check(Game.day==2 and Game.field_info(0).stage=="mature" and Game.field_info(3).stage!="mature","radish/cabbage real different growth")
	for p in [Vector2(48,208),Vector2(80,208),Vector2(112,208)]:
		await go(main,p)
	check(Game.item_count("radish")==3,"real harvest three radish")
	await go(main,Vector2(307,160))
	check(hud.modal=="craft" and hud.craft_choices.size()==10,"expanded ten recipes")
	click(hud.craft_pager.get_meta("next"))
	var pickled:int=row_index(hud.craft_recipes,"pickled_radish")
	check(pickled>=6 and hud.craft_choices[pickled].visible,"actual paging exposes pickled radish recipe")
	click(hud.craft_choices[pickled])
	check(not hud.craft_confirm.disabled,"actual gathered/harvested ingredients ready")
	click(hud.craft_confirm)
	check(Game.item_count("pickled_radish")==1 and Game.item_count("radish")==1,"processing real two-radish recipe")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await tool_at(main,KEY_4,Vector2(48,208))
	await go(main,Vector2(435,235))
	await tool_at(main,KEY_3,Vector2(48,208))
	await tool_at(main,KEY_3,Vector2(144,208))
	await sleep_ui(main)
	check(Game.day==3 and Game.field_info(3).stage=="mature","first cabbage ripe day3")
	await go(main,Vector2(144,208))
	await go(main,Vector2(435,235))
	await tool_at(main,KEY_3,Vector2(48,208))
	await sleep_ui(main)
	await go(main,Vector2(48,208))
	check(Game.item_count("cabbage")==2 and Game.day==4,"second cabbage harvest before weekly deadline")
	main.world.player.position=Vector2(618,96)
	await get_tree().process_frame
	key(KEY_E)
	await get_tree().process_frame
	await get_tree().process_frame
	check(Game.current_map=="village","return to market village after harvest")
	hud=main.hud
	await go(main,Vector2(741,382))
	check(hud.modal=="market" and hud.market_tab=="prices" and Game.world_frozen,"real expanded village board E")
	if hud.modal!="market":get_tree().quit(1);return
	check(hud.market_rows[0].id=="radish" and hud.market_labels.name.text.contains("白萝卜"),"market preview real crop price")
	var sale_price:int=Game.shop_price("radish",false)
	var coins:int=Game.coins
	check(hud.market_labels.quote.text.contains(str(sale_price)),"actual quote matches current core price")
	click(hud.market_buttons.sell)
	check(Game.item_count("radish")==0 and Game.coins==coins+sale_price,"actual market sale records supply and coins")
	click(hud.market_labels.pager.get_meta("next"))
	check(hud.market_index==1,"market price page next")
	for i in range(hud.market_rows.size()):
		if hud.market_rows[i].id=="pickled_radish":click(hud.market_rows[i].button)
	check(hud.market_labels.name.text.contains("腌萝卜"),"processed product price selected")
	coins=Game.coins
	sale_price=Game.shop_price("pickled_radish",false)
	click(hud.market_buttons.sell)
	check(Game.item_count("pickled_radish")==0 and Game.coins==coins+sale_price,"processed sale actual dynamic market")
	click(hud.market_tabs.contracts)
	check(hud.market_labels.summary.text.contains("18种") and hud.market_rows[0].id.contains("cabbage_crate"),"real rotating 18 order catalog")
	var order:int=-1
	for i in range(hud.market_rows.size()):
		if hud.market_rows[i].id.contains("cabbage_crate"):order=i
	check(order>=0 and not hud.market_rows[order].button.disabled,"weekly cabbage delivery eligible with actual harvest")
	if order>=0:
		var payout:int=0
		for c in Game.market_contracts():
			if str(c.contract_id).contains("cabbage_crate"):payout=int(c.payout)
		coins=Game.coins
		click(hud.market_rows[order].button)
		check(Game.item_count("cabbage")==0 and Game.coins==coins+payout and hud.market_rows[order].button.disabled,"delivery consumes real crops and pays once")
		click(hud.market_rows[order].button)
		check(Game.coins==coins+payout,"duplicate contract payout prohibited")
	click(hud.market_labels.pager.get_meta("next"))
	check(hud.market_index==1 and hud.market_rows.size()==3,"all order pages accessible")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(not Game.world_frozen,"market Esc unfreezes")
	# Explicit legacy fixture: demonstrate expanded business/production and build
	# paging without advancing the normal survival session artificially.
	main.start_new(false,true)
	await get_tree().process_frame
	await go(main,Vector2(305,301))
	hud=main.hud
	key(KEY_K)
	await get_tree().process_frame
	check(hud.build_choices.size()==11,"11 construction choices")
	click(hud.build_pager.get_meta("next"))
	check(hud.build_choices[7].visible and not hud.build_choices[0].visible,"new garden page actual input")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,Vector2(80,299))
	await go(main,Vector2(618,123))
	await go(main,Vector2(318,151))
	hud=main.hud
	await go(main,Vector2(214,184))
	check(hud.business_choices.size()==22,"expanded shop stock 22 goods")
	click(hud.business_goods_pager.get_meta("next"))
	check(hud.business_choices[10].visible and not hud.business_choices[0].visible,"business stock second page")
	click(hud.business_tabs.production)
	check(hud.production_choices.size()==5,"five production choices")
	click(hud.production_pager.get_meta("next"))
	check(hud.production_choices[3].visible and not hud.production_choices[0].visible,"production and warehouse second page")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	print("HUD_V12 passes=%d failures=%d" % [passes,failures])
	await Soundscape.shutdown_audio()
	get_tree().quit(0 if failures==0 else 1)
