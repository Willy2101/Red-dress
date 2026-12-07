class_name RedDressGhostAI
extends RefCounted

const FRAGMENT_ROOM_MAP := {
	"frag_1": "sewing_hall",
	"frag_2": "fabric_storage",
	"frag_3": "owner_office",
}


static func create_ghost_runtime(start_room_id: String) -> Dictionary:
	return {
		"state": "patrol",
		"currentRoomId": start_room_id,
		"routeIndex": 0,
		"waypointIndex": 0,
		"hesitateRemainingSec": 0.0,
		"searchRemainingSec": 0.0,
		"lastSeenRoomId": null,
		"sawPlayerEnterHidingSpotId": null,
	}


static func compute_heartbeat_intensity(distance_px: float, balance: Dictionary = {}) -> float:
	var bal := balance if not balance.is_empty() else BalanceConfig.load_balance()
	var max_r := float(bal["ghost"]["heartbeatMaxRadiusPx"])
	if distance_px >= max_r:
		return 0.0
	if distance_px <= 0.0:
		return 1.0
	return snappedf(1.0 - distance_px / max_r, 0.001)


static func get_subtle_herding_target_room(runtime: Dictionary) -> Variant:
	if bool(runtime.get("inTutorialChase", false)):
		return null
	var inv: Dictionary = runtime["save"]["inventory"]
	var collected: Array = inv["memoryFragmentsCollected"]
	for fid in ["frag_1", "frag_2", "frag_3"]:
		if not collected.has(fid):
			return FRAGMENT_ROOM_MAP[fid]
	if not bool(inv["fragmentsAssembled"]):
		return null
	if not bool(inv["hasDestinyNotebook"]):
		return "restroom_old_storage"
	return null


static func notify_ghost_player_entered_hiding(ghost: Dictionary, spot_id: String, was_in_line_of_sight: bool) -> void:
	ghost["sawPlayerEnterHidingSpotId"] = spot_id if was_in_line_of_sight else null


static func tick_ghost_ai(ghost: Dictionary, runtime: Dictionary, perception: Dictionary, balance: Dictionary = {}) -> Dictionary:
	var bal := balance if not balance.is_empty() else BalanceConfig.load_balance()
	var g_bal: Dictionary = bal["ghost"]
	var dist := float(perception.get("distanceToPlayerPx", 9999.0))
	var heartbeat_intensity := compute_heartbeat_intensity(dist, bal)

	if bool(runtime.get("isTabOpen", false)) and not bool(runtime.get("isBeingChased", false)):
		ghost["state"] = "paused"
		return {
			"caughtPlayer": false,
			"heartbeatIntensity": heartbeat_intensity,
			"herdingTargetRoomId": null,
			"state": "paused",
		}

	if String(ghost["state"]) == "paused":
		ghost["state"] = "patrol"

	if bool(runtime.get("inSafeZone", false)):
		ghost["state"] = "patrol"
		ghost["sawPlayerEnterHidingSpotId"] = null
		runtime["isBeingChased"] = false
		return {
			"caughtPlayer": false,
			"heartbeatIntensity": heartbeat_intensity,
			"herdingTargetRoomId": null,
			"state": "patrol",
		}

	var vision_range := float(g_bal["visionRangeLitPx"]) if (bool(runtime.get("flashlightOn", false)) or bool(perception.get("playerInPoweredLight", false))) else float(g_bal["visionRangeDarkPx"])
	var can_see_unhidden := (
		not bool(runtime.get("isHiding", false))
		and bool(perception.get("hasLineOfSight", false))
		and bool(perception.get("playerInVisionCone", false))
		and dist <= vision_range
	)
	var hears_sprint := (
		not bool(runtime.get("isHiding", false))
		and bool(perception.get("playerIsSprinting", false))
		and dist <= float(g_bal["hearingSprintRadiusPx"])
	)
	var known_spot: Variant = ghost.get("sawPlayerEnterHidingSpotId", null)
	var chasing_known_spot := (
		bool(runtime.get("isHiding", false))
		and known_spot != null
		and str(known_spot) == str(runtime.get("hidingSpotId", ""))
	)

	var dt := float(perception.get("dtSec", 0.016))
	var cur_state := String(ghost["state"])

	if can_see_unhidden or chasing_known_spot:
		ghost["lastSeenRoomId"] = perception.get("playerRoomId", null)
		if cur_state == "patrol" or cur_state == "search":
			ghost["state"] = "hesitate"
			ghost["hesitateRemainingSec"] = float(g_bal["hesitationSec"])
		elif cur_state == "hesitate":
			ghost["hesitateRemainingSec"] = float(ghost["hesitateRemainingSec"]) - dt
			if float(ghost["hesitateRemainingSec"]) <= 0.0:
				ghost["state"] = "chase"
				runtime["isBeingChased"] = true
		elif cur_state == "chase":
			runtime["isBeingChased"] = true
	elif cur_state == "chase" or cur_state == "hesitate":
		ghost["state"] = "search"
		ghost["searchRemainingSec"] = float(g_bal["searchDurationSec"])
		ghost["sawPlayerEnterHidingSpotId"] = null
		runtime["isBeingChased"] = false
	elif hears_sprint and cur_state == "patrol":
		ghost["state"] = "search"
		ghost["lastSeenRoomId"] = perception.get("playerRoomId", null)
		ghost["searchRemainingSec"] = float(g_bal["searchDurationSec"])
	elif cur_state == "search":
		ghost["searchRemainingSec"] = float(ghost["searchRemainingSec"]) - dt
		if float(ghost["searchRemainingSec"]) <= 0.0:
			ghost["state"] = "patrol"
			ghost["lastSeenRoomId"] = null

	var vulnerable := not bool(runtime.get("inTutorialChase", false)) and (not bool(runtime.get("isHiding", false)) or chasing_known_spot)
	var caught := vulnerable and dist <= 18.0
	var final_state := String(ghost["state"])
	return {
		"caughtPlayer": caught,
		"heartbeatIntensity": heartbeat_intensity,
		"herdingTargetRoomId": get_subtle_herding_target_room(runtime) if final_state == "chase" else null,
		"state": final_state,
	}
