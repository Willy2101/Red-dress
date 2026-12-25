extends Node2D

@onready var hud: CanvasLayer = $GameHUD
@onready var night_ui: CanvasLayer = $NightUI
@onready var player: CharacterBody2D = $Player
@onready var player_sprite: Sprite2D = $Player/Sprite2D
@onready var flashlight_light: PointLight2D = $Player/FlashlightCone
@onready var feet_light: PointLight2D = $Player/FeetGlow
@onready var ghost_body: CharacterBody2D = $Ghost
@onready var ghost_sprite: Sprite2D = $Ghost/Sprite2D
@onready var ghost_ray: RayCast2D = $Ghost/LineOfSight
@onready var points_node: Node2D = $Points
@onready var powered_lights: Node2D = $PoweredLights
@onready var fragment_markers: Node2D = $FragmentMarkers

var _runtime: Dictionary = {}
var _ghost: Dictionary = {}
var _facing_angle: float = -PI * 0.5
var _ghost_facing: float = PI * 0.5
var _tutorial_cutscene_played := false
var _tutorial_hide_elapsed := 0.0
var _ending_triggered := false
var _step_timer := 0.0
var _breath_timer := 0.0
var _heartbeat_timer := 0.0
var _room_boxes: Dictionary = {}
var _patrol_routes: Array = []
var _walk_grid: Dictionary = {}
var _anim_state: Dictionary = {"row": 0, "timer": 0.0}
var _ghost_anim_state: Dictionary = {"row": 0, "timer": 0.0}


func _ready() -> void:
	var gs := get_node("/root/GameSession")
	gs.active_save["chapter"] = "map3_night3"
	_runtime = GameState.create_night_runtime(gs.active_save, gs.qa_mode)
	_runtime["save"] = gs.active_save
	night_ui.attach_runtime(_runtime)
	night_ui.ending_action_selected.connect(_on_ending_action)

	_index_room_boxes_and_routes()
	_walk_grid = RedDressGhostAI.build_walk_grid_from_layers(
		get_node_or_null("FloorLayer") as TileMapLayer,
		[get_node_or_null("WallsLayer"), get_node_or_null("PropsLowLayer")]
	)
	var spawn := _get_point("spawn_sang_manager", Vector2(144, 608))
	player.position = spawn

	_ghost = RedDressGhostAI.create_ghost_runtime("sewing_hall")
	var is_manager_reload := String(gs.active_save.get("savePointId", "none")) == "save_checklist_manager"
	var ghost_spawn := _get_point("ghost_safe_reload_spawn", Vector2(504, 232)) if is_manager_reload else _get_point("sewing_hall", Vector2(480, 256))
	ghost_body.position = ghost_spawn
	if not bool(_runtime["save"]["dayProgress"]["tutorialChaseCompleted"]):
		ghost_body.visible = false
	else:
		_runtime["inTutorialChase"] = false
		_tutorial_cutscene_played = true

	_refresh_fragment_markers()
	_refresh_powered_lights()
	_refresh_hud()
	var se := get_node_or_null("/root/SoundEngine")
	if se != null:
		se.play_scene_stinger(true)
		se.start_rain()

	if not bool(_runtime["save"]["dayProgress"]["tutorialChaseCompleted"]):
		hud.start_dialogue([{
			"speaker": "Sang (Bật đèn pin)",
			"text": "Cúp điện thiệt rồi... Chú Bảy nói Phòng Điện ở cuối Hành lang Kính phía Tây Bắc. Mình ra kiểm tra thử coi sao.",
		}])


