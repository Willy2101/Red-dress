extends SceneTree

var _passed := 0
var _failed := 0


func _initialize() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	_test_ghost_ai_rules()
	_test_map3_night_scene()
	_test_night_ui_polish_rules()
	print("GODOT_NIGHT_AND_AI_TESTS: %d passed, %d failed" % [_passed, _failed])
	await process_frame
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

	var brk_clue := (inst.get_node("Points/clue_note_breaker_order") as Marker2D).position
	_assert(brk_clue == Vector2(560, 384), "Map3Night clue_note_breaker_order aligned at (560, 384)")

	var m3n_src := FileAccess.get_file_as_string("res://scripts/maps/Map3Night.gd")
	_assert(m3n_src.contains("player_sprite.visible = false") and m3n_src.contains("player_sprite.visible = true"), "Map3Night hides and restores player_sprite when hiding in locker")
	_assert(m3n_src.contains("CutsceneDirector.play_night3_glass_break_live") and not m3n_src.contains("CHOANG!! — CỬA KÍNH VỠ TAN"), "Map3Night uses live glass-break cutscene without static modal")
	_assert(m3n_src.contains("pickup_chime") and m3n_src.contains("set_hiding_muffle"), "Map3Night wires pickup_chime and set_hiding_muffle")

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

	# TASK-012b: Verify build_walk_grid_from_layers auto-detects full 80x60 grid on live Map3Night.tscn
	var floor_layer := inst.get_node("FloorLayer") as TileMapLayer
	var blocking_layers: Array = [inst.get_node("WallsLayer"), inst.get_node("PropsLowLayer")]
	var live_grid := RedDressGhostAI.build_walk_grid_from_layers(floor_layer, blocking_layers)
	_assert(int(live_grid["width"]) == 80, "live Map3Night _walk_grid width == 80")
	_assert(int(live_grid["height"]) == 60, "live Map3Night _walk_grid height == 60")
	var live_walkable: Dictionary = live_grid["walkable"]
	for target_room in ["fabric_storage", "restroom_old_storage", "lobby_guard"]:
		var dest := (inst.get_node("Points/" + target_room) as Marker2D).position
		var dest_cell := Vector2i(floori(dest.x / 16.0), floori(dest.y / 16.0))
		var wp_live := RedDressGhostAI.find_next_waypoint_world(live_grid, start_pos, dest)
		var wp_live_cell := Vector2i(floori(wp_live.x / 16.0), floori(wp_live.y / 16.0))
		_assert(wp_live != dest and live_walkable.has(wp_live_cell), "live 80x60 BFS finds walkable step toward " + target_room + " (" + str(dest_cell) + ")")
	# Also confirm the open aisle floor inside fabric_storage (x > 60) is directly walkable in live_grid
	var fs_open := (inst.get_node("Points/audit_fabric_storage") as Marker2D).position
	var fs_open_cell := Vector2i(floori(fs_open.x / 16.0), floori(fs_open.y / 16.0))
	_assert(fs_open_cell.x > 60 and live_walkable.has(fs_open_cell), "live 80x60 grid includes open aisle in fabric_storage (" + str(fs_open_cell) + ")")
	inst.free()


func _collect_label_texts(node: Node, out: Array) -> void:
	if node is Label:
		out.append((node as Label).text)
	elif node is Button:
		out.append((node as Button).text)
	for child in node.get_children():
		_collect_label_texts(child, out)


