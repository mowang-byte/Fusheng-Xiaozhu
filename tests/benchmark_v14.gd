# V1.1 fixture copy; original remains unchanged. Explicit legacy state except live title new-start.
extends SceneTree
## Measure actual nine-map and expanded-yard scene rendering on the
## current renderer, not a Windows benchmark. Warm each map before sampling.
var game:Node
var main:Node
var metrics:Array[Dictionary]=[]
var routes:Dictionary={"home":["village","yard"],"village":["home","forest","shop"],"forest":["village","estate"],"estate":["forest","shrine"],"shrine":["estate"],"yard":["home"],"shop":["village"]}
var failures:=0
func _initialize()->void:call_deferred("_run")
func _hop(id:String)->float:
    var t:=Time.get_ticks_usec()
    main.world.request_travel.emit(id)
    for i in range(5):await process_frame
    if game.current_map!=id:
        printerr("ERROR failed benchmark map ",id)
        failures+=1
    return (Time.get_ticks_usec()-t)/1000.0
func _sample(id:String,load_ms:float)->void:
    var warm:=Time.get_ticks_usec()
    while Time.get_ticks_usec()-warm<200000:await process_frame
    var times:Array[float]=[]
    var first:=Time.get_ticks_usec()
    var now:=first
    while Time.get_ticks_usec()-first<1000000:
        await process_frame
        var next:=Time.get_ticks_usec()
        times.append((next-now)/1000.0)
        now=next
    times.sort()
    var elapsed:float=(now-first)/1000000.0
    if times.is_empty():failures+=1;return
    var row:Dictionary={"map":id,"sample_frames":times.size(),"fps":snappedf(times.size()/elapsed,0.01),"p50_ms":snappedf(times[times.size()/2],0.01),"p95_ms":snappedf(times[mini(times.size()-1,ceili(times.size()*0.95)-1)],0.01),"load_and_5_frames_ms":snappedf(load_ms,0.01),"static_memory_mb":snappedf(Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.0,0.01),"nodes":int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))}
    metrics.append(row)
    print("BENCHMARK ",JSON.stringify(row))
func _run()->void:
    game=root.get_node("Game")
    game.save_path="user://benchmark-v14-%d.save"%OS.get_process_id()
    main=load("res://scenes/main.tscn").instantiate()
    root.add_child(main)
    Engine.max_fps=60
    var start:=Time.get_ticks_usec()
    main.start_new(false,true)
    for i in range(5):await process_frame
    await _sample("home",(Time.get_ticks_usec()-start)/1000.0)
    var measured:Array[String]=["home"]
    for id in ["yard","home","village","tea_hills","village","shop","village","forest","creek_valley","forest","estate","shrine"]:
        var m:=await _hop(id)
        if id not in measured:
            measured.append(id)
            await _sample(id,m)
    game.day=91
    game.refresh_calendar()
    await _sample("shrine_winter",0)
    for id in ["estate","forest","village","home","yard"]:
        await _hop(id)
    # Explicit expansion benchmark fixture, not an earning/playtime test.
    game.coins=3000
    game.add_item("wood",50)
    game.add_item("stone",50)
    game.add_item("fiber",50)
    var expand_start:=Time.get_ticks_usec()
    if not game.expand_garden():
        printerr("ERROR benchmark expansion failed");failures+=1
    for i in range(10):await process_frame
    for x in range(20,30):
        for y in [7,8,9,10]:
            game.place_build("stone_path",Vector2i(x,y))
    main.world.player.position=Vector2(900,300)
    await _sample("expanded_yard_winter",(Time.get_ticks_usec()-expand_start)/1000.0)
    print("BENCHMARK SUMMARY ",JSON.stringify({"engine":Engine.get_version_info().get("string",""),"display":DisplayServer.get_name(),"viewport":str(root.get_texture().get_size()),"window":str(DisplayServer.window_get_size()),"render_device":RenderingServer.get_video_adapter_name(),"max_fps":Engine.max_fps,"maps":metrics.size(),"failures":failures}))
    var f:=FileAccess.open("res://evidence/v14-preview/performance.json",FileAccess.WRITE)
    if f:
        f.store_string(JSON.stringify({"maps":metrics,"fps_cap":60,"renderer":RenderingServer.get_video_adapter_name()}, "  "))
        f.close()
    await root.get_node("Soundscape").shutdown_audio()
    quit(0 if failures==0 and metrics.size()==11 else 1)