func _index_room_boxes_and_routes() -> void:
	var txt := FileAccess.get_file_as_string("res://assets/maps/map3_factory.tmj")
	var tmj: Dictionary = JSON.parse_string(txt)
	for layer in tmj.get("layers", []):
		if String(layer.get("type", "")) != "objectgroup":
			continue
		if String(layer.get("name", "")) == "zones":
			for obj in layer.get("objects", []):
				if String(obj.get("type", "")) == "room_zone":
					var rname := String(obj.get("name", ""))
					var is_lit := false
					for prop in obj.get("properties", []):
						if String(prop.get("name", "")) == "isPoweredLightZone":
							is_lit = bool(prop.get("value", false))
					_room_boxes[rname] = {
						"rect": Rect2(float(obj.get("x", 0)), float(obj.get("y", 0)), float(obj.get("width", 16)), float(obj.get("height", 16))),
						"isPoweredLightZone": is_lit,
					}
	_patrol_routes = [
		["sewing_hall", "fabric_storage", "owner_office", "glass_corridor"],
		["sewing_hall", "restroom_old_storage", "south_west_junction"],
		["glass_corridor", "sewing_hall", "south_west_junction"],
	]


func _get_point(point_name: String, fallback: Vector2 = Vector2.ZERO) -> Vector2:
	var m := points_node.get_node_or_null(point_name) as Marker2D
	if m != null:
		return m.position
	return fallback


func _near_point(point_name: String, radius: float = 42.0) -> bool:
	var m := points_node.get_node_or_null(point_name) as Marker2D
	if m == null:
		return false
	return player.position.distance_to(m.position) <= radius


func _detect_room_id(pos: Vector2) -> String:
	for rname in _room_boxes.keys():
		var rect: Rect2 = _room_boxes[rname]["rect"]
		if rect.has_point(pos):
			return String(rname)
	return String(_runtime["currentRoomId"])


func _is_player_in_powered_light() -> bool:
	if not bool(_runtime["save"]["puzzles"]["powerEnabled"]):
		return false
	var rid := _detect_room_id(player.position)
	if _room_boxes.has(rid):
		return bool(_room_boxes[rid]["isPoweredLightZone"])
	return false


func _has_wall_los() -> bool:
	if not ghost_body.visible or ghost_ray == null:
		return false
	ghost_ray.target_position = player.position - ghost_body.position
	ghost_ray.force_raycast_update()
	return not ghost_ray.is_colliding()


func _refresh_fragment_markers() -> void:
	var collected: Array = _runtime["save"]["inventory"]["memoryFragmentsCollected"]
	for fid in ["frag_1", "frag_2", "frag_3"]:
		var node := fragment_markers.get_node_or_null(fid)
		if node != null:
			node.visible = not collected.has(fid)


func _refresh_powered_lights() -> void:
	if powered_lights != null:
		powered_lights.visible = bool(_runtime["save"]["puzzles"]["powerEnabled"])


func _refresh_hud() -> void:
	var objectives: Array = []
	if not bool(_runtime["save"]["dayProgress"]["tutorialChaseCompleted"]):
		objectives.append("• CHẠY! (Giữ Shift) tới khúc cua và bấm [E] nấp vào tủ!" if _tutorial_cutscene_played else "• Đi dọc Hành lang Kính lên kiểm tra Phòng Điện (Tây Bắc)")
	else:
		if not bool(_runtime["save"]["puzzles"]["breakerSolved"]):
			objectives.append("• Cấp điện lại ở Phòng Điện (Khóa số & Cầu dao)")
		else:
			objectives.append("✓ Điện đã cấp — Cửa chính đã mở chốt (bấm Rời xưởng để thoát)")
		objectives.append("• Tìm đường thoát an toàn (Phòng Quản lý là Khu An Toàn để lưu)")
	hud.show_gameplay_hud("ĐÊM NGÀY 3 · SINH TỒN", objectives)


