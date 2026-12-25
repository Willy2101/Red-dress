extends Node

const AUDIO_DIR := "res://assets/audio/"
const BUS_LAYOUT_PATH := "res://default_bus_layout.tres"

var _streams: Dictionary = {}
var _bgm_player: AudioStreamPlayer
var _stinger_player: AudioStreamPlayer
var _rain_player: AudioStreamPlayer
var _phone_player: AudioStreamPlayer
var _priority_sfx_player: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_idx: int = 0

var _bgm_tween: Tween = null
var _rain_tween: Tween = null
var _phone_tween: Tween = null
var _last_scene_path: String = ""
var _rain_intensity: float = 0.25
var _hiding_muffle: bool = false


func _ready() -> void:
	_ensure_bus_layout()

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = &"Music"
	add_child(_bgm_player)

	_stinger_player = AudioStreamPlayer.new()
	_stinger_player.bus = &"Music"
	add_child(_stinger_player)

	_rain_player = AudioStreamPlayer.new()
	_rain_player.bus = &"SFX"
	add_child(_rain_player)

	_phone_player = AudioStreamPlayer.new()
	_phone_player.bus = &"SFX"
	add_child(_phone_player)

	_priority_sfx_player = AudioStreamPlayer.new()
	_priority_sfx_player.bus = &"SFX"
	add_child(_priority_sfx_player)

	for i in range(8):
		var p := AudioStreamPlayer.new()
		p.bus = &"SFX"
		add_child(p)
		_sfx_pool.append(p)

	for fname in [
		"dialogue_tick", "switch_click", "footstep_walk", "footstep_sprint",
		"pickup_chime", "phone_ring", "heartbeat", "heavy_breath",
		"jumpscare_sting", "glass_shatter_scream", "rain_ambience", "title_bgm",
		"scene_sting_day", "scene_sting_night", "door_creak", "breaker_clunk",
	]:
		var path: String = AUDIO_DIR + String(fname) + ".wav"
		if ResourceLoader.exists(path):
			var st := load(path)
			if st is AudioStreamWAV and (fname == "rain_ambience" or fname == "title_bgm" or fname == "phone_ring"):
				(st as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
				(st as AudioStreamWAV).loop_end = int((st as AudioStreamWAV).get_length() * (st as AudioStreamWAV).mix_rate)
			_streams[fname] = st

	apply_volume_settings()


func _ensure_bus_layout() -> void:
	if AudioServer.get_bus_index("Music") == -1 or AudioServer.get_bus_index("SFX") == -1:
		if ResourceLoader.exists(BUS_LAYOUT_PATH):
			var layout := load(BUS_LAYOUT_PATH) as AudioBusLayout
			if layout != null:
				AudioServer.set_bus_layout(layout)


func _process(_delta: float) -> void:
	var tree := get_tree()
	if tree == null or tree.current_scene == null:
		return
	var cur_path := String(tree.current_scene.scene_file_path)
	if cur_path != "" and cur_path != _last_scene_path:
		var prev_path := _last_scene_path
		_last_scene_path = cur_path
		if prev_path != "":
			stop_scene_loops(250)
			if prev_path.ends_with("TitleMenu.tscn") and not cur_path.ends_with("TitleMenu.tscn"):
				fade_out_bgm()


func apply_volume_settings() -> void:
	var gs := get_node_or_null("/root/GameSession")
	var v_master := 0.8
	var v_music := 0.7
	var v_sfx := 0.85
	if gs != null and typeof(gs.settings) == TYPE_DICTIONARY and gs.settings.has("volume"):
		var v: Dictionary = gs.settings["volume"]
		v_master = clampf(float(v.get("master", 0.8)), 0.0, 1.0)
		v_music = clampf(float(v.get("music", 0.7)), 0.0, 1.0)
		v_sfx = clampf(float(v.get("sfx", 0.85)), 0.0, 1.0)

	_apply_bus_vol("Master", v_master)
	_apply_bus_vol("Music", v_music)
	_apply_bus_vol("SFX", v_sfx)


func _apply_bus_vol(bus_name: String, linear_val: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	var is_muted := linear_val <= 0.001
	AudioServer.set_bus_mute(idx, is_muted)
	AudioServer.set_bus_volume_db(idx, -80.0 if is_muted else linear_to_db(linear_val))


func _pick_sfx_player() -> AudioStreamPlayer:
	for p in _sfx_pool:
		if not p.playing:
			return p
	var chosen := _sfx_pool[_sfx_idx % _sfx_pool.size()]
	_sfx_idx += 1
	return chosen


func play_sfx(clip_name: String, gain: float = 1.0, pitch_scale: float = 1.0) -> void:
	if not _streams.has(clip_name):
		return
	var is_priority := clip_name == "jumpscare_sting" or clip_name == "glass_shatter_scream"
	var p := _priority_sfx_player if is_priority else _pick_sfx_player()
	p.stream = _streams[clip_name]
	p.volume_db = linear_to_db(clampf(gain, 0.0001, 1.0))
	if clip_name == "dialogue_tick" and is_equal_approx(pitch_scale, 1.0):
		p.pitch_scale = randf_range(0.96, 1.04)
	else:
		p.pitch_scale = pitch_scale
	p.play()


func play_footstep(is_sprinting: bool) -> void:
	var base_gain := 0.58 if is_sprinting else 0.72
	var jitter_gain := base_gain * randf_range(0.90, 1.10)
	var jitter_pitch := randf_range(0.93, 1.07)
	play_sfx("footstep_sprint" if is_sprinting else "footstep_walk", jitter_gain, jitter_pitch)


func play_scene_stinger(is_night: bool = false) -> void:
	var clip := "scene_sting_night" if is_night else "scene_sting_day"
	if not _streams.has(clip):
		return
	_stinger_player.stream = _streams[clip]
	_stinger_player.volume_db = linear_to_db(0.68)
	_stinger_player.play()


func play_door_creak() -> void:
	play_sfx("door_creak", 0.8)


func play_breaker_clunk() -> void:
	play_sfx("breaker_clunk", 0.85)


func start_title_bgm() -> void:
	if _bgm_tween != null and _bgm_tween.is_valid():
		_bgm_tween.kill()
		_bgm_tween = null
	if not _streams.has("title_bgm"):
		return
	_bgm_player.volume_db = linear_to_db(0.55)
	if not _bgm_player.playing:
		_bgm_player.stream = _streams["title_bgm"]
		_bgm_player.play()


func refresh_bgm_volume() -> void:
	apply_volume_settings()


func fade_out_bgm() -> void:
	if not _bgm_player.playing:
		return
	if _bgm_tween != null and _bgm_tween.is_valid():
		_bgm_tween.kill()
	_bgm_tween = create_tween()
	_bgm_tween.tween_property(_bgm_player, "volume_db", -60.0, 0.9)
	_bgm_tween.tween_callback(_bgm_player.stop)


func start_phone_ring() -> void:
	if _phone_tween != null and _phone_tween.is_valid():
		_phone_tween.kill()
		_phone_tween = null
	if not _streams.has("phone_ring"):
		return
	_phone_player.stream = _streams["phone_ring"]
	_phone_player.volume_db = linear_to_db(0.75)
	_phone_player.play()


func stop_phone_ring() -> void:
	if _phone_tween != null and _phone_tween.is_valid():
		_phone_tween.kill()
		_phone_tween = null
	if _phone_player != null and _phone_player.playing:
		_phone_player.stop()


func _apply_rain_volume() -> void:
	if _rain_player == null:
		return
	var base_lin := clampf(0.15 + _rain_intensity * 0.75, 0.1, 0.9)
	var db := linear_to_db(base_lin) + (-4.0 if _hiding_muffle else 0.0)
	_rain_player.volume_db = db


func start_rain() -> void:
	if _rain_tween != null and _rain_tween.is_valid():
		_rain_tween.kill()
		_rain_tween = null
	if not _streams.has("rain_ambience"):
		return
	_hiding_muffle = false
	_rain_intensity = 0.25
	_rain_player.stream = _streams["rain_ambience"]
	_apply_rain_volume()
	_rain_player.play()


func set_rain_intensity(intensity: float) -> void:
	_rain_intensity = clampf(intensity, 0.0, 1.0)
	if _rain_player != null and _rain_player.playing:
		_apply_rain_volume()


func set_hiding_muffle(is_hiding: bool) -> void:
	_hiding_muffle = is_hiding
	if _rain_player != null and _rain_player.playing:
		_apply_rain_volume()


func stop_rain() -> void:
	if _rain_tween != null and _rain_tween.is_valid():
		_rain_tween.kill()
		_rain_tween = null
	_hiding_muffle = false
	if _rain_player != null and _rain_player.playing:
		_rain_player.stop()


func stop_scene_loops(fade_ms: int = 250) -> void:
	_hiding_muffle = false
	var sec := maxf(0.0, float(fade_ms) / 1000.0)
	var is_headless := DisplayServer.get_name().to_lower() == "headless"
	if _rain_player != null and _rain_player.playing:
		if _rain_tween != null and _rain_tween.is_valid():
			_rain_tween.kill()
		if is_headless or sec <= 0.0:
			_rain_player.stop()
		else:
			_rain_tween = create_tween()
			_rain_tween.tween_property(_rain_player, "volume_db", -60.0, sec)
			_rain_tween.tween_callback(_rain_player.stop)
	if _phone_player != null and _phone_player.playing:
		if _phone_tween != null and _phone_tween.is_valid():
			_phone_tween.kill()
		if is_headless or sec <= 0.0:
			_phone_player.stop()
		else:
			_phone_tween = create_tween()
			_phone_tween.tween_property(_phone_player, "volume_db", -60.0, sec)
			_phone_tween.tween_callback(_phone_player.stop)
