extends SceneTree

var _passed := 0
var _failed := 0


func _init() -> void:
	_run_all()
	print("GODOT_CORE_TESTS: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _assert(cond: bool, name: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		push_error("TEST FAILED: " + name)


func _run_all() -> void:
	_test_balance_config()
	_test_save_manager_isolation()
	_test_puzzles_and_fragments()
	_test_endings_and_adr_rules()
	_test_survival_and_tutorial_protection()
	_test_qa_jump_stages()


func _test_balance_config() -> void:
	var bal := BalanceConfig.load_balance()
	_assert(bal["puzzles"]["comboLockCode"] == [1, 1, 2], "comboLockCode is [1, 1, 2]")
	_assert(bal["puzzles"]["breakerOrder"] == ["III", "V", "VIII"], "breakerOrder is III -> V -> VIII")
	_assert(String(bal["puzzles"]["safeCode"]) == "112358", "safeCode is 112358")


func _test_save_manager_isolation() -> void:
	var sm := SaveManager.new("user://", true)
	var real_save := GameState.create_initial_save_slot("2026-12-07T00:00:00Z")
	real_save["chapter"] = "map3_day3_afternoon"
	real_save["savePointId"] = "save_checklist_manager"

	var r1 := sm.save_real_slot(real_save, false, false)
	_assert(bool(r1["saved"]), "first real save succeeds")

	var overwrite_blocked := sm.save_real_slot(real_save, false, false)
	_assert(not bool(overwrite_blocked["saved"]), "real save requires overwrite confirmation")

	var qa_save := QAJump.build_qa_stage_save("stage5_night3")
	var r_qa := sm.save_real_slot(qa_save, false, true)
	_assert(bool(r_qa["saved"]), "QA save writes to qa_temp_slot")
	_assert(String(sm.load_real_save()["chapter"]) == "map3_day3_afternoon", "QA save does not overwrite real save")
	_assert(String(sm.load_qa_temp_slot()["chapter"]) == "map3_night3", "QA temp slot stores stage5_night3")

	var rec_qa := sm.record_ending_and_cutscene("chan_tuong_2", "broken_window", true)
	_assert(not bool(rec_qa["recorded"]), "QA mode never records real endings history")
	_assert((sm.load_endings_history()["unlockedEndings"] as Array).is_empty(), "endings history stays empty after QA run")

	var rec_real := sm.record_ending_and_cutscene("thoat_than_trong_dem", "broken_window", false)
	_assert(bool(rec_real["recorded"]), "real run records ending and cutscene")
	_assert(Endings.get_visible_ending_names(sm.load_endings_history()) == ["Thoát thân trong đêm"], "visible endings only show unlocked names")


func _test_puzzles_and_fragments() -> void:
	var save := GameState.create_initial_save_slot()
	save["chapter"] = "map3_night3"
	var rt := GameState.create_night_runtime(save)
	rt["inTutorialChase"] = false

	_assert(not bool(Puzzles.pickup_destiny_notebook(rt)["ok"]), "notebook blocked before fragment assembly")
	_assert(bool(Puzzles.pickup_memory_fragment(rt, "frag_1")["ok"]), "pickup frag_1")
	_assert(bool(Puzzles.pickup_memory_fragment(rt, "frag_2")["ok"]), "pickup frag_2")
	_assert(bool(Puzzles.pickup_memory_fragment(rt, "frag_3")["ok"]), "pickup frag_3")

	rt["isBeingChased"] = true
	_assert(not bool(Puzzles.can_open_fragment_assembly(rt)["ok"]), "assembly blocked while chased")
	rt["isBeingChased"] = false

	Puzzles.place_fragment_in_slot(rt, 0, "frag_2")
	Puzzles.place_fragment_in_slot(rt, 1, "frag_1")
	Puzzles.place_fragment_in_slot(rt, 0, "frag_1") # swaps frag_1 and frag_2
	var solved := Puzzles.place_fragment_in_slot(rt, 2, "frag_3")
	_assert(bool(solved["ok"]) and bool(rt["save"]["inventory"]["fragmentsAssembled"]), "3 fragments assembled after swap")
	_assert(bool(Puzzles.pickup_destiny_notebook(rt)["ok"]), "notebook obtained after assembly")

	_assert(not bool(Puzzles.set_combo_lock_digits(rt, [7, 0, 5])["ok"]), "705 rejected")
	_assert(rt["save"]["puzzles"]["comboLockDigits"] == [7, 0, 5], "digits preserved on failure")
	_assert(bool(Puzzles.set_combo_lock_digits(rt, [1, 1, 2])["ok"]), "112 unlocks combo lock")

	_assert(bool(Puzzles.pull_breaker_switch(rt, "III")["ok"]), "breaker step III")
	_assert(not bool(Puzzles.pull_breaker_switch(rt, "II")["ok"]), "wrong lever II rejected")
	_assert(rt["save"]["puzzles"]["breakerStepsDone"] == ["III"], "correct step III preserved after wrong lever")
	_assert(bool(Puzzles.pull_breaker_switch(rt, "V")["ok"]), "breaker step V")
	_assert(bool(Puzzles.pull_breaker_switch(rt, "VIII")["ok"]), "breaker step VIII solves power & main door")

	_assert(bool(Puzzles.toggle_factory_power(rt)["ok"]) and not bool(rt["save"]["puzzles"]["powerEnabled"]), "power can toggle off")
	_assert(bool(rt["save"]["puzzles"]["breakerSolved"]), "toggling power off keeps breaker solved")
	_assert(not bool(Puzzles.inspect_or_unlock_safe(rt, "112358")["ok"]), "safe blocked when power is off")

	Puzzles.toggle_factory_power(rt)
	_assert(bool(Puzzles.inspect_or_unlock_safe(rt, "112358")["ok"]), "safe unlocks with power + notebook + 112358")
	_assert(bool(Puzzles.unlock_side_gate(rt)["ok"]), "side gate unlocks with key + notebook + 3 fragments")


func _test_endings_and_adr_rules() -> void:
	var bad := Endings.evaluate_bad_ending("caught")
	_assert(bad["buttonsVi"] == ["Trở về menu chính", "Quay lại trước đó"], "bad ending has exact 2 buttons")

	var save := GameState.create_initial_save_slot()
	save["chapter"] = "map3_night3"
	var rt := GameState.create_night_runtime(save)
	rt["save"]["doors"]["mainDoorUnlocked"] = true
	_assert(String(Endings.evaluate_escape_ending(rt, "main_door")["endingId"]) == "thoat_than_trong_dem", "0 frags -> thoat_than_trong_dem")

	rt["save"]["inventory"]["memoryFragmentsCollected"] = ["frag_1", "frag_2"]
	var ho_so := Endings.evaluate_escape_ending(rt, "main_door")
	_assert(String(ho_so["endingId"]) == "ho_so_dang_do" and String(ho_so["displayTitleVi"]) == "Hồ sơ dang dở", "1-2 frags -> Hồ sơ dang dở")

	rt["save"]["inventory"]["memoryFragmentsCollected"] = ["frag_1", "frag_2", "frag_3"]
	rt["save"]["inventory"]["fragmentsAssembled"] = true
	rt["save"]["inventory"]["hasDestinyNotebook"] = true
	var ct1 := Endings.evaluate_escape_ending(rt, "main_door")
	_assert(String(ct1["endingId"]) == "chan_tuong_1" and not bool(ct1["show2002WitnessFlashback"]) and bool(ct1["showToBeContinueScreen"]), "Chân tướng 1 has NO 2002 flashback and shows to be continue")

	rt["save"]["inventory"]["hasSideGateKey"] = true
	rt["save"]["doors"]["sideGateUnlocked"] = true
	var ct2 := Endings.evaluate_escape_ending(rt, "side_gate")
	_assert(String(ct2["endingId"]) == "chan_tuong_2" and bool(ct2["show2002WitnessFlashback"]) and bool(ct2["showToBeContinueScreen"]), "Chân tướng 2 shows 2002 flashback and to be continue")


func _test_survival_and_tutorial_protection() -> void:
	var save := GameState.create_initial_save_slot()
	save["chapter"] = "map3_night3"
	var rt := GameState.create_night_runtime(save)

	# Tutorial chase sanity protection & cutscene skip safety
	var cut := Endings.resolve_broken_window_cutscene_end(rt)
	_assert(bool(cut["enterTutorialChase"]), "skipped cutscene still enters tutorial chase")
	var san_tut := GameState.tick_player_sanity(rt, "chase", 5.0)
	_assert(not bool(san_tut["sanityZeroTriggered"]) and float(rt["sanity"]) == 100.0, "sanity protected in tutorial chase")

	GameState.enter_hiding_spot(rt, "hide_tutorial_locker")
	_assert(not bool(rt["flashlightOn"]), "flashlight turns off on hide")
	_assert(bool(GameState.exit_hiding_spot(rt, false)["allowed"]) and bool(rt["inTutorialChase"]), "allows free exit anytime while keeping tutorial active if ghost has not passed")
	GameState.enter_hiding_spot(rt, "hide_tutorial_locker")
	_assert(bool(GameState.exit_hiding_spot(rt, true)["allowed"]) and not bool(rt["inTutorialChase"]), "allows exit after ghost passes and completes tutorial")

	# Real chase sanity drain & Esc priority
	var san_real := GameState.tick_player_sanity(rt, "chase", 2.0)
	_assert(float(rt["sanity"]) < 100.0 and bool(san_real["highlightSanityBar"]), "real chase drains sanity")

	rt["activePuzzlePanel"] = "combo_lock"
	rt["isTabOpen"] = true
	_assert(GameState.press_esc(rt) == "closed_puzzle", "Esc closes puzzle first")
	_assert(GameState.press_esc(rt) == "closed_tab", "Esc closes Tab second")
	_assert(GameState.press_esc(rt) == "open_pause_menu", "Esc opens pause menu third")


func _test_qa_jump_stages() -> void:
	_assert(QAJump.QA_STAGES.size() == 5, "QA jump has 5 stages")
	var s5 := QAJump.build_qa_stage_save("stage5_night3")
	_assert(String(s5["chapter"]) == "map3_night3" and String(s5["savePointId"]) == "save_checklist_manager", "stage5_night3 starts at manager room pre-outage")

	var day_save := GameState.create_initial_save_slot()
	for ch in ["map1_ptit", "map2_bus_gate", "map3_day1", "map3_day2", "map3_day3_afternoon"]:
		day_save["chapter"] = ch
		_assert(GameState.get_day_hint_vi(day_save).length() > 10, "day hint available for " + String(ch))
	day_save["chapter"] = "map3_day2"
	day_save["dayProgress"]["day2MetChuBay"] = true
	day_save["dayProgress"]["day2Eavesdropped"] = true
	_assert(GameState.get_day_hint_vi(day_save).contains("Ngày 3"), "day 2 post-eavesdrop hint guides to Day 3")
