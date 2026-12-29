class_name MarketV12
extends RefCounted
## Deterministic market policy. Game owns all state, inventory, coin and save
## transactions. This module has no singleton, file IO, clock or direct Game access.
const SEASONS: Array[String] = ["spring","summer","autumn","winter"]
const MAX_DAY := 99999
const MAX_TOTAL_CONTRACTS := 10000000

static func _integer(value: Variant, low: int, high: int) -> bool:
    if typeof(value)!=TYPE_INT and typeof(value)!=TYPE_FLOAT:return false
    var number:=float(value)
    return is_finite(number) and number==floor(number) and number>=low and number<=high

static func _week(config:Dictionary,day:int)->int:
    return 1+int((maxi(1,day)-1)/int(config.get("week_days",7)))

static func _season_for_day(day:int)->String:
    return SEASONS[int(posmod(maxi(1,day)-1,112)/28)]

static func _week_start(config:Dictionary,week:int)->int:
    return (week-1)*int(config.get("week_days",7))+1

static func _goods(config:Dictionary)->Dictionary:
    return config.get("goods",{})

static func fresh(config:Dictionary,day:int=1,season:String="spring")->Dictionary:
    var supply:Dictionary={}
    var today:Dictionary={}
    var history:Dictionary={}
    for id in _goods(config):
        supply[id]=0
        today[id]=0
        history[id]=[]
    var current:=clampi(day,1,MAX_DAY)
    return {"last_day":current,"week":_week(config,current),"supply":supply,"sold_today":today,"history":history,
        "reputation":0,"fulfilled":[],"total_contracts":0,"season":_season_for_day(current)}

static func price(config:Dictionary,state:Dictionary,id:String,base:int,day:int,season:String)->int:
    var good:Dictionary=_goods(config).get(id,{})
    if good.is_empty() or base<=0:return base # Preserve old/basic and unavailable channel prices.
    var configured:=int(good["base_price"])
    return _price_for_supply(config,good,configured,int(state.get("supply",{}).get(id,0)),season if season in SEASONS else _season_for_day(day))

static func _price_for_supply(config:Dictionary,good:Dictionary,base:int,supply:int,season:String)->int:
    var demand:=int(good["demand"].get(season,5))
    var floor_pct:=int(config["price_floor_percent"])
    var ceiling_pct:=int(config["price_ceiling_percent"])
    var pct:=clampi(100+(demand-supply)*int(config["price_step_percent"]),floor_pct,ceiling_pct)
    # Integer coin amounts, exact configured percentage limits (rounded inward).
    var low:=maxi(1,ceili(base*floor_pct/100.0))
    var high:=maxi(low,floori(base*ceiling_pct/100.0))
    return clampi(roundi(base*pct/100.0),low,high)

static func record_sale(config:Dictionary,state:Dictionary,id:String,qty:int,day:int)->void:
    if not _goods(config).has(id) or qty<=0 or day<int(state.get("last_day",1)):return
    if day>int(state["last_day"]):advance_day(config,state,day,_season_for_day(day))
    # Saturation protects save size/integers. Today's true price does not change.
    var cap:=int(config["sales_cap"])
    state["sold_today"][id]=mini(cap,int(state["sold_today"][id])+mini(qty,cap))

static func advance_day(config:Dictionary,state:Dictionary,day:int,season:String)->void:
    var last:=int(state.get("last_day",1))
    if day<=last or day>MAX_DAY:return
    var goods:=_goods(config)
    var history_days:=int(config["history_days"])
    # A skipped span beyond decay horizon plus retained history can be shortened.
    # Floor-decay of capped supply reaches zero well before this limit.
    if day-last>history_days+30:
        for id in goods:
            state["supply"][id]=0
            state["sold_today"][id]=0
            state["history"][id]=[]
        last=day-history_days
    for previous in range(last,day):
        var prev_season:=_season_for_day(previous)
        for id in goods:
            var good:Dictionary=goods[id]
            var backlog:=int(state["supply"][id])
            var sold:=int(state["sold_today"][id])
            var h:Array=state["history"][id]
            h.append({"day":previous,"price":_price_for_supply(config,good,int(good["base_price"]),backlog,prev_season),"supply":backlog,"sold":sold})
            while h.size()>history_days:h.pop_front()
            state["supply"][id]=mini(int(config["supply_cap"]),int(backlog*int(config["supply_decay_percent"])/100)+mini(sold,int(config["supply_cap"])))
            state["sold_today"][id]=0
    var next_week:=_week(config,day)
    if next_week!=int(state["week"]):state["fulfilled"]=[]
    state["week"]=next_week
    state["last_day"]=day
    state["season"]=_season_for_day(day)

