extends SceneTree

var _passed := 0
var _failed := 0


func _initialize() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	_verify_scene("res://scenes/TitleMenu.tscn", ["SettingsModal"])
	_verify_scene("res://scenes/ui/SettingsModal.tscn", [
		"Card/VBox/BodyScroll/Margin/Body/DisplayModeBtn",
		"Card/VBox/BodyScroll/Margin/Body/MasterRow/MasterSlider",
		"Card/VBox/BodyScroll/Margin/Body/MusicRow/MusicSlider",
		"Card/VBox/BodyScroll/Margin/Body/SfxRow/SfxSlider",
		"Card/VBox/FooterMargin/CloseBtn",
	])
	_verify_scene("res://scenes/ui/GameHUD.tscn", [
		"Root/TopRightHud/VBox/TopRightBody",
		"Root/DialoguePanel/VBox/DialogueScroll/DialogueText",
		"Root/ChoiceOverlay/Card/VBox/ChoiceScroll",
		"Root/TabOverlay/Card/VBox/FooterMargin/FooterRow/TabHintBtn",
		"Root/SettingsModal",
	])
	_verify_wasd_ui_input()
	_verify_game_hud_behaviors()
	_verify_scene("res://scenes/Map1Ptit.tscn", [
		"FloorLayer", "WallsLayer", "PropsLowLayer",
		"Points/spawn_sang", "Player", "Player/Sprite2D", "GameHUD",
	])
	_verify_scene("res://scenes/Map2Gate.tscn", [
		"FloorLayer", "WallsLayer", "PropsLowLayer",
		"Player", "NPCs/Tien", "NPCs/Owner", "Points/npc_owner", "GameHUD",
	])
	_verify_scene("res://scenes/Map3Day.tscn", [
		"FloorLayer", "WallsLayer", "PropsLowLayer", "PropsHighLayer",
		"Player",
		"NPCs/ChuBay", "NPCs/ChiTu", "NPCs/CoBa", "NPCs/SenLei", "NPCs/SuAn", "NPCs/WorkerGroup",
		"Points/spawn_sang_day1", "Points/spawn_sang_manager",
		"Points/audit_sewing_hall", "Points/audit_fabric_storage",
		"Points/save_checklist_manager", "Points/zone_eavesdrop_day2",
		"GameHUD",
	])
	_verify_task007_day_and_cutscenes()
	print("GODOT_DAY_SCENES_TESTS: %d passed, %d failed" % [_passed, _failed])
	await process_frame
	quit(0 if _failed == 0 else 1)


