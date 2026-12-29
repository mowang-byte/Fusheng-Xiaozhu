extends SceneTree
## Explicit placement/resource fixture validates real Game spatial transactions.
## No claims of natural earnings here; natural campaign test is separate.
var game:Node
var checks:=0
var fails:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:fails+=1;printerr("FAIL ",label)
func _state()->Variant:return JSON.parse_string(JSON.stringify(game._state(game.player_position)))
func _theme(id:String)->Dictionary:return game.garden_theme_status(id)
func _place(kind:String,x:int,y:int)->String:return game.place_build(kind,Vector2i(x,y))
func _layout(rows:Array)->bool:
    var ok:=true
    for row in rows:
        var id:=_place(row[0],row[1],row[2])
        if id.is_empty():ok=false;printerr("layout rejected ",row)
    return ok
func _clear()->void:
    for id in game.buildings.keys().duplicate():game.remove_build(str(id))
func _moon(x:int=4)->bool:
    return _layout([["garden_arch",x,2],["stone_path",x,3],["pebble_path",x+1,3],["stepping_stone",x+1,4],["stone_lantern",x+2,4]])
func _fixture()->void:
    game.new_game(true)
    # Explicit late-game resources fixture, separate from natural tests.
    game.coins=3000
    for id in ["wood","stone","fiber","herb","lotus_root"]:game.add_item(id,90)
    game.travel_to("yard")