static func preview(config:Dictionary,state:Dictionary,day:int,season:String)->Array[Dictionary]:
    var rows:Array[Dictionary]=[]
    for id in _goods(config):
        var good:Dictionary=config["goods"][id]
        var cost:=price(config,state,id,int(good["base_price"]),day,season)
        var history:Array=state["history"][id].duplicate(true)
        var last_price:=int(history.back()["price"]) if not history.is_empty() else cost
        var supply:=int(state["supply"][id])
        var sold:=int(state["sold_today"][id])
        history.append({"day":day,"price":cost,"supply":supply,"sold":sold})
        rows.append({"id":id,"name":good["name"],"base_price":int(good["base_price"]),"price":cost,"supply":supply,
            "sold_today":sold,"demand":int(good["demand"].get(season,5)),"trend":cost-last_price,"history":history,"season":season})
    return rows

static func _rotation_ids(config:Dictionary,week:int,season:String)->Array[String]:
    var active:Array[String]=[]
    for group in config["rotation"]:
        var eligible:Array[String]=[]
        for template:Dictionary in config["contracts"]:
            if template["group"]==group and season in template["seasons"]:eligible.append(str(template["id"]))
        if eligible.is_empty():continue
        # Sequential deterministic rotation, no RNG/reload rerolls. Each group
        # always has a year-round option. Two starter slots preserve early agency.
        var count:=mini(eligible.size(),int(config["rotation"][group]))
        var start:=posmod(week-1,eligible.size())
        for n in range(count):
            active.append(eligible[(start+n)%eligible.size()])
    return active

static func contracts(config:Dictionary,state:Dictionary,day:int,season:String,inventory_counts:Dictionary={})->Array[Dictionary]:
    var rows:Array[Dictionary]=[]
    var week:=_week(config,day)
    # Use fixed first-day season for rotation, so crossing a season during a
    # week will not reroll the contracts already offered. Current season may
    # lock a seasonal order; season length 28 is exactly four seven-day weeks.
    var start:=_week_start(config,week)
    var deadline:=start+int(config["week_days"])-1
    var active_ids:=_rotation_ids(config,week,_season_for_day(start))
    var fulfilled:Array=state.get("fulfilled",[]) if int(state.get("week",0))==week else []
    var rep:=int(state.get("reputation",0))
    for template:Dictionary in config["contracts"]:
        var id:String=template["id"]
        var key:="%d:%s"%[week,id]
        var active:=id in active_ids
        var claimed:=key in fulfilled
        var qty:=int(template["quantity"])
        var item_id:String=template["item_id"]
        var owned:=int(inventory_counts.get(item_id,0))
        var reason:=""
        if not active:reason="本周未轮换"
        elif claimed:reason="本周已交付"
        elif day<start or day>deadline:reason="不在契约期限"
        elif season not in template["seasons"]:reason="当前季节不适用"
        elif day<int(template["min_day"]):reason="第%d日起开放"%int(template["min_day"])
        elif rep<int(template["rep_required"]):reason="需要信誉%d"%int(template["rep_required"])
        elif owned<qty:reason="材料不足 %d/%d"%[owned,qty]
        var row:Dictionary=template.duplicate(true)
        row.merge({"contract_id":key,"template_id":id,"week":week,"start_day":start,"deadline":deadline,"active":active,
            "claimed":claimed,"available":reason.is_empty(),"reason":reason,"owned":owned,"reputation":rep},true)
        rows.append(row)
    # Active contracts first, then locked/unoffered catalog; stable JSON order.
    var ordered:Array[Dictionary]=[]
    for row in rows:
        if row["active"]:ordered.append(row)
    for row in rows:
        if not row["active"]:ordered.append(row)
    return ordered