func _assert(cond: bool, name: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		push_error("SCENE TEST FAILED: " + name)


func _verify_scene(path: String, required_nodes: Array) -> void:
	var packed := load(path) as PackedScene
	_assert(packed != null, "load " + path)
	if packed == null:
		return
	var inst := packed.instantiate()
	_assert(inst != null, "instantiate " + path)
	if inst == null:
		return
	for node_path in required_nodes:
		_assert(inst.get_node_or_null(String(node_path)) != null, path + " has " + String(node_path))
	inst.free()


func _action_has_key(action_name: String, key_const: int) -> bool:
	for ev in InputMap.action_get_events(action_name):
		if ev is InputEventKey:
			var k := ev as InputEventKey
			if k.keycode == key_const or k.physical_keycode == key_const:
				return true
	return false


func _verify_wasd_ui_input() -> void:
	_assert(_action_has_key("ui_up", KEY_W) and _action_has_key("ui_up", KEY_UP), "ui_up binds W and UP")
	_assert(_action_has_key("ui_down", KEY_S) and _action_has_key("ui_down", KEY_DOWN), "ui_down binds S and DOWN")
	_assert(_action_has_key("ui_left", KEY_A) and _action_has_key("ui_left", KEY_LEFT), "ui_left binds A and LEFT")
	_assert(_action_has_key("ui_right", KEY_D) and _action_has_key("ui_right", KEY_RIGHT), "ui_right binds D and RIGHT")


func _verify_game_hud_behaviors() -> void:
	var hud_scene := load("res://scenes/ui/GameHUD.tscn") as PackedScene
	var hud := hud_scene.instantiate()
	root.add_child(hud)

	# UI-06: Day Tab includes Danh sách hàng hóa with checkmarks
	var save := GameState.create_initial_save_slot()
	save["chapter"] = "map3_day1"
	save["dayProgress"]["day1CheckedSewing"] = true
	var tab_txt: String = hud.build_day_tab_text(save)
	_assert(tab_txt.contains("DANH SÁCH HÀNG HÓA"), "day Tab shows Danh sách hàng hóa header")
	_assert(tab_txt.contains("✓ Kiểm kê Khu Máy may chính"), "day Tab reflects checked Day 1 sewing item")
	_assert(tab_txt.contains("○ Kiểm kê Kho Vải"), "day Tab reflects unchecked Day 1 storage item")

	# UI-12 & TASK-009: Top corner boxes stay hidden; left-edge Mission icon shows in play and hides under modals/dialogue
	hud.show_gameplay_hud("MAP 3 · NGÀY 1", ["○ Kiểm kê"])
	hud.set_prompt("[E] Kiểm kê")
	_assert(hud.prompt_pill.visible and not hud.header_panel.visible and not hud.top_right_panel.visible, "Top corner boxes stay hidden in minimal HUD")
	_assert(hud.mission_widget != null and hud.mission_widget.visible and not hud.mission_drawer.visible, "MissionWidget icon visible and drawer collapsed by default")
	hud.toggle_mission_drawer()
	_assert(hud.mission_drawer.visible, "MissionDrawer opens horizontally on toggle")
	hud.handle_esc()
	_assert(not hud.mission_drawer.visible and not hud.pause_overlay.visible, "Esc collapses MissionDrawer before opening Pause")
	hud.start_dialogue([{"speaker": "Sang", "text": "Xin chào!"}])
	_assert(not hud.prompt_pill.visible and not hud.mission_widget.visible, "PromptPill & MissionWidget hidden while DialoguePanel is open")
	hud.advance_dialogue()
	_assert(hud.prompt_pill.visible and hud.mission_widget.visible, "PromptPill & MissionWidget restored after dialogue closes")

	# UI-01 / UI-11: Esc closes ChoiceOverlay sub-dialog and restores PauseOverlay
	var reopened := [false]
	hud.show_choice_modal("GỢI Ý", "Nội dung", [{"labelVi": "Đã hiểu", "onPick": Callable()}], func() -> void: reopened[0] = true)
	_assert(not hud.header_panel.visible and not hud.top_right_panel.visible, "Top HUD hidden while ChoiceOverlay is open")
	hud.handle_esc()
	_assert(not hud.choice_overlay.visible and reopened[0], "Esc closes ChoiceOverlay and invokes return-to-pause callback")

	# UI-08: OverheadBubble styled with BubblePanel
	_assert(hud.bubble_panel.theme_type_variation == &"BubblePanel", "OverheadBubble uses BubblePanel light style")

	# TASK-007: Letterbox + imagePath cutscene
	_assert(hud.get_node_or_null("Root/CutsceneOverlay/LetterboxTop") != null, "GameHUD has LetterboxTop")
	_assert(hud.get_node_or_null("Root/CutsceneOverlay/LetterboxBottom") != null, "GameHUD has LetterboxBottom")
	hud.show_cutscene({
		"titleVi": "TEST LETTERBOX",
		"bodyVi": "Nội dung thử nghiệm",
		"imagePath": "res://assets/sprites/cutscene_bus_2005.png",
		"useLetterbox": true,
	})
	_assert(hud.cutscene_image.visible and hud.letterbox_top.visible and hud.letterbox_bottom.visible, "Letterbox and cutscene_image visible when useLetterbox=true")
	hud._finish_cutscene()
	_assert(not hud.letterbox_top.visible and not hud.letterbox_bottom.visible, "Letterbox hidden after cutscene finishes")

	root.remove_child(hud)
	hud.free()


func _verify_task007_day_and_cutscenes() -> void:
	# Map 1: CollisionObstacles & sharp '!' PhoneIndicator
	var m1 := (load("res://scenes/Map1Ptit.tscn") as PackedScene).instantiate()
	for req in [
		"CollisionObstacles/StageAndBackdrop",
		"CollisionObstacles/LeftChairs",
		"CollisionObstacles/RightChairs",
		"PhoneIndicator/ExclLabel",
	]:
		_assert(m1.get_node_or_null(String(req)) != null, "Map1Ptit has " + String(req))
	var excl := m1.get_node_or_null("PhoneIndicator/ExclLabel") as Label
	_assert(excl != null and excl.text == "!", "Map1Ptit PhoneIndicator shows sharp '!'")
	m1.free()

	# Map 2: CollisionObstacles matching gate & road shoulders
	var m2 := (load("res://scenes/Map2Gate.tscn") as PackedScene).instantiate()
	for req in [
		"CollisionObstacles/TopFactoryWall",
		"CollisionObstacles/LeftUpperShoulder",
		"CollisionObstacles/RightUpperShoulder",
	]:
		_assert(m2.get_node_or_null(String(req)) != null, "Map2Gate has " + String(req))
	m2.free()

	# Map 3 Day: clue_note_breaker_order moved to (560, 384) right in front of wall sign (80x60 map)
	var m3d := (load("res://scenes/Map3Day.tscn") as PackedScene).instantiate()
	var brk_pt := m3d.get_node_or_null("Points/clue_note_breaker_order") as Marker2D
	_assert(brk_pt != null and brk_pt.position == Vector2(560, 384), "Map3Day clue_note_breaker_order aligned at (560, 384)")
	m3d.free()

	# Map3Day.gd: no meta label '(Bảo vệ — Ngày 1 khỏe mạnh)' and uses transition_to_scene
	var m3d_src := FileAccess.get_file_as_string("res://scripts/maps/Map3Day.gd")
	_assert(not m3d_src.contains("Ngày 1 khỏe mạnh"), "Map3Day.gd removed meta label")
	_assert(not m3d_src.contains("reload_current_scene()"), "Map3Day.gd no longer calls reload_current_scene()")

	# Cutscene artwork & GameSession transition_to_scene
	_assert(ResourceLoader.exists("res://assets/sprites/cutscene_bus_2005.png"), "cutscene_bus_2005.png exists")
	_assert(ResourceLoader.exists("res://assets/sprites/cutscene_blackout_2005.png"), "cutscene_blackout_2005.png exists")
	_assert(FileAccess.file_exists("res://assets/sprites/PROVENANCE.md"), "sprites/PROVENANCE.md exists")
	var gs_src := FileAccess.get_file_as_string("res://scripts/core/GameSession.gd")
	_assert(gs_src.contains("func transition_to_scene(") and gs_src.contains("SceneTransitionLayer"), "GameSession has transition_to_scene and SceneTransitionLayer")

	# TASK-008: CutsceneDirector (<180 lines) & DayDialogues 3-day 4-NPC progression
	var cd_src := FileAccess.get_file_as_string("res://scripts/core/CutsceneDirector.gd")
	var cd_lines := cd_src.split("\n").size()
	_assert(cd_lines > 40 and cd_lines < 180, "CutsceneDirector.gd is concise (<180 lines)")
	_assert(cd_src.contains("play_chubay_flashback") and cd_src.contains("play_day2_eavesdrop_pan") and cd_src.contains("play_night3_glass_break_live"), "CutsceneDirector defines all 3 core cutscenes")
	for npc_id in ["npc_chi_tu", "npc_co_ba", "npc_sen_lei", "npc_su_an"]:
		var d1 := String(DayDialogues.get_npc_dialogue(npc_id, "map3_day1")[0]["text"])
		var d2 := String(DayDialogues.get_npc_dialogue(npc_id, "map3_day2")[0]["text"])
		var d3 := String(DayDialogues.get_npc_dialogue(npc_id, "map3_day3_afternoon")[0]["text"])
		_assert(d1 != d2 and d2 != d3 and d1 != d3, npc_id + " has 3 distinct dialogues across Day 1-3")
