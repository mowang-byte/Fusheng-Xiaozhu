extends Node
## Persistent Soundscape: one music track, one action cue, one quiet step voice,
## two ambience voices only during a bounded crossfade.
## Music and SFX independent AudioServer buses are set by the user Settings autoload.
## The loop continues across world rebuilds; no map signal stops or restarts it.
const MUSIC_PATH := "res://assets/audio/pastoral_loop.wav"
const CUE_PATHS := {
    "water": "res://assets/audio/water.wav",
    "harvest": "res://assets/audio/harvest.wav",
    "coin": "res://assets/audio/coin.wav",
    "confirm": "res://assets/audio/confirm.wav",
    "reject": "res://assets/audio/reject.wav",
    "tool": "res://assets/audio/tool.wav",
    "build": "res://assets/audio/build.wav",
    "reward": "res://assets/audio/reward.wav",
    "step_ground": "res://assets/audio/step_ground.wav",
    "step_wood": "res://assets/audio/step_wood.wav",
    "step_stone": "res://assets/audio/step_stone.wav",
    "visitor_bell": "res://assets/audio/visitor_bell.wav",
}
const AMBIENT_PATHS := {
    "birds": "res://assets/audio/amb_birds.wav",
    "rain": "res://assets/audio/amb_rain.wav",
    "river": "res://assets/audio/amb_river.wav",
    "night_insects": "res://assets/audio/amb_night_insects.wav",
    "forest_wind": "res://assets/audio/amb_forest_wind.wav",
    "winter_wind": "res://assets/audio/amb_winter_wind.wav",
    "summer_field": "res://assets/audio/amb_summer_field.wav",
    "tea_terrace": "res://assets/audio/amb_tea_terrace.wav",
    "creek_run": "res://assets/audio/amb_creek_run.wav",
    "garden_basin": "res://assets/audio/amb_garden_basin.wav",
}
const AMBIENT_DB: float = -5.0
const AMBIENT_FADE: float = 1.25
var ambient_players: Array[AudioStreamPlayer] = []
var footstep_player: AudioStreamPlayer
var ambient_current: String = ""
var ambient_target: String = ""
var ambient_transition_count: int = 0
var ambient_paused: bool = false
var step_count: int = 0
var last_step_surface: String = ""
var _ambient_streams: Dictionary = {}
var _active_ambient_index: int = 0
var _next_ambient_index: int = 1
var _fade_elapsed: float = -1.0
var _ambient_refresh: float = 0.0
var _last_step_ms: int = -10000
var _music_target_db: float = -1.5
var music_player: AudioStreamPlayer
var effect_player: AudioStreamPlayer
var music_start_count: int = 0
var cue_count: int = 0
var last_effect: String = ""
var _last_effect_ms: int = -10000
var _last_water: int = 0
var last_visitor_greeting: String = ""
var visitor_greeting_count: int = 0
var _effects: Dictionary = {}
# Pure headless logic tests intentionally load all streams but do not create audio
# playback objects: the Dummy backend can leak pending start/stop commands when
# a test exits before its first audio mix frame. Dedicated audio tests explicitly
# opt in and allow actual playback frames. Graphical game runs always play.
var _playback_enabled: bool = false
var _closing: bool = false

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    music_player = AudioStreamPlayer.new()
    music_player.name = "PastoralMusic"
    music_player.bus = &"Music"
    music_player.max_polyphony = 1
    # Source peak ~-13 dBFS; leave extra headroom under voices/cues.
    music_player.volume_db = -1.5
    add_child(music_player)
    var stream := load(MUSIC_PATH) as AudioStreamWAV
    if stream != null:
        var private_music := stream.duplicate() as AudioStreamWAV
        private_music.loop_mode = AudioStreamWAV.LOOP_FORWARD
        private_music.loop_begin = 0
        private_music.loop_end = roundi(private_music.get_length()*private_music.mix_rate)
        music_player.stream = private_music
    effect_player = AudioStreamPlayer.new()
    effect_player.name = "EventCue"
    effect_player.bus = &"SFX"
    effect_player.max_polyphony = 1
    effect_player.volume_db = -4.5
    add_child(effect_player)
    # Nested under the two legacy roots so the V1.0 direct-child contract and
    # single persistent music/action players remain intact.
    footstep_player = AudioStreamPlayer.new()
    footstep_player.name = "QuietFootsteps"
    footstep_player.bus = &"SFX"
    footstep_player.max_polyphony = 1
    footstep_player.volume_db = -10.0
    effect_player.add_child(footstep_player)
    for i in range(2):
        var layer := AudioStreamPlayer.new()
        layer.name = "AmbientLayer%d" % i
        layer.bus = &"Ambient" if AudioServer.get_bus_index("Ambient") >= 0 else &"SFX"
        layer.max_polyphony = 1
        layer.volume_db = -80.0
        music_player.add_child(layer)
        ambient_players.append(layer)
    for kind in AMBIENT_PATHS:
        var source := load(AMBIENT_PATHS[kind]) as AudioStreamWAV
        if source != null:
            var clip := source.duplicate() as AudioStreamWAV
            clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
            clip.loop_begin = 0
            clip.loop_end = roundi(clip.get_length()*clip.mix_rate)
            _ambient_streams[kind] = clip
    for kind in CUE_PATHS:
        var cue := load(CUE_PATHS[kind]) as AudioStream
        if cue != null:
            _effects[kind] = cue
    _last_water = Game.water
    Game.notice.connect(_on_notice)
    Game.business_sale.connect(_on_business_sale)
    Game.field_changed.connect(_on_field_changed)
    Game.changed.connect(_on_game_changed)
    Game.loaded.connect(_on_game_loaded)
    if Game.has_signal("action_audio"):
        Game.connect("action_audio", _on_action_audio)
    _playback_enabled = DisplayServer.get_name() != "headless"
    if _playback_enabled:
        # The OS close button should drain the audio mixer just like the title
        # exit control, instead of tearing down the tree in the same frame.
        get_tree().auto_accept_quit = false
    ensure_music()

