extends Node

const AUDIO_DIR := "res://assets/audio/"

var _streams: Dictionary = {}
var _bgm_player: AudioStreamPlayer
var _rain_player: AudioStreamPlayer
var _phone_player: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_idx: int = 0


func _ready() -> void:
	_bgm_player = AudioStreamPlayer.new()
	add_child(_bgm_player)
	_rain_player = AudioStreamPlayer.new()
	add_child(_rain_player)
	_phone_player = AudioStreamPlayer.new()
	add_child(_phone_player)
	for i in range(6):
		var p := AudioStreamPlayer.new()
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


func _vol_db(channel: String, gain: float = 1.0) -> float:
	var gs := get_node_or_null("/root/GameSession")
	var master := 0.8
	var ch_vol := 0.8
	if gs != null and typeof(gs.settings) == TYPE_DICTIONARY and gs.settings.has("volume"):
		var v: Dictionary = gs.settings["volume"]
		master = float(v.get("master", 0.8))
		ch_vol = float(v.get(channel, 0.8))
	var linear := clampf(master * ch_vol * gain, 0.0001, 1.0)
	return linear_to_db(linear)


func play_sfx(clip_name: String, gain: float = 1.0) -> void:
	if not _streams.has(clip_name):
		return
	var p := _sfx_pool[_sfx_idx % _sfx_pool.size()]
	_sfx_idx += 1
	p.stream = _streams[clip_name]
	p.volume_db = _vol_db("sfx", gain)
	p.play()


func play_footstep(is_sprinting: bool) -> void:
	play_sfx("footstep_sprint" if is_sprinting else "footstep_walk", 0.75)


func play_scene_stinger(is_night: bool = false) -> void:
	var clip := "scene_sting_night" if is_night else "scene_sting_day"
	if not _streams.has(clip):
		return
	var p := _sfx_pool[_sfx_idx % _sfx_pool.size()]
	_sfx_idx += 1
	p.stream = _streams[clip]
	p.volume_db = _vol_db("music", 0.65)
	p.play()


func play_door_creak() -> void:
	play_sfx("door_creak", 0.8)


func play_breaker_clunk() -> void:
	play_sfx("breaker_clunk", 0.85)


func start_title_bgm() -> void:
	if not _streams.has("title_bgm") or _bgm_player.playing:
		return
	_bgm_player.stream = _streams["title_bgm"]
	_bgm_player.volume_db = _vol_db("music", 0.55)
	_bgm_player.play()


func refresh_bgm_volume() -> void:
	if _bgm_player != null and _bgm_player.playing:
		_bgm_player.volume_db = _vol_db("music", 0.55)


func fade_out_bgm() -> void:
	if not _bgm_player.playing:
		return
	var tw := create_tween()
	tw.tween_property(_bgm_player, "volume_db", -60.0, 0.9)
	tw.tween_callback(_bgm_player.stop)


func start_phone_ring() -> void:
	if not _streams.has("phone_ring"):
		return
	_phone_player.stream = _streams["phone_ring"]
	_phone_player.volume_db = _vol_db("sfx", 0.75)
	_phone_player.play()


func stop_phone_ring() -> void:
	if _phone_player != null and _phone_player.playing:
		_phone_player.stop()


func start_rain() -> void:
	if not _streams.has("rain_ambience"):
		return
	_rain_player.stream = _streams["rain_ambience"]
	_rain_player.volume_db = _vol_db("sfx", 0.35)
	_rain_player.play()


func set_rain_intensity(intensity: float) -> void:
	if _rain_player != null and _rain_player.playing:
		_rain_player.volume_db = _vol_db("sfx", clampf(0.15 + intensity * 0.75, 0.1, 0.9))


func stop_rain() -> void:
	if _rain_player != null and _rain_player.playing:
		_rain_player.stop()
