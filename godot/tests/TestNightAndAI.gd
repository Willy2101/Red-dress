extends SceneTree

var _passed := 0
var _failed := 0


func _init() -> void:
	_test_ghost_ai_rules()
	_test_map3_night_scene()
	print("GODOT_NIGHT_AND_AI_TESTS: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _assert(cond: bool, name: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		push_error("NIGHT/AI TEST FAILED: " + name)


func _test_ghost_ai_rules() -> void:
	var save := GameState.create_initial_save_slot()
	save["chapter"] = "map3_night3"
	save["dayProgress"]["tutorialChaseCompleted"] = true
	var rt := GameState.create_night_runtime(save)
	rt["inSafeZone"] = false
	var g := RedDressGhostAI.create_ghost_runtime("sewing_hall")

	# 1. Dark vision range (96px) vs lit vision range (168px)
	rt["flashlightOn"] = false
	var r_dark := RedDressGhostAI.tick_ghost_ai(g, rt, {
		"distanceToPlayerPx": 130.0, "hasLineOfSight": true, "playerInVisionCone": true,
		"playerInPoweredLight": false, "playerIsSprinting": false, "playerRoomId": "sewing_hall", "dtSec": 0.1,
	})
	_assert(String(r_dark["state"]) == "patrol", "ghost cannot see at 130px in dark")

	rt["flashlightOn"] = true
	var r_hes := RedDressGhostAI.tick_ghost_ai(g, rt, {
		"distanceToPlayerPx": 130.0, "hasLineOfSight": true, "playerInVisionCone": true,
		"playerInPoweredLight": false, "playerIsSprinting": false, "playerRoomId": "sewing_hall", "dtSec": 0.1,
	})
	_assert(String(r_hes["state"]) == "hesitate", "ghost hesitates first when spotting player with flashlight")

	# Finish hesitation -> chase + subtle herding toward frag_1 (sewing_hall)
	var r_chase := RedDressGhostAI.tick_ghost_ai(g, rt, {
		"distanceToPlayerPx": 130.0, "hasLineOfSight": true, "playerInVisionCone": true,
		"playerInPoweredLight": false, "playerIsSprinting": false, "playerRoomId": "sewing_hall", "dtSec": 1.0,
	})
	_assert(String(r_chase["state"]) == "chase" and bool(rt["isBeingChased"]), "ghost enters chase after hesitation")
	_assert(String(r_chase["herdingTargetRoomId"]) == "sewing_hall", "subtle herding points to frag_1 room")

	# 2. Safe zone breaks chase immediately
	GameState.enter_safe_zone(rt)
	var r_safe := RedDressGhostAI.tick_ghost_ai(g, rt, {
		"distanceToPlayerPx": 20.0, "hasLineOfSight": true, "playerInVisionCone": true,
		"playerInPoweredLight": false, "playerIsSprinting": false, "playerRoomId": "manager_room", "dtSec": 0.1,
	})
	_assert(String(r_safe["state"]) == "patrol" and not bool(r_safe["caughtPlayer"]), "safe zone breaks chase")

	# 3. Hiding out of sight protects player even at close distance
	GameState.leave_safe_zone(rt, "glass_corridor")
	GameState.enter_hiding_spot(rt, "hide_sewing_table")
	RedDressGhostAI.notify_ghost_player_entered_hiding(g, "hide_sewing_table", false)
	var r_hide := RedDressGhostAI.tick_ghost_ai(g, rt, {
		"distanceToPlayerPx": 10.0, "hasLineOfSight": true, "playerInVisionCone": true,
		"playerInPoweredLight": false, "playerIsSprinting": false, "playerRoomId": "sewing_hall", "dtSec": 0.1,
	})
	_assert(not bool(r_hide["caughtPlayer"]), "hiding out of sight protects player")

	# 4. Tab pauses ghost when not chased
	GameState.exit_hiding_spot(rt, true)
	rt["isBeingChased"] = false
	var tab_res := GameState.press_tab(rt)
	_assert(bool(tab_res["opened"]) and bool(tab_res["ghostShouldPause"]), "Tab opens and requests ghost pause")
	var r_pause := RedDressGhostAI.tick_ghost_ai(g, rt, {
		"distanceToPlayerPx": 50.0, "hasLineOfSight": true, "playerInVisionCone": true,
		"playerInPoweredLight": false, "playerIsSprinting": false, "playerRoomId": "sewing_hall", "dtSec": 0.1,
	})
	_assert(String(r_pause["state"]) == "paused", "ghost pauses when Tab is open")


func _test_map3_night_scene() -> void:
	var packed := load("res://scenes/Map3Night.tscn") as PackedScene
	_assert(packed != null, "load Map3Night.tscn")
	if packed == null:
		return
	var inst := packed.instantiate()
	_assert(inst != null, "instantiate Map3Night.tscn")
	for req in [
		"NightDarkness", "Player", "Player/FlashlightCone", "Player/FeetGlow",
		"Ghost", "Ghost/CollisionShape2D", "Ghost/LineOfSight", "PoweredLights", "FragmentMarkers",
		"GameHUD", "NightUI",
		"NightUI/Root/PuzzleOverlay/Card/VBox/BodyScroll/Body",
		"NightUI/Root/PuzzleOverlay/Card/VBox/FooterRow/HintBtn",
		"NightUI/Root/EndingOverlay/Card/VBox/FlashbackImage",
		"NightUI/Root/ToBeContinueOverlay/CenterBox/TbcTitle",
		"GameHUD/Root/TabOverlay/Card/VBox/TabScroll/TabBody",
		"GameHUD/Root/PauseOverlay/Card/VBox/HintBtn",
		"GameHUD/Root/PauseOverlay/Card/VBox/KeysBtn",
		"GameHUD/Root/PauseOverlay/Card/VBox/SettingsBtn",
		"Points/zone_tutorial_window_break", "Points/hide_tutorial_locker",
		"Points/puzzle_combo_lock", "Points/puzzle_breaker", "Points/puzzle_safe",
		"Points/clue_frag_1", "Points/clue_frag_2", "Points/clue_frag_3",
		"Points/clue_destiny_notebook", "Points/door_main", "Points/door_side_gate",
	]:
		_assert(inst.get_node_or_null(String(req)) != null, "Map3Night has " + String(req))

	var frag1 := (inst.get_node("Points/clue_frag_1") as Marker2D).position
	var hide_tbl := (inst.get_node("Points/hide_sewing_table") as Marker2D).position
	_assert(frag1.distance_to(hide_tbl) >= 48.0, "clue_frag_1 separated from hide_sewing_table (>= 48px)")

	var tmj := JSON.parse_string(FileAccess.get_file_as_string("res://assets/maps/map3_factory.tmj")) as Dictionary
	var grid := RedDressGhostAI.build_walk_grid_from_tmj(tmj)
	var walkable: Dictionary = grid["walkable"]
	_assert(walkable.size() > 300, "walkable grid built from tmj")
	var start_pos := (inst.get_node("Points/sewing_hall") as Marker2D).position
	for dest_name in ["lobby_guard", "fabric_storage", "electrical_room", "owner_office", "restroom_old_storage", "glass_corridor"]:
		var dest_pos := (inst.get_node("Points/" + dest_name) as Marker2D).position
		var wp := RedDressGhostAI.find_next_waypoint_world(grid, start_pos, dest_pos)
		var wp_cell := Vector2i(floori(wp.x / 16.0), floori(wp.y / 16.0))
		_assert(walkable.has(wp_cell), "ghost BFS next tile is walkable toward " + dest_name)
	inst.free()
