extends SceneTree
## Actual imported stereo streams and audio manager with actual travel. Dummy
## audio backend can check playback/resume/crossfade, not physical sound quality.
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("_run")
func check(ok:bool,label:String)->void:
    checks+=1
    if ok:print("PASS ",label)
    else:failures+=1;printerr("FAIL ",label)
func wait(seconds:float=1.6)->void:
    await create_timer(seconds).timeout
func layers(sound:Node)->int:
    var count:=0
    for p in sound.ambient_players:
        if p.playing:count+=1
    return count
func _run()->void:
    var game:Node=root.get_node("Game")
    var sound:Node=root.get_node("Soundscape")
    sound.enable_headless_audio_for_tests()
    game.new_game()
    var music_id:int=sound.music_player.get_instance_id()
    var starts:int=sound.music_start_count
    for name in ["tea_terrace","creek_run"]:
        var stream:=load("res://assets/audio/amb_%s.wav"%name) as AudioStreamWAV
        check(stream!=null and stream.stereo and stream.mix_rate==24000 and absf(stream.get_length()-20)<.01,"imported PCM stereo loop "+name)
    check(sound.resolve_ambient("tea_hills","sun","spring",500)=="tea_terrace","tea hill rustling daytime")
    check(sound.resolve_ambient("tea_hills","sun","spring",1100)=="night_insects","tea hill night crickets")
    check(sound.resolve_ambient("creek_valley","sun","summer",500)=="creek_run","daytime creek flow")
    check(sound.resolve_ambient("creek_valley","sun","summer",1100)=="creek_run","twilight creek remains audible")
    check(sound.resolve_ambient("tea_hills","rain","spring",500)=="rain","rain override tea hillside")
    check(sound.resolve_ambient("creek_valley","snow","winter",500)=="winter_wind","winter override creek")
    await wait()
    check(game.travel_to("village") and game.travel_to("tea_hills"),"real route to tea hills")
    await wait(.25)
    check(sound.ambient_target=="tea_terrace" and layers(sound)<=2,"bounded transition to tea terrace")
    await wait()
    check(sound.ambient_current=="tea_terrace" and layers(sound)==1,"one completed tea ambience")
    var p:AudioStreamPlayer
    for layer in sound.ambient_players:
        if layer.playing:p=layer
    var loop:=p.stream as AudioStreamWAV
    check(loop.loop_mode==AudioStreamWAV.LOOP_FORWARD and loop.loop_begin==0 and loop.loop_end==480000,"exact forward sample seam")
    game.set_frozen(true)
    await wait(.2)
    check(p.stream_paused and sound.ambient_paused and not sound.report_player_motion(true,"ground"),"freeze stops steps, pauses ambience")
    game.set_frozen(false)
    await wait(.25)
    check(not p.stream_paused and p.playing,"resume retains same tea layer")
    check(game.travel_to("village") and game.travel_to("forest") and game.travel_to("creek_valley"),"real connected path from tea mountains to creek")
    # Passing several maps in a single frame must not begin competing tracks.
    await wait(.30)
    check(sound.ambient_target=="creek_run" and layers(sound)<=2,"bounded transition to creek")
    await wait()
    check(sound.ambient_current=="creek_run" and layers(sound)==1,"one stable creek ambience")
    check(sound.music_player.get_instance_id()==music_id and sound.music_start_count==starts and sound.music_player.playing,"same persistent pastoral music")
    await sound.shutdown_audio()
    check(layers(sound)==0 and not sound.music_player.playing,"graceful shutdown drains both layers and music")
    print("V13_AUDIO ",checks-failures,"/",checks)
    quit(0 if failures==0 else 1)