func _physics_process(delta: float) -> void:
	if _ending_triggered:
		return
	var gs := get_node_or_null("/root/GameSession")
	if gs != null and gs.has_method("is_transitioning") and gs.is_transitioning():
		player.velocity = Vector2.ZERO
		return
	var dt := minf(delta, 0.05)

	if Input.is_action_just_pressed("pause_menu"):
		var act := GameState.press_esc(_runtime)
		if act == "closed_puzzle" or act == "closed_tab":
			night_ui.close_active_panel()
		else:
			hud.handle_esc()
		return

	if Input.is_action_just_pressed("tab_menu"):
		if hud.is_blocking_input() or night_ui.is_ending_open():
			return
		if night_ui.is_panel_open() and bool(_runtime["isTabOpen"]):
			_runtime["isTabOpen"] = false
			night_ui.close_active_panel()
		elif not night_ui.is_panel_open():
			var res := GameState.press_tab(_runtime)
			if bool(res["opened"]):
				night_ui.open_fragment_assembly_or_notebook()
			elif res.has("noticeVi"):
				hud.show_toast(String(res["noticeVi"]))
		return

	if hud.is_dialogue_open():
		player.velocity = Vector2.ZERO
		if Input.is_action_just_pressed("interact"):
			hud.advance_dialogue()
		return

	if hud.is_blocking_input() or night_ui.is_ending_open():
		player.velocity = Vector2.ZERO
		return

	# Tab pauses ghost/world when not chased; Puzzle panels leave ghost moving in background!
	if bool(_runtime["isTabOpen"]):
		player.velocity = Vector2.ZERO
		return

	if Input.is_action_just_pressed("flashlight") and not night_ui.is_panel_open():
		GameState.toggle_flashlight(_runtime)
		var se_fl := get_node_or_null("/root/SoundEngine")
		if se_fl != null:
			se_fl.play_sfx("switch_click", 0.7)

	var move_dir := Vector2.ZERO if (bool(_runtime["isHiding"]) or night_ui.is_panel_open()) else Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var is_moving := move_dir.length() > 0.0
	var shift_held: bool = Input.is_action_pressed("sprint") and not night_ui.is_panel_open()
	var move_tick := GameState.tick_player_stamina(_runtime, is_moving, shift_held, dt)

	if is_moving:
		_facing_angle = move_dir.angle()
		player.velocity = move_dir.normalized() * float(move_tick["effectiveSpeedPxPerSec"])
		player.move_and_slide()
		_step_timer += dt
		if _step_timer >= (0.24 if bool(move_tick["isSprinting"]) else 0.36):
			_step_timer = 0.0
			var se_step := get_node_or_null("/root/SoundEngine")
			if se_step != null:
				se_step.play_footstep(bool(move_tick["isSprinting"]))
	else:
		player.velocity = Vector2.ZERO
	PlayerAnimator.update_sprite_walk(player_sprite, move_dir, bool(move_tick["isSprinting"]), dt, _anim_state)

	var se_amb := get_node_or_null("/root/SoundEngine")
	if se_amb != null:
		var win_dist := player.position.distance_to(_get_point("zone_tutorial_window_break", Vector2(240, 220)))
		se_amb.set_rain_intensity(clampf(1.0 - win_dist / 420.0, 0.15, 1.0))
		if bool(move_tick["playHeavyBreathing"]):
			_breath_timer += dt
			if _breath_timer >= 0.75:
				_breath_timer = 0.0
				se_amb.play_sfx("heavy_breath", 0.65)

	_update_flashlight_visuals()
	_refresh_powered_lights()

	var room_id := _detect_room_id(player.position)
	_runtime["currentRoomId"] = room_id
	if room_id == "manager_room":
		if not bool(_runtime["inSafeZone"]):
			var sz := GameState.enter_safe_zone(_runtime)
			if bool(sz["chaseCut"]):
				hud.show_toast("Đã vào Phòng Quản lý (Khu An Toàn) — cắt đuôi Ma áo đỏ!")
	else:
		if bool(_runtime["inSafeZone"]):
			GameState.leave_safe_zone(_runtime, room_id)

	# Broken Window tutorial trigger
	if not _tutorial_cutscene_played and not bool(_runtime["save"]["dayProgress"]["tutorialChaseCompleted"]) and _near_point("zone_tutorial_window_break", 44.0):
		_trigger_broken_window()
		return

	var dist_to_player := ghost_body.position.distance_to(player.position)
	var has_los := _has_wall_los()
	var to_player := (player.position - ghost_body.position).normalized()
	var in_cone := Vector2.from_angle(_ghost_facing).dot(to_player) >= 0.35

	var ghost_res := RedDressGhostAI.tick_ghost_ai(_ghost, _runtime, {
		"distanceToPlayerPx": dist_to_player if ghost_body.visible else 9999.0,
		"hasLineOfSight": has_los,
		"playerInVisionCone": in_cone,
		"playerInPoweredLight": _is_player_in_powered_light(),
		"playerIsSprinting": bool(move_tick["isSprinting"]),
		"playerRoomId": room_id,
		"dtSec": dt,
	})

	var sanity_res := GameState.tick_player_sanity(_runtime, String(ghost_res["state"]), dt)
	var hb := float(ghost_res["heartbeatIntensity"])
	if hb > 0.05:
		_heartbeat_timer += dt
		var hb_interval := lerpf(1.1, 0.35, hb)
		if _heartbeat_timer >= hb_interval:
			_heartbeat_timer = 0.0
			var se_hb := get_node_or_null("/root/SoundEngine")
			if se_hb != null:
				se_hb.play_sfx("heartbeat", hb * 0.9)
	night_ui.update_survival_hud(
		float(_runtime["sanity"]),
		float(_runtime["stamina"]),
		bool(move_tick["showStaminaBar"]),
		bool(move_tick["playHeavyBreathing"]),
		hb,
		bool(sanity_res["highlightSanityBar"])
	)

	if bool(ghost_res["caughtPlayer"]):
		_trigger_bad_ending("caught")
		return
	if bool(sanity_res["sanityZeroTriggered"]):
		_trigger_bad_ending("sanity_zero")
		return

	_update_ghost_movement(dt, ghost_res.get("herdingTargetRoomId", null))

	if not night_ui.is_panel_open():
		var action := _find_nearest_action()
		if action.is_empty():
			hud.set_prompt("")
		else:
			hud.set_prompt(String(action["promptVi"]))
			if Input.is_action_just_pressed("interact"):
				var cb: Callable = action["run"]
				cb.call()
	else:
		hud.set_prompt("")


