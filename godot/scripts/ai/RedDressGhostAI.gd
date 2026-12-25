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


static func build_walk_grid_from_layers(floor_layer: TileMapLayer, blocking_layers: Array, width: int = 0, height: int = 0) -> Dictionary:
	var walkable: Dictionary = {}
	if floor_layer == null:
		return {"width": width, "height": height, "tileSize": 16, "walkable": walkable}
	if width <= 0 or height <= 0:
		var used := floor_layer.get_used_rect()
		if width <= 0:
			width = maxi(60, used.end.x)
		if height <= 0:
			height = maxi(45, used.end.y)
	for ty in range(height):
		for tx in range(width):
			var cell := Vector2i(tx, ty)
			if floor_layer.get_cell_source_id(cell) == -1:
				continue
			var blocked := false
			for layer in blocking_layers:
				if layer == null:
					continue
				var td: TileData = (layer as TileMapLayer).get_cell_tile_data(cell)
				if td != null and td.get_collision_polygons_count(0) > 0:
					blocked = true
					break
			if not blocked:
				walkable[cell] = true
	return {"width": width, "height": height, "tileSize": 16, "walkable": walkable}


static func build_walk_grid_from_tmj(tmj: Dictionary, colliding_tile_ids: Array = [7, 8, 9, 10, 12, 13, 14, 15, 16, 17, 18, 19, 20, 24, 29]) -> Dictionary:
	var layers: Dictionary = {}
	for l in tmj.get("layers", []):
		if String(l.get("type", "")) == "tilelayer":
			layers[String(l.get("name", ""))] = l
	var floor_layer: Dictionary = layers.get("floor", {})
	var width := int(floor_layer.get("width", 60))
	var height := int(floor_layer.get("height", 45))
	var floor_data: Array = floor_layer.get("data", [])
	var walls_data: Array = (layers.get("walls", {}) as Dictionary).get("data", [])
	var props_data: Array = (layers.get("props_low", {}) as Dictionary).get("data", [])
	var walkable: Dictionary = {}
	for i in range(floor_data.size()):
		if int(floor_data[i]) <= 0:
			continue
		var w_gid := int(walls_data[i]) if i < walls_data.size() else 0
		var p_gid := int(props_data[i]) if i < props_data.size() else 0
		if w_gid > 0 and colliding_tile_ids.has(w_gid - 1):
			continue
		if p_gid > 0 and colliding_tile_ids.has(p_gid - 1):
			continue
		walkable[Vector2i(i % width, i / width)] = true
	return {"width": width, "height": height, "tileSize": 16, "walkable": walkable}


static func _snap_to_walkable(walkable: Dictionary, cell: Vector2i) -> Variant:
	if walkable.has(cell):
		return cell
	for r in range(1, 5):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var cand := Vector2i(cell.x + dx, cell.y + dy)
				if walkable.has(cand):
					return cand
	return null


static func find_next_waypoint_world(grid: Dictionary, from_pos: Vector2, to_pos: Vector2) -> Vector2:
	var walkable: Dictionary = grid.get("walkable", {})
	if walkable.is_empty():
		return to_pos
	var ts := int(grid.get("tileSize", 16))
	var start_raw := Vector2i(floori(from_pos.x / ts), floori(from_pos.y / ts))
	var goal_raw := Vector2i(floori(to_pos.x / ts), floori(to_pos.y / ts))
	var start_opt: Variant = _snap_to_walkable(walkable, start_raw)
	var goal_opt: Variant = _snap_to_walkable(walkable, goal_raw)
	if start_opt == null or goal_opt == null:
		return to_pos
	var start: Vector2i = start_opt
	var goal: Vector2i = goal_opt
	if start == goal:
		return to_pos

	var queue: Array[Vector2i] = [start]
	var head := 0
	var came_from: Dictionary = {start: start}
	var dirs := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	var found := false
	while head < queue.size():
		var cur := queue[head]
		head += 1
		if cur == goal:
			found = true
			break
		for d in dirs:
			var nxt: Vector2i = cur + d
			if walkable.has(nxt) and not came_from.has(nxt):
				came_from[nxt] = cur
				queue.append(nxt)
	if not found:
		return to_pos

	var step := goal
	while came_from.get(step, start) != start:
		step = came_from[step]
	return Vector2((float(step.x) + 0.5) * ts, (float(step.y) + 0.5) * ts)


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