static func can_deliver(config:Dictionary,state:Dictionary,day:int,season:String,contract_id:String,inventory_counts:Dictionary)->Dictionary:
    if day<int(state.get("last_day",1)):return {"ok":false,"error":"日期不合法"}
    for row in contracts(config,state,day,season,inventory_counts):
        if row["contract_id"]==contract_id:
            row["ok"]=row["available"]
            row["error"]=row["reason"]
            return row
    return {"ok":false,"error":"契约无效或上周已结束"}

static func commit_delivery(config:Dictionary,state:Dictionary,day:int,season:String,contract_id:String)->bool:
    # Only Game calls this *after* inventory & money checks, before guaranteed
    # unchecked debit/credit. No separate reward is paid here, no async yield.
    if day<int(state.get("last_day",1)):return false
    var assumed_counts:Dictionary={}
    for t:Dictionary in config["contracts"]:
        assumed_counts[t["item_id"]]=maxi(int(assumed_counts.get(t["item_id"],0)),int(t["quantity"]))
    var decision:=can_deliver(config,state,day,season,contract_id,assumed_counts)
    if not decision.get("ok",false):return false
    if day>int(state["last_day"]):advance_day(config,state,day,season)
    if contract_id in state["fulfilled"]:return false
    state["fulfilled"].append(contract_id)
    state["reputation"]=mini(int(config["reputation_cap"]),int(state["reputation"])+int(decision["rep_reward"]))
    state["total_contracts"]=mini(MAX_TOTAL_CONTRACTS,int(state["total_contracts"])+1)
    # Delivery is a genuine supply transaction too, affecting tomorrow's prices.
    record_sale(config,state,str(decision["item_id"]),int(decision["quantity"]),day)
    return true

static func _keys_exact(value:Variant,keys:Array)->bool:
    if not value is Dictionary or value.size()!=keys.size():return false
    for key in keys:
        if not value.has(key):return false
    return true

static func validate_config(config:Dictionary,items:Dictionary)->bool:
    if not _keys_exact(config,["version","price_floor_percent","price_ceiling_percent","supply_decay_percent","price_step_percent","supply_cap","sales_cap","history_days","reputation_cap","week_days","rotation","goods","contracts"]):return false
    if not _integer(config["version"],1,1) or not _integer(config["price_floor_percent"],50,100) or not _integer(config["price_ceiling_percent"],100,150):return false
    if not _integer(config["supply_decay_percent"],1,90) or not _integer(config["price_step_percent"],1,10):return false
    if not _integer(config["supply_cap"],1,10000) or not _integer(config["sales_cap"],1,1000000) or not _integer(config["history_days"],1,28):return false
    if not _integer(config["reputation_cap"],1,9999) or not _integer(config["week_days"],7,7):return false
    if not _keys_exact(config["rotation"],["starter","artisan","premium"]):return false
    for n in config["rotation"].values():
        if not _integer(n,1,4):return false
    if not config["goods"] is Dictionary or config["goods"].size()<11:return false
    for id in config["goods"]:
        var good:Variant=config["goods"][id]
        if not id is String or not items.has(id) or not _keys_exact(good,["name","base_price","demand"]):return false
        var item:Dictionary=items[id]
        if not good["name"] is String or not _integer(good["base_price"],1,9999) or int(good["base_price"])!=int(item.get("sell",0)):return false
        if not _keys_exact(good["demand"],SEASONS):return false
        for d in good["demand"].values():
            if not _integer(d,1,50):return false
    if not config["contracts"] is Array or config["contracts"].size()<12:return false
    var ids:Dictionary={}
    for t in config["contracts"]:
        if not _keys_exact(t,["id","title","description","item_id","quantity","payout","group","rep_required","rep_reward","min_day","seasons"]):return false
        if not t["id"] is String or t["id"].is_empty() or ":" in t["id"] or ids.has(t["id"]):return false
        ids[t["id"]]=true
        if not t["title"] is String or not t["description"] is String or not items.has(t["item_id"]) or not config["rotation"].has(t["group"]):return false
        if not _integer(t["quantity"],1,99) or not _integer(t["payout"],1,999999) or not _integer(t["rep_required"],0,int(config["reputation_cap"])) or not _integer(t["rep_reward"],1,20) or not _integer(t["min_day"],1,MAX_DAY):return false
        var base:=int(items[t["item_id"]].get("sell",0))*int(t["quantity"])
        if base<=0 or int(t["payout"])<base or int(t["payout"])>ceili(base*1.5):return false
        if not t["seasons"] is Array or t["seasons"].is_empty():return false
        var found:Dictionary={}
        for season in t["seasons"]:
            if season not in SEASONS or found.has(season):return false
            found[season]=true
    for season in SEASONS:
        for group in config["rotation"]:
            var eligible:=0
            for t in config["contracts"]:
                if t["group"]==group and season in t["seasons"]:eligible+=1
            if eligible<int(config["rotation"][group]):return false
    return true

