extends Node
## Single source of truth for the V0.1 simulation. The world owns geometry;
## UI reads state and invokes these transactions; no overlapping inventory copies.
signal changed
signal field_changed(index: int)
signal notice(text: String)
signal day_started(day: int)
signal loaded
signal saved
signal respawn_requested
signal business_sale(item_id: String, price: int)
signal action_audio(kind: String)
signal garden_expanded_signal

const SAVE_VERSION := 13
const GARDEN_FILE := "res://data/garden_v14.json"
const V14_BUILDINGS := ["tea_table","viewing_pavilion","bamboo_lattice","garden_rock","willow_planter","pebble_path","flower_bed","hanging_lantern","garden_arch","stepping_stone"]
const LIFE_FILE := "res://data/life_v13.json"
const SIDEQUEST_FILE := "res://data/sidequests_v13.json"
const HOMESTEAD_FILE := "res://data/homestead_v13.json"
const V13_ITEMS := ["wild_tea","river_reed","mountain_medicine","wild_tea_brew","reed_basket","mountain_tonic"]
const OLD_NPC_IDS := ["lin","lu","yue"]
const NEW_NPC_IDS := ["tea_master","boatman","herbalist"]
const MARKET_FILE := "res://data/market_v12.json"
const V12_CROPS := ["radish","rice","lotus_root","sweet_potato","tea_leaf"]
const V12_SEEDS := ["radish_seed","rice_seed","lotus_seed","sweet_potato_seed","tea_seed"]
const V12_PRODUCTS := ["rice_flour","rice_cake","pickled_radish","lotus_soup","roasted_sweet_potato","tea_packet","tea_drink"]
const V12_BUILDINGS := ["moon_gate","bamboo_screen","stone_lantern","lotus_basin"]
const V12_PRODUCTION := ["rice_flour","tea_packet"]
const V12_GOALS := ["market_first","market_regular","market_reputation","crop_diversity","product_diversity","garden_landscape"]
const PROGRESSION_FILE := "res://data/progression.json"
const PROGRESSION_METRICS := ["drinks","gathers","meals","planted","harvested","sold","crafted"]
const MAX_COINS := 100000000
const MAX_BUSINESS_CASH := 1000000000
const MAX_BUSINESS_UNITS := 100000000
const SLOTS := 24
const FIELD_COUNT := 12
const WATER_MAX := 6
const STEPS_PER_SECOND := 6.0 # seconds per ten in-game minutes
const INITIAL_POSITION := Vector2(320, 214)
const ITEMS_FILE := "res://data/items.json"
const CROPS_FILE := "res://data/crops.json"
const RECIPES_FILE := "res://data/recipes.json"
const FORAGE_FILE := "res://data/forage.json"
const NPCS_FILE := "res://data/npcs.json"
const SHOPS_FILE := "res://data/shops.json"
const QUESTS_FILE := "res://data/quests.json"
const ENEMIES_FILE := "res://data/enemies.json"
const BUILDINGS_FILE := "res://data/buildings.json"
const BUSINESS_FILE := "res://data/business.json"
const CALENDAR_FILE := "res://data/calendar.json"
const FESTIVALS_FILE := "res://data/festivals.json"
const SOCIAL_FILE := "res://data/social.json"
const ESTATE_FILE := "res://data/estate.json"
const STORY_FILE := "res://data/story.json"
const ESTATE_SUPPLY_IDS := ["cabbage_seed","feed","wood"]
const ESTATE_OUTPUT_IDS := ["cabbage","wood","egg","plank"]
const PRODUCTION_LIMIT := 3
const LEDGER_LIMIT := 30
const BUSINESS_ROLES := ["idle","sales","production"]
const V06_ITEM_IDS := ["plank","dried_herb","egg_basket"]
const BUILD_CELL_SIZE := 32
const COOP_CAPACITY := 2
const V05_ITEM_IDS := ["chick","feed","egg"]
const MAP_SPAWNS := {
    "home":{"village":Vector2(80,289),"yard":Vector2(80,289)},
    "village":{"home":Vector2(611,123),"forest":Vector2(80,289),"shop":Vector2(80,289),"tea_hills":Vector2(320,480)},
    "forest":{"village":Vector2(596,235),"estate":Vector2(80,289),"creek_valley":Vector2(320,480)},
    "yard":{"home":Vector2(305,268)},
    "shop":{"village":Vector2(318,151)},
    "estate":{"forest":Vector2(503,260),"shrine":Vector2(80,289)},
    "shrine":{"estate":Vector2(520,312)},
    "tea_hills":{"village":Vector2(610,-45)},
    "creek_valley":{"forest":Vector2(805,425)}
}
const ENEMY_IDS := ["boar","spirit"]
const EQUIP_SLOTS := ["weapon","armor"]
const V04_ITEM_IDS := ["wooden_blade","woven_vest","wild_hide","spirit_herb"]
const NPC_IDS := ["lin","lu","yue","tea_master","boatman","herbalist"]
const QUEST_IDS := ["q_lin_meal","q_lu_wood","q_yue_herb"]
const QUEST_STATUSES := ["available","active","complete"]
const FORAGE_NODES := ["herb","fiber","berry","stone","fishing"]
const LEGACY_ITEM_IDS := ["hoe","axe","watering_can","cabbage_seed","wood","fish","bun","cabbage"]
const VALID_STAGES := ["wild", "tilled", "seed", "seedling", "mature"]
const DEFAULT_HOTBAR := ["hoe", "axe", "watering_can", "cabbage_seed", "wood", "fish", "bun", "bag"]

var items: Dictionary = {}
var crops: Dictionary = {}
var recipes: Dictionary = {}
var forage: Dictionary = {}
var npcs: Dictionary = {}
var shops: Dictionary = {}
var quests: Dictionary = {}
var enemies: Dictionary = {}
var equipment: Dictionary = {}
var enemy_hp: Dictionary = {}
var pending_loot: Dictionary = {}
var building_catalog: Dictionary = {}
var buildings: Dictionary = {}
var next_build_id: int = 1
var business_cfg: Dictionary = {}
var business: Dictionary = {}
var calendar_cfg: Dictionary = {}
var festivals: Dictionary = {}
var social_cfg: Dictionary = {}
var weather_id: String = "sun"
var festival_claims: Dictionary = {}
var social_claims: Dictionary = {}
var estate_config: Dictionary = {}
var estate: Dictionary = {}
var story_config: Dictionary = {}
var story: Dictionary = {}
var progression_cfg: Dictionary = {}
var progression: Dictionary = {}
var market_cfg: Dictionary = {}
var market: Dictionary = {}
var life_cfg: Dictionary = {}
var sidequest_cfg: Dictionary = {}
var life: Dictionary = {}
var homestead_cfg: Dictionary = {}
var homestead: Dictionary = {}
var garden_cfg: Dictionary = {}
var garden: Dictionary = {}
var current_map: String = "home"
var npc_relations: Dictionary = {}
var npc_talked: Dictionary = {}
var npc_gifted: Dictionary = {}
var quest_states: Dictionary = {}
var day: int = 3
var minute: int = 500
var health: int = 100
var stamina: int = 100
var hunger: int = 80
var thirst: int = 100
var gathered: Dictionary = {}
var coins: int = 368
var water: int = 0
var selected_slot: int = 0
var inventory: Array[Dictionary] = []
var hotbar: Array[String] = []
var fields: Array[Dictionary] = []
var stump_chopped: bool = false
var first_sale_rewarded: bool = false
var player_position: Vector2 = INITIAL_POSITION
var world_frozen: bool = true
var active_game: bool = false
var save_path: String = "user://fusheng_v01.save"
var _accumulator: float = 0.0
var _is_settling: bool = false

func _ready() -> void:
    items = _read_json(ITEMS_FILE)
    crops = _read_json(CROPS_FILE)
    recipes = _read_json(RECIPES_FILE)
    forage = _read_json(FORAGE_FILE)
    npcs = _read_json(NPCS_FILE)
    shops = _read_json(SHOPS_FILE)
    quests = _read_json(QUESTS_FILE)
    enemies = _read_json(ENEMIES_FILE)
    building_catalog = _read_json(BUILDINGS_FILE)
    business_cfg = _read_json(BUSINESS_FILE)
    calendar_cfg = _read_json(CALENDAR_FILE)
    festivals = _read_json(FESTIVALS_FILE)
    social_cfg = _read_json(SOCIAL_FILE)
    story_config = _read_json(STORY_FILE)
    progression_cfg = _read_json(PROGRESSION_FILE)
    market_cfg = _read_json(MARKET_FILE)
    life_cfg = _read_json(LIFE_FILE)
    sidequest_cfg = _read_json(SIDEQUEST_FILE)
    homestead_cfg = _read_json(HOMESTEAD_FILE)
    garden_cfg = _read_json(GARDEN_FILE)
    estate_config = _read_json(ESTATE_FILE)
    if life_cfg.is_empty() or sidequest_cfg.is_empty() or progression_cfg.is_empty() or story_config.is_empty() or estate_config.is_empty() or calendar_cfg.is_empty() or festivals.is_empty() or social_cfg.is_empty() or business_cfg.is_empty() or building_catalog.is_empty() or enemies.is_empty() or items.is_empty() or crops.is_empty() or recipes.is_empty() or forage.is_empty() or npcs.is_empty() or shops.is_empty() or quests.is_empty():
        push_error("Missing gameplay config")
    if not MarketV12.validate_config(market_cfg,items) or not HomesteadV13.validate_config(homestead_cfg,items) or not GardenV14.validate_config(garden_cfg,building_catalog,items):push_error("Invalid gameplay configuration")
    new_game()
    active_game = false
    world_frozen = true

func _read_json(path: String) -> Dictionary:
    var f := FileAccess.open(path, FileAccess.READ)
    if f == null: return {}
    var parser := JSON.new()
    if parser.parse(f.get_as_text()) != OK: return {}
    return parser.data if parser.data is Dictionary else {}

func new_game(legacy_start: bool=false) -> void:
    day = 3
    minute = 500
    health = 100
    stamina = 100
    hunger = 80
    thirst = 100
    gathered = _fresh_gathered()
    current_map = "home"
    npc_relations = _defaults(NPC_IDS,0)
    npc_talked = _defaults(NPC_IDS,false)
    npc_gifted = _defaults(NPC_IDS,false)
    quest_states = _defaults(QUEST_IDS,"available")
    equipment = _defaults(EQUIP_SLOTS,"")
    enemy_hp = _fresh_enemy_hp()
    pending_loot = _defaults(ENEMY_IDS,0)
    buildings = {}
    next_build_id = 1
    business = _fresh_business()
    weather_id = _weather_for_day(day)
    festival_claims = {}
    social_claims = _fresh_social_claims()
    estate = _fresh_estate()
    story = _fresh_story()
    coins = 368
    water = 0
    selected_slot = 0
    inventory.clear()
    for i in SLOTS:
        inventory.append({"id":"","count":0})
    var ids := ["hoe", "axe", "watering_can", "cabbage_seed", "wood", "fish", "bun"]
    var counts := [1, 1, 1, 5, 3, 1, 2]
    for i in ids.size():
        inventory[i] = {"id":ids[i],"count":counts[i]}
    hotbar.assign(DEFAULT_HOTBAR)
    fields.clear()
    for i in FIELD_COUNT:
        fields.append({"stage":"mature" if i < 4 else "seedling" if i < 8 else "wild", "watered":false})
    progression=_fresh_progression(legacy_start)
    if not legacy_start:
        var start:Dictionary=progression_cfg["start"]
        day=int(start["day"]);minute=int(start["minute"]);coins=int(start["coins"])
        hunger=int(start["hunger"]);thirst=int(start["thirst"]);health=int(start["health"]);stamina=int(start["stamina"])
        weather_id=_weather_for_day(day)
        for i in inventory.size():
            if i<3:continue
            inventory[i]={"id":"cabbage_seed","count":int(start["seeds"])} if i==3 else {"id":"","count":0}
        for i in fields.size():fields[i]={"stage":"tilled" if i<4 else "wild","watered":false}
    market=MarketV12.fresh(market_cfg,day,current_season())
    life=LifeV13.fresh(life_cfg,sidequest_cfg)
    homestead=HomesteadV13.fresh(homestead_cfg)
    garden=GardenV14.fresh(garden_cfg)
    stump_chopped = false
    first_sale_rewarded = false
    player_position = INITIAL_POSITION
    _accumulator = 0.0
    _is_settling = false
    active_game = true
    world_frozen = false
    changed.emit()
    for i in FIELD_COUNT:
        field_changed.emit(i)
    loaded.emit()

# V1.1 growth layer is additive: legacy saves retain all former economy and
# rest/drain rules while gaining optional goals/discovery without a forced reset.
func _fresh_progression(legacy:bool) -> Dictionary:
    return {"legacy":legacy,"home_level":3 if legacy else 0,"meal_day":0,"metrics":_defaults(PROGRESSION_METRICS,0),"claimed":[],"discovered":[]}

func _home_config() -> Dictionary:
    return progression_cfg["homes"][int(progression["home_level"])]

func _record_progress(metric:String,amount:int=1) -> void:
    if progression["metrics"].has(metric):
        progression["metrics"][metric]=mini(100000000,int(progression["metrics"][metric])+amount)

func progression_error(action:String) -> String:
    if action=="home_repair":return str(_next_repair()["error"])
    if progression.get("legacy",false):return ""
    var lock:Dictionary=progression_cfg["locks"].get(action,{})
    if lock.is_empty():return ""
    if day<int(lock["min_day"]):return "%s从第%d日起开放（现第%d日）"%[lock["name"],lock["min_day"],day]
    if int(progression["home_level"])<int(lock["home_level"]):return "%s需先修补草屋屋顶"%lock["name"]
    return ""

func _next_repair() -> Dictionary:
    var level:=int(progression["home_level"])
    if level>=3:return {"name":"已安家","description":"生活设施已全部修好。","min_day":0,"cost":{},"coins":0,"can_repair":false,"error":"修缮已经全部完成"}
    var repair:Dictionary=progression_cfg["homes"][level+1]["repair"].duplicate(true)
    repair["min_day"]=int(repair["min_day"]);repair["coins"]=int(repair["coins"])
    var error:=""
    if not active_game or current_map!="home":error="请回家修缮"
    elif day<int(repair["min_day"]):error="第%d日起可修缮（现第%d日）"%[repair["min_day"],day]
    else:error=_estate_cost_error(int(repair["coins"]),repair["cost"])
    repair["error"]=error
    repair["can_repair"]=error.is_empty()
    return repair

func repair_home() -> bool:
    var repair:=_next_repair()
    if not repair["can_repair"]:return _fail(str(repair["error"]))
    _pay_estate_cost(int(repair["coins"]),repair["cost"])
    progression["home_level"]=int(progression["home_level"])+1
    changed.emit()
    notice.emit("修缮完成："+str(_home_config()["name"])+"，从今夜起休息条件改善。")
    return true

func _meal_error() -> String:
    if not active_game or current_map!="home":return "请回家喝救急粥"
    if int(progression["meal_day"])==day:return "今天已喝过救急粥"
    if hunger>25:return "饱腹降至25后才需要救急粥"
    return ""

func emergency_meal() -> bool:
    var error:=_meal_error()
    if not error.is_empty():return _fail(error)
    progression["meal_day"]=day
    hunger=mini(100,hunger+30)
    thirst=mini(100,thirst+10)
    stamina=mini(100,stamina+10)
    _record_progress("meals")
    changed.emit()
    notice.emit("喝了救急粥，饱腹+30、水分+10、体力+10（每日一次）。")
    return true

func discover(id:String) -> bool:
    if life_cfg["discoveries"].has(id):return _discover_region(id)
    var discovery:Dictionary=progression_cfg["discoveries"].get(id,{})
    if not active_game or discovery.is_empty() or current_map!=discovery.get("map",""):return _fail("这里没有该探索地点")
    if progression["discovered"].has(id):return _fail("已经发现："+str(discovery["name"]))
    progression["discovered"].append(id)
    changed.emit()
    notice.emit("发现新景点："+str(discovery["name"]))
    return true

func npc_schedule(id:String)->Dictionary:
    var normal:=LifeV13.routine(life_cfg,id,minute,weather_id)
    if normal.is_empty() or garden.is_empty():return normal
    var pending:Dictionary=garden.get("visitor",{})
    if pending.get("npc_id","")!=id or int(pending.get("visit_day",0))!=day:return normal
    var visit:=GardenV14.visitor_status(garden_cfg,garden,buildings,building_catalog,day,minute,current_map)
    if bool(visit.get("present",false)) and visit.get("npc_id","")==id:
        var end:=int(visit["end_minute"])
        var after:=LifeV13.routine(life_cfg,id,end,weather_id)
        normal["map"]="yard";normal["position"]=Vector2(610,190);normal["status"]="受邀赏园"
        normal["until_minute"]=end;normal["next_minute"]=end
        normal["next_map"]=after["map"];normal["next_position"]=after["position"];normal["next_status"]=after["status"]
    return normal

func npc_location(id:String)->Dictionary:
    return npc_schedule(id)

func npc_schedules(map_id:String="")->Array[Dictionary]:
    var rows:Array[Dictionary]=[]
    for id in life_cfg["routines"]:
        var row:=npc_schedule(id)
        if map_id.is_empty() or row["map"]==map_id:rows.append(row)
    return rows

func _region_gather_error(id:String)->String:
    var node:Dictionary=life_cfg["nodes"].get(id,{})
    if not active_game or node.is_empty() or current_map!=node.get("map",""):return "请前往该物产所在区域"
    if world_frozen:return "当前菜单已暂停世界"
    if life["gathered_today"][id]:return "今日已采集，明天再来"
    var tool:String=node.get("requires","")
    if not tool.is_empty() and item_count(tool)==0:return "需要"+item_name(tool)
    if stamina<_energy(int(node["stamina"])):return "体力不足"
    if not can_add_item(node["item_id"],int(node["quantity"])):return "背包容量不足，物产保留"
    return ""

func region_nodes(map_id:String="")->Array[Dictionary]:
    var rows:Array[Dictionary]=[]
    for id in life_cfg["nodes"]:
        var node:Dictionary=life_cfg["nodes"][id]
        if not map_id.is_empty() and node["map"]!=map_id:continue
        var row:=node.duplicate(true)
        row["id"]=id
        row["position"]=Vector2(float(node["position"][0]),float(node["position"][1]))
        row["gathered"]=life["gathered_today"][id]
        row["gathered_ever"]=life["gathered_ever"].has(id)
        row["error"]=_region_gather_error(id)
        row["available"]=str(row["error"]).is_empty()
        rows.append(row)
    return rows

func gather_region(id:String)->bool:
    var error:=_region_gather_error(id)
    if not error.is_empty():return _fail(error)
    var node:Dictionary=life_cfg["nodes"][id]
    var item_id:String=node["item_id"]
    var quantity:=int(node["quantity"])
    _add_unchecked(item_id,quantity)
    stamina-=_energy(int(node["stamina"]))
    life["gathered_today"][id]=true
    if not life["gathered_ever"].has(id):life["gathered_ever"].append(id)
    _record_progress("gathers")
    changed.emit()
    notice.emit("获得%s ×%d"%[item_name(item_id),quantity])
    return true

