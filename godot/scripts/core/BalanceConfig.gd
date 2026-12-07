class_name BalanceConfig
extends RefCounted

const DEFAULT_BALANCE_PATH := "res://assets/config/balance.json"


static func load_balance(path: String = DEFAULT_BALANCE_PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("Balance config missing at %s, using fallback defaults." % path)
		return get_fallback_balance()
	var text := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("Balance config invalid JSON at %s, using fallback defaults." % path)
		return get_fallback_balance()
	var dict := parsed as Dictionary
	if dict.has("puzzles") and dict["puzzles"].has("comboLockCode"):
		var raw_code: Array = dict["puzzles"]["comboLockCode"]
		var int_code: Array = []
		for n in raw_code:
			int_code.append(int(n))
		dict["puzzles"]["comboLockCode"] = int_code
	return dict


static func get_fallback_balance() -> Dictionary:
	return {
		"puzzles": {
			"comboLockCode": [1, 1, 2],
			"breakerOrder": ["III", "V", "VIII"],
			"safeCode": "112358",
			"safeHintText": "1 ? ? 3 5 ?",
		},
		"player": {
			"walkSpeedPxPerSec": 76.0,
			"sprintSpeedPxPerSec": 132.0,
			"maxStamina": 100.0,
			"staminaDrainPerSec": 28.0,
			"staminaRecoverWalkPerSec": 14.0,
			"staminaRecoverIdlePerSec": 22.0,
			"staminaReSprintThreshold": 25.0,
			"lowStaminaBreathThreshold": 20.0,
			"maxSanity": 100.0,
			"sanityDrainChasePerSec": 6.5,
			"sanityRecoverAfterChasePerSec": 3.5,
		},
		"ghost": {
			"patrolSpeedPxPerSec": 58.0,
			"chaseSpeedPxPerSec": 118.0,
			"hesitationSec": 0.65,
			"visionRangeDarkPx": 96.0,
			"visionRangeLitPx": 168.0,
			"hearingSprintRadiusPx": 128.0,
			"searchDurationSec": 4.5,
			"heartbeatMaxRadiusPx": 260.0,
			"safeReloadMinDistancePx": 240.0,
		},
		"tutorialChase": {
			"windowBreakToLockerDistancePx": 192.0,
		},
	}
