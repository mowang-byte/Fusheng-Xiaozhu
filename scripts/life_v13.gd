class_name LifeV13
extends RefCounted
## Data-only deterministic routines and strict schema for independent daily
## resource limits, discoveries and quest histories. Game owns all transactions.
static func _int(value:Variant,low:int,high:int)->bool:
    return (value is int or value is float) and is_finite(float(value)) and float(value)==floor(float(value)) and value>=low and value<=high

static func fresh(config:Dictionary,quests:Dictionary)->Dictionary:
    var daily:Dictionary={}
    var progress:Dictionary={}
    for id in config["nodes"]:daily[id]=false
    for line in quests["quests"]:progress[line["id"]]={"step":0,"history":[]}
    return {"gathered_today":daily,"gathered_ever":[],"discoveries":[],"quests":progress}

static func next_day(config:Dictionary,state:Dictionary)->void:
    for id in config["nodes"]:state["gathered_today"][id]=false

static func routine(config:Dictionary,id:String,minute:int,weather:String)->Dictionary:
    var row:Dictionary=config["routines"].get(id,{})
    if row.is_empty():return {}
    var t:=posmod(minute,1440)
    var block:=0 if t>=360 and t<600 else (1 if t>=600 and t<960 else 2)
    var next_block:=posmod(block+1,3)
    var until:=600 if block==0 else (960 if block==1 else 360)
    var now_anchor:int=0 if weather in ["rain","snow"] else block
    var next_anchor:int=0 if weather in ["rain","snow"] else next_block
    var p:Array=row["positions"][now_anchor]
    var n:Array=row["positions"][next_anchor]
    var label: String=str(row["rain_status"] if weather in ["rain","snow"] else row["status"][block])
    var next_label:String=str(row["rain_status"] if weather in ["rain","snow"] else row["status"][next_block])
    return {"id":id,"name":row["name"],"map":row["map"],"position":Vector2(float(p[0]),float(p[1])),"next_map":row["map"],"next_position":Vector2(float(n[0]),float(n[1])),"until_minute":until,"next_minute":until,"status":label,"next_status":next_label,"block":block,"weather":weather,"dialogue":str(row["dialogue"][block])}

static func quest(config:Dictionary,id:String)->Dictionary:
    for line in config["quests"]:
        if line["id"]==id:return line
    return {}

static func validate(config:Dictionary,quests:Dictionary,state:Variant,day:int,relations:Dictionary)->bool:
    if not state is Dictionary or state.size()!=4:return false
    var daily=state.get("gathered_today")
    var ever=state.get("gathered_ever")
    var discovery=state.get("discoveries")
    var progress=state.get("quests")
    if not daily is Dictionary or daily.size()!=config["nodes"].size():return false
    if not ever is Array or ever.size()>config["nodes"].size():return false
    if not discovery is Array or discovery.size()>config["discoveries"].size():return false
    var seen:Dictionary={}
    for id in ever:
        if not id is String or not config["nodes"].has(id) or seen.has(id):return false
        seen[id]=true
    for id in config["nodes"]:
        if not daily.get(id) is bool or (daily[id] and not seen.has(id)):return false
    seen.clear()
    for id in discovery:
        if not id is String or not config["discoveries"].has(id) or seen.has(id):return false
        seen[id]=true
    if not progress is Dictionary or progress.size()!=quests["quests"].size():return false
    for line in quests["quests"]:
        var record=progress.get(line["id"])
        if not record is Dictionary or record.size()!=2:return false
        var steps:Array=line["steps"]
        if not _int(record.get("step"),0,steps.size()):return false
        var history=record.get("history")
        if not history is Array or history.size()!=int(record["step"]):return false
        var prior_day:=0
        for i in history.size():
            var entry=history[i]
            var step:Dictionary=steps[i]
            if not entry is Dictionary or entry.size()!=3 or entry.get("step_id")!=step["id"]:return false
            if not entry.get("choice_id") is String or not _int(entry.get("day"),maxi(prior_day,int(step.get("min_day",0))),day):return false
            prior_day=int(entry["day"])
            if int(relations.get(line["npc_id"],0))<int(step.get("min_relation",0)):return false
            var discovered:String=step.get("discover","")
            if not discovered.is_empty() and not discovery.has(discovered):return false
            var action:String=step.get("action","")
            if not action.is_empty() and action!="talk" and not ever.has(action):return false
            var choices:Array=step.get("choices",[])
            if choices.is_empty():
                if not str(entry["choice_id"]).is_empty():return false
            else:
                var valid:=false
                for choice in choices:
                    if entry["choice_id"]==choice["id"]:valid=true
                if not valid:return false
    return true

static func normalize(state:Dictionary)->Dictionary:
    var result:=state.duplicate(true)
    for record in result["quests"].values():
        record["step"]=int(record["step"])
        for entry in record["history"]:entry["day"]=int(entry["day"])
    return result