func region_discoveries(map_id:String="")->Array[Dictionary]:
    var rows:Array[Dictionary]=[]
    for id in life_cfg["discoveries"]:
        var entry:Dictionary=life_cfg["discoveries"][id]
        if not map_id.is_empty() and entry["map"]!=map_id:continue
        var row:=entry.duplicate(true)
        row["id"]=id
        row["position"]=Vector2(float(entry["position"][0]),float(entry["position"][1]))
        row["discovered"]=life["discoveries"].has(id)
        row["reward_lines"]=_story_reward_lines(entry["reward"])
        rows.append(row)
    return rows

func _discover_region(id:String)->bool:
    var entry:Dictionary=life_cfg["discoveries"].get(id,{})
    if not active_game or entry.is_empty() or current_map!=entry.get("map",""):return _fail("这里没有该探索地点")
    if life["discoveries"].has(id):return _fail("已经发现："+str(entry["name"]))
    var preview:=_story_reward_preview({},entry["reward"])
    if not str(preview["error"]).is_empty():return _fail(str(preview["error"]))
    _apply_story_reward(preview,entry["reward"])
    life["discoveries"].append(id)
    changed.emit()
    notice.emit("发现新景点："+str(entry["name"]))
    return true

func _sidequest_common_error(line:Dictionary,step:Dictionary)->String:
    if not active_game:return "请先进入游戏"
    var id:String=line["npc_id"]
    var schedule:=npc_schedule(id)
    if current_map!=schedule["map"]:return "请前往居民所在地点"
    if day<int(step.get("min_day",0)):return "第%d日起开放"%int(step["min_day"])
    if int(npc_relations[id])<int(step.get("min_relation",0)):return "需要%d点交情"%int(step["min_relation"])
    var discover_id:String=step.get("discover","")
    if not discover_id.is_empty() and not life["discoveries"].has(discover_id) and not progression["discovered"].has(discover_id):return "尚未发现指定景点"
    var action:String=step.get("action","")
    if action=="talk" and not npc_talked[id]:return "今日先与居民交谈"
    if not action.is_empty() and action!="talk" and not life["gathered_ever"].has(action):return "尚未亲手采集指定物产"
    return ""

func _merge_sidequest_materials(base:Dictionary,extra:Dictionary)->Dictionary:
    var items_needed:=base.duplicate(true)
    for id in extra:items_needed[id]=int(items_needed.get(id,0))+int(extra[id])
    return items_needed

func _merge_sidequest_reward(base:Dictionary,extra:Dictionary)->Dictionary:
    var reward:=base.duplicate(true)
    reward["items"]=_merge_sidequest_materials(base.get("items",{}),extra.get("items",{}))
    for key in ["coins","relation","relation_all","thirst","stamina"]:reward[key]=int(base.get(key,0))+int(extra.get(key,0))
    return reward

func _sidequest_reward_lines(reward:Dictionary,npc_id:String)->Array[String]:
    var result:=_story_reward_lines(reward)
    if int(reward.get("relation",0))>0:result.append("%s好感 +%d"%[npcs[npc_id]["name"],reward["relation"]])
    return result

func _sidequest_preview(line:Dictionary,step:Dictionary,choice:Dictionary={})->Dictionary:
    var error:=_sidequest_common_error(line,step)
    var materials:=_merge_sidequest_materials(step.get("items",{}),choice.get("items",{}))
    var reward:=_merge_sidequest_reward(step.get("reward",{}),choice.get("reward",{}))
    if error.is_empty():
        var preview:=_story_reward_preview(materials,reward)
        preview["materials"]=materials
        preview["reward"]=reward
        return preview
    return {"error":error,"materials":materials,"reward":reward}

func _sidequest_requirement_lines(step:Dictionary,materials:Dictionary)->Array[String]:
    var result:Array[String]=[]
    if int(step.get("min_day",0))>0:result.append("第%d日起"%int(step["min_day"]))
    if int(step.get("min_relation",0))>0:result.append("交情 %d"%int(step["min_relation"]))
    var discover_id:String=step.get("discover","")
    if not discover_id.is_empty():
        var entry:Dictionary=life_cfg["discoveries"].get(discover_id,progression_cfg["discoveries"].get(discover_id,{}))
        result.append("探索："+str(entry.get("name",discover_id)))
    var action:String=step.get("action","")
    if action=="talk":result.append("今日交谈")
    elif not action.is_empty():result.append("亲手采集："+str(life_cfg["nodes"].get(action,{}).get("name",action)))
    for id in materials:result.append("%s %d/%d"%[item_name(id),mini(item_count(id),int(materials[id])),int(materials[id])])
    return result

func sidequest_status(id:String)->Dictionary:
    var line:=LifeV13.quest(sidequest_cfg,id)
    if line.is_empty():return {}
    var record:Dictionary=life["quests"][id]
    var index:=int(record["step"])
    var steps:Array=line["steps"]
    var complete:=index>=steps.size()
    var status:Dictionary={"id":id,"npc_id":line["npc_id"],"name":line["name"],"description":line["description"],"step":index,"total_steps":steps.size(),"complete":complete,"current":{},"history":record["history"].duplicate(true),"can_advance":false,"error":"已完成" if complete else ""}
    if complete:return status
    var step:Dictionary=steps[index].duplicate(true)
    var choices:Array=[]
    var npc_id:String=line["npc_id"]
    step["min_day"]=int(step.get("min_day",0));step["min_relation"]=int(step.get("min_relation",0))
    step["items"]=step.get("items",{});step["discover"]=str(step.get("discover",""));step["action"]=str(step.get("action",""));step["reward"]=step.get("reward",{})
    step["requirement_lines"]=_sidequest_requirement_lines(step,step["items"])
    step["reward_lines"]=_sidequest_reward_lines(step["reward"],npc_id)
    var preview:=_sidequest_preview(line,step)
    status["error"]=str(preview["error"])
    if step.get("choices",[]).is_empty():
        status["can_advance"]=str(preview["error"]).is_empty()
    else:
        for raw in step["choices"]:
            var choice:Dictionary=raw.duplicate(true)
            var candidate:=_sidequest_preview(line,step,choice)
            choice["can_choose"]=str(candidate["error"]).is_empty()
            choice["error"]=str(candidate["error"])
            choice["items"]=candidate["materials"]
            choice["reward"]=candidate["reward"]
            choice["reward_lines"]=_sidequest_reward_lines(candidate["reward"],npc_id)
            choice["requirement_lines"]=_sidequest_requirement_lines(step,candidate["materials"])
            if choice["can_choose"]:status["can_advance"]=true
            choices.append(choice)
        if status["can_advance"]:status["error"]=""
        elif str(status["error"]).is_empty():status["error"]="尚无可完成的选择"
    step["choices"]=choices
    status["current"]=step
    return status

func sidequest_list(npc_id:String="")->Array[Dictionary]:
    var rows:Array[Dictionary]=[]
    for line in sidequest_cfg["quests"]:
        if npc_id.is_empty() or line["npc_id"]==npc_id:rows.append(sidequest_status(line["id"]))
    return rows

func advance_sidequest(id:String,choice_id:String="")->bool:
    var line:=LifeV13.quest(sidequest_cfg,id)
    if line.is_empty():return _fail("未知人物支线")
    var record:Dictionary=life["quests"][id]
    var index:=int(record["step"])
    if index>=line["steps"].size():return _fail("支线已完成，不能重复领取")
    var step:Dictionary=line["steps"][index]
    var choices:Array=step.get("choices",[])
    var choice:Dictionary={}
    if choices.is_empty():
        if not choice_id.is_empty():return _fail("本步骤无需选择")
    else:
        for option in choices:
            if option["id"]==choice_id:choice=option;break
        if choice.is_empty():return _fail("请选择一个有效选项")
    var preview:=_sidequest_preview(line,step,choice)
    if not str(preview["error"]).is_empty():return _fail(str(preview["error"]))
    # All material/coin/reward capacity checked atomically in candidate bag.
    _apply_story_reward(preview,preview["reward"])
    var npc_id:String=line["npc_id"]
    npc_relations[npc_id]=mini(100,int(npc_relations[npc_id])+int(preview["reward"].get("relation",0)))
    record["step"]=index+1
    record["history"].append({"step_id":step["id"],"choice_id":choice_id,"day":day})
    changed.emit()
    notice.emit("完成支线步骤："+str(step["name"]))
    return true


func water_capacity()->int:
    return HomesteadV13.water_capacity(homestead_cfg,homestead)

func homestead_catalog()->Array[Dictionary]:
    return HomesteadV13.catalog(homestead_cfg,homestead,day,int(progression["home_level"]),coins,_market_inventory_counts())

func upgrade_homestead(upgrade_id:String)->bool:
    if not active_game or current_map!="home":return _fail("请回家升级家园设施")
    var result:Dictionary=HomesteadV13.can_upgrade(homestead_cfg,homestead,day,int(progression["home_level"]),coins,_market_inventory_counts(),upgrade_id)
    if not result["ok"]:return _fail(str(result["error"]))
    if not HomesteadV13.commit(homestead_cfg,homestead,upgrade_id):return _fail("升级状态已改变")
    _pay_estate_cost(int(result["cost_coins"]),result["materials"])
    changed.emit()
    notice.emit("家园升级完成："+str(result.get("next_name",upgrade_id)))
    return true

func _market_variety(ids:Array)->int:
    var distinct:=0
    for id in ids:
        var has_sold:bool=int(market.get("sold_today",{}).get(id,0))>0
        for entry in market.get("history",{}).get(id,[]):
            if int(entry.get("sold",0))>0:has_sold=true
        if has_sold:distinct+=1
    return distinct

func _goal_metric(metric:String) -> int:
    if progression["metrics"].has(metric):return int(progression["metrics"][metric])
    if metric.begins_with("discover_"):return 1 if progression["discovered"].has(metric.trim_prefix("discover_")) else 0
    match metric:
        "home_level":return int(progression["home_level"])
        "days":return maxi(0,day-1)
        "relation":return _highest_relation()
        "quests":return _completed_quest_count()
        "story":return int(story["chapter"])
        "buildings":return buildings.size()
        "shop":return 1 if business["owned"] else 0
        "business_sales":return int(business["total_sales"])
        "estate":return int(estate["level"])
        "facilities":return estate["facilities"].size()
        "encounters":return story["encounters"].size()
        "market_orders":return int(market.get("total_contracts",0))
        "market_rep":return int(market.get("reputation",0))
        "market_crop_variety":return _market_variety(V12_CROPS)
        "market_product_variety":return _market_variety(V12_PRODUCTS)
        "landscape_variety":
            var distinct:Dictionary={}
            for entry in buildings.values():
                if entry["kind"] in V12_BUILDINGS:distinct[entry["kind"]]=true
            return distinct.size()
    return 0

func progression_status() -> Dictionary:
    var goals:Array[Dictionary]=[]
    var completed:=0
    for config in progression_cfg["goals"]:
        var goal:Dictionary=config.duplicate(true)
        var target:=int(goal["target"])
        var value:=_goal_metric(str(goal["metric"]))
        var met:=value>=target
        var claimed:bool=progression["claimed"].has(goal["id"])
        if met or claimed:completed+=1
        goal["condition"]=str(goal["description"])
        goal["progress"]="%d/%d"%[mini(value,target),target]
        goal["met"]=met
        goal["claimed"]=claimed
        goal["reward_lines"]=_story_reward_lines(goal["reward"])
        var preview:=_story_reward_preview({},goal["reward"]) if met and not claimed and active_game else {"error":""}
        goal["can_claim"]=active_game and met and not claimed and str(preview["error"]).is_empty()
        goal["error"]=str(preview["error"])
        goals.append(goal)
    var locks:Dictionary={}
    for action in progression_cfg["locks"]:
        locks[action]=progression_error(action)
    var level:=int(progression["home_level"])
    var legacy:bool=progression["legacy"]
    var effects:=_home_config().duplicate(true)
    if legacy:
        effects["stamina_floor"]=100;effects["hunger_floor"]=40;effects["thirst_floor"]=40
        effects["heal"]=10;effects["hour_hunger"]=3;effects["hour_thirst"]=4
    var phase: String=["求生","落脚","安家","自由经营与造园"][level]
    if legacy:phase="旧居延续"
    return {"legacy":legacy,"phase":phase,"days_survived":day,"home_level":level,"home_name":_home_config()["name"],
        "next_repair":_next_repair(),"objectives":goals,"completed_count":completed,"total":goals.size(),"claimed_count":progression["claimed"].size(),
        "discovered":progression["discovered"].duplicate()+life["discoveries"].duplicate(),"locks":locks,"can_emergency_meal":_meal_error().is_empty(),
        "meal_error":_meal_error(),"meal_day":int(progression["meal_day"]),"home_effects":effects}

func claim_goal(id:String) -> bool:
    if not active_game:return _fail("请先进入游戏")
    if progression["claimed"].has(id):return _fail("阶段奖励已经领取")
    for goal in progression_cfg["goals"]:
        if goal["id"]!=id:continue
        if _goal_metric(str(goal["metric"]))<int(goal["target"]):return _fail("阶段目标尚未完成")
        var preview:=_story_reward_preview({},goal["reward"])
        if not str(preview["error"]).is_empty():return _fail(str(preview["error"]))
        _apply_story_reward(preview,goal["reward"])
        progression["claimed"].append(id)
        changed.emit()
        notice.emit("阶段奖励已领取："+str(goal["name"]))
        return true
    return _fail("阶段目标不存在")

func _validate_progression(data:Dictionary) -> bool:
    var state=data.get("progression")
    if not state is Dictionary or not state.get("legacy") is bool:return false
    if not _integer(state.get("home_level"),0,3) or not _integer(state.get("meal_day"),0,int(data["day"])):return false
    if state["legacy"] and int(state["home_level"])!=3:return false
    if not state["legacy"]:
        var level:=int(state["home_level"])
        if level>0 and int(data["day"])<int(progression_cfg["homes"][level]["repair"]["min_day"]):return false
        # New cohorts cannot own assets before their durable prerequisites.
        for lock in progression_cfg["locks"]:
            var cfg:Dictionary=progression_cfg["locks"][lock]
            var owns:bool=(lock=="shop" and data["business"]["owned"]) or (lock=="estate" and int(data["estate"]["level"])>0) or (lock=="build" and not data["buildings"].is_empty())
            if owns and (int(data["day"])<int(cfg["min_day"]) or level<int(cfg["home_level"])):return false
    var metrics=state.get("metrics")
    if not metrics is Dictionary or metrics.size()!=PROGRESSION_METRICS.size():return false
    for key in PROGRESSION_METRICS:
        if not _integer(metrics.get(key),0,100000000):return false
    var claimed=state.get("claimed")
    var discovered=state.get("discovered")
    if not claimed is Array or claimed.size()>progression_cfg["goals"].size():return false
    if not discovered is Array or discovered.size()>progression_cfg["discoveries"].size():return false
    var valid_ids:Array=[]
    for goal in progression_cfg["goals"]:valid_ids.append(goal["id"])
    var seen:Dictionary={}
    for id in claimed:
        if not id is String or id not in valid_ids or seen.has(id):return false
        if int(data["version"])<11 and id in V12_GOALS:return false
        seen[id]=true
    # A claimed milestone for a monotonic condition cannot appear before its
    # prerequisite. Garden buildings are excluded because demolition is valid.
    for goal in progression_cfg["goals"]:
        if not claimed.has(goal["id"]):continue
        var metric:String=goal["metric"]
        var value:=0
        if metrics.has(metric):value=int(metrics[metric])
        elif metric.begins_with("discover_"):value=1 if discovered.has(metric.trim_prefix("discover_")) else 0
        else:
            match metric:
                "home_level":value=int(state["home_level"])
                "days":value=maxi(0,int(data["day"])-1)
                "relation":
                    for resident in OLD_NPC_IDS:value=maxi(value,int(data["npc_relations"][resident]))
                "quests":value=data["quest_states"].values().count("complete")
                "story":value=int(data["story"]["chapter"])
                "shop":value=1 if data["business"]["owned"] else 0
                "business_sales":value=int(data["business"]["total_sales"])
                "estate":value=int(data["estate"]["level"])
                "facilities":value=data["estate"]["facilities"].size()
                "encounters":value=data["story"]["encounters"].size()
                "market_orders":value=int(data["market"]["total_contracts"])
                "market_rep":value=int(data["market"]["reputation"])
                # Rolling sales history and buildings may legitimately expire
                # or be dismantled after claiming their one-time reward.
                "buildings","market_crop_variety","market_product_variety","landscape_variety":continue
        if value<int(goal["target"]):return false
    seen.clear()
    for id in discovered:
        if not id is String or not progression_cfg["discoveries"].has(id) or seen.has(id):return false
        seen[id]=true
    return true


func _process(delta: float) -> void:
    if world_frozen or not active_game: return
    _accumulator += delta
    while _accumulator >= STEPS_PER_SECOND:
        _accumulator -= STEPS_PER_SECOND
        var start_day := day
        advance_minutes(10)
        if day != start_day:
            _accumulator = 0.0
            break

func set_frozen(value: bool) -> void:
    world_frozen = value

func _season_index(absolute_day: int) -> int:
    var length:=int(calendar_cfg.get("days_per_season",28))
    return int(posmod(absolute_day-1,length*4)/length)

func _season_day_for(absolute_day: int) -> int:
    return posmod(absolute_day-1,int(calendar_cfg.get("days_per_season",28)))+1

func _year_for(absolute_day: int) -> int:
    return int((absolute_day-1)/(int(calendar_cfg.get("days_per_season",28))*4))+1

func current_season() -> String:
    return str(calendar_cfg.get("seasons",["spring","summer","autumn","winter"])[_season_index(day)])

func season_day() -> int:
    return _season_day_for(day)

func year_number() -> int:
    return _year_for(day)

func _weather_for_day(absolute_day: int) -> String:
    var season: String=calendar_cfg.get("seasons",["spring","summer","autumn","winter"])[_season_index(absolute_day)]
    var days: Dictionary=calendar_cfg.get("weather_schedule",{}).get(season,{})
    for weather in days:
        for configured_day in days[weather]:
            if int(configured_day)==_season_day_for(absolute_day):return str(weather)
    return "sun"

func weather_name() -> String:
    return str(calendar_cfg.get("weather_names",{}).get(weather_id,"晴"))

func calendar_info() -> Dictionary:
    var season:=current_season()
    return {"season":season,"season_name":str(calendar_cfg["season_names"][season]),"day":season_day(),"year":year_number(),"weather":weather_id,"weather_name":weather_name()}

func _rain_water() -> void:
    if weather_id!="rain":return
    for i in fields.size():
        var plot: Dictionary=fields[i]
        if plot["stage"] in ["seed","seedling"] and not plot["watered"] and _crop_can_grow(str(plot.get("crop","cabbage"))):
            plot["watered"]=true
            field_changed.emit(i)

