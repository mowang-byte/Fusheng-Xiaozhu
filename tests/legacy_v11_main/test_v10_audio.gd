# V1.1 fixture copy; original remains unchanged. Explicit legacy state except live title new-start.
extends SceneTree
## Run with an isolated XDG_DATA_HOME; no user save/settings modified.
## Verify streams and persistent players, bus and action signal semantics in Dummy.
var checks := 0
var failures := 0
func _initialize() -> void:
    call_deferred("_run")
func _check(ok: bool, label: String) -> void:
    checks += 1
    if ok:
        print("PASS ", label)
    else:
        failures += 1
        printerr("FAIL ", label)
func _run() -> void:
    var game := root.get_node_or_null("Game")
    var settings := root.get_node_or_null("Settings")
    var sound := root.get_node_or_null("Soundscape")
    if game == null or settings == null or sound == null:
        printerr("required autoload missing")
        quit(2)
        return
    var old_path: String = settings.config_path
    settings.config_path = "user://v10-audio-test-%d.cfg" % OS.get_process_id()
    settings.reset_defaults()
    sound.enable_headless_audio_for_tests()
    await create_timer(0.2).timeout
    await process_frame
    var music: AudioStreamPlayer = sound.music_player
    var cue: AudioStreamPlayer = sound.effect_player
    var id_before := music.get_instance_id()
    _check(sound.get_child_count()==2 and music.max_polyphony==1 and cue.max_polyphony==1,"one persistent music player and one transient voice only")
    _check(music.bus==&"Music" and cue.bus==&"SFX" and AudioServer.get_bus_index("Music")>=0 and AudioServer.get_bus_index("SFX")>=0,"dedicated Music/SFX buses")
    var imported := music.stream as AudioStreamWAV
    _check(imported!=null and imported.loop_mode==AudioStreamWAV.LOOP_FORWARD and imported.loop_begin==0 and imported.loop_end==roundi(imported.get_length()*imported.mix_rate) and imported.get_length()>=40.0 and imported.get_length()<=60.0,"imported 54-second loop enabled")
    _check(music.playing and sound.music_start_count==1,"music started once")
    for name in ["water","harvest","coin","confirm","reject"]:
        var sample := load("res://assets/audio/%s.wav"%name) as AudioStreamWAV
        _check(sample!=null and sample.get_length()>0.0 and sample.get_length()<1.0,"imported one-shot "+name)
    # Settings apply audio and persist independently; mute is on bus, so player
    # remains playing without restart/overlap.
    var mi:=AudioServer.get_bus_index("Music")
    var si:=AudioServer.get_bus_index("SFX")
    settings.set_audio("Music",30,true)
    _check(AudioServer.is_bus_mute(mi) and not AudioServer.is_bus_mute(si) and music.playing,"Music mute independent, keeps timeline")
    settings.set_audio("SFX",25,false)
    _check(not AudioServer.is_bus_mute(si) and absf(AudioServer.get_bus_volume_db(si)-linear_to_db(0.25))<0.1,"SFX volume updates bus")
    settings.set_audio("Music",35,false)
    _check(not AudioServer.is_bus_mute(mi) and absf(AudioServer.get_bus_volume_db(mi)-linear_to_db(0.35))<0.1,"music unmute retains same player")
    settings.set_audio("SFX",0,false)
    _check(AudioServer.is_bus_mute(si),"zero percent is true mute")
    settings.set_audio("SFX",65,false)
    var count_before:int=sound.cue_count
    game.new_game(true)
    _check(sound.cue_count==count_before,"new game loaded/reset silent")
    # Actual watering and harvest events / notices, not synthetic UI outcomes.
    var water_ok:bool=game.fill_water()
    _check(water_ok and sound.last_effect=="water","actual well fill triggers water effect")
    await create_timer(0.19).timeout
    game.selected_slot=2
    var irrigate:bool=game.use_field(4)
    _check(irrigate and sound.last_effect=="water" and game.water==5,"real field watering triggers water cue")
    await create_timer(0.08).timeout
    var duplicate:bool=game.use_field(4)
    _check(not duplicate and sound.last_effect=="reject","rejected duplicate watering triggers reject")
    await create_timer(0.08).timeout
    var harvested:bool=game.harvest(0)
    _check(harvested and sound.last_effect=="harvest","real crop harvest cue")
    await create_timer(0.08).timeout
    var sold:bool=game.sell("cabbage")
    _check(sold and sound.last_effect=="coin","real first sale triggers coin cue")
    var n:int=sound.cue_count
    _check(not sound.play_effect("coin") and sound.cue_count==n,"duplicate cue suppressed without stacking")
    await create_timer(0.08).timeout
    _check(sound.play_effect("confirm") and cue.playing,"generic UI confirmation cue available")
    _check(sound.play_effect("missing")==false,"unknown cue ignored")
    # Real routing functions across all seven maps, no music recreation and no
    # repeated ensure_music() restart. Dummy may report playback progress differently;
    # require timeline monotonic when it provides a nonzero sample.
    await create_timer(0.22).timeout
    var before_pos:=music.get_playback_position()
    var routes:bool=game.travel_to("village") and game.travel_to("shop") and game.travel_to("village") and game.travel_to("forest") and game.travel_to("estate") and game.travel_to("shrine") and game.travel_to("estate") and game.travel_to("forest") and game.travel_to("village") and game.travel_to("home") and game.travel_to("yard")
    sound.ensure_music()
    await create_timer(0.25).timeout
    var after_pos:=music.get_playback_position()
    _check(routes and game.current_map=="yard","actual Game travel routes across all seven maps")
    _check(music.get_instance_id()==id_before and sound.music_start_count==1 and music.playing,"map travel keeps one music player and never restarts")
    _check(after_pos>=before_pos,"music timeline monotonic across route sequence")
    game.set_frozen(true)
    _check(music.playing and sound.music_start_count==1,"game modal freeze does not reset soundscape")
    print("AudioServer output device=", AudioServer.output_device, " playback_before=",before_pos, " after=",after_pos, " driver requested Dummy")
    settings.config_path=old_path
    for suffix in ["",".tmp",".old"]:
        var path: String=("user://v10-audio-test-%d.cfg"%OS.get_process_id())+str(suffix)
        if FileAccess.file_exists(path):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    await sound.shutdown_audio()
    _check(not music.playing and not cue.playing and music.stream==null and cue.stream==null,"explicit shutdown stops and releases streams")
    print("V10_AUDIO checks=",checks," failures=",failures)
    quit(0 if failures==0 else 1)