func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://v14-garden-%d.save"%OS.get_process_id()
    game.new_game()
    _check(GardenV14.validate_config(game.garden_cfg,game.building_catalog,game.items) and game.garden_themes().size()==6,"actual six theme config/known building+reward ids")
    _check(GardenV14.validate(game.garden_cfg,game.garden,game.day) and not game.garden_expanded(),"fresh garden defaults unexpanded")
    _check(not game.invite_garden_visitor("moon_path"),"empty/non-yard cannot invite")
    _fixture()
    _check(not game.expand_garden(),"day gate expansion rejected")
    while game.day<12:game.sleep_day()
    var money:int=game.coins
    var wood:int=game.item_count("wood")
    var stone:int=game.item_count("stone")
    _check(_place("stone_path",20,2).is_empty(),"old yard rejects east build before expansion")
    _check(game.expand_garden() and game.garden_expanded() and game.coins==money-420 and game.item_count("wood")==wood-8 and game.item_count("stone")==stone-6,"actual expansion exact cost")
    var before:Variant=_state()
    _check(not game.expand_garden() and before==_state(),"expansion repeat atomic")
    _check(not _place("stone_path",20,2).is_empty() and _place("stone_path",20,6).is_empty(),"east legal cell and protected row real")
    _clear()
    _check(_layout([["garden_arch",4,2],["stone_path",4,3],["stone_path",6,3],["stone_path",8,3],["stone_lantern",9,3]]) and not _theme("moon_path").qualifies,"scattered path counts fail actual geometry")
    _clear()
    _check(_layout([["garden_arch",4,2],["stone_path",4,3],["stone_path",5,3],["stone_path",6,3],["stone_lantern",7,3]]) and not _theme("moon_path").qualifies,"straight path fails required bend")
    _clear()
    _check(_layout([["garden_arch",4,2],["stone_path",4,3],["stone_path",5,3],["stone_path",5,4],["stone_path",10,3],["stone_lantern",11,3]]) and not _theme("moon_path").qualifies,"lamp by disconnected path cannot fake matched same component")
    _clear()
    _check(_moon() and _theme("moon_path").qualifies and _theme("moon_path").matched_ids.size()==5,"actual turned connected moon path qualifies")
    var reward_before:int=game.item_count("stone")
    _check(game.claim_garden_theme("moon_path") and game.item_count("stone")==reward_before+2,"real one-time theme reward")
    before=_state()
    _check(not game.claim_garden_theme("moon_path") and _state()==before,"repeat theme no state change")
    var invite_day:int=game.day
    _check(game.invite_garden_visitor("moon_path") and not game.garden_visitor_status().present,"invitation scheduled next day not instant")
    _check(not game.invite_garden_visitor("moon_path"),"weekly invite repeat rejected")
    _check(game.sleep_day() and game.day==invite_day+1 and not game.garden_visitor_status().present,"tomorrow before 09 not present")
    game.advance_minutes(180)
    var vis:Dictionary=game.garden_visitor_status()
    _check(vis.present and vis.can_claim and vis.npc_id=="lu" and game.npc_schedule("lu").map=="yard","actual invited resident override present")
    var lamp_id:String=game.find_building(Vector2i(6,4))
    _check(game.remove_build(lamp_id) and not game.garden_visitor_status().present and not game.claim_garden_visitor(),"layout removal makes visit unavailable")
    _check(not _place("stone_lantern",6,4).is_empty() and game.garden_visitor_status().present,"restored layout restores scheduled visit")
    var prior_wood:int=game.item_count("wood")
    _check(game.claim_garden_visitor() and game.item_count("wood")==prior_wood+1,"actual visitor reward once")
    before=_state()
    _check(not game.claim_garden_visitor() and before==_state(),"visitor double claim atomic")
    _clear()
    _check(_moon() and _theme("moon_path").qualifies and _theme("moon_path").claimed and not game.claim_garden_theme("moon_path"),"demolish/rebuild doesn't reset theme reward")
    game.advance_minutes(540) # 09 ->18
    _check(not game.garden_visitor_status().present and game.npc_schedule("lu").map!="yard","visitor leaves and routine resumes")
    while game.day<invite_day+7:game.sleep_day()
    _check(game.invite_garden_visitor("moon_path"),"rolling seven-day invitation available")
    game.sleep_day();game.advance_minutes(720)
    _check(not game.garden_visitor_status().present and not game.claim_garden_visitor(),"expired same-day invitation cannot pay")
    # Remaining five themes: actual per-layout placement, exact anchor conditions.
    _clear()
    _check(_layout([["tea_table",8,2],["bamboo_lattice",8,3],["tea_table",13,2],["bench",15,2],["flower_bed",13,4]]) and not _theme("tea_retreat").qualifies,"different anchors cannot combine unrelated partial layouts")
    _clear()
    _check(_layout([["tea_table",8,2],["bamboo_lattice",8,3],["bench",10,2],["flower_bed",7,4]]) and _theme("tea_retreat").qualifies and game.claim_garden_theme("tea_retreat"),"actual bamboo tea-seat theme")
    _clear()
    _check(_layout([["viewing_pavilion",12,2],["lotus_basin",14,2],["stone_path",12,4],["flower_pot",14,4]]) and _theme("lotus_view").qualifies and game.claim_garden_theme("lotus_view"),"multi-cell pavilion/lotus edge distance theme")
    _clear()
    _check(_layout([["garden_rock",5,7],["flower_bed",7,7],["willow_planter",5,9],["stepping_stone",4,7]]) and _theme("rock_flower").qualifies and game.claim_garden_theme("rock_flower"),"actual rock-flower path theme")
    _clear()
    _check(_layout([["garden_arch",10,7],["hanging_lantern",9,7],["hanging_lantern",9,8],["stone_path",10,8],["stone_path",11,8],["stone_path",11,9]]) and not _theme("lantern_walk").qualifies,"same-side lamps fail opposite geometry")
    _clear()
    _check(_layout([["garden_arch",10,7],["hanging_lantern",9,7],["hanging_lantern",12,7],["stone_path",10,8],["stone_path",11,8],["stone_path",11,9]]) and _theme("lantern_walk").qualifies and game.claim_garden_theme("lantern_walk"),"opposite lantern corridor theme")
    _clear()
    _check(_layout([["bamboo_lattice",15,7],["bamboo_lattice",16,7],["flower_pot",15,8],["stone_path",16,8]]) and _theme("bamboo_courtyard").qualifies and game.claim_garden_theme("bamboo_courtyard"),"distinct adjacent bamboo/flower/path theme")
    _check(game.garden.claims.size()==6 and GardenV14.validate(game.garden_cfg,game.garden,game.day),"all six claimed, persisted strict state")
    var exact:Variant=_state()
    _check(game.save_game() and game.load_game() and exact==_state(),"schema13 exact state, expansion/claims/visit persistence")
    var forged:Dictionary=game.garden.duplicate(true)
    forged.claims.append("moon_path")
    _check(not GardenV14.validate(game.garden_cfg,forged,game.day),"duplicate claims invalid save")
    forged=game.garden.duplicate(true);forged.visitor.npc_id="boatman"
    _check(not GardenV14.validate(game.garden_cfg,forged,game.day),"wrong invited resident invalid save")
    # Explicit full-bag reward fixture; no resources injected into natural path.
    _fixture();_moon()
    for i in game.inventory.size():game.inventory[i]={"id":"wood","count":99}
    before=_state()
    _check(not game.claim_garden_theme("moon_path") and before==_state(),"full bag theme reward rejection atomic")
    game.inventory[0]={"id":"","count":0}
    game.inventory[1]={"id":"","count":0}
    _check(game.claim_garden_theme("moon_path") and game.item_count("stone")==2 and game.item_count("fiber")==1,"clear capacity and real reward succeeds")
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
    print("V1.4 GARDEN ",checks-fails,"/",checks)
    quit(0 if fails==0 else 1)