func _update_flashlight_visuals() -> void:
	var is_lit := bool(_runtime["flashlightOn"]) and not bool(_runtime["isHiding"])
	if flashlight_light != null:
		flashlight_light.enabled = is_lit
		flashlight_light.rotation = _facing_angle
	if feet_light != null:
		feet_light.enabled = true
		if is_lit:
			feet_light.energy = 0.45
			feet_light.texture_scale = 0.85
		elif bool(_runtime["isHiding"]):
			feet_light.energy = 0.10
			feet_light.texture_scale = 0.35
		else:
			feet_light.energy = 0.16
			feet_light.texture_scale = 0.42


func _trigger_broken_window() -> void:
	_tutorial_cutscene_played = true
	player.velocity = Vector2.ZERO
	var se_win := get_node_or_null("/root/SoundEngine")
	if se_win != null:
		se_win.play_sfx("glass_shatter_scream", 0.9)
	var win_pt := _get_point("zone_tutorial_window_break", Vector2(240, 220))
	ghost_body.position = win_pt + Vector2(0, -34)
	ghost_body.visible = true

	var gs := get_node("/root/GameSession")
	hud.show_cutscene({
		"titleVi": "CHOANG!! — CỬA KÍNH VỠ TAN",
		"bodyVi": "Giữa cơn mưa giông và tia chớp, cửa kính Hành lang Kính vỡ tung! Một bóng người mặc áo đỏ tóc đen dài lao vào hành lang phía trước!",
		"buttonLabelVi": "CHẠY NGAY! [Shift]",
		"isJumpscare": false,
		"onDone": func() -> void:
			gs.save_manager.record_ending_and_cutscene("", "night3_window_break", gs.qa_mode)
			Endings.resolve_broken_window_cutscene_end(_runtime)
			_ghost["state"] = "chase"
			_refresh_hud()
			hud.show_toast("CHẠY! Giữ [Shift] chạy xuống khúc cua bên phải và nấp vào tủ!", 3.6)
	})


