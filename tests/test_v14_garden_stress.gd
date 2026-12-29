extends SceneTree
## Explicit fixture: no claims about naturally earned assets or retention.
## Six independent spatial layout checks, actual 112 nights, expiry and repeat
## invitation prevention. All rewards and builds use public Game transactions.
var game:Node
var checks:=0
var failures:=0
var minted_units:=0
var visitor_count:=0
var theme_count:=0
var unique_themes:Dictionary={}
var expiry_count:=0
var seasons:Dictionary={}
func _initialize()->void:call_deferred("_run")
func check(ok:bool,label:String)->void:
    checks+=1
    if not ok:failures+=1;printerr("FAIL ",label)
func snap()->Dictionary:
    return game._state(game.player_position)
func mint(id:String,n:int)->bool:
    if n<=0:return true
    minted_units+=n
    return game.add_item(id,n)
func materials(cost:Dictionary)->bool:
    for id in cost:
        if not mint(id,maxi(0,int(cost[id])-game.item_count(id))):return false
    return true
func place(kind:String,x:int,y:int,rotation:int=0)->String:
    if not materials(game.building_catalog[kind]["cost"]):return ""
    return game.place_build(kind,Vector2i(x,y),rotation)
func clear_garden()->void:
    for id in game.buildings.keys():
        check(game.remove_build(id),"fixture remove actual building "+id)
func cleanup()->void:
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func total_reward_items(reward:Dictionary)->Dictionary:
    var result:Dictionary={}
    for id in reward.get("items",{}):result[id]=game.item_count(id)
    return result
func assert_reward(before:Dictionary,reward:Dictionary,coins_before:int)->void:
    check(game.coins-coins_before==int(reward.get("coins",0)),"exact gold reward")
    for id in before:check(game.item_count(id)-int(before[id])==int(reward["items"][id]),"exact reward item "+id)

const LAYOUTS={
    "moon_path":[["garden_arch",4,2],["pebble_path",4,3],["pebble_path",5,3],["stepping_stone",5,4],["stone_lantern",6,4]],
    "tea_retreat":[["tea_table",8,2],["bamboo_lattice",8,3],["bench",10,2],["flower_bed",7,4]],
    "lotus_view":[["viewing_pavilion",12,2],["lotus_basin",14,2],["stone_path",12,4],["flower_pot",14,4]],
    "rock_flower":[["garden_rock",5,7],["flower_bed",7,7],["willow_planter",5,9],["stepping_stone",4,7]],
    "lantern_walk":[["garden_arch",10,7],["hanging_lantern",9,7],["hanging_lantern",12,7],["pebble_path",10,8],["pebble_path",11,8],["stepping_stone",11,9]],
    "bamboo_courtyard":[["bamboo_lattice",15,7],["bamboo_lattice",16,7],["flower_pot",15,8],["stone_path",16,8]]
}
func construct(rows:Array,offset:Vector2i=Vector2i.ZERO)->Array[String]:
    var built:Array[String]=[]
    for row in rows:
        var id:=place(row[0],int(row[1])+offset.x,int(row[2])+offset.y)
        check(not id.is_empty(),"actual footprint build "+str(row))
        if not id.is_empty():built.append(id)
    return built
func individual_themes()->void:
    check(game.garden_themes().size()==6,"all six configured themes")
    for id in LAYOUTS:
        clear_garden()
        var snap0:=snap()
        check(not game.garden_theme_status(id)["qualifies"] and not game.claim_garden_theme(id) and snap()==snap0,"empty layout cannot claim "+id)
        var built:=construct(LAYOUTS[id])
        var row:Dictionary=game.garden_theme_status(id)
        check(row["qualifies"],"exact independent qualifying geometry "+id)
        var reward:Dictionary=row["reward"]
        var prev:=total_reward_items(reward)
        var money:int=game.coins
        if game.claim_garden_theme(id):
            theme_count+=1
            assert_reward(prev,reward,money)
        else:check(false,"real one-time theme claim "+id)
        var snapshot:=snap()
        check(not game.claim_garden_theme(id) and snap()==snapshot,"duplicate claim atomic "+id)
        # Remove first (defining anchor), verify the current layout is no
        # longer valid despite the permanently claimed reward record.
        var removed:Dictionary=game.buildings[built[0]].duplicate(true)
        var cost:Dictionary=game.building_catalog[removed["kind"]]["cost"]
        var before:Dictionary={}
        for item in cost:before[item]=game.item_count(item)
        check(game.remove_build(built[0]),"actual theme anchor removed "+id)
        for item in cost:check(game.item_count(item)==before[item]+int(cost[item]),"exact full refund "+item)
        check(not game.garden_theme_status(id)["qualifies"] and game.garden_theme_status(id)["claimed"],"theme breaks yet reward history stable "+id)
        var rebuilt:String=game.place_build(removed["kind"],Vector2i(removed["x"],removed["y"]),int(removed["rotation"]))
        check(not rebuilt.is_empty() and game.garden_theme_status(id)["qualifies"],"actual theme restored "+id)
        for item in cost:check(game.item_count(item)==before[item],"rebuild consumes exact refund "+item)
        snapshot=snap()
        check(not game.claim_garden_theme(id) and snap()==snapshot,"remove/rebuild cannot farm reward "+id)
        unique_themes[id]=true
    clear_garden()
    for id in LAYOUTS:construct(LAYOUTS[id])
    for id in LAYOUTS:check(game.garden_theme_status(id)["qualifies"],"all six simultaneously valid "+id)