func enable_headless_audio_for_tests() -> void:
    if DisplayServer.get_name() == "headless":
        _playback_enabled = true
        ensure_music()

func ensure_music() -> void:
    if _playback_enabled and is_instance_valid(music_player) and music_player.stream != null and not music_player.playing:
        music_player.play()
        music_start_count += 1

func resolve_ambient(map_id: String, weather: String, season: String, minute: int, active: bool = true, garden_water: bool = false) -> String:
    if not active or map_id == "shop":
        return ""
    if weather == "rain":
        return "rain"
    # Snow/winter stay hushed; no unrealistic insect bed in snowy weather.
    if weather == "snow" or season == "winter":
        return "winter_wind"
    # The creek stays audible at twilight; all other warm-night areas quieten.
    if map_id == "creek_valley":
        return "creek_run"
    if minute >= 18*60 or minute < 6*60:
        return "night_insects"
    if map_id == "yard" and garden_water:
        return "garden_basin"
    if map_id == "tea_hills":
        return "tea_terrace"
    if map_id == "shrine":
        return "river"
    if map_id == "forest" or season == "autumn" or weather == "cloud":
        return "forest_wind"
    if season == "summer":
        return "summer_field"
    # Home, yard, village & estate in spring: bird calls and quiet breezes.
    return "birds"

func _process(delta: float) -> void:
    if not _playback_enabled or ambient_players.size()!=2:
        return
    var next_pause: bool = Game.active_game and Game.world_frozen
    if next_pause != ambient_paused:
        ambient_paused = next_pause
        for player in ambient_players:
            if player.stream != null:
                player.stream_paused = ambient_paused
        if ambient_paused and is_instance_valid(footstep_player):
            footstep_player.stop()
    # Music is intentionally continuous under a dialog; the world, footstep
    # and environmental loop timeline freeze when Game.world_frozen is true.
    if ambient_paused:
        return
    _ambient_refresh -= delta
    if _ambient_refresh <= 0.0:
        _ambient_refresh = 0.15
        var desired := resolve_ambient(Game.current_map, Game.weather_id, Game.current_season(), Game.minute, Game.active_game, _garden_has_water())
        _poll_garden_visitor()
        _music_target_db = -3.0 if desired in ["rain","night_insects","winter_wind"] else -1.5
        if _fade_elapsed < 0.0 and desired != ambient_current:
            _begin_ambient_transition(desired)
    if is_instance_valid(music_player):
        music_player.volume_db = lerpf(music_player.volume_db,_music_target_db,minf(delta*1.0,1.0))
    if _fade_elapsed >= 0.0:
        _fade_elapsed += delta
        var t := clampf(_fade_elapsed/AMBIENT_FADE,0.0,1.0)
        var outgoing := ambient_players[_active_ambient_index]
        var incoming := ambient_players[_next_ambient_index]
        # Equal-power fades; only the old/new pair can coexist for 1.25 seconds.
        if outgoing.playing:
            outgoing.volume_db = AMBIENT_DB + linear_to_db(maxf(0.0001,cos(t*PI/2.0)))
        if incoming.playing:
            incoming.volume_db = AMBIENT_DB + linear_to_db(maxf(0.0001,sin(t*PI/2.0)))
        if t >= 1.0:
            outgoing.stop()
            outgoing.stream = null
            outgoing.volume_db = -80.0
            _active_ambient_index = _next_ambient_index
            _fade_elapsed = -1.0
            ambient_current = ambient_target
            if incoming.playing:
                incoming.volume_db = AMBIENT_DB

