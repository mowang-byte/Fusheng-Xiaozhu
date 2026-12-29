extends RefCounted
## A read-only, diegetic opening guide. Derive from existing saved game state.
## Goal changes never grant items, force a route, gate input, or alter the save schema.

static func active(g: Node) -> bool:
	if not g.active_game or g.current_map != "home" or g.progression.is_empty(): return false
	return not bool(g.progression.get("legacy",false)) and g.day <= 7 and (not g.first_sale_rewarded or int(g.progression.get("home_level",0)) < 1)

static func _hint(id: String, title: String, body: String, marker: String = "", field: int = -1) -> Dictionary:
	return {"id":id,"title":title,"body":body,"target":"home","marker":marker,"field":field}

static func _food_count(g: Node) -> int:
	var result := 0
	for item in ["berry","bun","veggie_soup","grilled_fish","berry_dish","herbal_wrap"]:
		result += int(g.item_count(item))
	return result

static func choose(g: Node) -> Dictionary:
	if not active(g): return {}
	var metrics: Dictionary = g.progression.get("metrics",{})
	var home_level := int(g.progression.get("home_level",0))
	# Need takes priority, but never prevent free actions or force a claim screen.
	if int(metrics.get("drinks",0))==0 or g.thirst<=30:
		return _hint("drink","到井边喝一口水","沿小路向右，到井边按 F。","well")
	if g.hunger<=25:
		if _food_count(g)>0:
			return _hint("eat","歇一歇，吃点东西","按 B 打开行囊，选食物并使用。")
		if not bool(g.gathered.get("berry",false)):
			return _hint("berry","找些野莓充饥","院子南边，走近野莓按 E。","berry")
		if int(g.progression.get("meal_day",0))!=g.day:
			return _hint("meal","先喝碗热粥","到屋旁起居牌 E，打开修缮起居。","progression")
	if int(metrics.get("meals",0))==0 and g.day<=2:
		if _food_count(g)>0:
			return _hint("eat","尝一尝山里的味道","按 B 打开行囊，选野莓并使用。")
		if not bool(g.gathered.get("berry",false)):
			return _hint("berry","采点野莓","院子南边的红色果丛，靠近按 E。","berry")
	if not g.first_sale_rewarded:
		if g.item_count("cabbage")>0:
			return _hint("trade","把第一棵白菜带去货箱","走到屋门旁货箱，按 E 出售。","trade")
		var needs_water := -1
		var plantable := -1
		var wild := -1
		var growing := 0
		for i in g.fields.size():
			var row: Dictionary = g.field_info(i)
			var stage := str(row.get("stage","wild"))
			if stage=="mature" and str(row.get("crop_id",""))=="cabbage":
				return _hint("harvest","第一茬菜成熟了","走近标记的菜地，按 E 收菜。","field",i)
			if stage in ["seed","seedling"] and bool(row.get("can_grow",true)):
				growing += 1
				if not bool(row.get("watered",false)) and needs_water<0: needs_water=i
			if stage=="tilled" and plantable<0: plantable=i
			if stage=="wild" and wild<0: wild=i
		if g.item_count("cabbage_seed")>0 and int(metrics.get("planted",0))<2:
			if plantable>=0:
				return _hint("plant","给院子播下一颗种子","走近左侧菜地，按 4，左键标记地块。","field",plantable)
			elif wild>=0:
				return _hint("till","先翻好一块荒地","按 1 选锄头，左键标记地块。","field",wild)
		if needs_water>=0:
			if g.water<=0:
				return _hint("fill","给水壶装满井水","回到井旁，按 E 打水。","well")
			return _hint("water","给刚种下的菜苗浇水","按 3 选水壶，左键标记菜地。","field",needs_water)
		if growing==0 and g.item_count("cabbage_seed")==0:
			if g.coins>=int(g.item_price("cabbage_seed",true)):
				return _hint("buy","再买几颗白菜种子","去屋旁货箱 E，选种子购买。","trade")
	# Roof repair is a real outcome, not a task menu counter.
	if home_level==0:
		if g.day>=2 and g.progression_error("home_repair").is_empty():
			return _hint("repair","给今晚的家添一片屋顶","在屋旁起居牌 E，选择修缮起居。","progression")
		if g.item_count("wood")<3 and not g.stump_chopped:
			return _hint("wood","拾些木材修屋顶","靠近院中枯木，按 E 砍取。","stump")
		if g.item_count("stone")<2 and not bool(g.gathered.get("stone",false)):
			return _hint("stone","捡两块石头","过桥到东岸石堆，走近按 E。","stone")
	if g.day==1:
		return _hint("rest","第一天，安心歇息","回到屋门按 E；浇过水的作物明日成长。","door")
	if not g.first_sale_rewarded:
		return _hint("rest","等菜苗在晨光中长大","可继续采集或散步；准备好再到屋门 E。","door")
	return _hint("repair_later","把漏雨的屋子修好","日积月累攒木材石头，屋旁起居牌查看。","progression")
