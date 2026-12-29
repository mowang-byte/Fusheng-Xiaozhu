class_name GardenV14
extends RefCounted
## Pure garden geometry and persistent invitation/claim policy. Game performs
## actual build placement, resource/currency transactions, world and saving.
const MAX_DAY:=99999
const NPC_IDS:Array[String]=["lin","lu","yue","tea_master","boatman","herbalist"]

static func _integer(value:Variant,lo:int,hi:int)->bool:
    if typeof(value)!=TYPE_INT and typeof(value)!=TYPE_FLOAT:return false
    var n:=float(value)
    return is_finite(n) and n==floor(n) and n>=lo and n<=hi

static func _exact(v:Variant,keys:Array)->bool:
    if not v is Dictionary or v.size()!=keys.size():return false
    for k in keys:
        if not v.has(k):return false
    return true

static func _valid_kinds(value:Variant,building_catalog:Dictionary)->bool:
    if not value is Array or value.is_empty():return false
    var seen:Dictionary={}
    for kind in value:
        if not kind is String or not building_catalog.has(kind) or seen.has(kind):return false
        seen[kind]=true
    return true

static func _valid_reward(value:Variant,items:Dictionary,max_units:int)->bool:
    # Decorative/seed/resource awards only; no repeated inflationary coins.
    if not _exact(value,["items"]) or not value["items"] is Dictionary or value["items"].is_empty():return false
    var total:=0
    for id in value["items"]:
        if not items.has(id) or not _integer(value["items"][id],1,max_units):return false
        total+=int(value["items"][id])
    return total<=max_units

static func validate_config(config:Dictionary,building_catalog:Dictionary,items:Dictionary)->bool:
    if not _exact(config,["version","expansion","visitor_cooldown_days","visit_start_minute","visit_end_minute","themes"]):return false
    if not _integer(config["version"],1,1) or not _integer(config["visitor_cooldown_days"],7,7):return false
    if not _integer(config["visit_start_minute"],540,540) or not _integer(config["visit_end_minute"],1080,1080):return false
    var ex:Variant=config["expansion"]
    if not _exact(ex,["cost_coins","materials","min_day","home_level"]) or not _integer(ex["cost_coins"],1,1000000) or not _integer(ex["min_day"],1,MAX_DAY) or not _integer(ex["home_level"],1,3):return false
    if not ex["materials"] is Dictionary or ex["materials"].is_empty():return false
    for id in ex["materials"]:
        if not items.has(id) or not _integer(ex["materials"][id],1,99):return false
    if not config["themes"] is Array or config["themes"].size()<6:return false
    var seen:Dictionary={}
    for theme in config["themes"]:
        if not _exact(theme,["id","name","description","anchor_kinds","anchor_label","conditions","reward","visitor"]):return false
        if not theme["id"] is String or theme["id"].is_empty() or seen.has(theme["id"]):return false
        seen[theme["id"]]=true
        if not theme["name"] is String or not theme["description"] is String or not theme["anchor_label"] is String:return false
        if not _valid_kinds(theme["anchor_kinds"],building_catalog) or not _valid_reward(theme["reward"],items,5):return false
        var visitor:Variant=theme["visitor"]
        if not _exact(visitor,["npc_id","name","reward"]) or visitor["npc_id"] not in NPC_IDS or not visitor["name"] is String or not _valid_reward(visitor["reward"],items,2):return false
        if not theme["conditions"] is Array or theme["conditions"].size()<2:return false
        var has_chain:=false
        for c in theme["conditions"]:
            if not c is Dictionary or not c.get("label") is String or not _valid_kinds(c.get("kinds"),building_catalog) or not _integer(c.get("max_dist"),1,6):return false
            var kind:String=c.get("type","")
            var keys:Array=["type","label","kinds","max_dist"]
            match kind:
                "near","near_chain":
                    keys.append("min_count")
                    if not _integer(c.get("min_count"),1,4):return false
                    if kind=="near_chain" and not has_chain:return false
                "chain":
                    keys.append_array(["min_cells","turn"])
                    if has_chain or not _integer(c.get("min_cells"),3,8) or typeof(c.get("turn"))!=TYPE_BOOL:return false
                    has_chain=true
                "opposite":pass
                _:return false
            if not _exact(c,keys):return false
    return true