func refresh_calendar() -> void:
    # Synchronize explicit fixture/day changes without advancing any day or costs.
    weather_id=_weather_for_day(day)
    MarketV12.advance_day(market_cfg,market,day,current_season())
    _rain_water()
    changed.emit()

func get_date_text() -> String:
    return "%s %02d日" % [calendar_cfg.get("season_names",{}).get(current_season(),"春"),season_day()]

func get_time_text() -> String:
    return "%02d:%02d" % [minute / 60, minute % 60]

func select_slot(index: int) -> void:
    if index >= 0 and index < 7:
        selected_slot = index
        changed.emit()

func selected_item() -> String:
    return hotbar[selected_slot] if selected_slot >= 0 and selected_slot < hotbar.size() else ""

func item_name(id: String) -> String:
    return str(items.get(id, {}).get("name", id))

func item_description(id: String) -> String:
    return str(items.get(id, {}).get("description", ""))

func item_price(id: String, buying: bool = false) -> int:
    var base:=int(items.get(id, {}).get("buy" if buying else "sell", 0))
    return base if buying else MarketV12.price(market_cfg,market,id,base,day,current_season())

func item_count(id: String) -> int:
    if id.is_empty(): return 0
    var total := 0
    for slot in inventory:
        if slot.get("id", "") == id:
            total += int(slot.get("count", 0))
    return total

func _stack(id: String) -> int:
    return int(items.get(id, {}).get("stack", 0))

func _defaults(keys: Array, value: Variant) -> Dictionary:
    var result: Dictionary={}
    for id in keys:
        result[id]=value
    return result

func travel_to(map_id: String) -> bool:
    if not _check_world(): return false
    if not MAP_SPAWNS.has(map_id): return _fail("目的地不存在")
    if current_map==map_id: return _fail("已在当前地图")
    var routes: Dictionary = MAP_SPAWNS.get(current_map,{})
    if not routes.has(map_id): return _fail("两地不相邻，请沿路牌前往")
    var target: Vector2 = routes[map_id]
    current_map=map_id
    if map_id=="shrine":story["visited_shrine"]=true
    player_position=target
    changed.emit()
    return true

func _fresh_story() -> Dictionary:
    return {"chapter":0,"choices":{},"seen":[],"encounters":{},"visited_shrine":false}

func _highest_relation() -> int:
    var best:=0
    for id in OLD_NPC_IDS:best=maxi(best,int(npc_relations[id]))
    return best

func _completed_quest_count() -> int:
    var total:=0
    for value in quest_states.values():
        if value=="complete":total+=1
    return total

func _story_condition_lines(requirements: Dictionary) -> Array[String]:
    var result:Array[String]=[]
    for id in requirements:
        match id:
            "first_sale_rewarded":
                result.append(("✓ " if first_sale_rewarded else "待完成：")+"完成第一笔白菜买卖")
            "min_npc_relation":
                var needed:=int(requirements[id])
                result.append(("✓ " if _highest_relation()>=needed else "待完成：")+"任意居民好感≥%d（当前最高%d）"%[needed,_highest_relation()])
            "min_completed_quests":
                var needed:=int(requirements[id])
                result.append(("✓ " if _completed_quest_count()>=needed else "待完成：")+"完成居民委托%d项（当前%d）"%[needed,_completed_quest_count()])
            "commercial_or_relation":
                var needed:=int(requirements[id])
                result.append(("✓ " if business["owned"] or _highest_relation()>=needed else "待完成：")+"拥有自营商铺，或任意居民好感≥%d"%needed)
            "min_chapter":
                var needed:=int(requirements[id])
                result.append(("✓ " if int(story["chapter"])>=needed else "待完成：")+"完成前%d章"%needed)
            "visited_shrine":
                result.append(("✓ " if story["visited_shrine"] else "待完成：")+"亲自到访古渡祠")
            "min_estate_level":
                var needed:=int(requirements[id])
                result.append(("✓ " if int(estate["level"])>=needed else "待完成：")+"购买山庄，等级≥%d"%needed)
    return result

func _story_requirements_met(requirements: Dictionary) -> bool:
    for id in requirements:
        match id:
            "first_sale_rewarded":
                if not first_sale_rewarded:return false
            "min_npc_relation":
                if _highest_relation()<int(requirements[id]):return false
            "min_completed_quests":
                if _completed_quest_count()<int(requirements[id]):return false
            "commercial_or_relation":
                if not business["owned"] and _highest_relation()<int(requirements[id]):return false
            "min_chapter":
                if int(story["chapter"])<int(requirements[id]):return false
            "visited_shrine":
                if not story["visited_shrine"]:return false
            "min_estate_level":
                if int(estate["level"])<int(requirements[id]):return false
            _:
                return false
    return true

func _story_reward_lines(reward: Dictionary) -> Array[String]:
    var result:Array[String]=[]
    for id in reward.get("items",{}):
        result.append("%s ×%d"%[item_name(id),int(reward["items"][id])])
    if int(reward.get("coins",0))>0:result.append("铜钱 +%d"%int(reward["coins"]))
    if int(reward.get("relation_all",0))>0:result.append("全体居民好感 +%d"%int(reward["relation_all"]))
    if int(reward.get("thirst",0))>0:result.append("水分 +%d"%int(reward["thirst"]))
    if int(reward.get("stamina",0))>0:result.append("体力 +%d"%int(reward["stamina"]))
    return result

func _story_reward_preview(materials: Dictionary,reward: Dictionary) -> Dictionary:
    if not _can_credit(int(reward.get("coins",0))):return {"error":"铜钱已达上限，奖励仍保留"}
    # Check all material costs and simulate inventory before any mutation.
    # A consumed bun may free the slot needed by the traveler's gift.
    var candidate:Array=inventory.duplicate(true)
    for id in materials:
        if _count_in(candidate,id)<int(materials[id]):
            return {"error":"缺少"+item_name(id)}
        _remove_from(candidate,id,int(materials[id]))
    for id in reward.get("items",{}):
        var quantity:=int(reward["items"][id])
        if not _capacity_in(candidate,id,quantity):
            return {"error":"背包容量不足，奖励与材料均保留"}
        _add_to(candidate,id,quantity)
    return {"error":"","inventory":candidate}

func _apply_story_reward(preview: Dictionary,reward: Dictionary) -> void:
    inventory.assign(preview["inventory"])
    coins+=int(reward.get("coins",0))
    var relation_bonus:=int(reward.get("relation_all",0))
    if relation_bonus>0:
        for id in OLD_NPC_IDS:npc_relations[id]=mini(100,int(npc_relations[id])+relation_bonus)
    thirst=mini(100,thirst+int(reward.get("thirst",0)))
    stamina=mini(100,stamina+int(reward.get("stamina",0)))

func story_choices() -> Array[Dictionary]:
    var result:Array[Dictionary]=[]
    for chapter in story_config["chapters"]:
        if not story["choices"].has(chapter["id"]):continue
        var choice_id:String=story["choices"][chapter["id"]]
        for choice in chapter["choices"]:
            if choice["id"]==choice_id:
                result.append({"chapter_id":chapter["id"],"chapter_name":chapter["name"],"choice_id":choice_id,"choice_name":choice["name"],
                    "description":choice["description"],"reward":choice["reward"].duplicate(true),"reward_lines":_story_reward_lines(choice["reward"]),"ending":choice.get("ending","")})
                break
    return result

func story_status() -> Dictionary:
    var chapters:Array=story_config["chapters"]
    var completed:=int(story["chapter"])
    var done:=completed>=chapters.size()
    var status:Dictionary={"chapter":completed,"chapter_total":chapters.size(),"current_id":"","current_name":"浮生记·终章",
        "description":"三章故事已完成，选择记录留在浮生日记中。","requirements":{},"requirements_met":true,
        "requirement_lines":[],"choices":[],"complete":done,"current_map":"","at_location":false,
        "selected_choices":story["choices"].duplicate(true),"completed_choices":story_choices(),
        "encounter_states":story["encounters"].duplicate(true),"visited_shrine":story["visited_shrine"]}
    if done:
        var log_entries:Array=status["completed_choices"]
        if not log_entries.is_empty() and not str(log_entries.back().get("ending","")).is_empty():
            status["description"]=log_entries.back()["ending"]
        return status
    var config:Dictionary=chapters[completed]
    status["current_id"]=config["id"]
    status["current_name"]=config["name"]
    status["description"]=config["description"]
    status["requirements"]=config["requirements"].duplicate(true)
    status["requirements_met"]=_story_requirements_met(config["requirements"])
    status["requirement_lines"]=_story_condition_lines(config["requirements"])
    status["current_map"]=config["map"]
    status["at_location"]=active_game and current_map==config["map"]
    for choice in config["choices"]:
        var item:Dictionary=choice.duplicate(true)
        item["reward_lines"]=_story_reward_lines(choice["reward"])
        var preview:=_story_reward_preview({},choice["reward"])
        item["capacity_error"]=preview["error"]
        item["can_choose"]=status["at_location"] and status["requirements_met"] and str(preview["error"]).is_empty()
        status["choices"].append(item)
    return status

func story_chapter_status() -> Dictionary:
    return story_status()

func choose_story(choice_id: String) -> bool:
    if not active_game:return _fail("请先进入游戏")
    var chapters:Array=story_config["chapters"]
    var index:=int(story["chapter"])
    if index>=chapters.size():return _fail("故事已经完成，不能重复领奖")
    var config:Dictionary=chapters[index]
    if current_map!=config["map"]:return _fail("请前往对应剧情地点")
    if not _story_requirements_met(config["requirements"]):return _fail("请先完成本章目标")
    for choice in config["choices"]:
        if choice["id"]!=choice_id:continue
        var reward:Dictionary=choice["reward"]
        var preview:=_story_reward_preview({},reward)
        if not str(preview["error"]).is_empty():return _fail(preview["error"])
        _apply_story_reward(preview,reward)
        story["choices"][config["id"]]=choice_id
        story["seen"].append(config["id"])
        story["chapter"]=index+1
        changed.emit()
        notice.emit("完成剧情："+str(config["name"])+" · "+str(choice["name"]))
        return true
    return _fail("该选择不属于当前章节或已经完成")

func _encounter_time_text(start: int,end: int) -> String:
    var last:=end-1
    return "%02d:%02d–%02d:%02d"%[int(start/60),start%60,int(last/60),last%60]

func encounter_status(id: String) -> Dictionary:
    if not story_config["encounters"].has(id):return {}
    var config:Dictionary=story_config["encounters"][id]
    var result:=config.duplicate(true)
    var start:=int(config["start_minute"])
    var end:=int(config["end_minute"])
    var chapter_needed:=int(config["min_chapter"])
    var in_time:=minute>=start and minute<end
    var story_met:=int(story["chapter"])>=chapter_needed
    var claimed:=bool(story["encounters"].get(id,false))
    var at_location:bool=active_game and current_map==config["map"]
    var materials:Dictionary=config["requirements"]
    var reward:Dictionary=config["reward"]
    var preview:=_story_reward_preview(materials,reward)
    var material_met:=true
    var lines:Array[String]=[]
    if chapter_needed>0:lines.append(("✓ " if story_met else "待完成：")+"完成前%d章"%chapter_needed)
    for item_id in materials:
        var have:=item_count(item_id)
        var needed:=int(materials[item_id])
        if have<needed:material_met=false
        lines.append(("✓ " if have>=needed else "缺少：")+"%s ×%d（持有%d）"%[item_name(item_id),needed,have])
    result["start_minute"]=start
    result["end_minute"]=end
    result["min_chapter"]=chapter_needed
    result["time_text"]=_encounter_time_text(start,end)
    result["active"]=in_time and story_met and not claimed
    result["in_time_window"]=in_time
    result["requirements_met"]=story_met and material_met
    result["claimed"]=claimed
    result["completed"]=claimed
    result["at_location"]=at_location
    result["can_resolve"]=at_location and in_time and story_met and material_met and not claimed and str(preview["error"]).is_empty()
    result["requirement_lines"]=lines
    result["reward_lines"]=_story_reward_lines(reward)
    result["capacity_error"]=preview["error"]
    return result

func resolve_encounter(id: String) -> bool:
    if not active_game:return _fail("请先进入游戏")
    if not story_config["encounters"].has(id):return _fail("奇遇不存在")
    var config:Dictionary=story_config["encounters"][id]
    if current_map!=config["map"]:return _fail("请前往奇遇地点")
    if bool(story["encounters"].get(id,false)):return _fail("奇遇奖励已领取，可回顾完成记录")
    if minute<int(config["start_minute"]) or minute>=int(config["end_minute"]):return _fail("当前时段尚未开放")
    if int(story["chapter"])<int(config["min_chapter"]):return _fail("请先完成对应剧情")
    var preview:=_story_reward_preview(config["requirements"],config["reward"])
    if not str(preview["error"]).is_empty():return _fail(preview["error"])
    _apply_story_reward(preview,config["reward"])
    story["encounters"][id]=true
    changed.emit()
    notice.emit("完成奇遇："+str(config["name"]))
    return true

func _fresh_estate() -> Dictionary:
    return {"level":0,"facilities":{},"steward":false,"enabled":{},"supplies":_defaults(ESTATE_SUPPLY_IDS,0),
        "warehouse":_defaults(ESTATE_OUTPUT_IDS,0),"auto_ship":_defaults(ESTATE_OUTPUT_IDS,false),
        "farm_planted":false,"last_report":[],"last_day":0}

func _total_units(values: Dictionary) -> int:
    var total:=0
    for qty in values.values():total+=int(qty)
    return total

func estate_summary() -> Dictionary:
    var result:=estate.duplicate(true)
    result["capacity"]={}
    for id in estate_config.get("capacity",{}):result["capacity"][id]=int(estate_config["capacity"][id])
    result["supply_total"]=_total_units(estate["supplies"])
    result["warehouse_total"]=_total_units(estate["warehouse"])
    result["shop_stock_total"]=_total_units(business["stock"])
    result["shop_owned"]=bool(business["owned"])
    return result

func _estate_error(require_owned: bool = true) -> String:
    if not active_game or current_map!="estate":return "请到山庄地契台操作"
    if require_owned and int(estate["level"])<=0:return "请先购置山庄"
    return ""

func _estate_cost_error(copper: int,materials: Dictionary) -> String:
    if coins<copper:return "铜钱不足，需要%d文"%copper
    for id in materials:
        if item_count(id)<int(materials[id]):return "缺少"+item_name(id)
    return ""

func _pay_estate_cost(copper: int,materials: Dictionary) -> void:
    coins-=copper
    for id in materials:_remove_unchecked(id,int(materials[id]))

func buy_estate() -> bool:
    var error:=_estate_error(false)
    if not error.is_empty():return _fail(error)
    if int(estate["level"])!=0:return _fail("已经购置山庄")
    var locked:=progression_error("estate")
    if not locked.is_empty():return _fail(locked)
    var cost: Dictionary=estate_config["levels"]["1"]["cost"]
    error=_estate_cost_error(int(cost["coins"]),cost["items"])
    if not error.is_empty():return _fail(error)
    _pay_estate_cost(int(cost["coins"]),cost["items"])
    estate["level"]=1
    changed.emit()
    notice.emit("山庄购置成功！")
    return true

func upgrade_estate() -> bool:
    var error:=_estate_error()
    if not error.is_empty():return _fail(error)
    var level:=int(estate["level"])
    if level>=3:return _fail("山庄已达最高三级")
    var next_level:=level+1
    var cost: Dictionary=estate_config["levels"][str(next_level)]["cost"]
    error=_estate_cost_error(int(cost["coins"]),cost["items"])
    if not error.is_empty():return _fail(error)
    _pay_estate_cost(int(cost["coins"]),cost["items"])
    estate["level"]=next_level
    changed.emit()
    notice.emit("山庄升至%d级"%next_level)
    return true

func build_estate_facility(id: String) -> bool:
    var error:=_estate_error()
    if not error.is_empty():return _fail(error)
    if not estate_config["facilities"].has(id):return _fail("设施不存在")
    if estate["facilities"].has(id):return _fail("该设施已经建成")
    var config: Dictionary=estate_config["facilities"][id]
    if int(estate["level"])<int(config["level"]):return _fail("需要山庄%d级"%int(config["level"]))
    error=_estate_cost_error(0,config["cost"])
    if not error.is_empty():return _fail(error)
    _pay_estate_cost(0,config["cost"])
    estate["facilities"][id]=true
    estate["enabled"][id]=true
    changed.emit()
    notice.emit("已兴建"+str(config["name"]))
    return true

func set_estate_enabled(id: String,enabled: bool) -> bool:
    var error:=_estate_error()
    if not error.is_empty():return _fail(error)
    if not estate["facilities"].has(id):return _fail("请先兴建设施")
    if estate["enabled"][id]==enabled:return _fail("设施状态未改变")
    estate["enabled"][id]=enabled
    changed.emit()
    notice.emit("已启用设施" if enabled else "已停用设施")
    return true

func hire_estate_steward() -> bool:
    var error:=_estate_error()
    if not error.is_empty():return _fail(error)
    if estate["steward"]:return _fail("已聘请山庄管事")
    var cost:=int(estate_config["steward"]["hire_cost"])
    if coins<cost:return _fail("铜钱不足，需要%d文"%cost)
    coins-=cost
    estate["steward"]=true
    changed.emit()
    notice.emit("已聘请山庄管事老周")
    return true

func dismiss_estate_steward() -> bool:
    var error:=_estate_error()
    if not error.is_empty():return _fail(error)
    if not estate["steward"]:return _fail("山庄没有管事")
    estate["steward"]=false
    changed.emit()
    notice.emit("已解雇山庄管事，设施暂停每日生产")
    return true

func deposit_estate(item_id: String,amount: int = 1) -> bool:
    var error:=_estate_error()
    if not error.is_empty():return _fail(error)
    if not ESTATE_SUPPLY_IDS.has(item_id) or amount<=0:return _fail("原料或数量不合法")
    if item_count(item_id)<amount:return _fail("背包原料数量不足")
    if _total_units(estate["supplies"])+amount>int(estate_config["capacity"]["supplies"]):return _fail("原料仓容量不足")
    _remove_unchecked(item_id,amount)
    estate["supplies"][item_id]=int(estate["supplies"][item_id])+amount
    changed.emit()
    notice.emit("已存入%s ×%d"%[item_name(item_id),amount])
    return true

func withdraw_estate_supply(id: String,amount: int = 1) -> bool:
    var error:=_estate_error()
    if not error.is_empty():return _fail(error)
    if not ESTATE_SUPPLY_IDS.has(id) or amount<=0:return _fail("原料或数量不合法")
    if int(estate["supplies"][id])<amount:return _fail("山庄原料不足")
    if not can_add_item(id,amount):return _fail("背包容量不足，原料留在山庄")
    _add_unchecked(id,amount)
    estate["supplies"][id]=int(estate["supplies"][id])-amount
    changed.emit()
    notice.emit("已领回%s ×%d"%[item_name(id),amount])
    return true