func _update_ghost_movement(dt: float, herding_room: Variant) -> void:
	if not ghost_body.visible:
		return
	var bal := BalanceConfig.load_balance()
	var g_state := String(_ghost["state"])
	var speed := float(bal["ghost"]["chaseSpeedPxPerSec"]) if g_state == "chase" else (0.0 if g_state == "hesitate" else float(bal["ghost"]["patrolSpeedPxPerSec"]))
	if speed <= 0.0:
		return

	var target := ghost_body.position
	if bool(_runtime["inTutorialChase"]):
		if bool(_runtime["isHiding"]):
			_tutorial_hide_elapsed += dt
			target = _get_point("south_west_junction", Vector2(256, 600))
		else:
			var locker := _get_point("hide_tutorial_locker", Vector2(256, 420))
			target = Vector2(player.position.x, minf(player.position.y - 28.0, locker.y))
	elif g_state == "chase":
		target = player.position
		if herding_room != null:
			var hr_pos := _get_point(String(herding_room), target)
			var away := player.position - hr_pos
			if away.length() > 40.0:
				target += away.normalized() * 24.0
	elif g_state == "search" and _ghost.get("lastSeenRoomId", null) != null:
		target = _get_point(String(_ghost["lastSeenRoomId"]), target)
	else:
		var route: Array = _patrol_routes[int(_ghost["routeIndex"]) % _patrol_routes.size()]
		var wp := String(route[int(_ghost["waypointIndex"]) % route.size()])
		target = _get_point(wp, target)
		if ghost_body.position.distance_to(target) < 18.0:
			_ghost["waypointIndex"] = int(_ghost["waypointIndex"]) + 1
			if int(_ghost["waypointIndex"]) >= route.size():
				_ghost["waypointIndex"] = 0
				_ghost["routeIndex"] = (int(_ghost["routeIndex"]) + 1) % _patrol_routes.size()

	var move_target := target
	if not bool(_runtime["inTutorialChase"]) and (not _has_wall_los() or ghost_body.position.distance_to(target) > 48.0):
		move_target = RedDressGhostAI.find_next_waypoint_world(_walk_grid, ghost_body.position, target)

	var delta_vec := move_target - ghost_body.position
	if delta_vec.length() > 2.0:
		_ghost_facing = delta_vec.angle()
		ghost_body.velocity = delta_vec.normalized() * speed
		ghost_body.move_and_slide()
		PlayerAnimator.update_sprite_walk(ghost_sprite, delta_vec, g_state == "chase", dt, _ghost_anim_state, false)
	else:
		PlayerAnimator.update_sprite_walk(ghost_sprite, Vector2.ZERO, false, dt, _ghost_anim_state, false)


func _add_action_candidate(candidates: Array, point_name: String, radius: float, prompt_vi: String, cb: Callable) -> void:
	var m := points_node.get_node_or_null(point_name) as Marker2D
	if m == null:
		return
	var dist := player.position.distance_to(m.position)
	if dist <= radius:
		candidates.append({"dist": dist, "promptVi": prompt_vi, "run": cb})