static func fresh(config:Dictionary)->Dictionary:
    return {"expanded":false,"claims":[],"last_invite_day":0,"visitor":{"theme_id":"","npc_id":"","invite_day":0,"visit_day":0,"claimed":false}}

static func _theme(config:Dictionary,id:String)->Dictionary:
    for t:Dictionary in config.get("themes",[]):
        if t["id"]==id:return t
    return {}

static func validate(config:Dictionary,state:Variant,day:int)->bool:
    if not _exact(state,["expanded","claims","last_invite_day","visitor"]):return false
    if typeof(state["expanded"])!=TYPE_BOOL or not _integer(state["last_invite_day"],0,day):return false
    if not state["claims"] is Array or state["claims"].size()>config["themes"].size():return false
    var known:Dictionary={}
    for id in state["claims"]:
        if not id is String or _theme(config,id).is_empty() or known.has(id):return false
        known[id]=true
    var v:Variant=state["visitor"]
    if not _exact(v,["theme_id","npc_id","invite_day","visit_day","claimed"]) or not v["theme_id"] is String or not v["npc_id"] is String or typeof(v["claimed"])!=TYPE_BOOL:return false
    var last:=int(state["last_invite_day"])
    if last==0:
        return v["theme_id"]=="" and v["npc_id"]=="" and _integer(v["invite_day"],0,0) and _integer(v["visit_day"],0,0) and not v["claimed"]
    if not _integer(v["invite_day"],last,last) or not _integer(v["visit_day"],last+1,last+1) or last>=MAX_DAY:return false
    var t:=_theme(config,v["theme_id"])
    if t.is_empty() or v["npc_id"]!=t["visitor"]["npc_id"]:return false
    if v["claimed"] and day<int(v["visit_day"]):return false
    return true

static func normalize(state:Dictionary)->Dictionary:
    var s:=state.duplicate(true)
    s["last_invite_day"]=int(s["last_invite_day"])
    s["visitor"]["invite_day"]=int(s["visitor"]["invite_day"])
    s["visitor"]["visit_day"]=int(s["visitor"]["visit_day"])
    return s

static func expansion_status(config:Dictionary,state:Dictionary,day:int,home_level:int,coins:int,counts:Dictionary)->Dictionary:
    var e:Dictionary=config["expansion"]
    var expanded:=bool(state.get("expanded",false))
    var mats:Dictionary=e["materials"].duplicate(true)
    var owned:Dictionary={}
    for id in mats:
        mats[id]=int(mats[id])
        owned[id]=int(counts.get(id,0))
    var error:=""
    if expanded:error="庭院已经扩建"
    elif day<int(e["min_day"]):error="第%d日起开放"%int(e["min_day"])
    elif home_level<int(e["home_level"]):error="先修缮家园至%d级"%int(e["home_level"])
    elif coins<int(e["cost_coins"]):error="铜钱不足"
    else:
        for id in mats:
            if owned[id]<mats[id]:error="材料不足";break
    return {"ok":error.is_empty(),"available":error.is_empty(),"error":error,"reason":error,"expanded":expanded,
        "cost_coins":int(e["cost_coins"]),"materials":mats,"owned_materials":owned,"min_day":int(e["min_day"]),
        "home_level":int(e["home_level"]),"required_home_level":int(e["home_level"]),"old_buildable":98,"new_buildable":294,
        "description":"东园扩至36×20地格，新区域开放196个可建格，原庭院和通道保留。"}

static func commit_expansion(config:Dictionary,state:Dictionary)->bool:
    if bool(state.get("expanded",false)):return false
    state["expanded"]=true
    return true

# Geometry is built from real Game placements and catalog footprint sizes.
static func _index(buildings:Dictionary,catalog:Dictionary)->Array[Dictionary]:
    var rows:Array[Dictionary]=[]
    var ids:Array=buildings.keys()
    ids.sort()
    for id in ids:
        var b:Dictionary=buildings[id]
        var kind:String= str(b.get("kind",""))
        if not catalog.has(kind):continue
        var raw:Array=catalog[kind]["size"]
        var size:=Vector2i(int(raw[0]),int(raw[1]))
        if int(b.get("rotation",0))==1:size=Vector2i(size.y,size.x)
        rows.append({"id":str(id),"kind":kind,"rect":Rect2i(Vector2i(int(b["x"]),int(b["y"])),size)})
    return rows

