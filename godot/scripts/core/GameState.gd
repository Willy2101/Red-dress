class_name GameState
extends RefCounted


static func create_initial_save_slot(now_iso: String = "") -> Dictionary:
	var iso := now_iso if now_iso != "" else Time.get_datetime_string_from_system(true, true) + "Z"
	return {
		"schemaVersion": 1,
		"savedAtIso": iso,
		"checkpointId": "map1_start",
		"chapter": "map1_ptit",
		"savePointId": "none",
		"dayProgress": {
			"day1CheckedStorage": false,
			"day1CheckedSewing": false,
			"day2MetChuBay": false,
			"day2Eavesdropped": false,
			"day3PreOutageChecked": false,
			"tutorialChaseCompleted": false,
		},
		"inventory": {
			"memoryFragmentsCollected": [],
			"fragmentBoardSlots": [null, null, null],
			"fragmentsAssembled": false,
			"hasDestinyNotebook": false,
			"hasSideGateKey": false,
		},
		"puzzles": {
			"comboLockDigits": [0, 0, 0],
			"comboLockSolved": false,
			"breakerStepsDone": [],
			"breakerSolved": false,
			"powerEnabled": false,
			"safeSolved": false,
		},
		"doors": {
			"mainDoorUnlocked": false,
			"sideGateUnlocked": false,
		},
		"notebookEntries": [],
	}


static func create_night_runtime(save: Dictionary, qa_mode: bool = false, balance: Dictionary = {}) -> Dictionary:
	var bal := balance if not balance.is_empty() else BalanceConfig.load_balance()
	var cloned_save: Dictionary = save.duplicate(true)
	var player_bal: Dictionary = bal["player"]
	var is_manager_save := String(cloned_save.get("savePointId", "none")) == "save_checklist_manager"
	var day_prog: Dictionary = cloned_save["dayProgress"]
	var entries: Array = cloned_save.get("notebookEntries", [])
	return {
		"save": cloned_save,
		"currentRoomId": "manager_room" if is_manager_save else "glass_corridor",
		"flashlightOn": true,
		"isHiding": false,
		"hidingSpotId": null,
		"inSafeZone": is_manager_save,
		"inTutorialChase": not bool(day_prog.get("tutorialChaseCompleted", false)),
		"isBeingChased": false,
		"isTabOpen": false,
		"activePuzzlePanel": null,
		"sanity": float(player_bal["maxSanity"]),
		"stamina": float(player_bal["maxStamina"]),
		"staminaExhaustedLock": false,
		"shiftReleasedSinceExhaustion": true,
		"hasUnsavedChanges": false,
		"qaMode": qa_mode,
		"observedClues": entries.duplicate(true),
	}


static func tick_player_stamina(runtime: Dictionary, is_moving: bool, shift_held: bool, dt_sec: float, balance: Dictionary = {}) -> Dictionary:
	var bal := balance if not balance.is_empty() else BalanceConfig.load_balance()
	var p: Dictionary = bal["player"]

	if not shift_held:
		runtime["shiftReleasedSinceExhaustion"] = true

	var save: Dictionary = runtime["save"]
	if String(save.get("chapter", "")) != "map3_night3":
		var day_sprinting := is_moving and shift_held
		return {
			"effectiveSpeedPxPerSec": float(p["sprintSpeedPxPerSec"]) if day_sprinting else (float(p["walkSpeedPxPerSec"]) if is_moving else 0.0),
			"isSprinting": day_sprinting,
			"showStaminaBar": false,
			"playHeavyBreathing": false,
		}

	if bool(runtime["staminaExhaustedLock"]) and float(runtime["stamina"]) >= float(p["staminaReSprintThreshold"]) and bool(runtime["shiftReleasedSinceExhaustion"]):
		runtime["staminaExhaustedLock"] = false

	var wants_sprint := is_moving and shift_held and not bool(runtime["isHiding"])
	var can_sprint := wants_sprint and not bool(runtime["staminaExhaustedLock"]) and float(runtime["stamina"]) > 0.0

	if can_sprint:
		var next_stamina := maxf(0.0, float(runtime["stamina"]) - float(p["staminaDrainPerSec"]) * dt_sec)
		runtime["stamina"] = next_stamina
		if next_stamina <= 0.0:
			runtime["stamina"] = 0.0
			runtime["staminaExhaustedLock"] = true
			runtime["shiftReleasedSinceExhaustion"] = false
	else:
		var recovery_rate := float(p["staminaRecoverWalkPerSec"]) if is_moving else float(p["staminaRecoverIdlePerSec"])
		runtime["stamina"] = minf(float(p["maxStamina"]), float(runtime["stamina"]) + recovery_rate * dt_sec)

	var is_sprinting := can_sprint and float(runtime["stamina"]) > 0.0
	var speed := 0.0
	if is_moving:
		speed = float(p["sprintSpeedPxPerSec"]) if is_sprinting else float(p["walkSpeedPxPerSec"])

	return {
		"effectiveSpeedPxPerSec": speed,
		"isSprinting": is_sprinting,
		"showStaminaBar": is_sprinting or float(runtime["stamina"]) < float(p["maxStamina"]),
		"playHeavyBreathing": float(runtime["stamina"]) <= float(p["lowStaminaBreathThreshold"]),
	}