func collect_estate(id: String,amount: int = 1) -> bool:
    var error:=_estate_error()
    if not error.is_empty():return _fail(error)
    if not ESTATE_OUTPUT_IDS.has(id) or amount<=0:return _fail("成品或数量不合法")
    if int(estate["warehouse"][id])<amount:return _fail("山庄成品不足")
    if not can_add_item(id,amount):return _fail("背包容量不足，成品留在山庄")
    _add_unchecked(id,amount)
    estate["warehouse"][id]=int(estate["warehouse"][id])-amount
    changed.emit()
    notice.emit("已领取%s ×%d"%[item_name(id),amount])
    return true

func set_estate_auto_ship(id: String,enabled: bool) -> bool:
    var error:=_estate_error()
    if not error.is_empty():return _fail(error)
    if not ESTATE_OUTPUT_IDS.has(id) or not business_cfg["stock_prices"].has(id):return _fail("该产品不可自动发往店铺")
    if estate["auto_ship"][id]==enabled:return _fail("自动发货状态未改变")
    estate["auto_ship"][id]=enabled
    changed.emit()
    notice.emit("已开启自动发货" if enabled else "已关闭自动发货")
    return true

func _estate_output_route(id: String,quantity: int) -> Dictionary:
    # Estate automatic receiving has a 100-unit aggregate shop limit. Existing
    # manual deposit_stock is deliberately unchanged; if manual stock already
    # exceeds the limit, or an entire batch does not fit, fall back to the
    # estate warehouse without splitting or losing a batch.
    var fallback: String=""
    if estate["auto_ship"][id]:
        if business["owned"] and business["stock"].has(id):
            if _total_units(business["stock"])+quantity<=int(estate_config["capacity"]["shop_auto_ship"]):
                return {"destination":"shop","reason":""}
            fallback="店铺自动收货容量不足，"
        else:fallback="尚未购置店铺，"
    if _total_units(estate["warehouse"])+quantity<=int(estate_config["capacity"]["warehouse"]):
        return {"destination":"warehouse","reason":fallback}
    return {"destination":"","reason":fallback+"山庄成品仓容量不足"}

func _estate_input_error(inputs: Dictionary) -> String:
    for id in inputs:
        if int(estate["supplies"][id])<int(inputs[id]):return "缺少"+item_name(id)
    return ""

func _estate_consume_inputs(inputs: Dictionary) -> void:
    for id in inputs:
        estate["supplies"][id]=int(estate["supplies"][id])-int(inputs[id])

func _estate_deliver_output(id: String,quantity: int,route: Dictionary) -> String:
    if route["destination"]=="shop":
        business["stock"][id]=int(business["stock"][id])+quantity
        _ledger("estate_ship","山庄转入%s ×%d"%[item_name(id),quantity])
        return "自动发往店铺"+item_name(id)+" ×%d"%quantity
    estate["warehouse"][id]=int(estate["warehouse"][id])+quantity
    return str(route["reason"])+"入仓"+item_name(id)+" ×%d"%quantity

func _estate_next_day() -> void:
    if int(estate["level"])<=0 or int(estate["last_day"])>=day:return
    # Mark first, before processing any cost or output. This is the single daily
    # idempotence guard, including midnight, fainting and independent reloads.
    estate["last_day"]=day
    var report: Array=[]
    estate["last_report"]=report
    if not estate["steward"]:
        report.append("未聘管事，设施未生产。")
        return
    var active_ids: Array[String]=[]
    # Configuration insertion order is farm, lumber, coop, mill.
    for id in estate_config["facilities"]:
        if estate["facilities"].has(id) and bool(estate["enabled"].get(id,false)):
            active_ids.append(id)
    if active_ids.is_empty():
        report.append("无启用设施，未扣日薪。")
        return
    var wage:=int(estate_config["steward"]["wage"])
    if coins<wage:
        report.append("铜钱不足，管事今日停工，未扣原料。")
        return
    coins-=wage
    report.append("已发管事日薪%d文。"%wage)
    for id in active_ids:
        var config: Dictionary=estate_config["facilities"][id]
        var name: String=config["name"]
        var inputs: Dictionary=config["inputs"]
        var output: Dictionary=config["output"]
        var item_id: String=output["id"]
        var quantity:=int(output["count"])
        if id=="farm" and not estate["farm_planted"]:
            var input_error:=_estate_input_error(inputs)
            if not input_error.is_empty():
                report.append(name+"："+input_error+"，今日未播种。")
                continue
            _estate_consume_inputs(inputs)
            estate["farm_planted"]=true
            report.append(name+"：已播种，下一有薪工作日收获。")
            continue
        # A planted farm has already paid its inputs. No replanting or additional
        # seed debit on harvest. Other facilities debit inputs only after route
        # validation, so lack of warehouse room cannot consume ingredients.
        if id!="farm":
            var input_error:=_estate_input_error(inputs)
            if not input_error.is_empty():
                report.append(name+"："+input_error+"，未生产。")
                continue
        var route:=_estate_output_route(item_id,quantity)
        if str(route["destination"]).is_empty():
            report.append(name+"："+str(route["reason"])+("，保留待收作物。" if id=="farm" else "，原料未扣。"))
            continue
        if id=="farm":estate["farm_planted"]=false
        else:_estate_consume_inputs(inputs)
        report.append(name+"："+_estate_deliver_output(item_id,quantity,route)+"。")

func _fresh_business() -> Dictionary:
    var stock: Dictionary={}
    var prices: Dictionary={}
    var warehouse: Dictionary={}
    var employees: Dictionary={}
    for id in business_cfg.get("stock_prices",{}):
        stock[id]=0
        prices[id]=int(business_cfg["stock_prices"][id]["base_price"])
    for id in business_cfg.get("production",{}):
        warehouse[business_cfg["production"][id]["output"]["id"]]=0
    for id in business_cfg.get("staff",{}):
        employees[id]={"hired":false,"role":"idle","paid_day":0}
    return {"owned":false,"open":false,"stock":stock,"prices":prices,"cash":0,"total_sales":0,"ledger":[],"employees":employees,"production":[],"warehouse":warehouse}

func business_snapshot() -> Dictionary:
    return business.duplicate(true)

func _business_error(require_owned: bool = true) -> String:
    if not active_game or current_map!="shop": return "请先来到自己的店铺"
    if require_owned and not business["owned"]: return "请先办理开业执照"
    return ""

func _ledger(type: String,message: String,amount: int = 0) -> void:
    var entries: Array=business["ledger"]
    entries.append({"day":day,"minute":minute,"type":type,"message":message,"amount":amount})
    while entries.size()>LEDGER_LIMIT:entries.pop_front()

func open_business() -> bool:
    var error:=_business_error(false)
    if not error.is_empty():return _fail(error)
    if business["owned"]:return _fail("店铺已开业，无需再次办理")
    var locked:=progression_error("shop")
    if not locked.is_empty():return _fail(locked)
    var amount:=int(business_cfg["purchase_cost"])
    if coins<amount:return _fail("铜钱不足，需要%d文办理开业"%amount)
    coins-=amount
    business["owned"]=true
    business["open"]=true
    _ledger("open","购置店铺执照",-amount)
    changed.emit()
    notice.emit("恭喜开业！可上架商品，整点营业。")
    return true

func set_shop_open(value: bool) -> bool:
    var error:=_business_error()
    if not error.is_empty():return _fail(error)
    if business["open"]==value:return _fail("营业状态未改变")
    business["open"]=value
    _ledger("switch","开始营业" if value else "暂停营业")
    changed.emit()
    notice.emit("店铺开始营业" if value else "店铺已停止营业")
    return true

func business_price_range(id: String) -> Vector2i:
    if not business_cfg["stock_prices"].has(id):return Vector2i.ZERO
    var base:=int(business_cfg["stock_prices"][id]["base_price"])
    return Vector2i(maxi(1,ceili(base*0.8)),maxi(1,floori(base*1.2)))

func business_catalog() -> Array[Dictionary]:
    var result: Array[Dictionary]=[]
    for id in business_cfg["stock_prices"]:
        result.append({"id":id,"name":item_name(id),"base_price":int(business_cfg["stock_prices"][id]["base_price"]),"price":int(business["prices"][id]),"count":int(business["stock"][id])})
    return result

func deposit_stock(id: String,qty: int) -> bool:
    var error:=_business_error()
    if not error.is_empty():return _fail(error)
    if not business["stock"].has(id) or qty<=0:return _fail("商品或数量无效")
    if item_count(id)<qty:return _fail("背包商品数量不足")
    if qty>MAX_BUSINESS_UNITS-int(business["stock"][id]):return _fail("店铺库存已达上限，商品仍保留")
    _remove_unchecked(id,qty)
    business["stock"][id]=int(business["stock"][id])+qty
    _ledger("deposit","上架%s ×%d"%[item_name(id),qty])
    changed.emit()
    notice.emit("已上架%s ×%d"%[item_name(id),qty])
    return true

func withdraw_stock(id: String,qty: int) -> bool:
    var error:=_business_error()
    if not error.is_empty():return _fail(error)
    if not business["stock"].has(id) or qty<=0:return _fail("商品或数量无效")
    if int(business["stock"][id])<qty:return _fail("店铺库存不足")
    if not can_add_item(id,qty):return _fail("背包容量不足，商品仍在货架")
    _add_unchecked(id,qty)
    business["stock"][id]=int(business["stock"][id])-qty
    _ledger("withdraw","取回%s ×%d"%[item_name(id),qty])
    changed.emit()
    notice.emit("已取回%s ×%d"%[item_name(id),qty])
    return true

func set_business_price(id: String,price: int) -> bool:
    var error:=_business_error()
    if not error.is_empty():return _fail(error)
    if not business["prices"].has(id):return _fail("商品无效")
    var allowed:=business_price_range(id)
    if price<allowed.x or price>allowed.y:return _fail("售价可调整至%d–%d文"%[allowed.x,allowed.y])
    if price==int(business["prices"][id]):return _fail("价格未改变")
    business["prices"][id]=price
    _ledger("price","%s调整售价为%d文"%[item_name(id),price])
    changed.emit()
    notice.emit("已更新售价")
    return true

func collect_business_cash() -> bool:
    var error:=_business_error()
    if not error.is_empty():return _fail(error)
    var amount:=int(business["cash"])
    if amount<=0:return _fail("没有待领取的营业收入")
    if not _can_credit(amount):return _fail("铜钱已达上限，收入仍留在店铺")
    coins+=amount
    business["cash"]=0
    _ledger("collect","提取营业收入",amount)
    changed.emit()
    notice.emit("已提取营业收入%d文"%amount)
    return true

func production_catalog() -> Array[Dictionary]:
    var result: Array[Dictionary]=[]
    for recipe in business_cfg["production"].values():result.append(recipe.duplicate(true))
    return result

func _production_error(id: String) -> String:
    var error:=_business_error()
    if not error.is_empty():return error
    if not business_cfg["production"].has(id):return "生产配方不存在"
    if business["production"].size()>=PRODUCTION_LIMIT:return "在制订单已满，最多三个"
    var ingredients: Dictionary=business_cfg["production"][id]["ingredients"]
    for item_id in ingredients:
        if item_count(item_id)<int(ingredients[item_id]):return "缺少"+item_name(item_id)
    return ""

func queue_production(id: String) -> bool:
    var error:=_production_error(id)
    if not error.is_empty():return _fail(error)
    var recipe: Dictionary=business_cfg["production"][id]
    for item_id in recipe["ingredients"]:_remove_unchecked(item_id,int(recipe["ingredients"][item_id]))
    business["production"].append({"recipe_id":id,"remaining_hours":int(recipe["hours"])})
    _ledger("queue","排入%s生产订单"%recipe["name"])
    changed.emit()
    notice.emit("已排入生产订单")
    return true

func collect_product(id: String,qty: int) -> bool:
    var error:=_business_error()
    if not error.is_empty():return _fail(error)
    if not business["warehouse"].has(id) or qty<=0:return _fail("成品或数量无效")
    if int(business["warehouse"][id])<qty:return _fail("仓储成品数量不足")
    if not can_add_item(id,qty):return _fail("背包容量不足，产品仍在仓储")
    _add_unchecked(id,qty)
    business["warehouse"][id]=int(business["warehouse"][id])-qty
    _ledger("product_collect","领取%s ×%d"%[item_name(id),qty])
    changed.emit()
    notice.emit("已领取%s ×%d"%[item_name(id),qty])
    return true

func staff_catalog() -> Array[Dictionary]:
    var result: Array[Dictionary]=[]
    for entry in business_cfg["staff"].values():result.append(entry.duplicate(true))
    return result

func hire_employee(id: String) -> bool:
    var error:=_business_error()
    if not error.is_empty():return _fail(error)
    if not business["employees"].has(id):return _fail("员工不存在")
    var person: Dictionary=business["employees"][id]
    if person["hired"]:return _fail("已雇佣该员工")
    var config: Dictionary=business_cfg["staff"][id]
    var amount:=int(config["hire_cost"])
    if coins<amount:return _fail("铜钱不足，需要%d文"%amount)
    coins-=amount
    person["hired"]=true
    person["role"]="idle"
    person["paid_day"]=day
    _ledger("hire","雇佣"+str(config["name"]),-amount)
    changed.emit()
    notice.emit("已雇佣"+str(config["name"]))
    return true

func assign_employee(id: String,role: String) -> bool:
    var error:=_business_error()
    if not error.is_empty():return _fail(error)
    if not business["employees"].has(id) or role not in BUSINESS_ROLES:return _fail("员工或岗位无效")
    var person: Dictionary=business["employees"][id]
    if not person["hired"]:return _fail("请先雇佣员工")
    if person["role"]==role:return _fail("岗位未改变")
    person["role"]=role
    var role_name: String={"idle":"休息","sales":"销售","production":"生产"}[role]
    _ledger("assign",str(business_cfg["staff"][id]["name"])+"调整岗位："+role_name)
    changed.emit()
    notice.emit("已安排岗位："+role_name)
    return true

func _pay_employee(id: String,record_unpaid: bool = false) -> bool:
    var person: Dictionary=business["employees"][id]
    var config: Dictionary=business_cfg["staff"][id]
    if not person["hired"] or int(person["paid_day"])>=day:return false
    var amount:=int(config["wage"])
    if coins<amount:
        if record_unpaid:_ledger("wage_unpaid",str(config["name"])+"工资不足，当天停工")
        return false
    coins-=amount
    person["paid_day"]=day
    _ledger("wage",str(config["name"])+"当日工资",-amount)
    return true

func pay_employee(id: String) -> bool:
    var error:=_business_error()
    if not error.is_empty():return _fail(error)
    if not business["employees"].has(id):return _fail("员工不存在")
    var person: Dictionary=business["employees"][id]
    if not person["hired"]:return _fail("员工尚未雇佣")
    if int(person["paid_day"])>=day:return _fail("今天工资已结清")
    if not _pay_employee(id):return _fail("铜钱不足，员工当天暂停工作")
    changed.emit()
    notice.emit("当日工资已补缴")
    return true

func _staff_working(role: String) -> bool:
    for person in business["employees"].values():
        if person["hired"] and person["role"]==role and int(person["paid_day"])==day:return true
    return false

func _business_hour(hour: int) -> void:
    if not business["owned"] or hour<9 or hour>18:return
    # Shop workers may operate from other maps. One action per system per hour;
    # multiple people on the same role never multiply transactions.
    if business["open"] and (current_map=="shop" or _staff_working("sales")):
        for id in business_cfg["stock_prices"]:
            if int(business["stock"][id])<=0:continue
            var price:=int(business["prices"][id])
            var base:=int(business_cfg["stock_prices"][id]["base_price"])
            if price>base and hour%2!=0:continue
            if price>MAX_BUSINESS_CASH-int(business["cash"]) or int(business["total_sales"])>=MAX_BUSINESS_UNITS:continue
            business["stock"][id]=int(business["stock"][id])-1
            business["cash"]=int(business["cash"])+price
            business["total_sales"]=int(business["total_sales"])+1
            _ledger("sale","售出%s ×1"%item_name(id),price)
            MarketV12.record_sale(market_cfg,market,id,1,day)
            business_sale.emit(id,price)
            if current_map=="shop":notice.emit("卖出%s，收入%d文"%[item_name(id),price])
            break
    if not business["production"].is_empty() and (current_map=="shop" or _staff_working("production")):
        var job: Dictionary=business["production"][0]
        var recipe: Dictionary=business_cfg["production"][job["recipe_id"]]
        var output: Dictionary=recipe["output"]
        var id: String=output["id"]
        var quantity:=int(output["count"])
        if int(job["remaining_hours"])==1 and quantity>MAX_BUSINESS_UNITS-int(business["warehouse"][id]):return
        job["remaining_hours"]=int(job["remaining_hours"])-1
        if int(job["remaining_hours"])<=0:
            business["warehouse"][id]=int(business["warehouse"][id])+quantity
            business["production"].pop_front()
            _ledger("production","完成%s ×%d"%[recipe["name"],quantity])
            if current_map=="shop":notice.emit("生产完成：%s"%recipe["name"])

func _business_next_day() -> void:
    if not business["owned"]:return
    for id in business_cfg["staff"]:
        var person: Dictionary=business["employees"][id]
        if person["hired"] and person["role"]!="idle":_pay_employee(id,true)

func garden_expanded()->bool:
    return bool(garden.get("expanded",false))

func garden_expansion_status()->Dictionary:
    var row:=GardenV14.expansion_status(garden_cfg,garden,day,int(progression["home_level"]),coins,_market_inventory_counts())
    if not active_game or current_map!="yard":
        if bool(row.get("ok",false)):
            row["ok"]=false;row["available"]=false;row["error"]="请到后院扩建"
    row["can_expand"]=bool(row.get("ok",false))
    return row

func expand_garden()->bool:
    if not active_game or current_map!="yard":return _fail("请到后院扩建")
    var result:=garden_expansion_status()
    if not result["ok"]:return _fail(str(result["error"]))
    if not GardenV14.commit_expansion(garden_cfg,garden):return _fail("庭院扩建状态已改变")
    _pay_estate_cost(int(result["cost_coins"]),result["materials"])
    changed.emit()
    notice.emit("庭院扩建完成：东园可建造区域已开放。")
    garden_expanded_signal.emit()
    return true

func _garden_theme_ui(row:Dictionary)->Dictionary:
    if row.is_empty():return row
    row["reward_lines"]=_story_reward_lines(row.get("reward",{}))
    var error:=""
    if not active_game or current_map!="yard":error="请到后院领取主题奖励"
    elif row.get("claimed",false):error="主题奖励已经领取"
    elif not row.get("qualifies",false):error="当前庭院布局尚未满足主题"
    else:
        var preview:=_story_reward_preview({},row.get("reward",{}))
        error=str(preview["error"])
    row["can_claim"]=error.is_empty()
    row["error"]=error
    var invite:=GardenV14.can_invite(garden_cfg,garden,buildings,building_catalog,day,str(row["id"]))
    row["can_invite"]=active_game and current_map=="yard" and bool(invite["ok"])
    row["invite_error"]="请到后院邀请" if not active_game or current_map!="yard" else str(invite.get("error",""))
    return row

