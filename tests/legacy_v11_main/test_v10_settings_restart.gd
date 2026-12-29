# V1.1 fixture copy; original remains unchanged. Explicit legacy state except live title new-start.
extends SceneTree
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var settings:Node=root.get_node("Settings")
    var args:=OS.get_cmdline_user_args()
    if args.size()!=1:quit(2);return
    if args[0]=="write":
        var ok:bool=settings.set_window(3,false) and settings.set_audio("Music",47,true) and settings.set_audio("SFX",21,false)
        print("SETTINGS RESTART WRITE ",ok)
        quit(0 if ok else 1)
    elif args[0]=="read":
        var m:=AudioServer.get_bus_index("Music")
        var s:=AudioServer.get_bus_index("SFX")
        var ok:bool=settings.scale==3 and not settings.fullscreen and settings.music_percent==47 and settings.music_muted and settings.effects_percent==21 and not settings.effects_muted
        ok=ok and m>=0 and s>=0 and AudioServer.is_bus_mute(m) and not AudioServer.is_bus_mute(s) and is_equal_approx(AudioServer.get_bus_volume_db(s),linear_to_db(.21))
        ok=ok and not FileAccess.file_exists("user://fusheng_v01.save")
        print("SETTINGS RESTART READ ",ok)
        quit(0 if ok else 1)
    else:quit(2)
