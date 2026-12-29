class_name HomesteadV13
extends RefCounted
## Pure policy/state module. Game owns inventory, money, clock, saving and
## actual tool/water actions. No signals, file IO, RNG or singleton access.
const TRACKS: Array[String] = ["tools","reservoir"]

static func _integer(v:Variant,low:int,high:int)->bool:
    if typeof(v)!=TYPE_INT and typeof(v)!=TYPE_FLOAT:return false
    var x:=float(v)
    return is_finite(x) and x==floor(x) and x>=low and x<=high

static func _exact(v:Variant,keys:Array)->bool:
    if not v is Dictionary or v.size()!=keys.size():return false
    for k in keys:
        if not v.has(k):return false
    return true

static func validate_config(config:Dictionary,items:Dictionary)->bool:
    if not _exact(config,["version","base_water","tracks"]) or not _integer(config["version"],1,1) or not _integer(config["base_water"],6,6):return false
    if not _exact(config["tracks"],TRACKS):return false
    for id in TRACKS:
        var track:Variant=config["tracks"][id]
        if not _exact(track,["name","description","tiers"]) or not track["name"] is String or not track["description"] is String:return false
        if not track["tiers"] is Array or track["tiers"].size()!=2:return false
        var previous_day:=0
        var previous_energy:=0
        var previous_water:=int(config["base_water"])
        for i in range(track["tiers"].size()):
            var tier:Variant=track["tiers"][i]
            var keys:Array=["level","name","benefits","min_day","home_level","cost_coins","materials"]
            if id=="tools":keys.append("energy_reduction")
            else:keys.append_array(["water_capacity","rain_refill"])
            if not _exact(tier,keys):return false
            if not _integer(tier["level"],i+1,i+1) or not tier["name"] is String or not tier["benefits"] is String:return false
            if not _integer(tier["min_day"],maxi(1,previous_day),99999) or not _integer(tier["home_level"],1,3) or not _integer(tier["cost_coins"],1,1000000):return false
            previous_day=int(tier["min_day"])
            if not tier["materials"] is Dictionary or tier["materials"].is_empty():return false
            for item_id in tier["materials"]:
                if not items.has(item_id) or not _integer(tier["materials"][item_id],1,99):return false
            if id=="tools":
                if not _integer(tier["energy_reduction"],previous_energy+1,3):return false
                previous_energy=int(tier["energy_reduction"])
            else:
                if not _integer(tier["water_capacity"],previous_water+1,24) or typeof(tier["rain_refill"])!=TYPE_BOOL:return false
                if i==0 and tier["rain_refill"]:return false
                previous_water=int(tier["water_capacity"])
    return true

static func fresh(config:Dictionary)->Dictionary:
    return {"tools":0,"reservoir":0}

static func validate(config:Dictionary,state:Variant)->bool:
    if not _exact(state,TRACKS):return false
    for id in TRACKS:
        if not config.get("tracks",{}).has(id) or not _integer(state[id],0,config["tracks"][id]["tiers"].size()):return false
    return true

static func normalize(state:Dictionary)->Dictionary:
    return {"tools":int(state["tools"]),"reservoir":int(state["reservoir"])}

static func _current_tier(config:Dictionary,state:Dictionary,id:String)->Dictionary:
    var level:=int(state.get(id,0))
    var tiers:Array=config.get("tracks",{}).get(id,{}).get("tiers",[])
    if level<1 or level>tiers.size():return {}
    return tiers[level-1]

static func energy_cost(config:Dictionary,state:Dictionary,cost:int)->int:
    if cost<=0:return 0
    return maxi(1,cost-int(_current_tier(config,state,"tools").get("energy_reduction",0)))

static func water_capacity(config:Dictionary,state:Dictionary)->int:
    return int(_current_tier(config,state,"reservoir").get("water_capacity",config.get("base_water",6)))

static func rain_refill(config:Dictionary,state:Dictionary)->bool:
    return bool(_current_tier(config,state,"reservoir").get("rain_refill",false))

static func catalog(config:Dictionary,state:Dictionary,day:int,home_level:int,coins:int,counts:Dictionary)->Array[Dictionary]:
    var rows:Array[Dictionary]=[]
    for id in TRACKS:
        var track:Dictionary=config["tracks"][id]
        var tiers:Array=track["tiers"]
        var level:=int(state.get(id,0))
        var max_level:=tiers.size()
        var next:Dictionary=tiers[level] if level<max_level else {}
        var mats:Dictionary=next.get("materials",{}).duplicate(true)
        for item_id in mats:mats[item_id]=int(mats[item_id])
        var reason:=""
        if next.is_empty():reason="已整修至最高级"
        elif day<int(next["min_day"]):reason="第%d日起开放"%int(next["min_day"])
        elif home_level<int(next["home_level"]):reason="先修缮家园至%d级"%int(next["home_level"])
        elif coins<int(next["cost_coins"]):reason="铜钱不足"
        else:
            for item_id in mats:
                if int(counts.get(item_id,0))<int(mats[item_id]):
                    reason="材料不足";break
        var current:=_current_tier(config,state,id)
        var baseline:="基础体力消耗不变" if id=="tools" else "储水容量%d份"%int(config["base_water"])
        var need_counts:Dictionary={}
        for item_id in mats:
            need_counts[item_id]=int(counts.get(item_id,0))
        rows.append({
            "id":id,"name":track["name"],"description":track["description"],"current_level":level,"max_level":max_level,
            "next_level":level+1 if not next.is_empty() else level,"upgrade_id":"%s:%d"%[id,level+1] if not next.is_empty() else "",
            "next_name":next.get("name","已完成"),"cost_coins":int(next.get("cost_coins",0)),"materials":mats,"owned_materials":need_counts,
            "benefits":next.get("benefits","当前设施已完善。"),"current_benefit":current.get("benefits",baseline),
            "min_day":int(next.get("min_day",0)),"required_home_level":int(next.get("home_level",0)),
            "available":reason.is_empty(),"reason":reason
        })
    return rows

static func can_upgrade(config:Dictionary,state:Dictionary,day:int,home_level:int,coins:int,counts:Dictionary,upgrade_id:String)->Dictionary:
    if upgrade_id.is_empty():return {"ok":false,"error":"整修目标无效"}
    for row in catalog(config,state,day,home_level,coins,counts):
        if row["upgrade_id"]==upgrade_id:
            row["ok"]=row["available"]
            row["error"]=row["reason"]
            return row
    return {"ok":false,"error":"整修已完成或等级顺序不符"}

static func commit(config:Dictionary,state:Dictionary,upgrade_id:String)->bool:
    # Game prevalidates actual day, home, inventory and coins, then calls this
    # synchronous expected-tier commit before guaranteed unchecked debit.
    var parts:PackedStringArray=upgrade_id.split(":")
    if parts.size()!=2 or parts[0] not in TRACKS:return false
    var id:=parts[0]
    var expected:=int(state.get(id,0))+1
    if parts[1]!=str(expected) or expected>config["tracks"][id]["tiers"].size():return false
    state[id]=expected
    return true