func _garden_has_water() -> bool:
    if not Game.active_game or Game.current_map!="yard":
        return false
    for building in Game.buildings.values():
        if building.get("kind","")=="lotus_basin":
            return true
    return false

func _poll_garden_visitor() -> void:
    # Only a real scheduled/present visitor in this yard can ring the bell.
    # No cue just for an invitation, repeated entry, expired or dismantled theme.
    if not Game.active_game or Game.current_map!="yard" or not Game.has_method("garden_visitor_status"):
        return
    var status:Dictionary=Game.garden_visitor_status()
    if not status.get("present",false) or status.get("claimed",false):
        return
    var key:="%s:%s:%s"%[status.get("visit_day",0),status.get("npc_id",""),status.get("theme_id","")]
    if key==last_visitor_greeting:return
    if play_effect("visitor_bell"):
        last_visitor_greeting=key
        visitor_greeting_count+=1

func _begin_ambient_transition(desired: String) -> void:
    if not desired.is_empty() and not _ambient_streams.has(desired):
        return
    _next_ambient_index = 1-_active_ambient_index
    var incoming := ambient_players[_next_ambient_index]
    incoming.stop()
    incoming.stream = null
    incoming.volume_db = -80.0
    incoming.stream_paused = false
    if not desired.is_empty():
        incoming.stream = _ambient_streams[desired] as AudioStreamWAV
        incoming.play()
    ambient_target = desired
    ambient_transition_count += 1
    _fade_elapsed = 0.0

func report_player_motion(moving: bool, surface: String = "ground") -> bool:
    if not moving or not _playback_enabled or not Game.active_game or Game.world_frozen or not is_instance_valid(footstep_player):
        return false
    if not surface in ["ground","wood","stone"]:
        surface = "ground"
    var kind := "step_"+surface
    if not _effects.has(kind):
        return false
    var now := Time.get_ticks_msec()
    if now - _last_step_ms < 340:
        return false
    _last_step_ms = now
    footstep_player.stop()
    footstep_player.stream = _effects[kind] as AudioStream
    footstep_player.play()
    step_count += 1
    last_step_surface = surface
    return true

func _on_action_audio(kind: String) -> void:
    if Game.active_game and not Game.world_frozen:
        play_effect(kind)

func play_effect(kind: String) -> bool:
    if not _playback_enabled or not _effects.has(kind) or not is_instance_valid(effect_player):
        return false
    var now := Time.get_ticks_msec()
    # UI confirmation + Game.notice, or shop sale signal + notice, can both
    # happen on the same frame. Never play an identical cue twice in a burst.
    if now - _last_effect_ms < 65 or (kind == last_effect and now - _last_effect_ms < 160):
        return false
    # One transient voice: quickly repeated actions replace the old short cue,
    # rather than stack several sounds into a louder overlapping mix.
    effect_player.stop()
    effect_player.stream = _effects[kind] as AudioStream
    effect_player.play()
    last_effect = kind
    _last_effect_ms = now
    cue_count += 1
    return true

