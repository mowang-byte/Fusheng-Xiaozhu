extends SceneTree
## Actual shared season/weather layer on real Main, original/replacement texture
## checks, freeze, particles, and indoor vs outdoor meteorology.
var count:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func _check(ok:bool,label:String)->void:
    count+=1
    print(("PASS " if ok else "FAIL ")+label)
    if not ok:failures+=1
func _run()->void:
    var game:=root.get_node("Game")
    var main:Node=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    main.start_new(false,true)
    await process_frame
    var layer:Node=main.season_visual
    _check(layer.season_id=="spring" and layer.weather_id=="sun" and layer.original_textures.size()>0 and layer.replaced_trees.is_empty(),"actual spring original independent trees")
    game.day=31
    game.refresh_calendar()
    await process_frame
    _check(layer.season_id=="summer" and layer.replaced_trees.size()>0,"live summer tree sprite replacements")
    var valid:=true
    for sprite in layer.replaced_trees:
        var tex:Texture2D=layer.replaced_trees[sprite]
        if not ResourceLoader.exists(tex.resource_path) or tex.get_size()!=layer.original_textures[sprite].get_size():valid=false
    _check(valid,"season texture paths and dimensions match originals")
    game.day=59
    game.refresh_calendar()
    await process_frame
    _check(layer.season_id=="autumn" and layer.particle_kinds.has("autumn_leaf") and layer.replaced_trees.size()>0,"actual autumn replacement and leaf particles")
    game.day=91
    game.refresh_calendar()
    await process_frame
    _check(layer.season_id=="winter" and layer.weather_id=="snow" and layer.snow_patches.size()>0 and layer.particle_kinds.has("snowflake"),"winter snowy assets and precipitation")
    game.set_frozen(true)
    var start:Vector2=layer.particle_sprites[0].position
    await create_timer(.15).timeout
    _check(layer.particle_sprites[0].position==start,"weather particle motion freezes with menu")
    game.set_frozen(false)
    game.day=7
    game.refresh_calendar()
    await process_frame
    _check(layer.season_id=="spring" and layer.weather_id=="rain" and layer.snow_patches.is_empty() and layer.replaced_trees.is_empty() and layer.particle_kinds.has("rain_drop"),"spring restores original textures, rain overlays real sprites")
    _check(game.fields[4]["watered"],"rain has real farming effect on seedlings")
    main.world.request_travel.emit("village")
    await process_frame
    await process_frame
    _check(main.season_visual.map_id=="village" and main.season_visual.particle_kinds.has("rain_drop"),"new village visual reflects same actual rain")
    main.world.request_travel.emit("shop")
    await process_frame
    await process_frame
    _check(main.season_visual.map_id=="shop" and main.season_visual.weather_id=="rain" and main.season_visual.particle_sprites.is_empty(),"actual indoor shop remains dry")
    print("V07 VISUAL RESULT ",count-failures,"/",count," passed")
    quit(0 if failures==0 else 1)