func garden_themes()->Array[Dictionary]:
    var rows:Array[Dictionary]=[]
    for row in GardenV14.themes(garden_cfg,garden,buildings,building_catalog):rows.append(_garden_theme_ui(row))
    return rows

func garden_theme_status(id:String)->Dictionary:
    return _garden_theme_ui(GardenV14.theme_status(garden_cfg,garden,buildings,building_catalog,id))

func claim_garden_theme(id:String)->bool:
    if not active_game or current_map!="yard":return _fail("请到后院领取主题奖励")
    var status:=GardenV14.theme_status(garden_cfg,garden,buildings,building_catalog,id)
    if status.is_empty():return _fail("未知造园主题")
    if status["claimed"]:return _fail("造园主题奖励已经领取")
    if not status["qualifies"]:return _fail("当前庭院布局尚未满足主题")
    var preview:=_story_reward_preview({},status["reward"])
    if not str(preview["error"]).is_empty():return _fail(str(preview["error"]))
    if not GardenV14.commit_theme(garden_cfg,garden,buildings,building_catalog,id):return _fail("主题状态已改变")
    _apply_story_reward(preview,status["reward"])
    changed.emit()
    notice.emit("造园主题奖励已领取："+str(status["name"]))
    return true

func invite_garden_visitor(theme_id:String)->bool:
    if not active_game or current_map!="yard":return _fail("请到后院邀请赏园来客")
    var result:=GardenV14.can_invite(garden_cfg,garden,buildings,building_catalog,day,theme_id)
    if not bool(result["ok"]):return _fail(str(result["error"]))
    if not GardenV14.commit_invite(garden_cfg,garden,buildings,building_catalog,day,theme_id):return _fail("邀请状态已改变")
    changed.emit()
    notice.emit("赏园来客已邀请，次日9:00至18:00等候。")
    return true

func garden_visitor_status()->Dictionary:
    var row:=GardenV14.visitor_status(garden_cfg,garden,buildings,building_catalog,day,minute,current_map)
    row["reward_lines"]=_story_reward_lines(row.get("reward",{}))
    if bool(row.get("can_claim",false)):
        var preview:=_story_reward_preview({},row.get("reward",{}))
        if not str(preview["error"]).is_empty():
            row["can_claim"]=false;row["available"]=false;row["reason"]=str(preview["error"])
    if not active_game:row["can_claim"]=false;row["available"]=false
    return row

func claim_garden_visitor()->bool:
    if not active_game or current_map!="yard":return _fail("请到后院与赏园来客交谈")
    var status:=garden_visitor_status()
    if not bool(status.get("can_claim",false)):return _fail(str(status.get("reason","当前没有可领取的赏园回礼")))
    var reward:Dictionary=status["reward"]
    var preview:=_story_reward_preview({},reward)
    if not str(preview["error"]).is_empty():return _fail(str(preview["error"]))
    if not GardenV14.commit_visitor(garden_cfg,garden,buildings,building_catalog,day,minute):return _fail("赏园状态已改变")
    _apply_story_reward(preview,reward)
    changed.emit()
    notice.emit("赏园回礼已领取："+str(status.get("name","来客")))
    return true

func garden_summary()->Dictionary:
    var expansion:=garden_expansion_status()
    var rows:=garden_themes()
    var qualified:=0
    var claimed:=0
    for row in rows:
        if row["qualifies"]:qualified+=1
        if row["claimed"]:claimed+=1
    var expanded:=garden_expanded()
    return {"expanded":expanded,"expansion":expansion,"can_expand":expansion["can_expand"],"themes":rows,"visitor":garden_visitor_status(),"qualified_count":qualified,"claimed_count":claimed,"theme_count":rows.size(),"grid_width":36 if expanded else 20,"grid_height":20 if expanded else 12,"buildable_cells":294 if expanded else 98}


func build_catalog() -> Array[Dictionary]:
    var result: Array[Dictionary]=[]
    for entry in building_catalog.values(): result.append(entry.duplicate(true))
    return result

func _build_size(kind: String,rotation: int) -> Vector2i:
    var raw: Array=building_catalog[kind]["size"]
    var size:=Vector2i(int(raw[0]),int(raw[1]))
    return Vector2i(size.y,size.x) if rotation==1 else size

func _rotation_valid(kind: String,rotation: int) -> bool:
    return rotation==0 or (rotation==1 and bool(building_catalog[kind]["rotate"]))

func _footprint(kind: String,cell: Vector2i,rotation: int) -> Rect2i:
    return Rect2i(cell,_build_size(kind,rotation))

func _legal_build_cell(kind: String,footprint: Rect2i,expanded:bool=false) -> String:
    # A complete footprint must fit entirely in one region; the x18–19
    # connector stays clear, as do protected east rows 6 and 12.
    var old_region:=Rect2i(4,2,14,8)
    var east_region:=Rect2i(20,2,14,16)
    var in_old:=old_region.encloses(footprint)
    var in_east:=expanded and east_region.encloses(footprint)
    if not in_old and not in_east:return "超出后院可建范围（东园需扩建）"
    for y in range(footprint.position.y,footprint.end.y):
        for x in range(footprint.position.x,footprint.end.x):
            if y==6 or (in_east and y==12):return "保留主路，不能在这里建造"
            if kind=="coop" and ((in_old and (x<10 or y<7)) or (in_east and y<13)):
                return "鸡舍只能建在右下室外区域"
    return ""

func find_building(cell: Vector2i) -> String:
    for id in buildings:
        var built: Dictionary=buildings[id]
        if _footprint(built["kind"],Vector2i(built["x"],built["y"]),int(built["rotation"])).has_point(cell):
            return str(id)
    return ""

func build_error(kind: String,cell: Vector2i,rotation: int = 0) -> String:
    var locked:=progression_error("build")
    if not locked.is_empty():return locked
    if not active_game or current_map!="yard": return "只能在后院建造"
    if not building_catalog.has(kind): return "未知的设施"
    if not _rotation_valid(kind,rotation): return "此设施不支持该方向"
    var footprint:=_footprint(kind,cell,rotation)
    var legal:=_legal_build_cell(kind,footprint,garden_expanded())
    if not legal.is_empty(): return legal
    # Feet collider is centered four pixels above the foot anchor. Give it a
    # conservative radius plus tolerance to avoid creating geometry on the player.
    var world_bounds:=Rect2(Vector2(footprint.position*BUILD_CELL_SIZE),Vector2(footprint.size*BUILD_CELL_SIZE))
    var foot_bounds:=Rect2(player_position+Vector2(-8,-12),Vector2(16,16))
    if world_bounds.intersects(foot_bounds,true): return "请先离开设施占格"
    for id in buildings:
        var other: Dictionary=buildings[id]
        var existing:=_footprint(other["kind"],Vector2i(other["x"],other["y"]),int(other["rotation"]))
        if existing.intersects(footprint): return "与已建设施重叠"
    var cost: Dictionary=building_catalog[kind]["cost"]
    for id in cost:
        if item_count(id)<int(cost[id]): return "缺少"+item_name(id)
    return ""

func place_build(kind: String,cell: Vector2i,rotation: int = 0) -> String:
    if not _check_world(): return ""
    var error:=build_error(kind,cell,rotation)
    if not error.is_empty():
        notice.emit(error)
        return ""
    var config: Dictionary=building_catalog[kind]
    var cost: Dictionary=config["cost"]
    for item_id in cost:
        _remove_unchecked(item_id,int(cost[item_id]))
    var id: String="b%d"%next_build_id
    next_build_id+=1
    buildings[id]={"id":id,"kind":kind,"x":cell.x,"y":cell.y,"rotation":rotation,"animals":[],"eggs":0}
    changed.emit()
    notice.emit("已建成"+str(config["name"]))
    return id

func remove_build(id: String) -> bool:
    if not _check_world(): return false
    if current_map!="yard" or not buildings.has(id): return _fail("找不到可拆除的后院设施")
    var entry: Dictionary=buildings[id]
    if entry["kind"]=="coop" and (not entry["animals"].is_empty() or int(entry["eggs"])>0):
        return _fail("鸡舍内还有鸡或鸡蛋，不能拆除")
    var config: Dictionary=building_catalog[entry["kind"]]
    var refund: Dictionary=config["cost"]
    var candidate: Array=inventory.duplicate(true)
    # Capacity for all refund items evaluated in one simulated transaction.
    for item_id in refund:
        var quantity:=int(refund[item_id])
        if not _capacity_in(candidate,item_id,quantity):
            return _fail("背包容量不足，设施原样保留")
        _add_to(candidate,item_id,quantity)
    inventory.assign(candidate)
    buildings.erase(id)
    changed.emit()
    notice.emit("已拆除"+str(config["name"])+"，材料全额返还")
    return true

func coop_info(id: String) -> Dictionary:
    var entry: Dictionary=buildings.get(id,{})
    return entry.duplicate(true) if entry.get("kind","")=="coop" else {}

func _coop_error(id: String) -> String:
    if not active_game or current_map!="yard": return "请在后院照料鸡舍"
    var entry: Dictionary=buildings.get(id,{})
    if entry.get("kind","")!="coop": return "这里不是鸡舍"
    return ""

func add_chick(id: String) -> bool:
    var error:=_coop_error(id)
    if not error.is_empty(): return _fail(error)
    var entry: Dictionary=buildings[id]
    var animals: Array=entry["animals"]
    if animals.size()>=COOP_CAPACITY: return _fail("鸡舍已满，最多两只")
    if item_count("chick")<1: return _fail("背包中没有雏鸡")
    _remove_unchecked("chick",1)
    animals.append({"age":0,"fed":false})
    changed.emit()
    notice.emit("已添入一只雏鸡")
    return true

func feed_coop(id: String) -> bool:
    var error:=_coop_error(id)
    if not error.is_empty(): return _fail(error)
    var animals: Array=buildings[id]["animals"]
    if animals.is_empty(): return _fail("鸡舍没有鸡")
    var quantity:=0
    for animal in animals:
        if not bool(animal["fed"]):quantity+=1
    if quantity==0: return _fail("今天已经全部喂过")
    if item_count("feed")<quantity: return _fail("谷料不足，需要%d份"%quantity)
    _remove_unchecked("feed",quantity)
    for animal in animals:animal["fed"]=true
    changed.emit()
    notice.emit("已喂养%d只鸡"%quantity)
    return true

func collect_eggs(id: String) -> bool:
    var error:=_coop_error(id)
    if not error.is_empty():return _fail(error)
    var entry: Dictionary=buildings[id]
    var quantity:=int(entry["eggs"])
    if quantity<=0:return _fail("暂时没有鸡蛋")
    if not can_add_item("egg",quantity):return _fail("背包容量不足，鸡蛋保留在鸡舍")
    _add_unchecked("egg",quantity)
    entry["eggs"]=0
    changed.emit()
    notice.emit("收取鸡蛋 ×%d"%quantity)
    return true

func _advance_animals() -> void:
    for entry in buildings.values():
        if entry["kind"]!="coop":continue
        for animal in entry["animals"]:
            if bool(animal["fed"]):
                if int(animal["age"])==0:
                    animal["age"]=1
                else:
                    entry["eggs"]=int(entry["eggs"])+1
            animal["fed"]=false

func _fresh_enemy_hp() -> Dictionary:
    var result: Dictionary={}
    for id in ENEMY_IDS:
        result[id]=int(enemies.get(id,{}).get("health",0))
    return result

func equip_item(id: String) -> bool:
    if not active_game: return _fail("请先进入游戏")
    var slot: String = items.get(id,{}).get("equip_slot","")
    if not EQUIP_SLOTS.has(slot) or item_count(id)!=1:
        return _fail("该物品不可装备或背包中没有")
    if equipment[slot]==id: return _fail("已经装备"+item_name(id))
    equipment[slot]=id
    changed.emit()
    notice.emit("已装备："+item_name(id))
    return true

func unequip(slot: String) -> bool:
    if not active_game: return _fail("请先进入游戏")
    if not EQUIP_SLOTS.has(slot) or str(equipment.get(slot,"")).is_empty():
        return _fail("装备栏为空或无效")
    var id: String=equipment[slot]
    equipment[slot]=""
    changed.emit()
    notice.emit("已卸下："+item_name(id))
    return true

func _equipped_bonus(slot: String, attr: String) -> int:
    var id: String=equipment.get(slot,"")
    if id.is_empty() or item_count(id)!=1: return 0
    return maxi(0,int(items.get(id,{}).get(attr,0)))

func attack_power() -> int:
    return 7+_equipped_bonus("weapon","attack_bonus")

func armor_bonus() -> int:
    return _equipped_bonus("armor","armor_bonus")

func _check_forest() -> bool:
    if not _check_world(): return false
    if current_map!="forest": return _fail("这里不能交战或拾取林地战利品")
    if health<=0: return _fail("已无法行动")
    return true

func attack_enemy(id: String) -> bool:
    if not _check_forest(): return false
    if not enemies.has(id) or not enemy_hp.has(id): return _fail("没有可以攻击的目标")
    if int(enemy_hp[id])<=0: return _fail("敌人已被击退")
    var cost:=_energy(2)
    if stamina<cost: return _fail("体力不足，吃点东西或撤退休息")
    stamina-=cost
    var damage:=attack_power()
    enemy_hp[id]=maxi(0,int(enemy_hp[id])-damage)
    if int(enemy_hp[id])>0:
        changed.emit()
        notice.emit("命中%s，造成%d点伤害"%[enemies[id]["name"],damage])
        return true
    # Reward once, on the successful transition from alive to zero HP.
    var loot: Dictionary=enemies[id]["loot"]
    var item_id: String=loot["id"]
    var quantity: int=int(loot["count"])
    if can_add_item(item_id,quantity):
        _add_unchecked(item_id,quantity)
        changed.emit()
        notice.emit("击退%s，获得%s ×%d"%[enemies[id]["name"],item_name(item_id),quantity])
    else:
        pending_loot[id]=int(pending_loot[id])+quantity
        changed.emit()
        notice.emit("背包已满，战利品留在原地")
    return true

func receive_damage(amount: int) -> bool:
    if not _check_forest(): return false
    if amount<=0: return _fail("伤害数值无效")
    var damage:=maxi(1,amount-armor_bonus())
    health=maxi(0,health-damage)
    if health==0:
        # sleep_day freezes and redirects a forest faint BEFORE emitting any
        # gameplay signal. This prevents the old world overwriting return spawn.
        sleep_day(true)
    else:
        changed.emit()
        notice.emit("受到%d点伤害，注意体力与健康"%damage)
    return true

func collect_loot(enemy_id: String) -> bool:
    if not _check_forest(): return false
    if not enemies.has(enemy_id) or not pending_loot.has(enemy_id): return _fail("这里没有战利品")
    var quantity: int=int(pending_loot[enemy_id])
    if quantity<=0: return _fail("战利品已经拾取")
    var loot: Dictionary=enemies[enemy_id]["loot"]
    var item_id: String=loot["id"]
    if not can_add_item(item_id,quantity): return _fail("背包容量不足，战利品保留")
    _add_unchecked(item_id,quantity)
    pending_loot[enemy_id]=0
    changed.emit()
    notice.emit("拾取%s ×%d"%[item_name(item_id),quantity])
    return true

func _fresh_social_claims() -> Dictionary:
    var result: Dictionary={}
    for id in NPC_IDS:result[id]=[]
    return result

func relationship_title(id: String) -> String:
    var relation:=int(npc_relations.get(id,0))
    var title: String="初识"
    for entry in social_cfg.get("titles",[]):
        if relation>=int(entry["threshold"]):title=str(entry["name"])
    return title

func _birthday_today(id: String) -> bool:
    var birthday: Dictionary = social_cfg.get("npcs",{}).get(id,{}).get("birthday",{})
    return birthday.get("season","")==current_season() and int(birthday.get("day",0))==season_day()

func social_status(id: String) -> Dictionary:
    if not npcs.has(id):return {}
    var milestone: Dictionary={}
    for entry in social_cfg["milestones"]:
        if int(entry["threshold"]) not in social_claims[id]:
            milestone=entry
            break
    var threshold:=int(milestone.get("threshold",0))
    var reward_id: String=milestone.get("reward_id","")
    var reward_count:=int(milestone.get("reward_count",0))
    var coins_reward:=int(milestone.get("reward_coins",0))
    var relation:=int(npc_relations[id])
    var birthday: Dictionary=social_cfg["npcs"][id]["birthday"]
    var eligible:=threshold>0 and relation>=threshold
    return {"id":id,"name":npcs[id]["name"],"relation":relation,"title":relationship_title(id),
        "birthday_season":birthday["season"],"birthday_day":int(birthday["day"]),"birthday_today":_birthday_today(id),
        "next_threshold":threshold,"reward_id":reward_id,"reward_count":reward_count,"reward_coins":coins_reward,
        "eligible":eligible,"can_claim":eligible and active_game and current_map==str(npc_schedule(id).get("map","village")) and _can_credit(coins_reward) and (reward_id.is_empty() or can_add_item(reward_id,reward_count))}

func claim_social_reward(id: String) -> bool:
    if not active_game or not npcs.has(id):return _fail("居民不存在")
    if current_map!=str(npc_schedule(id).get("map","village")):return _fail("请到居民所在地点领取交情回礼")
    var status:=social_status(id)
    if int(status["next_threshold"])==0:return _fail("交情回礼已全部领取")
    if not bool(status["eligible"]):return _fail("好感尚未达到下一阶段")
    if not _can_credit(int(status["reward_coins"])):return _fail("铜钱已达上限，回礼仍可领取")
    if not bool(status["can_claim"]):return _fail("背包容量不足，回礼仍可领取")
    var reward: String=status["reward_id"]
    if not reward.is_empty():_add_unchecked(reward,int(status["reward_count"]))
    coins+=int(status["reward_coins"])
    social_claims[id].append(int(status["next_threshold"]))
    changed.emit()
    notice.emit("已领取%s的交情回礼"%status["name"])
    return true

func talk_to(npc_id: String) -> String:
    if not active_game or not npcs.has(npc_id):
        notice.emit("没有可交谈的居民")
        return ""
    if npc_id in NEW_NPC_IDS and current_map!=str(npc_schedule(npc_id).get("map","")):
        notice.emit("请先前往居民所在地点");return ""
    if not npc_talked[npc_id]:
        npc_talked[npc_id]=true
        npc_relations[npc_id]=mini(100,int(npc_relations[npc_id])+1)
        changed.emit()
    var social: Dictionary=social_cfg["npcs"][npc_id]
    return str(npc_schedule(npc_id).get("dialogue",""))+" "+str(npcs[npc_id]["dialogue"])+" "+str(social["season_dialogue"][current_season()])+" "+str(social["title_dialogue"][relationship_title(npc_id)])