func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://v14-garden-fixture-%d.save"%OS.get_process_id()
    cleanup();game.new_game()
    # Deliberate fixture: high cash for all upgrades, materials as required.
    game.coins=10000
    var invited_day:=0
    var current_theme:=""
    var invite_count:=0
    var expanded:=false
    var keys:Array=LAYOUTS.keys()
    for day in range(1,113):
        game.stamina=100;game.hunger=100;game.thirst=100;game.health=100
        seasons[game.current_season()]=true
        if game.current_map=="yard":check(game.travel_to("home"),"fixture home travel")
        if day in [2,4,7]:
            var repair:Dictionary=game.progression_status()["next_repair"]
            check(materials(repair["cost"]) and game.repair_home(),"actual fixture house repair")
        check(game.travel_to("yard"),"fixture yard path")
        if day<12:
            var snapshot:=snap()
            check(not game.expand_garden() and snap()==snapshot,"pre-gate expansion cannot charge")
            check(not game.build_error("pebble_path",Vector2i(20,2)).is_empty(),"east locked before expansion")
        if day==4:
            individual_themes()
        if day==12:
            var expansion:Dictionary=game.garden_expansion_status()
            check(materials(expansion["materials"]),"fixture expansion materials")
            var before:int=game.coins
            check(game.expand_garden() and before-game.coins==420,"real 420 currency expansion")
            expanded=true
            var snapshot:=snap()
            check(not game.expand_garden() and snap()==snapshot,"expansion once")
            check(game.garden_summary()["buildable_cells"]==294,"east area exactly 196 extra cells")
            check(not place("tea_table",20,2).is_empty(),"actual east building")
            check(not place("pebble_path",33,17).is_empty(),"actual last legal east cell")
            for invalid in [Vector2i(18,2),Vector2i(19,2),Vector2i(20,6),Vector2i(20,12),Vector2i(34,17),Vector2i(33,18)]:
                check(not game.build_error("pebble_path",invalid).is_empty(),"illegal protected/outer cell "+str(invalid))
            check(not game.build_error("tea_table",Vector2i(33,3)).is_empty(),"footprint cannot cross east border")
        if invited_day>0 and day==invited_day+1:
            var before:=snap()
            check(not game.garden_visitor_status()["present"] and not game.claim_garden_visitor() and snap()==before,"before09 visitor unavailable")
            game.advance_minutes(180)
            check(game.garden_visitor_status()["present"] and game.garden_visitor_status()["can_claim"],"real visitor present 09:00")
            # Wrong map cannot collect a scheduled present visitor.
            check(game.travel_to("home"),"leave yard during visit")
            before=snap()
            check(not game.claim_garden_visitor() and snap()==before,"wrong map visitor atomic")
            check(game.travel_to("yard"),"return actual yard")
            # A qualifying invitation is not a permanent permission to earn:
            # a real tea table is essential during the visit too.
            if invite_count==2 and current_theme=="tea_retreat":
                var tea_id:String=game.find_building(Vector2i(8,2))
                check(not tea_id.is_empty() and game.remove_build(tea_id),"remove current visit anchor")
                before=snap()
                check(not game.garden_visitor_status()["present"] and not game.claim_garden_visitor() and before==snap(),"dismantled current theme cancels present eligibility")
                check(not game.place_build("tea_table",Vector2i(8,2)).is_empty() and game.garden_visitor_status()["present"],"restored current theme makes actual visit present again")
            if invite_count%3==0:
                # Intentionally skip one third; verify 18:00 upper boundary.
                game.advance_minutes(540)
                before=snap()
                check(not game.garden_visitor_status()["present"] and not game.claim_garden_visitor() and snap()==before,"expired exactly18:00")
                expiry_count+=1
            else:
                var status:Dictionary=game.garden_visitor_status()
                var reward:Dictionary=status["reward"]
                var items_before:=total_reward_items(reward)
                var money:int=game.coins
                check(game.claim_garden_visitor(),"actual visitor reward")
                assert_reward(items_before,reward,money)
                visitor_count+=1
                before=snap()
                check(not game.claim_garden_visitor() and snap()==before,"visitor cannot double claim")
        if day>=4 and (invited_day==0 or day>=invited_day+7):
            current_theme=str(keys[invite_count%keys.size()])
            if game.garden_theme_status(current_theme).get("can_invite",false):
                check(game.invite_garden_visitor(current_theme),"actual weekly invitation "+current_theme)
                invited_day=day;invite_count+=1
                var before:=snap()
                check(not game.invite_garden_visitor(current_theme) and not game.claim_garden_visitor() and before==snap(),"same day invitation/claim blocked")
        elif invited_day>0 and day>invited_day+1 and day<invited_day+7:
            var before:=snap()
            check(not game.invite_garden_visitor(current_theme) and before==snap(),"rolling cooldown cannot reschedule")
        if day%7==0:
            check(game.save_game(),"weekly garden save")
            var expected:=snap()
            check(game.load_game() and snap()==expected,"weekly garden visitor/layout roundtrip")
        check(game.sleep_day(),"actual overnight")
        check(game.day==day+1,"exact fixture calendar")
    check(game.day==113 and game.year_number()==2 and seasons.size()==4,"112 nights and four season rollover")
    check(expanded and theme_count==6 and unique_themes.size()==6,"all 6 reward states plus expansion persist")
    check(game.garden_summary()["claimed_count"]==6,"claimed count survives year")
    check(visitor_count>=8 and expiry_count>=3 and invite_count>=12,"repeated weekly invitations and expiry over year")
    print("V14_GARDEN_FIXTURE themes=",theme_count," invitations=",invite_count," visitors=",visitor_count," expired=",expiry_count," minted_units=",minted_units," seasons=",seasons.keys()," year=",game.year_number())
    cleanup()
    print("V14_GARDEN_FIXTURE_RESULT ",checks-failures,"/",checks)
    quit(0 if failures==0 else 1)
