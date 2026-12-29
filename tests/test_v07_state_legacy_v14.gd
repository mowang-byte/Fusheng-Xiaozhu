extends SceneTree
## V1.4 fixture: intentional schema13 and expanded building catalog; prior tests retained.
## V1.3 fixture: intentional schema13, catalog/relationship expansion; old test retained.
## V1.2 regression: intentional schema13 and catalog expansion only; retained V1.1 test.
## V1.1 regression fixture: preserve prior new-game start explicitly (legacy=true); schema13 envelope only. Original test retained.
## Godot 4.8 headless: --path . --script res://tests/test_v07_state_regression_v9.gd
## V0.7 regression; intended envelope 7→9 only.
var game:Node
var checks:=0
var failures:=0
var original_path:String
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func _state()->Dictionary:return game._state(game.player_position).duplicate(true)
func _set_day(value:int)->void:game.day=value;game.refresh_calendar()
func _cleanup()->void:
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func _run()->void:
    game=root.get_node_or_null("Game")
    if game==null:quit(2);return
    original_path=game.save_path
    game.save_path="user://v07-state-isolated-%d.save"%OS.get_process_id()
    _cleanup();game.new_game(true)
    _check(game.day==3 and game.current_season()=="spring" and game.season_day()==3 and game.year_number()==1 and game.weather_id=="sun" and game.get_date_text()=="春 03日","initial calendar and original UI")
    _check(game.calendar_info()=={"season":"spring","season_name":"春","day":3,"year":1,"weather":"sun","weather_name":"晴"},"calendar exact fields")
    var schedule:Dictionary={7:"rain",14:"cloud",21:"rain",28:"cloud",35:"rain",42:"rain",49:"rain",56:"cloud",63:"cloud",70:"rain",77:"cloud",84:"sun",91:"snow",98:"cloud",105:"snow",112:"snow"}
    for day in range(1,113):
        _set_day(day)
        var expected: String=schedule.get(day,"sun")
        _check(game.weather_id==expected,"deterministic first-year weather absolute day "+str(day))
    for fixture in [[28,"spring",28,1],[29,"summer",1,1],[56,"summer",28,1],[57,"autumn",1,1],[84,"autumn",28,1],[85,"winter",1,1],[112,"winter",28,1],[113,"spring",1,2],[225,"spring",1,3]]:
        _set_day(fixture[0])
        _check(game.current_season()==fixture[1] and game.season_day()==fixture[2] and game.year_number()==fixture[3],"season/year boundary "+str(fixture[0]))
    game.new_game(true)
    _set_day(6)
    game.fill_water();game.select_slot(2);game.use_field(4)
    _check(game.sleep_day() and game.day==7 and game.weather_id=="rain" and game.weather_name()=="雨","natural sleep starts rain on scheduled day")
    _check(game.fields[4]["stage"]=="mature" and not game.fields[4]["watered"] and game.fields[5]["stage"]=="seedling" and game.fields[5]["watered"],"rain applied after prior-day growth; mature untouched, dry seedling wetted")
    game.select_slot(0);game.use_field(8)
    var stamina:int=game.stamina;var water:int=game.water
    game.select_slot(3)
    _check(game.use_field(8) and game.fields[8]["stage"]=="seed" and game.fields[8]["watered"] and game.water==water and game.stamina==stamina,"new seed in rain wets without cost")
    game.select_slot(2);var snap:=_state()
    _check(not game.use_field(8) and _state()==snap,"rain-wetted seed rejects repeat manual water with no loss")
    _check(game.sleep_day() and game.day==8 and game.fields[8]["stage"]=="seedling" and not game.fields[8]["watered"] and game.fields[5]["stage"]=="mature","rain natural growth once, markers clear on dry next day")
    _set_day(90)
    game.fields[9]={"stage":"seed","watered":false}
    _check(game.sleep_day() and game.day==91 and game.weather_id=="snow" and game.fields[9]["stage"]=="seed" and not game.fields[9]["watered"],"winter snow visual only, no watering")
    game.set_frozen(true);snap=_state()
    game.advance_minutes(100)
    _check(_state()==snap,"frozen clock does not change weather/calendar")
    game.set_frozen(false)
    _set_day(112);game.minute=1430
    game.advance_minutes(10)
    _check(game.day==113 and game.current_season()=="spring" and game.season_day()==1 and game.year_number()==2 and game.minute==360,"actual midnight crosses year once")
    # Cross-system daily settlement on the rainy morning.
    game.new_game(true);game.travel_to("yard")
    game.add_item("wood",4);game.add_item("stone",2);game.add_item("chick",1);game.add_item("feed",1)
    var coop:String=game.place_build("coop",Vector2i(10,7))
    game.add_chick(coop);game.feed_coop(coop)
    game.travel_to("home");game.travel_to("village")
    game.talk_to("lin")
    game.travel_to("shop");game.open_business();game.hire_employee("afu");game.assign_employee("afu","sales")
    game.travel_to("village");game.travel_to("home");game.gather("herb")
    _set_day(6);game.minute=1430
    var coins:int=game.coins
    game.advance_minutes(10)
    _check(game.weather_id=="rain" and game.day==7 and game.coins==coins-5 and game.business["employees"]["afu"]["paid_day"]==7 and game.coop_info(coop)["animals"][0]["age"]==1 and game.coop_info(coop)["eggs"]==0 and not game.gathered["herb"] and not game.npc_talked["lin"],"rain rollover executes wages, animals, resources, NPC daily reset once")
    game.advance_minutes(10)
    _check(game.day==7 and game.coins==coins-5 and game.coop_info(coop)["eggs"]==0,"next tick no extra daily settlement")
    # Festivals: each event fixed date, exact materials, one annual reward.
    game.new_game(true)
    var event:=game.festival_status() as Dictionary
    _check(event["id"]=="spring_lantern" and event["day"]==14 and event["current_day"]==3 and not event["active"],"off-date festival schedule")
    snap=_state()
    _check(not game.join_festival() and not game.can_join_festival() and _state()==snap,"outside village rejects festival")
    game.travel_to("village");snap=_state()
    _check(not game.join_festival() and _state()==snap,"wrong date festival no loss")
    for festival in [[14,"spring_lantern","cabbage",2,25],[42,"summer_river","fish",1,25],[70,"autumn_harvest","egg",2,30],[98,"winter_warm","bun",1,30]]:
        _set_day(festival[0])
        event=game.festival_status()
        _check(event["active"] and event["id"]==festival[1] and not event["claimed"] and event["key"]=="1_"+festival[1],"active festival "+festival[1])
        var id:String=festival[2]
        var required:int=festival[3]
        var amount:int=game.item_count(id)
        if amount>0:game.remove_item(id,amount)
        snap=_state()
        _check(not game.can_join_festival() and not game.join_festival() and _state()==snap,"not enough materials fails "+festival[1])
        game.add_item(id,required)
        coins=game.coins
        var before:Dictionary=game.npc_relations.duplicate()
        game.set_frozen(true)
        _check(game.can_join_festival() and game.join_festival() and game.coins==coins+int(festival[4]) and game.item_count(id)==0,"join while modal frozen exact materials/coins "+festival[1])
        var relations_ok:=true
        for npc in game.OLD_NPC_IDS:
            relations_ok=relations_ok and game.npc_relations[npc]==mini(100,int(before[npc])+3)
        _check(relations_ok and game.festival_status()["claimed"],"everyone +3 and claimed "+festival[1])
        snap=_state()
        _check(not game.join_festival() and _state()==snap,"same-year repeat rejected "+festival[1])
        game.set_frozen(false)
    _set_day(126)
    game.add_item("cabbage",2)
    _check(game.year_number()==2 and game.festival_status()["active"] and not game.festival_status()["claimed"] and game.join_festival() and game.festival_claims.size()==5 and game.festival_claims["1_spring_lantern"] and game.festival_claims["2_spring_lantern"],"next year new festival key and previous claims preserved")
    # Birthday and social dialogue, relation stage and milestone checks.
    game.new_game(true);game.travel_to("village")
    game.add_item("cabbage",3);game.add_item("herb",2)
    _check(game.relationship_title("lin")=="初识" and game.social_status("lin")["birthday_season"]=="summer" and game.social_status("lin")["birthday_day"]==12,"social status and birthday config")
    var line:String=game.talk_to("lin")
    _check(game.npc_relations["lin"]==1 and line.contains(str(game.social_cfg["npcs"]["lin"]["season_dialogue"]["spring"])) and line.contains(str(game.social_cfg["npcs"]["lin"]["title_dialogue"]["初识"])),"season/stage dialog and first talk +1")
    snap=_state()
    _check(not game.talk_to("lin").is_empty() and _state()==snap,"repeat conversation no extra relation")
    _check(game.gift_to("lin","cabbage") and game.npc_relations["lin"]==5,"ordinary liked gift +4")
    snap=_state()
    _check(not game.gift_to("lin","cabbage") and not game.gift_to("yue","fish") and _state()==snap,"same-day gift and wrong gift preserve inventory")
    # Use actual sleep to reset daily flags, jumping only to day before birthday fixture.
    _set_day(39);game.sleep_day()
    _check(game.social_status("lin")["birthday_today"] and game.current_season()=="summer" and game.season_day()==12,"Lin birthday summer12")
    _check(game.gift_to("lin","cabbage") and game.npc_relations["lin"]==13 and game.relationship_title("lin")=="熟悉","birthday liked gift +8 crosses stage")
    _check(game.talk_to("lin").contains(str(game.social_cfg["npcs"]["lin"]["season_dialogue"]["summer"])),"dialogue changes in summer")
    _set_day(73);game.sleep_day()
    _check(game.social_status("lu")["birthday_today"] and game.gift_to("lu","wood") and game.npc_relations["lu"]==8,"Lu autumn18 birthday +8")
    _set_day(125);game.sleep_day()
    _check(game.social_status("yue")["birthday_today"] and game.gift_to("yue","herb") and game.npc_relations["yue"]==8,"Yue spring14 birthday +8 next year")
    game.npc_relations["lin"]=99
    _check(game.gift_to("lin","cabbage") and game.npc_relations["lin"]==100 and game.relationship_title("lin")=="至交","relationship caps at100")
    game.npc_relations["lu"]=25
    _check(game.relationship_title("lu")=="友好","relation 25 friendly threshold")
    game.travel_to("home");snap=_state()
    _check(not game.claim_social_reward("lin") and _state()==snap,"social reward can't claim remotely")
    game.travel_to("village");game.set_frozen(true)
    var before_buns:int=game.item_count("bun")
    _check(game.social_status("lin")["next_threshold"]==10 and game.claim_social_reward("lin") and game.item_count("bun")==before_buns+1 and game.social_claims["lin"]==[10],"first milestone bun exactly")
    coins=game.coins
    _check(game.social_status("lin")["next_threshold"]==25 and game.claim_social_reward("lin") and game.coins==coins+25 and game.social_claims["lin"]==[10,25],"second milestone coin exactly")
    _check(game.social_status("lin")["next_threshold"]==50 and game.claim_social_reward("lin") and game.item_count("herbal_wrap")==1 and game.social_status("lin")["next_threshold"]==0,"third milestone medicinal wrap and exhausted status")
    snap=_state()
    _check(not game.claim_social_reward("lin") and not game.claim_social_reward("yue") and _state()==snap,"no repeated or below-threshold claims")
    # Lu reward item cannot fit; no claimed flag when backpack capacity fails.
    for i in game.inventory.size():
        if game.inventory[i]["id"]=="":game.inventory[i]={"id":"stone","count":99}
        elif game.inventory[i]["id"]=="bun":game.inventory[i]["count"]=99
    snap=_state()
    _check(game.social_status("lu")["eligible"] and not game.social_status("lu")["can_claim"] and not game.claim_social_reward("lu") and _state()==snap,"full bag leaves social reward eligible and unclaimed")
    game.remove_item("cabbage_seed",5)
    _check(game.claim_social_reward("lu") and game.social_claims["lu"]==[10],"empty slot allows deferred reward")
    game.set_frozen(false)
    # Save current year festival claim + social claims + weather exact.
    game.new_game(true);_set_day(14);game.add_item("cabbage",2);game.travel_to("village");game.join_festival()
    game.npc_relations["lin"]=50;game.claim_social_reward("lin");game.claim_social_reward("lin")
    game.player_position=Vector2(325,218);snap=_state()
    _check(game.save_game() and game._read_json(game.save_path)["version"]==13,"save schema13")
    game.new_game(true)
    _check(game.load_game() and _state()==snap and game.weather_id=="cloud" and game.festival_claims["1_spring_lantern"] and game.social_claims["lin"]==[10,25],"reload full calendar/festival/social/old data")
    var invalid:=snap.duplicate(true);invalid["weather_id"]="snow"
    _check(not game._validate(invalid),"schema rejects weather mismatched date")
    invalid=snap.duplicate(true);invalid["festival_claims"]["3_spring_lantern"]=true
    _check(not game._validate(invalid),"schema rejects future-year festival claim")
    invalid=snap.duplicate(true);invalid["social_claims"]["lin"]=[25]
    _check(not game._validate(invalid),"schema rejects skipped threshold claim")
    invalid=snap.duplicate(true);invalid["social_claims"]["lin"]=[10,10]
    _check(not game._validate(invalid),"schema rejects duplicate threshold claim")
    _cleanup();game.save_path=original_path
    print("RESULT ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
