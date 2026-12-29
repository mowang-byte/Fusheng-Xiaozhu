extends Node
## User preferences live outside the game save. Invalid values fall back safely.
signal changed
const BASE_SIZE:=Vector2i(640,360)
const DEFAULT_SCALE:=2
const DEFAULT_MUSIC:=30
const DEFAULT_EFFECTS:=65
const DEFAULT_AMBIENT:=45
var config_path: String="user://fusheng_settings.cfg"
var scale:int=DEFAULT_SCALE
var fullscreen:bool=false
var music_percent:int=DEFAULT_MUSIC
var effects_percent:int=DEFAULT_EFFECTS
var ambient_percent:int=DEFAULT_AMBIENT
var music_muted:bool=false
var effects_muted:bool=false
var ambient_muted:bool=false
var _window_epoch:int=0

func _ready()->void:
    process_mode=Node.PROCESS_MODE_ALWAYS
    reload()

func _int_pref(config:ConfigFile, section:String,key:String,fallback:int,minimum:int,maximum:int)->int:
    var value:Variant=config.get_value(section,key,fallback)
    if typeof(value)!=TYPE_INT or int(value)<minimum or int(value)>maximum:return fallback
    return int(value)

func _bool_pref(config:ConfigFile,section:String,key:String,fallback:bool)->bool:
    var value:Variant=config.get_value(section,key,fallback)
    return bool(value) if typeof(value)==TYPE_BOOL else fallback

func reload()->void:
    var cfg:=ConfigFile.new()
    var result:=cfg.load(config_path) if FileAccess.file_exists(config_path) else ERR_FILE_NOT_FOUND
    # A vanished primary after an interrupted replace may be restored from backup.
    if result==ERR_FILE_NOT_FOUND and FileAccess.file_exists(config_path+".old"):
        result=cfg.load(config_path+".old")
    if result!=OK:cfg=ConfigFile.new()
    scale=_int_pref(cfg,"display","scale",DEFAULT_SCALE,1,3)
    fullscreen=_bool_pref(cfg,"display","fullscreen",false)
    music_percent=_int_pref(cfg,"audio","music_percent",DEFAULT_MUSIC,0,100)
    effects_percent=_int_pref(cfg,"audio","effects_percent",DEFAULT_EFFECTS,0,100)
    ambient_percent=_int_pref(cfg,"audio","ambient_percent",DEFAULT_AMBIENT,0,100)
    music_muted=_bool_pref(cfg,"audio","music_muted",false)
    effects_muted=_bool_pref(cfg,"audio","effects_muted",false)
    ambient_muted=_bool_pref(cfg,"audio","ambient_muted",false)
    _apply_audio()
    _apply_window()
    changed.emit()

func _apply_audio()->void:
    _apply_bus("Music",music_percent,music_muted)
    _apply_bus("SFX",effects_percent,effects_muted)
    _apply_bus("Ambient",ambient_percent,ambient_muted)

func _apply_bus(bus:String,percent:int,muted:bool)->void:
    var index:=AudioServer.get_bus_index(bus)
    if index<0:return
    # Zero is a true mute; retain stored percent so unmuting restores volume.
    AudioServer.set_bus_volume_db(index,linear_to_db(maxf(0.0001,float(percent)/100.0)))
    AudioServer.set_bus_mute(index,muted or percent==0)

func _apply_window()->void:
    _window_epoch+=1
    if DisplayServer.get_name()=="headless":return
    var window:=get_tree().root
    if fullscreen:
        window.mode=Window.MODE_FULLSCREEN
    else:
        window.mode=Window.MODE_WINDOWED
        _resize_window.call_deferred(_window_epoch)

func _resize_window(epoch:int)->void:
    if fullscreen or epoch!=_window_epoch:return
    var window:=get_tree().root
    window.size=BASE_SIZE*scale
    # Center on the current monitor, avoiding a window off-screen after resize.
    var screen:=window.current_screen
    var usable:=DisplayServer.screen_get_usable_rect(screen)
    if usable.size.x>0 and usable.size.y>0:
        window.position=usable.position+Vector2i(maxi(0,(usable.size.x-window.size.x)/2),maxi(0,(usable.size.y-window.size.y)/2))

func set_window(new_scale:int,new_fullscreen:bool)->bool:
    if new_scale<1 or new_scale>3:return false
    scale=new_scale
    fullscreen=new_fullscreen
    _apply_window()
    changed.emit()
    return save()

func set_audio(bus:String,percent:int,muted:bool)->bool:
    if percent<0 or percent>100:return false
    if bus=="Music":
        music_percent=percent
        music_muted=muted
    elif bus=="SFX":
        effects_percent=percent
        effects_muted=muted
    elif bus=="Ambient":
        ambient_percent=percent
        ambient_muted=muted
    else:return false
    _apply_audio()
    changed.emit()
    return save()

func reset_defaults()->bool:
    scale=DEFAULT_SCALE
    fullscreen=false
    music_percent=DEFAULT_MUSIC
    effects_percent=DEFAULT_EFFECTS
    ambient_percent=DEFAULT_AMBIENT
    music_muted=false
    effects_muted=false
    ambient_muted=false
    _apply_audio()
    _apply_window()
    changed.emit()
    return save()

func save()->bool:
    var cfg:=ConfigFile.new()
    cfg.set_value("display","scale",scale)
    cfg.set_value("display","fullscreen",fullscreen)
    cfg.set_value("audio","music_percent",music_percent)
    cfg.set_value("audio","effects_percent",effects_percent)
    cfg.set_value("audio","ambient_percent",ambient_percent)
    cfg.set_value("audio","music_muted",music_muted)
    cfg.set_value("audio","effects_muted",effects_muted)
    cfg.set_value("audio","ambient_muted",ambient_muted)
    var temporary:=ProjectSettings.globalize_path(config_path+".tmp")
    var target:=ProjectSettings.globalize_path(config_path)
    var backup:=ProjectSettings.globalize_path(config_path+".old")
    if cfg.save(temporary)!=OK:return false
    # Replace by rename, preserving the previous complete cfg until success.
    if FileAccess.file_exists(target):
        if FileAccess.file_exists(backup) and DirAccess.remove_absolute(backup)!=OK:return false
        if DirAccess.rename_absolute(target,backup)!=OK:return false
    if DirAccess.rename_absolute(temporary,target)!=OK:
        if FileAccess.file_exists(backup):DirAccess.rename_absolute(backup,target)
        return false
    if FileAccess.file_exists(backup):DirAccess.remove_absolute(backup)
    return true
