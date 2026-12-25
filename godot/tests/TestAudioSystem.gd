extends SceneTree

var _passed := 0
var _failed := 0


func _initialize() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	var se_script := load("res://scripts/audio/SoundEngine.gd") as Script
	_assert(se_script != null, "load SoundEngine.gd")
	var clips := [
		"dialogue_tick", "switch_click", "footstep_walk", "footstep_sprint",
		"pickup_chime", "phone_ring", "heartbeat", "heavy_breath",
		"jumpscare_sting", "glass_shatter_scream", "rain_ambience", "title_bgm",
		"scene_sting_day", "scene_sting_night", "door_creak", "breaker_clunk",
	]
	for c in clips:
		var path: String = "res://assets/audio/" + String(c) + ".wav"
		_assert(ResourceLoader.exists(path), "audio asset exists: " + path)
	_assert(FileAccess.file_exists("res://assets/audio/PROVENANCE.md"), "PROVENANCE.md exists")

	# AUD-03: Bus layout with Master + Limiter -2dB, Music, SFX
	_assert(ResourceLoader.exists("res://default_bus_layout.tres"), "default_bus_layout.tres exists")
	var se := root.get_node_or_null("SoundEngine")
	_assert(se != null, "SoundEngine autoload present")
	if se != null:
		var m_idx := AudioServer.get_bus_index("Master")
		var mu_idx := AudioServer.get_bus_index("Music")
		var sfx_idx := AudioServer.get_bus_index("SFX")
		_assert(m_idx == 0 and mu_idx > 0 and sfx_idx > 0, "3 Audio Buses (Master/Music/SFX) configured")
		var lim := AudioServer.get_bus_effect(m_idx, 0) as AudioEffectLimiter
		_assert(lim != null and is_equal_approx(lim.ceiling_db, -2.0), "Master bus has AudioEffectLimiter at -2.0 dB")

		# AUD-04: Dedicated stinger, priority SFX, and 8-channel pool
		_assert(se._bgm_player.bus == &"Music" and se._stinger_player.bus == &"Music", "BGM & Stinger routed to Music bus")
		_assert(se._rain_player.bus == &"SFX" and se._priority_sfx_player.bus == &"SFX", "Rain & Priority SFX routed to SFX bus")
		_assert(se._sfx_pool.size() == 8, "SFX pool expanded to 8 channels")
		_assert(se._streams.has("pickup_chime"), "pickup_chime stream preloaded")

		# AUD-03: 0% mutes bus immediately, >0% unmutes
		var gs := root.get_node_or_null("GameSession")
		if gs != null:
			var orig_vol: Dictionary = gs.settings.get("volume", {}).duplicate(true)
			gs.settings["volume"] = {"master": 0.0, "music": 0.0, "sfx": 0.0}
			se.refresh_bgm_volume()
			_assert(AudioServer.is_bus_mute(m_idx) and AudioServer.is_bus_mute(mu_idx) and AudioServer.is_bus_mute(sfx_idx), "0% mutes Master/Music/SFX buses")
			gs.settings["volume"] = {"master": 0.8, "music": 0.7, "sfx": 0.85}
			se.refresh_bgm_volume()
			_assert(not AudioServer.is_bus_mute(m_idx) and not AudioServer.is_bus_mute(mu_idx) and not AudioServer.is_bus_mute(sfx_idx), ">0% unmutes buses")
			gs.settings["volume"] = orig_vol
			se.refresh_bgm_volume()

		# AUD-08 & AUD-02: set_hiding_muffle & stop_scene_loops
		se.start_rain()
		var normal_db: float = se._rain_player.volume_db
		se.set_hiding_muffle(true)
		_assert(is_equal_approx(se._rain_player.volume_db, normal_db - 4.0), "set_hiding_muffle(true) attenuates rain by -4.0 dB")
		se.set_hiding_muffle(false)
		_assert(is_equal_approx(se._rain_player.volume_db, normal_db), "set_hiding_muffle(false) restores rain volume")
		se.stop_scene_loops(0)
		_assert(not se._rain_player.playing and not se._phone_player.playing, "stop_scene_loops stops rain & phone")

	print("GODOT_AUDIO_TESTS: %d passed, %d failed" % [_passed, _failed])
	await process_frame
	quit(0 if _failed == 0 else 1)


func _assert(cond: bool, name: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		push_error("AUDIO TEST FAILED: " + name)