func gift_to(npc_id: String, item_id: String) -> bool:
    if not active_game or not npcs.has(npc_id): return _fail("没有可赠礼的居民")
    if npc_id in NEW_NPC_IDS and current_map!=str(npc_schedule(npc_id).get("map","")):return _fail("请先前往居民所在地点")
    var person: Dictionary=npcs[npc_id]
    if item_id!=person["liked_item"]: return _fail("%s喜欢%s"%[person["name"],item_name(person["liked_item"])])
    if npc_gifted[npc_id]: return _fail("今日已赠礼，明天再来")
    if item_count(item_id)<1: return _fail("背包中没有"+item_name(item_id))
    _remove_unchecked(item_id,1)
    npc_gifted[npc_id]=true
    var birthday:=_birthday_today(npc_id)
    npc_relations[npc_id]=mini(100,int(npc_relations[npc_id])+(8 if birthday else 4))
    changed.emit()
    notice.emit("%s收到了生日礼物，好感提升。"%person["name"] if birthday else "%s收到了礼物，好感提升。"%person["name"])
    return true

func festival_status() -> Dictionary:
    var season:=current_season()
    for entry in festivals.values():
        if entry["season"]!=season:continue
        var result: Dictionary=entry.duplicate(true)
        var key: String="%d_%s"%[year_number(),entry["id"]]
        result["key"]=key
        result["year"]=year_number()
        result["day"]=int(entry["day"])
        result["current_day"]=season_day()
        result["active"]=season_day()==int(entry["day"])
        result["claimed"]=bool(festival_claims.get(key,false))
        result["reward_coins"]=int(entry["reward_coins"])
        result["reward_relation"]=int(entry["reward_relation"])
        return result
    return {}

func _festival_error() -> String:
    if not active_game or current_map!="village":return "请到村庄参加节庆"
    var status:=festival_status()
    if status.is_empty() or not bool(status["active"]):return "节庆尚未到来，本季十四日举行"
    if bool(status["claimed"]):return "今年的节庆已经参加"
    if not _can_credit(int(status["reward_coins"])):return "铜钱已达上限，奖励仍保留"
    for id in status["requirements"]:
        if item_count(id)<int(status["requirements"][id]):return "缺少"+item_name(id)
    return ""

func can_join_festival() -> bool:
    return _festival_error().is_empty()

func join_festival() -> bool:
    var error:=_festival_error()
    if not error.is_empty():return _fail(error)
    var status:=festival_status()
    for id in status["requirements"]:_remove_unchecked(id,int(status["requirements"][id]))
    coins+=int(status["reward_coins"])
    for id in OLD_NPC_IDS:npc_relations[id]=mini(100,int(npc_relations[id])+int(status["reward_relation"]))
    festival_claims[status["key"]]=true
    changed.emit()
    notice.emit("参加%s，邻里同庆！获得%d文。"%[status["name"],status["reward_coins"]])
    return true

func quest_for(npc_id: String) -> Dictionary:
    for quest in quests.values():
        if quest.get("npc_id","")==npc_id:
            return quest.duplicate(true)
    return {}

func accept_quest(id: String) -> bool:
    if not active_game: return _fail("请先进入游戏")
    if not quests.has(id): return _fail("委托不存在")
    if quest_states[id]!="available": return _fail("委托已经接取或完成")
    quest_states[id]="active"
    changed.emit()
    notice.emit("已接取委托："+str(quests[id]["name"]))
    return true

func _quest_error(id: String) -> String:
    if not active_game: return "请先进入游戏"
    if not quests.has(id): return "委托不存在"
    if quest_states[id]!="active": return "委托未接取或已完成"
    if not _can_credit(int(quests[id]["reward_coins"])):return "铜钱已达上限，委托仍可提交"
    var requirements: Dictionary=quests[id]["requirements"]
    for item_id in requirements:
        if item_count(item_id)<int(requirements[item_id]):
            return "委托材料不足："+item_name(item_id)
    return ""

func can_complete_quest(id: String) -> bool:
    return _quest_error(id).is_empty()

func complete_quest(id: String) -> bool:
    var error:=_quest_error(id)
    if not error.is_empty(): return _fail(error)
    var quest: Dictionary=quests[id]
    var requirements: Dictionary=quest["requirements"]
    var person_id: String=quest["npc_id"]
    # All quantities are checked above before any mutation; only one signal
    # publishes the consumption, relation, reward and final quest state.
    for item_id in requirements:
        _remove_unchecked(item_id,int(requirements[item_id]))
    quest_states[id]="complete"
    coins+=int(quest["reward_coins"])
    npc_relations[person_id]=mini(100,int(npc_relations[person_id])+int(quest["reward_relation"]))
    changed.emit()
    notice.emit("委托完成：%s，奖励%d文。"%[quest["name"],quest["reward_coins"]])
    return true

func shop_price(id: String,buying: bool) -> int:
    var base:=int(shops.get("lin",{}).get("buy" if buying else "sell",{}).get(id,0))
    return base if buying else MarketV12.price(market_cfg,market,id,base,day,current_season())

func shop_items(buying: bool) -> Array[Dictionary]:
    var result: Array[Dictionary]=[]
    var prices: Dictionary=shops.get("lin",{}).get("buy" if buying else "sell",{})
    for id in prices:
        result.append({"id":id,"name":item_name(id),"price":shop_price(id,buying)})
    return result

func shop_buy(id: String,quantity: int = 1) -> bool:
    if not active_game: return _fail("请先进入游戏")
    var price:=shop_price(id,true)
    if price<=0 or quantity<1 or quantity>99: return _fail("该物品不能购买或数量无效")
    if quantity>coins/price: return _fail("铜钱不足")
    if not can_add_item(id,quantity): return _fail("背包已满")
    _add_unchecked(id,quantity)
    coins-=price*quantity
    changed.emit()
    notice.emit("购入%s ×%d" % [item_name(id),quantity])
    return true

func shop_sell(id: String,quantity: int = 1) -> bool:
    if not active_game: return _fail("请先进入游戏")
    var price:=shop_price(id,false)
    if price<=0 or quantity<1 or quantity>99: return _fail("该物品不能出售或数量无效")
    if item_count(id)<quantity: return _fail("物品数量不足")
    return _settle_sale(id,quantity,price)

func _fresh_gathered() -> Dictionary:
    var result: Dictionary = {}
    for node_id in FORAGE_NODES:
        result[node_id] = false
    return result

func _count_in(slots: Array, id: String) -> int:
    var total := 0
    for slot in slots:
        if slot.get("id","") == id:
            total += int(slot.get("count",0))
    return total

func _capacity_in(slots: Array, id: String, quantity: int) -> bool:
    var max_stack := _stack(id)
    if quantity <= 0 or max_stack <= 0: return false
    if items[id].get("kind", "") == "tool":
        return quantity == 1 and _count_in(slots,id) == 0 and slots.any(func(slot): return slot["id"] == "")
    var capacity := 0
    for slot in slots:
        if slot["id"] == id:
            capacity += max_stack - int(slot["count"])
        elif slot["id"] == "":
            capacity += max_stack
    return capacity >= quantity

func can_add_item(id: String, quantity: int = 1) -> bool:
    return _capacity_in(inventory,id,quantity)

func add_item(id: String, quantity: int = 1) -> bool:
    if not can_add_item(id,quantity): return _fail("背包已满或物品无效")
    _add_unchecked(id,quantity)
    changed.emit()
    return true

func _add_to(slots: Array,id: String,quantity: int) -> void:
    var remaining := quantity
    var max_stack := _stack(id)
    # Fill compatible partial stacks before free slots.
    for slot in slots:
        if slot["id"] == id:
            var take := mini(max_stack - int(slot["count"]), remaining)
            slot["count"] = int(slot["count"]) + take
            remaining -= take
            if remaining == 0: return
    for i in slots.size():
        if slots[i]["id"] == "":
            var take := mini(max_stack, remaining)
            slots[i] = {"id":id, "count":take}
            remaining -= take
            if remaining == 0: return

func _add_unchecked(id: String, quantity: int) -> void:
    _add_to(inventory,id,quantity)

func remove_item(id: String, quantity: int = 1) -> bool:
    if quantity <= 0 or item_count(id)<quantity: return _fail("物品数量不足")
    if items.get(id,{}).get("kind","") == "tool": return _fail("工具不能丢弃")
    _remove_unchecked(id,quantity)
    changed.emit()
    return true

func _remove_from(slots: Array,id: String,quantity: int) -> void:
    var remaining := quantity
    for i in range(slots.size()-1,-1,-1):
        if slots[i]["id"] == id:
            var take := mini(remaining,int(slots[i]["count"]))
            slots[i]["count"] = int(slots[i]["count"]) - take
            if slots[i]["count"] == 0: slots[i] = {"id":"","count":0}
            remaining -= take
            if remaining == 0: return

func _remove_unchecked(id: String, quantity: int) -> void:
    _remove_from(inventory,id,quantity)

func _fail(reason: String) -> bool:
    notice.emit(reason)
    return false

# Stable implicit cabbage representation preserves old plot bytes. New crops
# add only their crop ID and elapsed watered days.
func _crop_for_seed(seed_id:String)->String:
    for id in crops:
        if crops[id]["seed"]==seed_id:return str(id)
    return ""

func _crop_can_grow(crop_id:String)->bool:
    return current_season() in crops.get(crop_id,{}).get("seasons",[])

func _season_text(seasons:Array)->String:
    var names:Array[String]=[]
    for season in seasons:names.append(str(calendar_cfg["season_names"].get(season,season)))
    return "、".join(names)

func assign_seed(seed_id:String)->bool:
    if not active_game or _crop_for_seed(seed_id).is_empty():return _fail("请选择有效种子")
    if item_count(seed_id)<1:return _fail("背包中没有这种种子")
    hotbar[3]=seed_id
    selected_slot=3
    changed.emit()
    notice.emit("已选择"+item_name(seed_id))
    return true

func seed_catalog()->Array[Dictionary]:
    var result:Array[Dictionary]=[]
    for id in crops:
        var c:Dictionary=crops[id]
        var seed_id:String=c["seed"]
        result.append({"id":id,"crop_id":id,"seed_id":seed_id,"harvest_id":c["harvest"],"name":c["name"],"seed_name":item_name(seed_id),"seasons":c["seasons"].duplicate(),"season_names":_season_text(c["seasons"]),"growth_days":int(c["days"]),"yield":int(c["yield"]),"water_cost":int(c["water_cost"]),"can_plant":_crop_can_grow(id),"in_stock":item_count(seed_id),"price":item_price(seed_id,true),"description":c["description"]})
    return result

func field_info(index:int)->Dictionary:
    if index<0 or index>=fields.size():return {}
    var plot:Dictionary=fields[index]
    var stage:String=plot["stage"]
    if stage not in ["seed","seedling","mature"]:
        return {"crop_id":"","name":"未开垦" if stage=="wild" else "空耕地","stage":stage,"watered":false,"growth_days":0,"days_required":0,"water_cost":0,"seasons":[],"season_names":"","can_grow":false,"description":"选好种子后播种","harvest_id":""}
    var id:=str(plot.get("crop","cabbage"))
    var c:Dictionary=crops[id]
    var grown:=int(plot.get("growth_days",c["growth"].find(stage)))
    return {"crop_id":id,"name":c["name"],"stage":stage,"watered":plot["watered"],"growth_days":grown,"days_required":int(c["days"]),"water_cost":int(c["water_cost"]),"seasons":c["seasons"].duplicate(),"season_names":_season_text(c["seasons"]),"can_grow":_crop_can_grow(id),"description":c["description"],"harvest_id":c["harvest"]}

func market_price(id:String)->int:
    return item_price(id,false)

func market_preview()->Array[Dictionary]:
    return MarketV12.preview(market_cfg,market,day,current_season())

func _market_inventory_counts()->Dictionary:
    var counts:Dictionary={}
    for slot in inventory:
        var id:String=slot["id"]
        if not id.is_empty():counts[id]=int(counts.get(id,0))+int(slot["count"])
    return counts

func market_contracts()->Array[Dictionary]:
    return MarketV12.contracts(market_cfg,market,day,current_season(),_market_inventory_counts())

func deliver_market_contract(id:String)->bool:
    if not active_game or current_map!="village":return _fail("请到村庄市集交付订货")
    var preview:Dictionary=MarketV12.can_deliver(market_cfg,market,day,current_season(),id,_market_inventory_counts())
    if not preview["ok"]:return _fail(str(preview["error"]))
    var payout:=int(preview["payout"])
    if not _can_credit(payout):return _fail("铜钱已达上限，订货仍保留")
    var item_id:String=preview["item_id"]
    var quantity:=int(preview["quantity"])
    # Commit checks the active week/claimed/rep again. All subsequent inventory
    # and money operations are guaranteed by the validated preview above.
    if not MarketV12.commit_delivery(market_cfg,market,day,current_season(),id):return _fail("订货状态已改变")
    _remove_unchecked(item_id,quantity)
    coins+=payout
    _record_progress("sold",quantity)
    changed.emit()
    notice.emit("完成市集订货：%s ×%d，获得%d文"%[item_name(item_id),quantity,payout])
    return true


func _check_world() -> bool:
    if world_frozen or not active_game: return _fail("当前菜单已暂停世界操作")
    return true

func _energy(cost: int) -> int:
    return HomesteadV13.energy_cost(homestead_cfg,homestead,cost) * (2 if hunger == 0 or thirst == 0 else 1)

func use_field(index: int) -> bool:
    if not _check_world(): return false
    if index < 0 or index >= fields.size(): return _fail("这里不是可操作的田地")
    var selected := selected_item()
    var plot := fields[index]
    var stage: String = plot["stage"]
    if selected == "hoe":
        if stage != "wild": return _fail("这格已经开垦或有作物")
        var cost := _energy(2)
        if stamina < cost: return _fail("体力不足，吃点东西或休息吧")
        if item_count("hoe") == 0: return _fail("没有锄头")
        stamina -= cost
        plot["stage"] = "tilled"
    elif not _crop_for_seed(selected).is_empty():
        if stage != "tilled": return _fail("先开垦空地才能播种")
        var crop_id:=_crop_for_seed(selected)
        var crop:Dictionary=crops[crop_id]
        if not _crop_can_grow(crop_id):return _fail("当前季节不适合播种："+str(crop["name"]))
        if item_count(selected) == 0: return _fail("没有种子，可以去货箱购买")
        _remove_unchecked(selected,1)
        _record_progress("planted")
        plot["stage"]="seed"
        if crop_id!="cabbage":
            plot["crop"]=crop_id
            plot["growth_days"]=0
        if weather_id=="rain":plot["watered"]=true
    elif selected == "watering_can":
        if stage != "seed" and stage != "seedling": return _fail("这里没有需要浇水的幼苗")
        if plot["watered"]: return _fail("今天已经浇过水了")
        var crop_id:=str(plot.get("crop","cabbage"))
        if not _crop_can_grow(crop_id):return _fail("作物休眠，适宜季节再浇水")
        var water_cost:=int(crops[crop_id]["water_cost"])
        if water < water_cost: return _fail("水壶空了或水量不足，去井边打水吧")
        var cost := _energy(2*water_cost)
        if stamina < cost: return _fail("体力不足，吃点东西或休息吧")
        if item_count("watering_can") == 0: return _fail("没有水壶")
        water -= water_cost
        stamina -= cost
        plot["watered"] = true
    else:
        return _fail("请选中锄头、种子或水壶")
    field_changed.emit(index)
    changed.emit()
    if selected=="hoe" or not _crop_for_seed(selected).is_empty():action_audio.emit("tool")
    return true

func harvest(index: int) -> bool:
    if not _check_world(): return false
    if index < 0 or index >= fields.size(): return _fail("这里不是可操作的田地")
    if fields[index]["stage"] != "mature": return _fail("作物还没成熟")
    var crop: Dictionary = crops[str(fields[index].get("crop","cabbage"))]
    var crop_id: String = crop["harvest"]
    var quantity: int = crop["yield"]
    if not can_add_item(crop_id,quantity): return _fail("背包已满，作物没有损失")
    _add_unchecked(crop_id,quantity)
    _record_progress("harvested",quantity)
    fields[index] = {"stage":"tilled","watered":false}
    field_changed.emit(index)
    changed.emit()
    notice.emit("收获%s ×%d" % [item_name(crop_id),quantity])
    return true

func fill_water() -> bool:
    if not _check_world(): return false
    if item_count("watering_can") == 0: return _fail("没有水壶")
    var capacity:=water_capacity()
    if water >= capacity: return _fail("水壶已经装满")
    water = capacity
    changed.emit()
    notice.emit("水壶装满 %d/%d"%[water,capacity])
    return true

func chop_wood() -> bool:
    if not _check_world(): return false
    if item_count("axe") == 0: return _fail("没有斧头")
    if stump_chopped: return _fail("今天的枯木已经砍完")
    var cost := _energy(5)
    if stamina < cost: return _fail("体力不足，吃点东西或休息吧")
    if not can_add_item("wood",2): return _fail("背包已满，不能收取木材")
    stamina -= cost
    stump_chopped = true
    _add_unchecked("wood",2)
    _record_progress("gathers")
    changed.emit()
    notice.emit("获得木材 ×2")
    return true

func drink_water() -> bool:
    if not _check_world(): return false
    if thirst == 100: return _fail("现在不渴")
    thirst = mini(100,thirst+35)
    _record_progress("drinks")
    changed.emit()
    notice.emit("喝了一碗井水，水分恢复")
    return true

func gather(node_id: String) -> bool:
    if not _check_world(): return false
    if not forage.has(node_id) or not gathered.has(node_id): return _fail("这里没有可采集资源")
    if gathered[node_id]: return _fail("今日已采集，明天再来")
    var rule: Dictionary = forage[node_id]
    var tool_id: String = rule.get("requires","")
    if not tool_id.is_empty() and item_count(tool_id)==0:
        return _fail("需要先在工坊制作"+item_name(tool_id))
    var cost := _energy(int(rule["stamina"]))
    if stamina<cost: return _fail("体力不足，吃点东西或休息吧")
    var item_id: String = rule["output"]["id"]
    var quantity: int = int(rule["output"]["count"])
    if not can_add_item(item_id,quantity): return _fail("背包已满，资源没有损失")
    _add_unchecked(item_id,quantity)
    gathered[node_id]=true
    _record_progress("gathers")
    stamina-=cost
    changed.emit()
    notice.emit("获得%s ×%d"%[item_name(item_id),quantity])
    return true

func recipe_list(station: String) -> Array[Dictionary]:
    var result: Array[Dictionary]=[]
    for recipe in recipes.values():
        if recipe.get("station","")==station:
            result.append(recipe.duplicate(true))
    return result