static func _distance(a:Rect2i,b:Rect2i)->int:
    # Minimum Manhattan distance between occupied cells. Edge contact is1,
    # diagonal corner is2, overlap is0 (illegal in actual Game placements).
    var dx:=maxi(0,maxi(a.position.x,b.position.x)-mini(a.end.x-1,b.end.x-1))
    var dy:=maxi(0,maxi(a.position.y,b.position.y)-mini(a.end.y-1,b.end.y-1))
    return dx+dy

static func _condition(label:String,matched:Array,met:bool)->Dictionary:
    return {"label":label,"met":met,"matched":matched.duplicate(),"matched_ids":matched.duplicate()}

static func _near(index:Array[Dictionary],anchor:Dictionary,c:Dictionary)->Dictionary:
    var rect:Rect2i=anchor["rect"]
    var hits:Array[String]=[]
    for b in index:
        if b["id"]==anchor["id"] or b["kind"] not in c["kinds"]:continue
        var dist:=_distance(rect,b["rect"])
        if dist>0 and dist<=int(c["max_dist"]):hits.append(b["id"])
    return _condition(c["label"],hits,hits.size()>=int(c["min_count"]))

static func _opposite(index:Array[Dictionary],anchor:Dictionary,c:Dictionary)->Dictionary:
    var rect:Rect2i=anchor["rect"]
    var left:Array[String]=[];var right:Array[String]=[];var above:Array[String]=[];var below:Array[String]=[]
    for row in index:
        if row["id"]==anchor["id"] or row["kind"] not in c["kinds"]:continue
        var b:Rect2i=row["rect"]
        var dist:=_distance(rect,b)
        if dist<1 or dist>int(c["max_dist"]):continue
        if b.end.x<=rect.position.x:left.append(row["id"])
        if b.position.x>=rect.end.x:right.append(row["id"])
        if b.end.y<=rect.position.y:above.append(row["id"])
        if b.position.y>=rect.end.y:below.append(row["id"])
    if not left.is_empty() and not right.is_empty():
        return _condition(c["label"],[left[0],right[0]],true)
    if not above.is_empty() and not below.is_empty():
        return _condition(c["label"],[above[0],below[0]],true)
    var hits:Array[String]=[]
    for group in [left,right,above,below]:
        for id in group:
            if id not in hits:hits.append(id)
    return _condition(c["label"],hits,false)

static func _path_components(index:Array[Dictionary],kinds:Array)->Array[Dictionary]:
    # BFS of occupied path cells (four directions), not counts of scattered
    # stamps. Store actual matched building IDs alongside the component cells.
    var cells:Dictionary={}
    for row in index:
        if row.kind not in kinds:continue
        var rect:Rect2i=row.rect
        for y in range(rect.position.y,rect.end.y):
            for x in range(rect.position.x,rect.end.x):cells[Vector2i(x,y)]=row.id
    var seen:Dictionary={}
    var result:Array[Dictionary]=[]
    var dirs:Array[Vector2i]=[Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]
    for root in cells:
        if seen.has(root):continue
        seen[root]=true
        var queue:Array[Vector2i]=[root]
        var ids:Array[String]=[]
        var turned:=false
        var offset:=0
        while offset<queue.size():
            var cell:Vector2i=queue[offset];offset+=1
            if cells[cell] not in ids:ids.append(cells[cell])
            var horizontal:=cells.has(cell+Vector2i.LEFT) or cells.has(cell+Vector2i.RIGHT)
            var vertical:=cells.has(cell+Vector2i.UP) or cells.has(cell+Vector2i.DOWN)
            if horizontal and vertical:turned=true
            for dir in dirs:
                var next:=cell+dir
                if cells.has(next) and not seen.has(next):
                    seen[next]=true;queue.append(next)
        ids.sort()
        result.append({"cells":queue,"ids":ids,"turn":turned})
    return result