func _test_night_ui_polish_rules() -> void:
	var nui_scene := load("res://scenes/ui/NightUI.tscn") as PackedScene
	var nui := nui_scene.instantiate()
	root.add_child(nui)

	# UI-02: HeartbeatVignette is ABOVE PuzzleOverlay and uses ShaderMaterial
	var puzzle_node: Node = nui.get_node("Root/PuzzleOverlay")
	var vignette_node: Node = nui.get_node("Root/HeartbeatVignette")
	_assert(vignette_node.get_index() > puzzle_node.get_index(), "HeartbeatVignette renders ABOVE PuzzleOverlay")
	_assert((vignette_node as ColorRect).material is ShaderMaterial, "HeartbeatVignette uses radial ShaderMaterial")

	# UI-14: LockerOverlay uses ShaderMaterial on layer 9 (under GameHUD)
	var locker_node := nui.get_node("LockerLayer/LockerOverlay") as ColorRect
	_assert(locker_node.material is ShaderMaterial, "LockerOverlay uses 2D slats ShaderMaterial")

	# TASK-009: Minimal bottom-left SurvivalBars (no PanelContainer box, no NightKeyBar)
	_assert(nui.get_node_or_null("Root/NightKeyBar") == null, "NightKeyBar removed for clean minimal HUD")
	_assert(nui.bars_box is VBoxContainer and nui.bars_box.anchor_left == 0.0 and nui.bars_box.anchor_bottom == 1.0, "SurvivalBars is a clean VBoxContainer anchored bottom-left")
	_assert(nui.sanity_bar.size.y <= 6.0 or nui.get_node("Root/SurvivalBars/SanityBorder").custom_minimum_size.y <= 8.0, "SanityBar is slim (4-5px inner height)")
	nui.update_survival_hud(80.0, 100.0, false, false, 0.0, false)
	_assert(nui.bars_box.visible and not nui.stamina_row.visible, "StaminaRow hidden when not sprinting/recovering")
	nui.update_survival_hud(75.0, 20.0, true, true, 0.4, true)
	_assert(nui.stamina_row.visible and nui.breath_label.visible, "StaminaRow & BreathLabel visible when sprinting/exhausted")

	# UI-04 & UI-09: EndingScroll & LINEAR texture filtering on high-res artwork
	_assert(nui.get_node_or_null("Root/EndingOverlay/Card/VBox/EndingScroll/EndingBody") != null, "EndingBody wrapped in EndingScroll")
	_assert(nui.flashback_image.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR, "FlashbackImage uses LINEAR filter")
	_assert(nui.fullscreen_jumpscare.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR, "FullscreenJumpscare uses LINEAR filter")

	# Prepare runtime with 3 fragments + Destiny Notebook
	var save := GameState.create_initial_save_slot()
	save["chapter"] = "map3_night3"
	save["dayProgress"]["tutorialChaseCompleted"] = true
	save["inventory"]["memoryFragmentsCollected"] = ["frag_1", "frag_2", "frag_3"]
	save["inventory"]["fragmentsAssembled"] = true
	save["inventory"]["hasDestinyNotebook"] = true
	var rt := GameState.create_night_runtime(save)
	nui.attach_runtime(rt)

	# UI-03: Notebook MUST NOT leak 112358 and fragment buttons use neutral A/B/C labels
	nui.open_fragment_assembly_or_notebook()
	var texts: Array = []
	_collect_label_texts(nui.panel_body, texts)
	var joined := "\n".join(PackedStringArray(texts))
	_assert(not joined.contains("112358"), "Night Tab NEVER leaks safe password 112358")
	_assert(joined.contains("1 ? ? 3 5 ?"), "Night Tab shows blurred safe hint 1 ? ? 3 5 ?")
	_assert(joined.contains("Mảnh A") and joined.contains("Mảnh B") and joined.contains("Mảnh C"), "Fragment board uses neutral Mảnh A/B/C labels")
	_assert(not nui.bars_box.visible, "SurvivalBars hidden while PuzzleOverlay is open (UI-12)")
	nui.close_active_panel()

	# UI-06 & UI-13: Combo lock persists partial digits on +/- and auto-opens breaker on 112
	nui.open_combo_lock()
	_assert(nui.panel_overlay.color.a <= 0.45 and nui.panel_card.size.x <= 320.0, "Real-time puzzle uses translucent ~0.42 backdrop & compact card exposing corridor")
	var row: Node = nui.panel_body.get_child(0)
	var col0_up := row.get_child(0).get_child(0) as Button
	var col1_up := row.get_child(1).get_child(0) as Button
	var col2_up := row.get_child(2).get_child(0) as Button
	col0_up.emit_signal("pressed")
	col1_up.emit_signal("pressed")
	col2_up.emit_signal("pressed")
	col2_up.emit_signal("pressed")
	_assert(rt["save"]["puzzles"]["comboLockDigits"] == [1, 1, 2], "Combo lock immediately persists partial digits to save on +/-")
	var confirm_btn := nui.panel_body.get_child(1) as Button
	confirm_btn.emit_signal("pressed")
	_assert(str(rt.get("activePuzzlePanel", "")) == "breaker", "Unlocking combo lock 112 auto-opens Breaker panel (UI-13)")

	# UI-09: Breaker progress strip displays III -> V -> VIII
	var b_texts: Array = []
	_collect_label_texts(nui.panel_body, b_texts)
	var b_joined := "\n".join(PackedStringArray(b_texts))
	_assert(b_joined.contains("III") and b_joined.contains("V") and b_joined.contains("VIII"), "Breaker panel displays live progress strip")
	nui.close_active_panel()

	# UI-13: ToBeContinueOverlay enforces 0.6s anti-skip cooldown
	nui._enter_to_be_continue("Về menu RED-DRESS")
	_assert(nui.tbc_overlay.visible and nui.tbc_skip_btn.disabled, "ToBeContinueOverlay starts with skip button locked during 0.6s cooldown")
	nui._on_tbc_skip_requested()
	_assert(nui.tbc_overlay.visible, "ToBeContinueOverlay ignores immediate skip press within 0.6s")
	nui._tbc_opened_msec -= 700
	nui._on_tbc_skip_requested()
	_assert(not nui.tbc_overlay.visible, "ToBeContinueOverlay allows skip after 0.6s cooldown")

	root.remove_child(nui)
	nui.free()
