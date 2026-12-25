extends SceneTree

var _passed := 0
var _failed := 0


func _initialize() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	_test_appdata_dir()
	_test_updater_flow_and_recall()
	_test_title_menu_with_update_btn()
	print("GODOT_PLATFORM_UPDATER_TESTS: %d passed, %d failed" % [_passed, _failed])
	await process_frame
	await process_frame
	quit(0 if _failed == 0 else 1)


func _assert(cond: bool, name: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		push_error("PLATFORM/UPDATER TEST FAILED: " + name)


func _test_appdata_dir() -> void:
	var user_dir := OS.get_user_data_dir()
	_assert(user_dir.ends_with("RED-DRESS-2005"), "OS.get_user_data_dir() uses RED-DRESS-2005 (%s)" % user_dir)


func _test_updater_flow_and_recall() -> void:
	var sm := SaveManager.new("user://", true)
	var real_save := GameState.create_initial_save_slot()
	real_save["chapter"] = "map3_day3_afternoon"
	sm.save_real_slot(real_save, true, false)
	sm.record_ending_and_cutscene("thoat_than_trong_dem", "", false)

	_assert(UpdaterClient.compare_semver("0.1.1", "0.1.0") > 0, "0.1.1 > 0.1.0")
	_assert(UpdaterClient.compare_semver("0.2.0", "0.1.9") > 0, "0.2.0 > 0.1.9")

	# 1. Offline on first launch -> blocked_offline
	var d_off := UpdaterClient.evaluate_startup_update(sm, "0.1.0", {"isOnline": false})
	_assert(String(d_off["status"]) == "blocked_offline", "offline blocks first launch")

	# 2. Manifest error without sticky -> allow current
	var d_err := UpdaterClient.evaluate_startup_update(sm, "0.1.0", {"isOnline": true, "manifestResult": {"ok": false}})
	_assert(String(d_err["status"]) == "manifest_error_allow_current", "manifest error allows current when no sticky")

	# 3. Newer version available -> update_required + sets stickyRequiredVersion
	var d_req := UpdaterClient.evaluate_startup_update(sm, "0.1.0", {
		"isOnline": true,
		"manifestResult": {
			"ok": true,
			"rawManifest": {
				"latestVersion": "0.1.1",
				"allowedVersions": ["0.1.0", "0.1.1"],
				"recalledVersions": [],
				"downloadUrl": "https://github.com/Willy2101/Red-dress/releases/download/v0.1.1/app.zip",
				"sha256": "abc123",
			},
		},
	})
	_assert(String(d_req["status"]) == "update_required" and String(d_req["targetVersion"]) == "0.1.1", "update_required to 0.1.1")

	# 4. Going offline after update detected -> blocked_update_retry (sticky lock)
	var d_sticky := UpdaterClient.evaluate_startup_update(sm, "0.1.0", {"isOnline": false})
	_assert(String(d_sticky["status"]) == "blocked_update_retry", "stickyRequiredVersion blocks offline bypass")

	# 5. Recall rollback (0.1.1 recalled, 0.1.0 allowed & latest) -> clears sticky & allows enter
	var d_recall := UpdaterClient.evaluate_startup_update(sm, "0.1.0", {
		"isOnline": true,
		"manifestResult": {
			"ok": true,
			"rawManifest": {
				"latestVersion": "0.1.0",
				"allowedVersions": ["0.1.0"],
				"recalledVersions": ["0.1.1"],
				"downloadUrl": "https://github.com/Willy2101/Red-dress/releases/download/v0.1.0/app.zip",
				"sha256": "abc123",
			},
		},
	})
	_assert(String(d_recall["status"]) == "allow_enter_game", "recall rollback clears sticky and allows 0.1.0")

	# 6. Apply update outcome preserves save_slot.json and endings_history.json
	var d_done := UpdaterClient.apply_update_outcome(sm, "0.1.0", "0.1.1", true)
	_assert(String(d_done["status"]) == "allow_enter_game", "apply update succeeds")
	_assert(String(sm.load_real_save()["chapter"]) == "map3_day3_afternoon", "real save preserved after update")
	_assert((sm.load_endings_history()["unlockedEndings"] as Array).has("thoat_than_trong_dem"), "endings history preserved after update")


func _test_title_menu_with_update_btn() -> void:
	var packed := load("res://scenes/TitleMenu.tscn") as PackedScene
	_assert(packed != null, "load TitleMenu.tscn")
	if packed != null:
		var inst := packed.instantiate()
		root.add_child(inst)
		_assert(inst.get_node_or_null("Layout/MainPanel/ButtonColumn/UpdateBtn") != null, "TitleMenu has UpdateBtn")
		_assert(inst.get_node_or_null("SettingsModal") != null, "TitleMenu has shared SettingsModal")

		# UI-05: Updater dialog renders all action buttons from decision["buttonsVi"]
		var sm := SaveManager.new("user://", true)
		var d_off := UpdaterClient.evaluate_startup_update(sm, "0.1.0", {"isOnline": false})
		inst.render_updater_decision(d_off, "0.1.0")
		var btn_labels: Array = []
		for c in inst.modal_body.get_children():
			if c is Button:
				btn_labels.append((c as Button).text)
		_assert(btn_labels.has("Kiểm tra lại") and btn_labels.has("Thoát game"), "Updater offline renders Kiểm tra lại & Thoát game buttons")

		var d_err := UpdaterClient.evaluate_startup_update(sm, "0.1.0", {"isOnline": true, "manifestResult": {"ok": false}})
		inst.render_updater_decision(d_err, "0.1.0")
		btn_labels.clear()
		for c in inst.modal_body.get_children():
			if c is Button:
				btn_labels.append((c as Button).text)
		_assert(btn_labels.has("Chơi bản hiện tại") and btn_labels.has("Thử kiểm tra lại"), "Updater manifest error renders Chơi bản hiện tại & Thử kiểm tra lại")

		# UI-15: Endings list never exposes total ending count (/5)
		inst._on_endings_pressed()
		var end_texts: Array = []
		for c in inst.modal_body.get_children():
			if c is Label:
				end_texts.append((c as Label).text)
		_assert(not "\n".join(PackedStringArray(end_texts)).contains("/5"), "Endings list never leaks total count /5")
		root.remove_child(inst)
		inst.free()