static func _near_component(rect:Rect2i,component:Dictionary,max_dist:int)->bool:
    for cell in component["cells"]:
        var dist:=_distance(rect,Rect2i(cell,Vector2i.ONE))
        if dist>=1 and dist<=max_dist:return true
    return false

static func _chain_matches(anchor:Dictionary,c:Dictionary,components:Array[Dictionary])->Array[Dictionary]:
    var valid:Array[Dictionary]=[]
    for component in components:
        if component["cells"].size()<int(c["min_cells"]) or (bool(c["turn"]) and not component["turn"]):continue
        if _near_component(anchor.rect,component,int(c["max_dist"])):valid.append(component)
    return valid

static func _near_chain(index:Array[Dictionary],component:Dictionary,c:Dictionary)->Dictionary:
    var hits:Array[String]=[]
    if not component.is_empty():
        for row in index:
            if row.kind in c["kinds"] and row.id not in component["ids"] and _near_component(row.rect,component,int(c["max_dist"])):
                hits.append(row.id)
    return _condition(c["label"],hits,hits.size()>=int(c["min_count"]))

static func _evaluate(t:Dictionary,index:Array[Dictionary])->Dictionary:
    # Evaluate all conditions against ONE qualifying anchor and a single
    # qualifying path component; disconnected partial arrangements cannot combine.
    var best:Array[Dictionary]=[_condition(t["anchor_label"],[],false)]
    for c:Dictionary in t["conditions"]:best.append(_condition(c["label"],[],false))
    var best_score:=0
    var components:Array[Dictionary]=[]
    var chain:Dictionary={}
    for c:Dictionary in t["conditions"]:
        if c["type"]=="chain":
            chain=c
            components=_path_components(index,c["kinds"])
            break
    for anchor in index:
        if anchor.kind not in t["anchor_kinds"]:continue
        var variants:Array[Dictionary]=[{}]
        if not chain.is_empty():
            var eligible:=_chain_matches(anchor,chain,components)
            if not eligible.is_empty():variants=eligible
        for path in variants:
            var conditions:Array[Dictionary]=[_condition(t["anchor_label"],[anchor.id],true)]
            for c:Dictionary in t["conditions"]:
                match c["type"]:
                    "near":conditions.append(_near(index,anchor,c))
                    "opposite":conditions.append(_opposite(index,anchor,c))
                    "chain":conditions.append(_condition(c["label"],[] if path.is_empty() else path["ids"],not path.is_empty()))
                    "near_chain":conditions.append(_near_chain(index,path,c))
            var score:=0
            for cond in conditions:
                if cond["met"]:score+=1
            if score>best_score:
                best=conditions
                best_score=score
            if best_score==best.size():break
        if best_score==best.size():break
    var hits:Array[String]=[]
    var lines:Array[String]=[]
    for c in best:
        lines.append(("✓ " if c["met"] else "○ ")+str(c["label"]))
        for id in c["matched"]:
            if id not in hits:hits.append(id)
    hits.sort()
    return {"conditions":best,"condition_lines":lines,"matched_ids":hits,"matched_count":best_score,"requirement_count":best.size(),"qualifies":best_score==best.size()}

static func _row(t:Dictionary,state:Dictionary,index:Array[Dictionary])->Dictionary:
    var result:=_evaluate(t,index)
    var claimed:bool=str(t["id"]) in state["claims"]
    result.merge({"id":t["id"],"name":t["name"],"title":t["name"],"description":t["description"],"claimed":claimed,
        "can_claim":result["qualifies"] and not claimed,"reward":t["reward"].duplicate(true),"visitor_npc_id":t["visitor"]["npc_id"],
        "visitor_name":t["visitor"]["name"]},true)
    return result

static func themes(config:Dictionary,state:Dictionary,buildings:Dictionary,building_catalog:Dictionary)->Array[Dictionary]:
    var index:=_index(buildings,building_catalog)
    var rows:Array[Dictionary]=[]
    for t in config["themes"]:rows.append(_row(t,state,index))
    return rows