static func validate(config:Dictionary,state:Variant,day:int)->bool:
    var names:=["last_day","week","supply","sold_today","history","reputation","fulfilled","total_contracts","season"]
    if not _keys_exact(state,names):return false
    if not _integer(state["last_day"],1,day):return false
    var last:=int(state["last_day"])
    var week:=_week(config,last)
    if not _integer(state["week"],week,week) or state["season"]!=_season_for_day(last):return false
    var max_slots:=0
    for count in config["rotation"].values():max_slots+=int(count)
    if not _integer(state["total_contracts"],0,mini(MAX_TOTAL_CONTRACTS,week*max_slots)):return false
    var total:=int(state["total_contracts"])
    var max_reward:=0
    for t:Dictionary in config["contracts"]:max_reward=maxi(max_reward,int(t["rep_reward"]))
    if not _integer(state["reputation"],mini(int(config["reputation_cap"]),total),mini(int(config["reputation_cap"]),total*max_reward)):return false
    var goods:=_goods(config)
    for sub in ["supply","sold_today","history"]:
        if not _keys_exact(state[sub],goods.keys()):return false
    for id in goods:
        if not _integer(state["supply"][id],0,int(config["supply_cap"])) or not _integer(state["sold_today"][id],0,int(config["sales_cap"])):return false
        var good:Dictionary=goods[id]
        var hist:Variant=state["history"][id]
        if not hist is Array or hist.size()>int(config["history_days"]):return false
        var prior:=0
        var expected_supply:=-1
        for entry in hist:
            if not _keys_exact(entry,["day","price","supply","sold"]):return false
            if not _integer(entry["day"],1,last-1) or int(entry["day"])<=prior:return false
            if prior>0 and int(entry["day"])!=prior+1:return false
            prior=int(entry["day"])
            if not _integer(entry["supply"],0,int(config["supply_cap"])) or not _integer(entry["sold"],0,int(config["sales_cap"])):return false
            var expected:=_price_for_supply(config,good,int(good["base_price"]),int(entry["supply"]),_season_for_day(prior))
            if not _integer(entry["price"],expected,expected):return false
            if expected_supply>=0 and int(entry["supply"])!=expected_supply:return false
            expected_supply=mini(int(config["supply_cap"]),int(int(entry["supply"])*int(config["supply_decay_percent"])/100)+mini(int(entry["sold"]),int(config["supply_cap"])))
        if prior>0 and (prior!=last-1 or int(state["supply"][id])!=expected_supply):return false
    var fulfilled:Variant=state["fulfilled"]
    if not fulfilled is Array or fulfilled.size()>max_slots or fulfilled.size()>int(state["total_contracts"]):return false
    var active:=_rotation_ids(config,week,_season_for_day(_week_start(config,week)))
    var seen:Dictionary={}
    for key in fulfilled:
        if not key is String or seen.has(key):return false
        var parts:PackedStringArray=key.split(":")
        if parts.size()!=2 or parts[0]!=str(week) or parts[1] not in active:return false
        var matched:=false
        for t:Dictionary in config["contracts"]:
            if t["id"]==parts[1] and int(t["min_day"])<=last:
                matched=true;break
        if not matched:return false
        seen[key]=true
    return true

static func normalize(config:Dictionary,state:Dictionary)->Dictionary:
    var normalized:=state.duplicate(true)
    for field in ["last_day","week","reputation","total_contracts"]:normalized[field]=int(normalized[field])
    for id in _goods(config):
        normalized["supply"][id]=int(normalized["supply"][id])
        normalized["sold_today"][id]=int(normalized["sold_today"][id])
        for row in normalized["history"][id]:
            for field in ["day","price","supply","sold"]:row[field]=int(row[field])
    return normalized
