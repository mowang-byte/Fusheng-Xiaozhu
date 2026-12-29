# V1.1 fixture copy; original remains unchanged. Explicit legacy state except live title new-start.
extends SceneTree
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var settings:Node=root.get_node("Settings")
    settings.config_path="user://v10-corrupt-settings-%d.cfg"%OS.get_process_id()
    var file:=FileAccess.open(settings.config_path,FileAccess.WRITE)
    file.store_string("[display\nscale=not a valid configuration\n")
    file.close()
    settings.reload()
    var ok:bool=settings.scale==2 and not settings.fullscreen and settings.music_percent==30 and settings.effects_percent==65 and not settings.music_muted and not settings.effects_muted
    DirAccess.remove_absolute(ProjectSettings.globalize_path(settings.config_path))
    print("MALFORMED CONFIG SAFE DEFAULTS ",ok)
    quit(0 if ok else 1)