func _find_nearest_action() -> Dictionary:
	if bool(_runtime["isHiding"]):
		return {
			"promptVi": "[E] Bước ra khỏi chỗ nấp",
			"run": func() -> void:
				var passed := (not bool(_runtime["inTutorialChase"])) or (_tutorial_cutscene_played and _tutorial_hide_elapsed >= 2.0)
				var spotted_in_spot := _ghost.get("sawPlayerEnterHidingSpotId", null) != null
				GameState.exit_hiding_spot(_runtime, passed)
				player.visible = true
				if player_sprite != null:
					player_sprite.visible = true
				var se_exit := get_node_or_null("/root/SoundEngine")
				if se_exit != null:
					se_exit.play_door_creak()
				get_node("/root/GameSession").has_unsaved_changes = bool(_runtime["hasUnsavedChanges"])
				if not bool(_runtime["inTutorialChase"]):
					if not spotted_in_spot:
						_ghost["state"] = "patrol"
					_refresh_hud()
		}

	var candidates: Array = []

	for h_key in ["hide_tutorial_locker", "hide_sewing_table", "hide_storage_cabinet", "hide_office_cabinet", "hide_restroom_stall"]:
		var spot: String = String(h_key)
		_add_action_candidate(candidates, spot, 40.0, "[E] Nấp vào bên trong (đèn pin sẽ tự tắt)", func() -> void:
			var saw := ghost_body.visible and not bool(_runtime["inTutorialChase"]) and _has_wall_los() and ghost_body.position.distance_to(player.position) <= 168.0
			GameState.enter_hiding_spot(_runtime, spot)
			RedDressGhostAI.notify_ghost_player_entered_hiding(_ghost, spot, saw)
			player.visible = false
			if player_sprite != null:
				player_sprite.visible = false
			var se_hide := get_node_or_null("/root/SoundEngine")
			if se_hide != null:
				se_hide.play_door_creak()
		)

	for fid in ["frag_1", "frag_2", "frag_3"]:
		if not (_runtime["save"]["inventory"]["memoryFragmentsCollected"] as Array).has(fid):
			var f_id: String = String(fid)
			_add_action_candidate(candidates, "clue_" + f_id, 38.0, "[E] Nhặt mẩu giấy cũ", func() -> void:
				var res := Puzzles.pickup_memory_fragment(_runtime, f_id)
				if bool(res["ok"]):
					_refresh_fragment_markers()
					get_node("/root/GameSession").has_unsaved_changes = true
					hud.show_toast("Đã nhặt: " + String(res.get("toastVi", "Mảnh ký ức")))
			)

	_add_action_candidate(candidates, "clue_destiny_notebook", 40.0, "[E] Kiểm tra tủ đồ cũ của Cô Ba", func() -> void:
		var res := Puzzles.pickup_destiny_notebook(_runtime)
		if bool(res["ok"]):
			get_node("/root/GameSession").has_unsaved_changes = true
			hud.show_toast("Đã tìm thấy: Cuốn sổ định mệnh! (Mở Tab để đọc)")
		else:
			hud.show_toast(String(res["messageVi"]))
	)

	_add_action_candidate(candidates, "clue_note_power_code", 40.0, "[E] Đọc tờ hướng dẫn khóa điện ở Chốt Chú Bảy", func() -> void:
		hud.start_dialogue([{"speaker": "Tờ hướng dẫn vận hành điện", "text": "«Tủ cầu dao Phòng Điện khóa bằng mã 3 số quen thuộc ngày trực khẩn cấp: 1 – 1 – 2. Khi cúp điện, chốt điện Cửa chính tự khóa cho tới khi cấp nguồn lại.»"}])
	)

	_add_action_candidate(candidates, "clue_note_breaker_order", 46.0, "[E] Xem biển sơ đồ cầu dao Khu Máy may", func() -> void:
		hud.start_dialogue([{"speaker": "Biển sơ đồ điện xưởng may", "text": "«Thứ tự gạt cầu dao an toàn tránh chập cháy: cần III → cần V → cần VIII. Khi có điện, Phòng Chủ xưởng và các hành lang chính sẽ sáng.»"}])
	)

	if not bool(_runtime["save"]["puzzles"]["comboLockSolved"]):
		_add_action_candidate(candidates, "puzzle_combo_lock", 42.0, "[E] Mở Khóa số tủ điện", func() -> void: night_ui.open_combo_lock())

	var unlocked := bool(_runtime["save"]["puzzles"]["comboLockSolved"])
	_add_action_candidate(
		candidates,
		"puzzle_breaker",
		42.0,
		"[E] Thao tác Bảng Cầu dao / Công tắc điện" if unlocked else "[E] Mở Khóa số tủ điện trước khi gạt cầu dao",
		func() -> void:
			if unlocked:
				night_ui.open_breaker_panel()
			else:
				night_ui.open_combo_lock()
	)

	_add_action_candidate(candidates, "puzzle_safe", 50.0, "[E] Mở khóa Két điện tử Phòng Chủ xưởng", func() -> void: night_ui.open_safe_panel())

	_add_action_candidate(candidates, "save_checklist_manager", 44.0, "[E] Lưu giữa đêm qua Danh sách hàng hóa (Khu An Toàn)", func() -> void:
		_runtime["save"]["checkpointId"] = "night3_safe_room"
		_runtime["save"]["savePointId"] = "save_checklist_manager"
		hud.save_with_confirm_prompt(func(saved: bool) -> void:
			if saved:
				_runtime["hasUnsavedChanges"] = false
		)
	)

	if bool(_runtime["save"]["doors"]["mainDoorUnlocked"]):
		_add_action_candidate(candidates, "door_main", 46.0, "[E] Rời xưởng (qua Cửa chính)", func() -> void:
			var se_d := get_node_or_null("/root/SoundEngine")
			if se_d != null:
				se_d.play_door_creak()
			var check := Puzzles.can_leave_through_exit(_runtime, "main_door")
			if bool(check["ok"]):
				_trigger_escape_ending("main_door")
			else:
				hud.show_toast(String(check["messageVi"]))
		)
	else:
		_add_action_candidate(candidates, "door_main", 46.0, "[E] Thử mở Cửa chính", func() -> void:
			var se_d := get_node_or_null("/root/SoundEngine")
			if se_d != null:
				se_d.play_door_creak()
			hud.show_toast("Cửa chính đang bị chốt điện khóa chặt — cần kiểm tra Phòng Điện (Tây Bắc) để cấp điện lại!")
		)

	if bool(_runtime["save"]["doors"]["sideGateUnlocked"]):
		_add_action_candidate(candidates, "door_side_gate", 46.0, "[E] Rời xưởng (qua Cổng phụ)", func() -> void:
			var se_d2 := get_node_or_null("/root/SoundEngine")
			if se_d2 != null:
				se_d2.play_door_creak()
			var check := Puzzles.can_leave_through_exit(_runtime, "side_gate")
			if bool(check["ok"]):
				_trigger_escape_ending("side_gate")
			else:
				hud.show_toast(String(check["messageVi"]))
		)
	else:
		_add_action_candidate(
			candidates,
			"door_side_gate",
			46.0,
			"[E] Mở khóa Cổng phụ bằng Chìa khóa két" if bool(_runtime["save"]["inventory"]["hasSideGateKey"]) else "[E] Kiểm tra Cổng phụ",
			func() -> void:
				var se_d3 := get_node_or_null("/root/SoundEngine")
				if se_d3 != null:
					se_d3.play_door_creak()
				var res := Puzzles.unlock_side_gate(_runtime)
				hud.show_toast(String(res["messageVi"]))
		)

	if candidates.is_empty():
		return {}
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["dist"]) < float(b["dist"]))
	return candidates[0]