# Simulate both consumption and output on a temporary inventory. This matters
# when the only free output slot is one of the consumed ingredient stacks.
func _craft_preview(recipe_id: String) -> Dictionary:
    if not active_game: return {"error":"请先进入游戏"}
    if not recipes.has(recipe_id): return {"error":"配方不存在"}
    var recipe: Dictionary=recipes[recipe_id]
    var ingredients: Dictionary=recipe["ingredients"]
    var cost:=_energy(int(recipe["stamina"]))
    if stamina<cost: return {"error":"体力不足"}
    for id in ingredients:
        if item_count(id)<int(ingredients[id]):
            return {"error":"缺少"+item_name(id)}
    var candidate: Array=inventory.duplicate(true)
    for id in ingredients:
        _remove_from(candidate,id,int(ingredients[id]))
    var output_id: String=recipe["output"]["id"]
    var quantity: int=int(recipe["output"]["count"])
    if items[output_id].get("kind","")=="tool" and _count_in(candidate,output_id)>0:
        return {"error":"已经拥有"+item_name(output_id)}
    if not _capacity_in(candidate,output_id,quantity):
        return {"error":"背包已满，材料没有损失"}
    _add_to(candidate,output_id,quantity)
    return {"error":"","inventory":candidate,"cost":cost,"output_id":output_id,"quantity":quantity}

func craft_error(recipe_id: String) -> String:
    return str(_craft_preview(recipe_id)["error"])

func can_craft(recipe_id: String) -> bool:
    return craft_error(recipe_id).is_empty()

func craft(recipe_id: String) -> bool:
    # Unlike world resource actions, confirmed station UI transactions may run
    # while the modal freezes the clock/world.
    var preview:=_craft_preview(recipe_id)
    if not str(preview["error"]).is_empty(): return _fail(preview["error"])
    inventory.assign(preview["inventory"])
    stamina-=int(preview["cost"])
    _record_progress("crafted")
    changed.emit()
    notice.emit("完成%s ×%d"%[item_name(preview["output_id"]),preview["quantity"]])
    return true

func consume(id: String) -> bool:
    if not active_game: return _fail("请先进入游戏")
    var effects: Dictionary = items.get(id,{}).get("effects",{})
    if effects.is_empty(): return _fail("该物品本版不能直接使用")
    if item_count(id)==0: return _fail("没有"+item_name(id))
    var next_health:=mini(100,health+int(effects.get("health",0)))
    var next_hunger:=mini(100,hunger+int(effects.get("hunger",0)))
    var next_stamina:=mini(100,stamina+int(effects.get("stamina",0)))
    var next_thirst:=mini(100,thirst+int(effects.get("thirst",0)))
    if next_health==health and next_hunger==hunger and next_stamina==stamina and next_thirst==thirst:
        return _fail("当前不需要使用"+item_name(id))
    _remove_unchecked(id,1)
    health=next_health
    if next_hunger>hunger:_record_progress("meals")
    hunger=next_hunger
    stamina=next_stamina
    thirst=next_thirst
    changed.emit()
    notice.emit("使用了"+item_name(id))
    return true

func eat_bun() -> bool:
    return consume("bun")

func sell(id: String, quantity: int = 1) -> bool:
    if not active_game: return _fail("请先进入游戏")
    var price := item_price(id)
    if price <= 0 or quantity <= 0: return _fail("该物品不能出售")
    if item_count(id) < quantity: return _fail("物品数量不足")
    return _settle_sale(id,quantity,price)

func _can_credit(amount: int) -> bool:
    return amount >= 0 and amount <= MAX_COINS - coins

func _settle_sale(id: String, quantity: int, price: int) -> bool:
    var earned := price * quantity
    var bonus:=20 if id=="cabbage" and not first_sale_rewarded else 0
    if not _can_credit(earned+bonus):return _fail("铜钱已达上限，商品仍保留")
    _remove_unchecked(id,quantity)
    _record_progress("sold",quantity)
    MarketV12.record_sale(market_cfg,market,id,quantity,day)
    coins += earned
    if id == "cabbage" and not first_sale_rewarded:
        first_sale_rewarded = true
        coins += 20
        notice.emit("完成任务：第一笔买卖！额外奖励20文")
    else:
        notice.emit("售出%s ×%d，获得%d文" % [item_name(id),quantity,earned])
    changed.emit()
    return true

func buy(id: String, quantity: int = 1) -> bool:
    if not active_game: return _fail("请先进入游戏")
    var price := item_price(id,true)
    if price <= 0 or quantity <= 0: return _fail("该物品不能购买")
    # Check by division before multiplication, preventing an extreme input overflow.
    if quantity > coins / price: return _fail("铜钱不足")
    if not can_add_item(id,quantity): return _fail("背包已满")
    _add_unchecked(id,quantity)
    coins -= price * quantity
    changed.emit()
    notice.emit("购入%s ×%d" % [item_name(id),quantity])
    return true

func advance_minutes(amount: int) -> void:
    if amount <= 0 or not active_game or world_frozen: return
    var next := minute + mini(amount,1440-minute)
    # Process hour boundaries individually so starvation cannot skip damage or
    # execute both fainting and midnight settlement during the same advance.
    var first_hour:=int(minute/60)+1
    var final_hour:=int(next/60)
    for hour in range(first_hour,final_hour+1):
        minute=hour*60
        var home:Dictionary=_home_config()
        hunger=maxi(0,hunger-(3 if progression["legacy"] else int(home["hour_hunger"])))
        thirst=maxi(0,thirst-(4 if progression["legacy"] else int(home["hour_thirst"])))
        var damage: int=(5 if hunger==0 else 0)+(5 if thirst==0 else 0)
        health=maxi(0,health-damage)
        if health==0:
            sleep_day(true)
            return
        _business_hour(hour)
    minute=next
    if minute>=1440:
        sleep_day()
    else:
        changed.emit()

func sleep_day(fainted: bool = false) -> bool:
    if not active_game or _is_settling: return false
    _is_settling = true
    var forest_respawn: bool=fainted and current_map=="forest"
    if forest_respawn:
        world_frozen=true
        current_map="home"
        player_position=INITIAL_POSITION
    for i in fields.size():
        var plot := fields[i]
        var crop_id:=str(plot.get("crop","cabbage"))
        if plot["watered"] and plot["stage"] in ["seed","seedling"] and _crop_can_grow(crop_id):
            if crop_id=="cabbage":
                plot["stage"]="seedling" if plot["stage"]=="seed" else "mature"
            else:
                plot["growth_days"]=int(plot["growth_days"])+1
                plot["stage"]="mature" if int(plot["growth_days"])>=int(crops[crop_id]["days"]) else "seedling"
        plot["watered"]=false
        field_changed.emit(i)
    day += 1
    minute = 360
    weather_id = _weather_for_day(day)
    _rain_water()
    if weather_id=="rain" and HomesteadV13.rain_refill(homestead_cfg,homestead) and item_count("watering_can")>0:water=water_capacity()
    var home:Dictionary=_home_config()
    stamina = maxi(stamina,100 if progression["legacy"] else int(home["stamina_floor"]))
    hunger = maxi(40 if progression["legacy"] else int(home["hunger_floor"]),hunger)
    thirst = maxi(40 if progression["legacy"] else int(home["thirst_floor"]),thirst)
    health = mini(100,health+(10 if progression["legacy"] else int(home["heal"])))
    if fainted:
        health=maxi(50,health)
    stump_chopped = false
    gathered = _fresh_gathered()
    LifeV13.next_day(life_cfg,life)
    npc_talked = _defaults(NPC_IDS,false)
    npc_gifted = _defaults(NPC_IDS,false)
    enemy_hp = _fresh_enemy_hp()
    MarketV12.advance_day(market_cfg,market,day,current_season())
    _advance_animals()
    _business_next_day()
    _estate_next_day()
    _accumulator = 0.0
    changed.emit()
    day_started.emit(day)
    notice.emit("你在林地昏倒，已安全回家休息至次日，物品未丢失。" if forest_respawn else ("你昏倒了，休息到次日清晨，物品未丢失。" if fainted else "新的清晨到了"))
    save_game() # Failure emits its own notice; the completed day never retries.
    _is_settling = false
    if forest_respawn: respawn_requested.emit()
    return true

func has_save() -> bool:
    return FileAccess.file_exists(save_path) or FileAccess.file_exists(save_path+".bak")

func _state(position: Vector2) -> Dictionary:
    return {
        "version":SAVE_VERSION, "garden":garden.duplicate(true), "life":life.duplicate(true), "homestead":homestead.duplicate(true), "market":market.duplicate(true), "progression":progression.duplicate(true), "day":day,"minute":minute, "health":health,"stamina":stamina,
        "weather_id":weather_id,"festival_claims":festival_claims.duplicate(true),"social_claims":social_claims.duplicate(true),
        "hunger":hunger,"thirst":thirst,"gathered":gathered.duplicate(true),"current_map":current_map,
        "npc_relations":npc_relations.duplicate(true),"npc_talked":npc_talked.duplicate(true),"npc_gifted":npc_gifted.duplicate(true),"quest_states":quest_states.duplicate(true),
        "equipment":equipment.duplicate(true),"enemy_hp":enemy_hp.duplicate(true),"pending_loot":pending_loot.duplicate(true),"buildings":buildings.duplicate(true),"next_build_id":next_build_id,"business":business.duplicate(true),"estate":estate.duplicate(true),"story":story.duplicate(true),"coins":coins,"water":water,"selected_slot":selected_slot,
        "inventory":inventory.duplicate(true),"hotbar":hotbar.duplicate(),"fields":fields.duplicate(true),
        "stump_chopped":stump_chopped,"first_sale_rewarded":first_sale_rewarded,"position":[position.x,position.y]
    }

func _integer(value: Variant, low: int, high: int) -> bool:
    if not (value is int or value is float): return false
    if not is_finite(float(value)): return false
    return float(value) == floor(float(value)) and value >= low and value <= high

func _validate_buildings(data: Dictionary) -> bool:
    if not _integer(data.get("next_build_id"),1,100000000): return false
    var stored=data.get("buildings")
    var expanded:bool=false
    if int(data["version"])>=13:
        var saved_garden=data.get("garden")
        if not saved_garden is Dictionary or not saved_garden.get("expanded") is bool:return false
        expanded=bool(saved_garden["expanded"])
    if not stored is Dictionary or stored.size()>14*7+(14*14 if expanded else 0): return false
    var occupied: Dictionary={}
    var highest_id:=0
    for id in stored:
        if not id is String or not id.begins_with("b"): return false
        var digits: String=id.substr(1)
        if not digits.is_valid_int(): return false
        var id_num:=int(digits)
        if id_num<1 or id_num>=int(data["next_build_id"]) or id!="b%d"%id_num: return false
        highest_id=maxi(highest_id,id_num)
        var entry=stored[id]
        if not entry is Dictionary or entry.get("id")!=id: return false
        var kind=entry.get("kind")
        if not kind is String or not building_catalog.has(kind): return false
        if int(data["version"])<11 and kind in V12_BUILDINGS:return false
        if int(data["version"])<13 and kind in V14_BUILDINGS:return false
        if not _integer(entry.get("x"),4,33 if expanded else 17) or not _integer(entry.get("y"),2,17 if expanded else 9) or not _integer(entry.get("rotation"),0,1): return false
        var rotation:=int(entry["rotation"])
        if not _rotation_valid(kind,rotation):return false
        var footprint:=_footprint(kind,Vector2i(int(entry["x"]),int(entry["y"])),rotation)
        if not _legal_build_cell(kind,footprint,expanded).is_empty():return false
        for y in range(footprint.position.y,footprint.end.y):
            for x in range(footprint.position.x,footprint.end.x):
                var cell:=Vector2i(x,y)
                if occupied.has(cell):return false
                occupied[cell]=id
        var animals=entry.get("animals")
        if not animals is Array or animals.size()>COOP_CAPACITY: return false
        if not _integer(entry.get("eggs"),0,10000000): return false
        if kind!="coop":
            if not animals.is_empty() or int(entry["eggs"])!=0:return false
        else:
            for animal in animals:
                if not animal is Dictionary or not _integer(animal.get("age"),0,1) or not animal.get("fed") is bool:return false
    return int(data["next_build_id"])>highest_id

func _validate_business(data: Dictionary) -> bool:
    var state=data.get("business")
    if not state is Dictionary:return false
    if not state.get("owned") is bool or not state.get("open") is bool:return false
    if not state["owned"] and state["open"]:return false
    if not _integer(state.get("cash"),0,MAX_BUSINESS_CASH) or not _integer(state.get("total_sales"),0,MAX_BUSINESS_UNITS):return false
    var stock=state.get("stock")
    var prices=state.get("prices")
    var warehouse=state.get("warehouse")
    var employees=state.get("employees")
    var orders=state.get("production")
    var ledger=state.get("ledger")
    var old_schema:=int(data["version"])<11
    var stock_ids:Array=business_cfg["stock_prices"].keys()
    var production_ids:Array=business_cfg["production"].keys()
    if old_schema:
        for id in V12_CROPS+V12_PRODUCTS:stock_ids.erase(id)
        for id in V12_PRODUCTION:production_ids.erase(id)
    if not stock is Dictionary or stock.size()!=stock_ids.size():return false
    if not prices is Dictionary or prices.size()!=stock_ids.size():return false
    for id in stock_ids:
        if not _integer(stock.get(id),0,MAX_BUSINESS_UNITS):return false
        var allowed:=business_price_range(id)
        if not _integer(prices.get(id),allowed.x,allowed.y):return false
    if not warehouse is Dictionary or warehouse.size()!=production_ids.size():return false
    for id in production_ids:
        var recipe:Dictionary=business_cfg["production"][id]
        if not _integer(warehouse.get(recipe["output"]["id"]),0,MAX_BUSINESS_UNITS):return false
    if not employees is Dictionary or employees.size()!=business_cfg["staff"].size():return false
    for id in business_cfg["staff"]:
        var person=employees.get(id)
        if not person is Dictionary or not person.get("hired") is bool or person.get("role") not in BUSINESS_ROLES:return false
        if not _integer(person.get("paid_day"),0,int(data["day"])):return false
        if person["hired"] and int(person["paid_day"])<1:return false
        if not person["hired"] and (person["role"]!="idle" or int(person["paid_day"])!=0):return false
    if not orders is Array or orders.size()>PRODUCTION_LIMIT:return false
    for job in orders:
        if not job is Dictionary:return false
        var id=job.get("recipe_id")
        if not id is String or id not in production_ids:return false
        if not _integer(job.get("remaining_hours"),1,int(business_cfg["production"][id]["hours"])):return false
    if not ledger is Array or ledger.size()>LEDGER_LIMIT:return false
    var types:=["open","switch","deposit","withdraw","price","collect","queue","product_collect","hire","assign","wage_unpaid","wage","sale","production","estate_ship"]
    for entry in ledger:
        if not entry is Dictionary or entry.get("type") not in types:return false
        if not _integer(entry.get("day"),1,int(data["day"])) or not _integer(entry.get("minute"),0,1439) or not _integer(entry.get("amount"),-1000000000,1000000000):return false
        var message=entry.get("message")
        if not message is String or message.is_empty() or message.length()>200:return false
    if not state["owned"]:
        # No pre-license cash, inventory, manipulated price, employees or jobs.
        var fresh:=_fresh_business()
        if old_schema:
            for id in V12_CROPS+V12_PRODUCTS:fresh["stock"].erase(id);fresh["prices"].erase(id)
            for id in V12_PRODUCTION:fresh["warehouse"].erase(id)
        return JSON.parse_string(JSON.stringify(state))==JSON.parse_string(JSON.stringify(fresh))
    return true

func _validate_calendar_social(data: Dictionary) -> bool:
    var absolute_day:=int(data["day"])
    if data.get("weather_id")!=_weather_for_day(absolute_day):return false
    var fc=data.get("festival_claims")
    var sc=data.get("social_claims")
    if not fc is Dictionary or fc.size()>4*_year_for(absolute_day):return false
    var ids:Array=OLD_NPC_IDS if int(data["version"])<12 else NPC_IDS
    if not sc is Dictionary or sc.size()!=ids.size():return false
    for key in fc:
        if not key is String:return false
        var cut: int=key.find("_")
        if cut<1:return false
        var year_text: String=key.substr(0,cut)
        if not year_text.is_valid_int():return false
        var year:=int(year_text)
        var id:String=key.substr(cut+1)
        if year<1 or year>_year_for(absolute_day) or year_text!=str(year) or not festivals.has(id) or not fc[key] is bool:return false
        var season_index: int=calendar_cfg["seasons"].find(festivals[id]["season"])
        var festival_day: int=(year-1)*112+season_index*28+int(festivals[id]["day"])
        if bool(fc[key]) and festival_day>absolute_day:return false
    var relations=data.get("npc_relations")
    if not relations is Dictionary:return false
    var milestones:Array=social_cfg["milestones"]
    for id in ids:
        var claims=sc.get(id)
        if not claims is Array or claims.size()>milestones.size():return false
        if not _integer(relations.get(id),0,100):return false
        for i in claims.size():
            var threshold:=int(milestones[i]["threshold"])
            if not _integer(claims[i],threshold,threshold) or threshold>int(relations[id]):return false
    return true

func _validate_estate(data: Dictionary) -> bool:
    var state=data.get("estate")
    if not state is Dictionary:return false
    if not _integer(state.get("level"),0,3) or not state.get("steward") is bool or not state.get("farm_planted") is bool:return false
    if not _integer(state.get("last_day"),0,int(data["day"])):return false
    var built=state.get("facilities")
    var enabled=state.get("enabled")
    var supplies=state.get("supplies")
    var warehouse=state.get("warehouse")
    var shipments=state.get("auto_ship")
    var report=state.get("last_report")
    if not built is Dictionary or not enabled is Dictionary or built.size()!=enabled.size() or built.size()>estate_config["facilities"].size():return false
    for id in built:
        if not id is String or not estate_config["facilities"].has(id) or built[id]!=true or not built[id] is bool:return false
        if not enabled.get(id) is bool or int(state["level"])<int(estate_config["facilities"][id]["level"]):return false
    if bool(state["farm_planted"]) and not built.has("farm"):return false
    if not supplies is Dictionary or supplies.size()!=ESTATE_SUPPLY_IDS.size():return false
    if not warehouse is Dictionary or warehouse.size()!=ESTATE_OUTPUT_IDS.size():return false
    if not shipments is Dictionary or shipments.size()!=ESTATE_OUTPUT_IDS.size():return false
    for id in ESTATE_SUPPLY_IDS:
        if not _integer(supplies.get(id),0,int(estate_config["capacity"]["supplies"])):return false
    for id in ESTATE_OUTPUT_IDS:
        if not _integer(warehouse.get(id),0,int(estate_config["capacity"]["warehouse"])) or not shipments.get(id) is bool:return false
        if not business_cfg["stock_prices"].has(id):return false
    if _total_units(supplies)>int(estate_config["capacity"]["supplies"]) or _total_units(warehouse)>int(estate_config["capacity"]["warehouse"]):return false
    if not report is Array or report.size()>1+estate_config["facilities"].size():return false
    for entry in report:
        if not entry is String or entry.is_empty() or entry.length()>200:return false
    if int(state["last_day"])==0 and not report.is_empty():return false
    if int(state["level"])==0:return JSON.parse_string(JSON.stringify(state))==JSON.parse_string(JSON.stringify(_fresh_estate()))
    return true

