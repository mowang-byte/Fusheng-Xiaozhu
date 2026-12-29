extends SceneTree
## Dedicated audio test: deliberately fixture material and cash, use actual
## Game build/visitor transactions. Dummy playback verifies engine timing and
## imported streams, not real speaker output.
var game:Node
var sound:Node
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func wait(seconds:float=1.6)->void:
    await create_timer(seconds).timeout
func active_layers()->int:
    var n:=0
    for p in sound.ambient_players:
        if p.playing:n+=1
    return n
func place(kind:String,x:int,y:int)->String:
    for id in game.building_catalog[kind]["cost"]:
        var qty:int=int(game.building_catalog[kind]["cost"][id])-game.item_count(id)
        if qty>0:game.add_item(id,qty)
    return game.place_build(kind,Vector2i(x,y))
func cleanup()->void:
    for suffix in ["",".bak",".tmp",".bak.tmp"]:
        if FileAccess.file_exists(game.save_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
func _run()->void:
    game=root.get_node("Game")
    sound=root.get_node("Soundscape")
    game.save_path="user://v14-garden-audio-%d.save"%OS.get_process_id()
    cleanup()
    game.new_game(true) # explicit legacy fixture
    sound.enable_headless_audio_for_tests()
    var music_id:int=sound.music_player.get_instance_id()
    var starts:int=sound.music_start_count
    var basin:=load("res://assets/audio/amb_garden_basin.wav") as AudioStreamWAV
    var bell:=load("res://assets/audio/visitor_bell.wav") as AudioStreamWAV
    check(basin!=null and basin.stereo and basin.mix_rate==24000 and absf(basin.get_length()-20)<.01,"actual imported basin loop")
    check(bell!=null and not bell.stereo and bell.mix_rate==24000 and absf(bell.get_length()-.82)<.01,"actual imported visitor bell")
    check(sound.resolve_ambient("yard","sun","spring",600,true,false)=="birds","empty garden has no water sound")
    check(sound.resolve_ambient("yard","sun","spring",600,true,true)=="garden_basin","actual water feature changes clear daylight ambience")
    check(sound.resolve_ambient("yard","rain","spring",600,true,true)=="rain","rain takes precedence")
    check(sound.resolve_ambient("yard","snow","winter",600,true,true)=="winter_wind","winter takes precedence")
    check(sound.resolve_ambient("yard","sun","spring",1200,true,true)=="night_insects","night insects take precedence")
    check(game.travel_to("yard"),"actual garden route")
    await wait()
    check(sound.ambient_current=="birds" and active_layers()==1,"real garden starts existing environment")
    var basin_id:=place("lotus_basin",5,2)
    check(not basin_id.is_empty(),"real basin constructed for fixture")
    await wait(.3)
    check(sound.ambient_target=="garden_basin" and active_layers()<=2,"actual basin triggers bounded transition")
    await wait()
    check(sound.ambient_current=="garden_basin" and active_layers()==1,"single persistent garden basin")
    check(game.remove_build(basin_id),"actual basin removed")
    await wait()
    check(sound.ambient_current=="birds" and active_layers()==1,"removed basin no longer makes water noise")
    await visitor_fixture()
    game.new_game(true)
    check(sound.last_visitor_greeting.is_empty(),"fresh earlier save rearms visitor sound")
    check(sound.music_player.get_instance_id()==music_id and sound.music_start_count==starts and sound.music_player.playing,"no music restarts")
    await sound.shutdown_audio()
    check(active_layers()==0 and not sound.music_player.playing,"audio shutdown drains all")
    cleanup()
    print("V14_GARDEN_AUDIO ",checks-failures,"/",checks)
    quit(0 if failures==0 else 1)

func visitor_fixture()->void:
    var layout=[["garden_arch",4,2],["pebble_path",4,3],["pebble_path",5,3],["stepping_stone",5,4],["stone_lantern",6,4]]
    for row in layout:check(not place(row[0],row[1],row[2]).is_empty(),"actual theme build "+str(row))
    check(game.garden_theme_status("moon_path")["qualifies"] and game.invite_garden_visitor("moon_path"),"actual theme invitation")
    var greetings:int=sound.visitor_greeting_count
    await wait(.35)
    check(sound.visitor_greeting_count==greetings,"invitation does not emit false arrival")
    check(game.sleep_day(),"actual next day")
    await wait(.35)
    check(sound.visitor_greeting_count==greetings,"before09 no visitor bell")
    game.advance_minutes(180)
    await wait(.4)
    check(game.garden_visitor_status()["present"] and sound.visitor_greeting_count==greetings+1 and sound.last_effect=="visitor_bell","actual present visitor triggers one ceramic bell")
    check(game.travel_to("home") and game.travel_to("yard"),"real map re-entry during same visit")
    await wait(.4)
    check(sound.visitor_greeting_count==greetings+1,"re-entry cannot replay same visitor arrival")
    check(game.claim_garden_visitor(),"actual visitor relay")
    await wait(.4)
    check(sound.visitor_greeting_count==greetings+1,"reward does not duplicate arrival")