func _trigger_bad_ending(cause: String) -> void:
	if _ending_triggered:
		return
	_ending_triggered = true
	var se_end := get_node_or_null("/root/SoundEngine")
	if se_end != null:
		se_end.stop_rain()
		se_end.play_sfx("jumpscare_sting", 0.95)
	var gs := get_node("/root/GameSession")
	var outcome := Endings.evaluate_bad_ending(cause)
	gs.save_manager.record_ending_and_cutscene(String(outcome["endingId"]), "", gs.qa_mode)
	gs.endings_history = gs.save_manager.load_endings_history()
	night_ui.play_fullscreen_jumpscare_then_game_over(outcome)


func _trigger_escape_ending(exit_door: String) -> void:
	if _ending_triggered:
		return
	_ending_triggered = true
	var se_esc := get_node_or_null("/root/SoundEngine")
	if se_esc != null:
		se_esc.stop_rain()
	var gs := get_node("/root/GameSession")
	var outcome := Endings.evaluate_escape_ending(_runtime, exit_door)
	gs.save_manager.record_ending_and_cutscene(String(outcome["endingId"]), "", gs.qa_mode)
	gs.endings_history = gs.save_manager.load_endings_history()
	night_ui.show_ending_sequence(outcome)


func _on_ending_action(action_name: String) -> void:
	var gs := get_node("/root/GameSession")
	if action_name == "Quay lại trước đó" or action_name == "Quay về nơi đã lưu":
		if gs.qa_mode:
			gs.start_qa_stage("stage5_night3")
		elif not gs.continue_real_game():
			gs.go_to_scene("title")
	else:
		gs.go_to_scene("title")
