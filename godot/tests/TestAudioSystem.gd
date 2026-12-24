extends SceneTree

var _passed := 0
var _failed := 0


func _init() -> void:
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
	print("GODOT_AUDIO_TESTS: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _assert(cond: bool, name: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		push_error("AUDIO TEST FAILED: " + name)
