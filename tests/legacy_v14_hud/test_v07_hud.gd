extends Node
## Actual Main/World E & L keyboard and GUI click; calendar fixtures only
## choose test dates, real sleep_day advances and updates weather.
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
	check(hud.date_label.text=="春 03日" and hud.calendar_subtitle.text.contains("晴") and hud.calendar_subtitle.text.contains("1年"),"initial date weather year")
	check(hud._ledger_date(3)=="春03" and hud._ledger_date(29)=="夏01" and hud._ledger_date(57)=="秋01" and hud._ledger_date(85)=="冬01" and hud._ledger_date(113)=="2年春01","ledger absolute days map to seasonal dates and years")
	Game.minute=1320
	Game.changed.emit()
	check(hud.weather_icon.texture==hud._texture("moon"),"sunny night moon icon")
	key(KEY_L)
	await get_tree().process_frame
	check(hud.modal=="social" and hud.social_rows.size()==7 and Game.world_frozen,"L global social book")
	click(hud.social_rows.yue.button)
	await get_tree().process_frame
	check(hud.modal=="social_detail" and hud.social_detail_label.text.contains("春14") and Game.world_frozen,"social detail read-only birthday and relation")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(hud.modal=="social" and Game.world_frozen,"Esc detail returns book")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(not Game.world_frozen and hud.modal.is_empty(),"Esc social unfreezes")
	await go(main,Vector2(618,123))
	check(Game.current_map=="village","E home enters village")
	hud=main.hud
	await go(main,Vector2(334,174))
	check(hud.modal=="festival" and hud.festival_join.disabled and hud.festival_reason.text.contains("不是活动日"),"E off-day festival shows future date")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	Game.day=6
	Game.sleep_day()
	await get_tree().process_frame
	check(Game.weather_id=="rain" and hud.calendar_subtitle.text.contains("雨") and hud.weather_icon.texture==hud._texture("weather_rain"),"day seven rain updates icon calendar")
	Game.day=13
	Game.sleep_day()
	await get_tree().process_frame
	check(Game.weather_id=="cloud" and hud.calendar_subtitle.text.contains("阴") and hud.festival_hint_label.text.contains("春灯会"),"spring14 cloud festival active")
	await go(main,Vector2(334,174))
	check(hud.modal=="festival" and hud.festival_join.disabled and hud.festival_reason.text.contains("材料不足"),"active festival needs materials")
	Game.add_item("cabbage",2)
	click(hud.festival_join)
	check(Game.item_count("cabbage")==0 and Game.coins==393 and hud.festival_join.disabled and Game.npc_relations.yue==3,"festival actual click rewards once and relation")
	click(hud.festival_join)
	check(Game.coins==393,"repeat participation prevented")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,main.world.npc_nodes["yue"].position)
	Game.add_item("herb",1)
	check(hud.modal=="npc" and hud.npc_current=="yue" and hud.npc_gift_label.text.contains("+8好感") and hud.npc_social_label.text.contains("今日"),"birthday gift bonus and label visible")
	click(hud.npc_gift_button)
	check(Game.npc_relations.yue==12 and Game.item_count("herb")==0 and hud.npc_gift_button.disabled,"birthday gift real +8 once")
	var buns:int=Game.item_count("bun")
	click(hud.npc_social_reward)
	check(Game.item_count("bun")==buns+1 and 10 in Game.social_claims.yue and hud.npc_social_reward.disabled,"NPC actual milestone reward claim")
	click(hud.npc_social_reward)
	check(Game.item_count("bun")==buns+1,"duplicate milestone prevented")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	await go(main,main.world.npc_nodes["lu"].position)
	check(hud.npc_current=="lu" and hud.npc_gift_label.text.contains("+4好感"),"ordinary gift UI shows +4")
	click(hud.npc_gift_button)
	check(Game.npc_relations.lu==8,"ordinary gift actual +4")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	Game.day=39
	Game.sleep_day()
	await get_tree().process_frame
	Game.npc_relations.lin=49
	Game.add_item("cabbage",1)
	await go(main,main.world.npc_nodes["lin"].position)
	check(hud.npc_current=="lin" and hud.npc_social_label.text.contains("至交") and hud.npc_social_label.text.contains("今日"),"summer birthday and high relation")
	click(hud.npc_gift_button)
	check(Game.npc_relations.lin==58,"林婶 birthday gift +8 after talking")
	for i in range(3):
		click(hud.npc_social_reward)
	check(Game.social_claims.lin.size()==3 and hud.npc_social_reward.disabled,"all three milestone claims visible and once-only")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	Game.day=90
	Game.sleep_day()
	await get_tree().process_frame
	check(Game.weather_id=="snow" and hud.date_label.text=="冬 07日" and hud.weather_icon.texture==hud._texture("weather_snow"),"winter snow date and icon")
	Game.day=112
	Game.sleep_day()
	await get_tree().process_frame
	check(hud.date_label.text=="春 01日" and hud.calendar_subtitle.text.contains("2年"),"cross-year calendar")
	Game.day=125
	Game.sleep_day()
	await get_tree().process_frame
	await go(main,Vector2(334,174))
	Game.add_item("cabbage",2)
	check(not hud.festival_join.disabled,"next-year festival claim resets")
	var prev:int=Game.coins
	click(hud.festival_join)
	check(Game.coins==prev+25 and hud.festival_join.disabled,"year two festival rewards again once")
	key(KEY_ESCAPE)
	await get_tree().process_frame
	check(not Game.world_frozen,"Esc festival unfreezes")
	print("HUD_V07 passes=",passes," failures=",failures)
	get_tree().quit(1 if failures else 0)