func classify_notice(text: String) -> String:
    if _any_prefix(text, ["庭院扩建完成", "已建成", "已拆除", "已兴建", "修缮完成", "已修缮"]):
        return "build"
    if _any_prefix(text, ["造园主题奖励已领取", "赏园回礼已领取", "完成市集订货：", "完成支线步骤：", "完成剧情", "完成奇遇", "委托完成", "参加", "领取成长", "已领取成长", "完成目标", "已认领", "阶段奖励已领取", "发现新景点"]):
        return "reward"
    if _any_prefix(text, ["获得木材", "命中", "击退"]):
        return "tool"
    if text.begins_with("水壶装满") or text.begins_with("喝了一碗井水"):
        return "water"
    if _any_prefix(text, ["收获", "收取鸡蛋", "获得木材", "拾取", "获得", "已领取"]):
        return "harvest"
    if _any_prefix(text, ["售出", "卖出", "购入", "完成任务：第一笔买卖", "已提取营业收入"]):
        return "coin"
    # Explicit user feedback on successful actions; map transitions, routine
    # state changes/initialization, tutorial hints and ordinary NPC text are silent.
    if _any_prefix(text, ["赏园来客已邀请", "完成剧情", "完成奇遇", "山庄购置成功", "山庄升至", "已兴建", "已启用设施", "已停用设施", "已聘请", "已解雇", "已存入", "已领回", "已开启自动发货", "已关闭自动发货", "恭喜开业", "店铺开始营业", "店铺已停止营业", "已上架", "已取回", "已更新售价", "已排入生产订单", "生产完成", "已雇佣", "已安排岗位", "当日工资已补缴", "已建成", "已拆除", "已添入", "已喂养", "已装备", "已卸下", "已接取委托", "委托完成", "参加", "使用了", "喝了救急粥"]):
        return "confirm"
    if text.contains("收到了礼物") or text.contains("收到了生日礼物"):
        return "confirm"
    # Precise failure categories; do not play a cue on every free-form notice.
    if _any_prefix(text, ["请先", "请到", "请前往", "请靠近", "请选中", "离得太远", "两地不相邻", "目的地不存在", "目标地图暂不可用", "这里没有", "这里不能", "这里不是", "附近没有", "当前菜单已暂停", "当前时段尚未开放", "背包已满", "没有种子", "没有锄头", "没有水壶", "没有斧头", "没有可", "水壶空了", "水壶已经装满", "现在不渴", "今天已经浇过水", "今日已采集", "今天的枯木已经砍完", "白菜还没成熟"]):
        return "reject"
    if text.contains("不足") or text.contains("不能重复") or text.contains("不可重复") or text.contains("容量已满") or text.contains("已经完成") or text.contains("已领取，可回顾") or text.contains("无库存"):
        return "reject"
    if _any_prefix(text, ["完成"]) and text.contains(" ×"):
        return "confirm"
    return ""

func _any_prefix(text: String, prefixes: Array) -> bool:
    for prefix in prefixes:
        if text.begins_with(str(prefix)):
            return true
    return false

func _on_notice(text: String) -> void:
    if not Game.active_game:
        return
    var kind := classify_notice(text)
    if not kind.is_empty():
        play_effect(kind)

func _on_business_sale(_item_id: String, _price: int) -> void:
    # Only audible if the player is in the shop. Background employee sales
    # across the valley have a ledger, not a constant coin notification.
    if Game.active_game and Game.current_map == "shop":
        play_effect("coin")

func _on_field_changed(_index: int) -> void:
    # The field signal occurs after a successful water use and before changed;
    # avoid guessing from weather or a failed interaction: actual water is lower.
    if Game.active_game and Game.water < _last_water:
        play_effect("water")
    _last_water = Game.water

func _on_game_changed() -> void:
    _last_water = Game.water

func _on_game_loaded() -> void:
    _last_water = Game.water
    # A truly new/earlier game may schedule the same day/resident again;
    # loading the same ongoing visit does not replay its arrival bell.
    if not last_visitor_greeting.is_empty() and Game.day<int(last_visitor_greeting.get_slice(":",0)):
        last_visitor_greeting=""
    # Never stop/restart music on reload. Any previous short action is not carried
    # into a resumed session.
    if is_instance_valid(effect_player):
        effect_player.stop()
    if is_instance_valid(footstep_player):
        footstep_player.stop()
    _ambient_refresh = 0.0

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST and DisplayServer.get_name() != "headless" and not _closing:
        _closing = true
        _close_window.call_deferred()

func _close_window() -> void:
    await shutdown_audio()
    if is_inside_tree():
        get_tree().quit()

func shutdown_audio() -> void:
    # Normal menu/window exit can wait a mix interval after stop. This is also
    # used by the explicit headless audio test. Pure logic tests never schedule
    # playback, and exported graphical play remains unchanged.
    _release_streams()
    if is_inside_tree():
        await get_tree().create_timer(0.18,true).timeout

func _release_streams() -> void:
    _playback_enabled = false
    # Explicit shutdown prevents retained playback and decoded streams when
    # a headless test or actual exit immediately destroys the root tree.
    if is_instance_valid(effect_player):
        effect_player.stop()
        effect_player.stream = null
    if is_instance_valid(music_player):
        music_player.stop()
        music_player.stream = null
    if is_instance_valid(footstep_player):
        footstep_player.stop()
        footstep_player.stream = null
    for player in ambient_players:
        if is_instance_valid(player):
            player.stop()
            player.stream = null
    _ambient_streams.clear()
    _effects.clear()

func _exit_tree() -> void:
    _release_streams()
    var game := get_node_or_null("/root/Game")
    if is_instance_valid(game):
        for signal_name in ["notice", "business_sale", "field_changed", "changed", "loaded", "action_audio"]:
            var method := Callable(self, "_on_" + ("game_" if signal_name in ["changed", "loaded"] else "") + str(signal_name))
            if game.has_signal(signal_name) and game.is_connected(signal_name, method):
                game.disconnect(signal_name, method)