static func tick_player_sanity(runtime: Dictionary, ghost_state: String, dt_sec: float, balance: Dictionary = {}) -> Dictionary:
	var bal := balance if not balance.is_empty() else BalanceConfig.load_balance()
	var p: Dictionary = bal["player"]

	if bool(runtime["inTutorialChase"]) or ghost_state == "paused":
		return {"sanityZeroTriggered": false, "highlightSanityBar": false}

	if ghost_state == "chase":
		var next_sanity := maxf(0.0, float(runtime["sanity"]) - float(p["sanityDrainChasePerSec"]) * dt_sec)
		runtime["sanity"] = next_sanity
		return {
			"sanityZeroTriggered": next_sanity <= 0.0,
			"highlightSanityBar": true,
		}

	if ghost_state == "patrol" and float(runtime["sanity"]) < float(p["maxSanity"]):
		runtime["sanity"] = minf(float(p["maxSanity"]), float(runtime["sanity"]) + float(p["sanityRecoverAfterChasePerSec"]) * dt_sec)

	return {"sanityZeroTriggered": false, "highlightSanityBar": false}


static func toggle_flashlight(runtime: Dictionary) -> bool:
	if bool(runtime["isHiding"]):
		runtime["flashlightOn"] = false
		return false
	runtime["flashlightOn"] = not bool(runtime["flashlightOn"])
	return bool(runtime["flashlightOn"])


static func enter_hiding_spot(runtime: Dictionary, spot_id: String) -> void:
	runtime["isHiding"] = true
	runtime["hidingSpotId"] = spot_id
	runtime["flashlightOn"] = false


static func exit_hiding_spot(runtime: Dictionary, ghost_has_passed_in_tutorial: bool = true) -> Dictionary:
	if not bool(runtime["isHiding"]):
		return {"allowed": true}

	if bool(runtime["inTutorialChase"]) and not ghost_has_passed_in_tutorial:
		return {
			"allowed": false,
			"messageVi": "Khoan đã! Ma áo đỏ vẫn còn sát bên ngoài — hãy nấp lại chờ tiếng bước chân đi qua.",
		}

	runtime["isHiding"] = false
	runtime["hidingSpotId"] = null
	if bool(runtime["inTutorialChase"]) and ghost_has_passed_in_tutorial:
		runtime["inTutorialChase"] = false
		runtime["isBeingChased"] = false
		runtime["save"]["dayProgress"]["tutorialChaseCompleted"] = true
		runtime["hasUnsavedChanges"] = true

	return {"allowed": true}


static func enter_safe_zone(runtime: Dictionary) -> Dictionary:
	runtime["inSafeZone"] = true
	runtime["currentRoomId"] = "manager_room"
	var was_chased := bool(runtime["isBeingChased"])
	runtime["isBeingChased"] = false
	return {"chaseCut": was_chased}


static func leave_safe_zone(runtime: Dictionary, next_room_id: String) -> void:
	runtime["inSafeZone"] = false
	runtime["currentRoomId"] = next_room_id


static func press_tab(runtime: Dictionary) -> Dictionary:
	if bool(runtime["isTabOpen"]):
		runtime["isTabOpen"] = false
		return {"opened": false, "ghostShouldPause": false}

	if bool(runtime["isBeingChased"]):
		return {
			"opened": false,
			"ghostShouldPause": false,
			"noticeVi": "Đang bị rượt — tạm khóa Danh sách & Tài liệu! Tiếp tục chạy tìm chỗ nấp hoặc lối thoát.",
		}

	runtime["isTabOpen"] = true
	return {"opened": true, "ghostShouldPause": true}


static func press_esc(runtime: Dictionary) -> String:
	if runtime["activePuzzlePanel"] != null:
		runtime["activePuzzlePanel"] = null
		return "closed_puzzle"
	if bool(runtime["isTabOpen"]):
		runtime["isTabOpen"] = false
		return "closed_tab"
	return "open_pause_menu"


static func get_contextual_hint_vi(runtime: Dictionary) -> String:
	if bool(runtime["inTutorialChase"]):
		return "Chạy nhanh (giữ Shift) theo khúc cua trước mặt và nấp vào tủ nhân viên chờ ma đi qua."
	var puzzles: Dictionary = runtime["save"]["puzzles"]
	var doors: Dictionary = runtime["save"]["doors"]
	if not bool(puzzles["comboLockSolved"]):
		return "Phòng Điện ở cuối Hành lang Kính (Tây Bắc). Chú Bảy có nhắc tờ hướng dẫn khóa tủ điện để ở Phòng Quản lý hoặc chốt bảo vệ."
	if not bool(puzzles["breakerSolved"]):
		return "Hộp cầu dao đã mở nhưng chưa cấp điện. Hãy xem lại biển sơ đồ điện treo trong Khu Máy may để gạt đúng thứ tự."
	if not bool(doors["mainDoorUnlocked"]):
		return "Hãy hoàn tất cầu dao tại Phòng Điện để mở chốt điện Cửa chính."
	return "Cửa chính phía Nam đã mở chốt điện — bạn có thể tới bấm «Rời xưởng» để thoát thân, hoặc kiểm tra lại những gì còn bỏ sót trong xưởng."
