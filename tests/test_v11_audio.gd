extends SceneTree
## Real Godot imported PCM playback through Dummy; no physical-speaker claim.
## Run with isolated XDG_DATA_HOME, does not change a real save.
var checks := 0
var failures := 0
func _initialize() -> void:
    call_deferred("_run")
func _check(ok: bool,label: String) -> void:
    checks += 1
    if ok: print("PASS ",label)
    else: failures += 1; printerr("FAIL ",label)
func _wait() -> void:
    await create_timer(1.55).timeout
func _active_layers(sound: Node) -> int:
    var count := 0
    for layer in sound.ambient_players:
        if layer.playing: count+=1
    return count
func _run() -> void:
    var game := root.get_node_or_null("Game")
    var settings := root.get_node_or_null("Settings")
    var sound := root.get_node_or_null("Soundscape")
    if game==null or settings==null or sound==null:
        quit(2);return
    var old_path:String=settings.config_path
    settings.config_path="user://v11-audio-%d.cfg"%OS.get_process_id()
    settings.reset_defaults()
    sound.enable_headless_audio_for_tests()
    await create_timer(.15).timeout
    var music: AudioStreamPlayer = sound.music_player
    var music_id := music.get_instance_id()
    _check(sound.ambient_players.size()==2 and sound.footstep_player.max_polyphony==1 and sound.effect_player.max_polyphony==1,"fixed ambience crossfade pair, separate single step and action voices")
    var bus:=AudioServer.get_bus_index("Ambient")
    _check(bus>=0 and sound.ambient_players[0].bus==&"Ambient" and sound.footstep_player.bus==&"SFX","dedicated Ambient and action SFX bus")
    for name in ["birds","rain","river","night_insects","forest_wind","winter_wind","summer_field"]:
        var stream:=load("res://assets/audio/amb_%s.wav"%name) as AudioStreamWAV
        _check(stream!=null and absf(stream.get_length()-20.0)<.05,"imported original 20s ambient "+name)
    for name in ["step_ground","step_wood","step_stone","tool","build","reward"]:
        var stream:=load("res://assets/audio/%s.wav"%name) as AudioStreamWAV
        _check(stream!=null and stream.get_length()>0 and stream.get_length()<1.0,"imported original action "+name)
    _check(sound.resolve_ambient("home","sun","spring",500)=="birds","spring daytime bird layer")
    _check(sound.resolve_ambient("home","rain","spring",500)=="rain","outdoor rain priority")
    _check(sound.resolve_ambient("shrine","sun","spring",500)=="river","shrine stream layer")
    _check(sound.resolve_ambient("forest","sun","spring",500)=="forest_wind","woodland wind layer")
    _check(sound.resolve_ambient("yard","sun","summer",500)=="summer_field","summer separate field insects")
    _check(sound.resolve_ambient("village","sun","spring",1200)=="night_insects","dusk insects")
    _check(sound.resolve_ambient("home","snow","winter",1200)=="winter_wind","winter suppresses warm insect ambience")
    _check(sound.resolve_ambient("shop","rain","spring",500)=="" and sound.resolve_ambient("home","sun","spring",500,false)=="","shop/title no exterior bed")
    game.new_game()
    await _wait()
    _check(sound.ambient_current=="birds" and _active_layers(sound)==1,"actual new game home starts one bird loop")
    var current:AudioStreamPlayer
    for layer in sound.ambient_players:
        if layer.playing: current=layer
    var loop:=current.stream as AudioStreamWAV
    _check(loop!=null and loop.loop_mode==AudioStreamWAV.LOOP_FORWARD and loop.loop_end==roundi(loop.get_length()*loop.mix_rate),"ambient real forward full sample loop")
    var p0:=current.get_playback_position()
    game.set_frozen(true)
    await create_timer(.30).timeout
    var p1:=current.get_playback_position()
    _check(sound.ambient_paused and current.stream_paused and absf(p1-p0)<.22,"menu freeze pauses ambient timeline locally")
    _check(not sound.report_player_motion(true,"ground") and music.playing,"menu prevents footsteps; music continuous")
    game.set_frozen(false)
    await create_timer(.30).timeout
    print("RESUME timeline paused=",sound.ambient_paused," stream_paused=",current.stream_paused," playing=",current.playing," p0=",p0," p1=",p1," resumed=",current.get_playback_position()," current=",sound.ambient_current)
    _check(not sound.ambient_paused and not current.stream_paused and current.get_playback_position()>=p1,"resume continues ambient without restart")
    var steps:int=sound.step_count
    _check(sound.report_player_motion(true,"ground") and sound.last_step_surface=="ground" and sound.step_count==steps+1,"actual movement hook step voice")
    _check(not sound.report_player_motion(true,"wood") and not sound.report_player_motion(false,"stone"),"step burst and idle suppressed")
    await create_timer(.37).timeout
    _check(sound.report_player_motion(true,"wood") and sound.last_step_surface=="wood","wood footsteps distinct")
    await create_timer(.37).timeout
    _check(sound.report_player_motion(true,"stone") and sound.last_step_surface=="stone","stone footsteps distinct")
    # Actual Game transaction hook from core: hoe succeeds on a wild plot.
    game.selected_slot=0
    var before:int=sound.cue_count
    _check(game.use_field(8) and sound.last_effect=="tool" and sound.cue_count>before,"real hoe action emits tool cue")
    _check(sound.classify_notice("已建成木凳")=="build" and sound.classify_notice("完成剧情：归田初识")=="reward" and sound.classify_notice("售出白菜 ×1，获得12文")=="coin","construction/reward/transaction distinct classifications")
    # Test deterministic context transition using actual route transaction.
    var starts:int=sound.music_start_count
    _check(game.travel_to("village"),"actual map travel village")
    await create_timer(.22).timeout
    print("ROUTE context current=",sound.ambient_current," target=",sound.ambient_target," layers=",_active_layers(sound)," weather=",game.weather_id," season=",game.current_season()," minute=",game.minute)
    _check(sound.ambient_current=="birds" and _active_layers(sound)==1,"same day ambience not restarted on village map")
    _check(game.travel_to("shop"),"actual map travel shop")
    await _wait()
    _check(sound.ambient_current=="" and _active_layers(sound)==0,"indoor shop fades exterior out")
    game.travel_to("village")
    game.travel_to("forest")
    await _wait()
    _check(sound.ambient_current=="forest_wind" and _active_layers(sound)==1,"real forest map resolves wind")
    game.minute=20*60
    await create_timer(.35).timeout
    _check(sound.ambient_target=="night_insects" and _active_layers(sound)<=2,"bounded crossfade to night")
    await _wait()
    _check(sound.ambient_current=="night_insects" and _active_layers(sound)==1,"crossfade retires outgoing layer")
    _check(sound.music_player.get_instance_id()==music_id and music.playing and sound.music_start_count==starts,"music uninterrupted across contexts")
    if bus>=0:
        var original_music:=AudioServer.is_bus_mute(AudioServer.get_bus_index("Music"))
        settings.set_audio("Ambient",30,true)
        _check(AudioServer.is_bus_mute(bus) and AudioServer.is_bus_mute(AudioServer.get_bus_index("Music"))==original_music,"ambient mute independent of Music")
        settings.set_audio("Ambient",50,false)
        _check(not AudioServer.is_bus_mute(bus) and absf(AudioServer.get_bus_volume_db(bus)-linear_to_db(.5))<.10,"ambient volume percent controls own bus")
    settings.config_path=old_path
    for suffix in ["",".tmp",".old"]:
        var path:String=("user://v11-audio-%d.cfg"%OS.get_process_id())+str(suffix)
        if FileAccess.file_exists(path):DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    await sound.shutdown_audio()
    _check(not sound.music_player.playing and not sound.effect_player.playing and not sound.footstep_player.playing and _active_layers(sound)==0,"explicit shutdown releases all five voices")
    print("V11_AUDIO checks=",checks," failures=",failures," device=",AudioServer.output_device)
    quit(0 if failures==0 else 1)