func _validate_story(data: Dictionary) -> bool:
    var state=data.get("story")
    if not state is Dictionary:return false
    var chapters:Array=story_config["chapters"]
    if not _integer(state.get("chapter"),0,chapters.size()) or not state.get("visited_shrine") is bool:return false
    var completed:=int(state["chapter"])
    var choices=state.get("choices")
    var seen=state.get("seen")
    var encounters=state.get("encounters")
    if not choices is Dictionary or choices.size()!=completed:return false
    if not seen is Array or seen.size()!=completed:return false
    if not encounters is Dictionary or encounters.size()>story_config["encounters"].size():return false
    for i in completed:
        var chapter:Dictionary=chapters[i]
        if seen[i]!=chapter["id"]:return false
        var selected=choices.get(chapter["id"])
        if not selected is String:return false
        var valid:=false
        for choice in chapter["choices"]:
            if selected==choice["id"]:valid=true
        if not valid:return false
    for id in encounters:
        if not id is String or not story_config["encounters"].has(id) or not encounters[id] is bool or not encounters[id]:return false
        if completed<int(story_config["encounters"][id]["min_chapter"]):return false
    if (data.get("current_map")=="shrine" or completed==chapters.size() or not encounters.is_empty()) and not state["visited_shrine"]:return false
    # Durable story progression prerequisites are themselves monotonic, so
    # impossible progress cannot be smuggled through an otherwise valid save.
    if completed>=1:
        if not data.get("first_sale_rewarded"):return false
        var relations=data.get("npc_relations")
        if not relations is Dictionary:return false
        var best:=0
        for id in OLD_NPC_IDS:
            var val:Variant=relations.get(id)
            if not _integer(val,0,100):return false
            best=maxi(best,int(val))
        if best<1:return false
        if completed>=2:
            var q=data.get("quest_states")
            var b=data.get("business")
            if not q is Dictionary or not b is Dictionary:return false
            if not q.values().has("complete") or (not b.get("owned",false) and best<10):return false
    if completed>=3:
        var estate_state=data.get("estate")
        if not estate_state is Dictionary or not _integer(estate_state.get("level"),1,3):return false
    return true

func _validate(data: Dictionary) -> bool:
    if not _integer(data.get("version"),1,SAVE_VERSION): return false
    var version:=int(data["version"])
    if version>=5 and not _validate_buildings(data):return false
    if version>=4:
        var saved_equip = data.get("equipment")
        var saved_hp = data.get("enemy_hp")
        var saved_pending = data.get("pending_loot")
        if not saved_equip is Dictionary or saved_equip.size()!=EQUIP_SLOTS.size(): return false
        if not saved_hp is Dictionary or saved_hp.size()!=ENEMY_IDS.size(): return false
        if not saved_pending is Dictionary or saved_pending.size()!=ENEMY_IDS.size(): return false
        for id in ENEMY_IDS:
            if not _integer(saved_hp.get(id),0,int(enemies[id]["health"])): return false
            # Every source is a whole enemy drop. An accumulated quantity is
            # therefore a nonnegative exact multiple of the configured yield.
            if not _integer(saved_pending.get(id),0,10000000): return false
            if int(saved_pending[id]) % int(enemies[id]["loot"]["count"]) != 0: return false
        for slot in EQUIP_SLOTS:
            var item_id = saved_equip.get(slot)
            if not item_id is String: return false
            if item_id!="" and items.get(item_id,{}).get("equip_slot","")!=slot: return false
    if version>=3:
        if data.get("current_map") not in MAP_SPAWNS: return false
        if version==3 and data.get("current_map")=="forest": return false
        if version<5 and data.get("current_map")=="yard": return false
        if version<6 and data.get("current_map")=="shop": return false
        if version<8 and data.get("current_map")=="estate": return false
        if version<9 and data.get("current_map")=="shrine": return false
        if version<12 and data.get("current_map") in ["tea_hills","creek_valley"]:return false
        var ids:Array=OLD_NPC_IDS if version<12 else NPC_IDS
        for key in ["npc_relations","npc_talked","npc_gifted"]:
            var values=data.get(key)
            if not values is Dictionary or values.size()!=ids.size(): return false
            for id in ids:
                if key=="npc_relations":
                    if not _integer(values.get(id),0,100): return false
                elif not values.get(id) is bool: return false
        var stored_quests=data.get("quest_states")
        if not stored_quests is Dictionary or stored_quests.size()!=QUEST_IDS.size(): return false
        for id in QUEST_IDS:
            if stored_quests.get(id) not in QUEST_STATUSES: return false
    if version>=2:
        if not _integer(data.get("thirst"),0,100): return false
        var gathered_saved = data.get("gathered")
        if not gathered_saved is Dictionary or gathered_saved.size()!=FORAGE_NODES.size(): return false
        for id in FORAGE_NODES:
            if not gathered_saved.get(id) is bool: return false
    if not _integer(data.get("day"),1,99999): return false
    if version>=6 and not _validate_business(data): return false
    if version>=7 and not _validate_calendar_social(data):return false
    if version>=8 and not _validate_estate(data):return false
    if version>=9 and not _validate_story(data):return false
    if version>=11 and (not data.get("market") is Dictionary or not MarketV12.validate(market_cfg,data["market"],int(data["day"]))):return false
    if version>=10 and not _validate_progression(data):return false
    if version>=12 and not LifeV13.validate(life_cfg,sidequest_cfg,data.get("life"),int(data["day"]),data["npc_relations"]):return false
    if version>=12:
        if not HomesteadV13.validate(homestead_cfg,data.get("homestead")):return false
        for track in homestead_cfg["tracks"]:
            var level:=int(data["homestead"][track])
            if level<=0:continue
            var tier:Dictionary=homestead_cfg["tracks"][track]["tiers"][level-1]
            if int(data["day"])<int(tier["min_day"]) or int(data["progression"]["home_level"])<int(tier["home_level"]):return false
    if version>=13:
        if not GardenV14.validate(garden_cfg,data.get("garden"),int(data["day"])):return false
        if data["garden"]["expanded"] and (int(data["day"])<int(garden_cfg["expansion"]["min_day"]) or int(data["progression"]["home_level"])<int(garden_cfg["expansion"]["home_level"])):return false
    if not _integer(data.get("minute"),0,1439): return false
    for attr in ["health","stamina","hunger"]:
        if not _integer(data.get(attr),0,100): return false
    if not _integer(data.get("coins"),0,MAX_COINS): return false
    var max_water:=HomesteadV13.water_capacity(homestead_cfg,data["homestead"]) if version>=12 else WATER_MAX
    if not _integer(data.get("water"),0,max_water) or not _integer(data.get("selected_slot"),0,6): return false
    if not (data.get("stump_chopped") is bool and data.get("first_sale_rewarded") is bool): return false
    var pos = data.get("position")
    if not pos is Array or pos.size()!=2: return false
    for coord in pos:
        if not (coord is int or coord is float) or not is_finite(float(coord)) or absf(float(coord)) > 100000: return false
    if version>=12 and data.get("current_map") in ["tea_hills","creek_valley"] and (float(pos[0])<0 or float(pos[0])>960 or float(pos[1])<0 or float(pos[1])>672):return false
    if version>=13 and data.get("current_map")=="yard":
        var expanded:bool=data["garden"]["expanded"]
        if float(pos[0])<0 or float(pos[0])>(1152 if expanded else 640) or float(pos[1])<0 or float(pos[1])>(640 if expanded else 384):return false
    var stored = data.get("inventory")
    if not stored is Array or stored.size()!=SLOTS: return false
    var tool_counts: Dictionary = {}
    for slot in stored:
        if not slot is Dictionary: return false
        var id = slot.get("id")
        if not id is String: return false
        if id == "":
            if not _integer(slot.get("count"),0,0): return false
        else:
            if not items.has(id) or not _integer(slot.get("count"),1,_stack(id)): return false
            if version==1 and id not in LEGACY_ITEM_IDS: return false
            if version<4 and id in V04_ITEM_IDS: return false
            if version<5 and id in V05_ITEM_IDS: return false
            if version<6 and id in V06_ITEM_IDS: return false
            if version<11 and (id in V12_CROPS or id in V12_SEEDS or id in V12_PRODUCTS):return false
            if version<12 and id in V13_ITEMS:return false
            if items[id].get("kind","")=="tool":
                if tool_counts.has(id): return false
                tool_counts[id]=true
    # Tools are irreplaceable and may not be sold/removed; reject saves missing any.
    for id in ["hoe","axe","watering_can"]:
        if not tool_counts.has(id): return false
    if version>=4:
        for slot in EQUIP_SLOTS:
            var item_id: String=data["equipment"][slot]
            if not item_id.is_empty() and not tool_counts.has(item_id): return false
    var slots = data.get("hotbar")
    if not slots is Array or slots.size()!=8: return false
    for i in slots.size():
        if i==3 and version>=11:
            if not slots[i] is String or _crop_for_seed(slots[i]).is_empty():return false
        elif slots[i] != DEFAULT_HOTBAR[i]: return false
    var plots = data.get("fields")
    if not plots is Array or plots.size()!=FIELD_COUNT: return false
    for plot in plots:
        if not plot is Dictionary or plot.get("stage") not in VALID_STAGES or not plot.get("watered") is bool: return false
        if plot["watered"] and plot["stage"] not in ["seed","seedling"]: return false
        if plot.has("crop") or plot.has("growth_days"):
            if version<11 or not plot.get("crop") is String or plot["crop"] not in V12_CROPS:return false
            if plot["stage"] not in ["seed","seedling","mature"]:return false
            var required:=int(crops[plot["crop"]]["days"])
            if not _integer(plot.get("growth_days"),0,required):return false
            var grown:=int(plot["growth_days"])
            if plot["stage"]!=("seed" if grown==0 else ("mature" if grown==required else "seedling")):return false
    return true

func _remove_if_exists(path: String) -> void:
    if FileAccess.file_exists(path):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _rename(source: String, destination: String) -> bool:
    return DirAccess.rename_absolute(ProjectSettings.globalize_path(source),ProjectSettings.globalize_path(destination)) == OK

func save_game(position: Variant = null) -> bool:
    if not active_game: return _fail("没有正在进行的游戏")
    var target_position:Vector2=position if position is Vector2 else player_position
    var data := _state(target_position)
    if not _validate(data): return _fail("存档数据异常，没有覆盖旧档")
    var temporary := save_path+".tmp"
    var backup := save_path+".bak"
    var archive_temp := save_path+".bak.tmp"
    var file := FileAccess.open(temporary,FileAccess.WRITE)
    if file == null: return _fail("无法创建存档文件")
    file.store_string(JSON.stringify(data))
    file.flush()
    var error := file.get_error()
    file.close()
    if error != OK or not _validate(_read_json(temporary)):
        _remove_if_exists(temporary)
        return _fail("存档校验失败，旧档保留")
    # Only rotate a known-good main file to backup; never replace a good backup
    # with corrupt main. The temp copy is independently checked.
    if FileAccess.file_exists(save_path) and _validate(_read_json(save_path)):
        _remove_if_exists(archive_temp)
        var copy_err := DirAccess.copy_absolute(ProjectSettings.globalize_path(save_path),ProjectSettings.globalize_path(archive_temp))
        if copy_err!=OK or not _validate(_read_json(archive_temp)):
            _remove_if_exists(temporary)
            return _fail("备份校验失败，旧档保留")
        # rename on same filesystem is a replacement; if platform rejects overwrite,
        # keep the old valid backup instead of deleting the only recovery file.
        if not _rename(archive_temp,backup):
            _remove_if_exists(archive_temp)
            _remove_if_exists(temporary)
            return _fail("备份替换失败，旧档保留")
    if not _rename(temporary,save_path):
        _remove_if_exists(temporary)
        return _fail("存档替换失败，旧档保留")
    player_position=target_position
    saved.emit()
    return true

func load_game() -> bool:
    var data := _read_json(save_path)
    var recovered := false
    if not _validate(data):
        data = _read_json(save_path+".bak")
        if not _validate(data): return _fail("存档损坏或不存在，备份也不可用")
        recovered = true
    day = int(data["day"])
    minute = int(data["minute"])
    health = int(data["health"])
    stamina = int(data["stamina"])
    hunger = int(data["hunger"])
    thirst = int(data.get("thirst",100))
    gathered = data.get("gathered",_fresh_gathered()).duplicate(true) if int(data["version"])>=2 else _fresh_gathered()
    var version:=int(data["version"])
    current_map = str(data.get("current_map","home")) if version>=3 else "home"
    npc_relations = _defaults(NPC_IDS,0)
    npc_talked = _defaults(NPC_IDS,false)
    npc_gifted = _defaults(NPC_IDS,false)
    quest_states = _defaults(QUEST_IDS,"available")
    if version>=3:
        for id in NPC_IDS:
            npc_relations[id]=int(data["npc_relations"].get(id,0))
            npc_talked[id]=bool(data["npc_talked"].get(id,false))
            npc_gifted[id]=bool(data["npc_gifted"].get(id,false))
        for id in QUEST_IDS: quest_states[id]=str(data["quest_states"][id])
    equipment = _defaults(EQUIP_SLOTS,"")
    enemy_hp = _fresh_enemy_hp()
    pending_loot = _defaults(ENEMY_IDS,0)
    if version>=4:
        for slot in EQUIP_SLOTS: equipment[slot]=str(data["equipment"][slot])
        for id in ENEMY_IDS:
            enemy_hp[id]=int(data["enemy_hp"][id])
            pending_loot[id]=int(data["pending_loot"][id])
    buildings={}
    next_build_id=1
    if version>=5:
        next_build_id=int(data["next_build_id"])
        for id in data["buildings"]:
            var entry: Dictionary=data["buildings"][id]
            var animals: Array=[]
            for animal in entry["animals"]:
                animals.append({"age":int(animal["age"]),"fed":bool(animal["fed"])})
            buildings[id]={"id":id,"kind":str(entry["kind"]),"x":int(entry["x"]),"y":int(entry["y"]),"rotation":int(entry["rotation"]),"animals":animals,"eggs":int(entry["eggs"])}
    business=_fresh_business()
    if version>=6:
        var stored: Dictionary=data["business"]
        business["owned"]=bool(stored["owned"])
        business["open"]=bool(stored["open"])
        business["cash"]=int(stored["cash"])
        business["total_sales"]=int(stored["total_sales"])
        for id in business["stock"]:
            business["stock"][id]=int(stored["stock"].get(id,0))
            business["prices"][id]=int(stored["prices"].get(id,business["prices"][id]))
        for id in business["warehouse"]:
            business["warehouse"][id]=int(stored["warehouse"].get(id,0))
        for id in business["employees"]:
            var person: Dictionary=stored["employees"][id]
            business["employees"][id]={"hired":bool(person["hired"]),"role":str(person["role"]),"paid_day":int(person["paid_day"])}
        for job in stored["production"]:
            business["production"].append({"recipe_id":str(job["recipe_id"]),"remaining_hours":int(job["remaining_hours"])})
        for entry in stored["ledger"]:
            business["ledger"].append({"day":int(entry["day"]),"minute":int(entry["minute"]),"type":str(entry["type"]),"message":str(entry["message"]),"amount":int(entry["amount"])})
    weather_id=_weather_for_day(day)
    festival_claims={}
    social_claims=_fresh_social_claims()
    if version>=7:
        for key in data["festival_claims"]:festival_claims[key]=bool(data["festival_claims"][key])
        for id in NPC_IDS:
            for threshold in data["social_claims"].get(id,[]):social_claims[id].append(int(threshold))
    estate=_fresh_estate()
    if version>=8:
        var stored_estate: Dictionary=data["estate"]
        estate["level"]=int(stored_estate["level"])
        estate["steward"]=bool(stored_estate["steward"])
        estate["farm_planted"]=bool(stored_estate["farm_planted"])
        estate["last_day"]=int(stored_estate["last_day"])
        estate["last_report"]=stored_estate["last_report"].duplicate()
        for id in stored_estate["facilities"]:
            estate["facilities"][id]=bool(stored_estate["facilities"][id])
            estate["enabled"][id]=bool(stored_estate["enabled"][id])
        for id in ESTATE_SUPPLY_IDS:estate["supplies"][id]=int(stored_estate["supplies"][id])
        for id in ESTATE_OUTPUT_IDS:
            estate["warehouse"][id]=int(stored_estate["warehouse"][id])
            estate["auto_ship"][id]=bool(stored_estate["auto_ship"][id])
    story=_fresh_story()
    if version>=9:
        var stored_story: Dictionary=data["story"]
        story["chapter"]=int(stored_story["chapter"])
        story["visited_shrine"]=bool(stored_story["visited_shrine"])
        for id in stored_story["choices"]:story["choices"][id]=str(stored_story["choices"][id])
        for id in stored_story["seen"]:story["seen"].append(str(id))
        for id in stored_story["encounters"]:story["encounters"][id]=bool(stored_story["encounters"][id])
    market=MarketV12.normalize(market_cfg,data["market"]) if version>=11 else MarketV12.fresh(market_cfg,day,current_season())
    life=LifeV13.normalize(data["life"]) if version>=12 else LifeV13.fresh(life_cfg,sidequest_cfg)
    homestead=HomesteadV13.normalize(data["homestead"]) if version>=12 else HomesteadV13.fresh(homestead_cfg)
    garden=GardenV14.normalize(data["garden"]) if version>=13 else GardenV14.fresh(garden_cfg)
    progression=_fresh_progression(version<10)
    if version>=10:
        var pp:Dictionary=data["progression"]
        progression["legacy"]=bool(pp["legacy"])
        progression["home_level"]=int(pp["home_level"])
        progression["meal_day"]=int(pp["meal_day"])
        for key in PROGRESSION_METRICS:progression["metrics"][key]=int(pp["metrics"][key])
        progression["claimed"]=pp["claimed"].duplicate(true)
        progression["discovered"]=pp["discovered"].duplicate(true)
    coins = int(data["coins"])
    water = int(data["water"])
    selected_slot = int(data["selected_slot"])
    inventory.clear()
    for slot in data["inventory"]:
        inventory.append({"id":str(slot["id"]),"count":int(slot["count"])})
    hotbar.assign(data["hotbar"])
    fields.clear()
    for plot in data["fields"]:
        var normalized:Dictionary={"stage":str(plot["stage"]),"watered":bool(plot["watered"])}
        if version>=11 and plot.has("crop"):
            normalized["crop"]=str(plot["crop"])
            normalized["growth_days"]=int(plot["growth_days"])
        fields.append(normalized)
    stump_chopped = bool(data["stump_chopped"])
    first_sale_rewarded = bool(data["first_sale_rewarded"])
    player_position=Vector2(float(data["position"][0]),float(data["position"][1]))
    _accumulator=0
    _is_settling=false
    active_game=true
    world_frozen=false
    for i in fields.size(): field_changed.emit(i)
    changed.emit()
    loaded.emit()
    if recovered: notice.emit("主存档损坏，已从最近有效备份恢复")
    if version<SAVE_VERSION: notice.emit("已读入旧版存档；下次保存才升级至 V1.4（保留原有田地、庭院和进度）。")
    return true