static func theme_status(config:Dictionary,state:Dictionary,buildings:Dictionary,building_catalog:Dictionary,id:String)->Dictionary:
    var t:=_theme(config,id)
    if t.is_empty():return {}
    return _row(t,state,_index(buildings,building_catalog))

static func commit_theme(config:Dictionary,state:Dictionary,buildings:Dictionary,building_catalog:Dictionary,id:String)->bool:
    var row:=theme_status(config,state,buildings,building_catalog,id)
    if row.is_empty() or not row["can_claim"]:return false
    state["claims"].append(id)
    return true

static func can_invite(config:Dictionary,state:Dictionary,buildings:Dictionary,building_catalog:Dictionary,day:int,theme_id:String)->Dictionary:
    var theme:=_theme(config,theme_id)
    if theme.is_empty():return {"ok":false,"error":"未知造园主题"}
    var last:=int(state["last_invite_day"])
    var next_day:=last+int(config["visitor_cooldown_days"]) if last>0 else day
    var row:=theme_status(config,state,buildings,building_catalog,theme_id)
    var error:=""
    if day>=MAX_DAY:error="日期超出范围"
    elif day<next_day:error="第%d日可再次邀请"%next_day
    elif not row["qualifies"]:error="当前庭院布局尚未满足主题"
    return {"ok":error.is_empty(),"error":error,"theme_id":theme_id,"npc_id":theme["visitor"]["npc_id"],
        "name":theme["visitor"]["name"],"invite_day":day,"visit_day":day+1,"next_invite_day":next_day}

static func commit_invite(config:Dictionary,state:Dictionary,buildings:Dictionary,building_catalog:Dictionary,day:int,theme_id:String)->bool:
    var row:=can_invite(config,state,buildings,building_catalog,day,theme_id)
    if not row["ok"]:return false
    state["last_invite_day"]=day
    state["visitor"]={"theme_id":theme_id,"npc_id":row["npc_id"],"invite_day":day,"visit_day":day+1,"claimed":false}
    return true

static func visitor_status(config:Dictionary,state:Dictionary,buildings:Dictionary,building_catalog:Dictionary,day:int,minute:int,current_map:String="")->Dictionary:
    var v:Dictionary=state["visitor"]
    var t:=_theme(config,v["theme_id"])
    var start:=int(config["visit_start_minute"])
    var end:=int(config["visit_end_minute"])
    var visit:=int(v["visit_day"])
    var claimed:=bool(v["claimed"])
    var last:=int(state["last_invite_day"])
    var next:=last+int(config["visitor_cooldown_days"]) if last>0 else day
    var timer_ok:=not t.is_empty() and day==visit and minute>=start and minute<end
    var layout_ok:=false
    if timer_ok:layout_ok=bool(theme_status(config,state,buildings,building_catalog,v["theme_id"]).get("qualifies",false))
    var present:=timer_ok and layout_ok
    var available:=present and not claimed and current_map=="yard"
    var reason:=""
    if t.is_empty():reason="尚未邀请赏园来客"
    elif day<visit:reason="来客第%d日9时到访"%visit
    elif day>visit or minute>=end:reason="本次来客已离开"
    elif minute<start:reason="今日9时来客到访"
    elif not layout_ok:reason="恢复符合主题的庭院布局"
    elif claimed:reason="本次赏园回礼已领取"
    elif current_map!="yard":reason="回后院与来客见面"
    else:reason="来客正在赏园，可交谈领取回礼"
    return {"active":present,"present":present,"available":available,"can_claim":available,"claimed":claimed,
        "theme_id":v["theme_id"],"npc_id":v["npc_id"],"name":t.get("visitor",{}).get("name",""),
        "invite_day":int(v["invite_day"]),"visit_day":visit,"start_minute":start,"end_minute":end,"next_invite_day":next,
        "reward":t.get("visitor",{}).get("reward",{}).duplicate(true),"reason":reason}

static func commit_visitor(config:Dictionary,state:Dictionary,buildings:Dictionary,building_catalog:Dictionary,day:int,minute:int)->bool:
    var row:=visitor_status(config,state,buildings,building_catalog,day,minute,"yard")
    if not row["can_claim"]:return false
    state["visitor"]["claimed"]=true
    return true
