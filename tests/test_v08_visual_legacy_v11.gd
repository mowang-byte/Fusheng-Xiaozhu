extends SceneTree
## Genuine full business integration crossing map signals, deed UI, live visual
## changes, two dawns, and store's actual sales from shipped estate output.
var checks:=0
var failures:=0
var game:Node
var main:Node
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    checks+=1
    print(("PASS " if ok else "FAIL ")+label)
    if not ok:failures+=1
func _frames()->void:
    for i in range(4):await process_frame
func _travel(id:String)->void:
    main.world.request_travel.emit(id)
    await _frames()
func _run()->void:
    game=root.get_node("Game")
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    main.start_new(false,true)
    await _frames()
    game.coins=1000
    for material in {"wood":45,"stone":25,"plank":12,"cabbage_seed":8,"feed":6}:
        game.add_item(material,{"wood":45,"stone":25,"plank":12,"cabbage_seed":8,"feed":6}[material])
    await _travel("village")
    await _travel("shop")
    _check(game.current_map=="shop" and game.open_business(),"genuine shop licence and initial stock")
    await _travel("village")
    await _travel("forest")
    main.world.player.position=Vector2(514,253)
    await _frames()
    main.world._interact()
    await _frames()
    _check(game.current_map=="estate" and main.season_visual.map_id=="estate","real forest entry into sixth map")
    if game.current_map!="estate":quit(1);return
    var w:Node=main.world
    w.player.position=Vector2(320,177)
    w._interact(w._nearest())
    await _frames()
    _check(main.hud.modal=="estate" and game.world_frozen,"deed actual modal pauses world")
    if main.hud.modal!="estate":quit(1);return
    main.hud.estate_buttons.upgrade.pressed.emit()
    await _frames()
    var first:String=w.hall_sprite.texture.resource_path
    _check(game.estate.level==1 and not first.is_empty() and is_instance_valid(w.hall_body),"purchase draws actual hall with physics")
    main.hud.estate_buttons.hire.pressed.emit()
    await _frames()
    _check(game.estate.steward and w.steward_node.visible,"hiring reveals real steward")
    main.hud.estate_buttons.upgrade.pressed.emit()
    await _frames()
    var second:String=w.hall_sprite.texture.resource_path
    main.hud.estate_buttons.upgrade.pressed.emit()
    await _frames()
    var third:String=w.hall_sprite.texture.resource_path
    _check(game.estate.level==3 and first!=second and first!=third and second!=third,"three separate upgrade textures")
    main.hud.estate_tabs.facilities.pressed.emit()
    await _frames()
    var independent:Dictionary={}
    for id in ["farm","lumber","coop","mill"]:
        var before_path:String=w.facility_sprites[id].texture.resource_path
        main.hud.estate_rows[id].button.pressed.emit()
        await _frames()
        var path:String=w.facility_sprites[id].texture.resource_path
        independent[path]=true
        _check(game.estate.facilities.get(id,false) and before_path!=path and ResourceLoader.exists(path),"building "+id+" replaces plot with independent asset")
    _check(independent.size()==4,"facilities are separately authored materials")
    main.hud.estate_tabs.supplies.pressed.emit()
    await _frames()
    for id in ["cabbage_seed","wood","feed"]:
        main.hud.estate_rows[id].five.pressed.emit()
        await _frames()
    main.hud.estate_tabs.warehouse.pressed.emit()
    await _frames()
    main.hud.estate_rows.cabbage.ship.pressed.emit()
    await _frames()
    main.hud.close_modal()
    await _frames()
    _check(not game.world_frozen and game.estate.auto_ship.cabbage,"configure real GUI automatic shipment and resume")
    game.sleep_day()
    await _frames()
    _check(game.estate.farm_planted and game.estate.warehouse.wood==2 and game.estate.warehouse.egg==2 and game.estate.warehouse.plank==1,"first genuine daily production with planted field, other three outputs")
    game.sleep_day()
    await _frames()
    _check(not game.estate.farm_planted and game.business.stock.cabbage==2 and game.estate.warehouse.cabbage==0,"second actual dawn ships full crop into owned store")
    w.player.position=Vector2(80,315)
    w._interact(w._nearest())
    await _frames()
    _check(game.current_map=="forest","actual return trail")
    await _travel("village")
    await _travel("shop")
    var money:int=game.business.cash
    game.minute=480
    game.advance_minutes(60)
    _check(game.business.stock.cabbage==1 and game.business.cash==money+int(game.business.prices.cabbage),"automatically shipped produce sells through real shop hourly logic")
    await _travel("village")
    await _travel("forest")
    await _travel("estate")
    game.day=91
    game.refresh_calendar()
    await _frames()
    _check(main.season_visual.weather_id=="snow" and main.season_visual.map_id=="estate" and main.season_visual.particle_kinds.has("snowflake") and main.season_visual.original_textures.size()>0,"estate seasonal independent textures and snow")
    print("V08 VISUAL RESULT ",checks-failures,"/",checks," passed")
    quit(0 if failures==0 else 1)
