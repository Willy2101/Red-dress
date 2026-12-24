extends Control

@onready var continue_btn: Button = $Layout/MainPanel/ButtonColumn/ContinueBtn
@onready var new_game_btn: Button = $Layout/MainPanel/ButtonColumn/NewGameBtn
@onready var endings_btn: Button = $Layout/MainPanel/ButtonColumn/EndingsBtn
@onready var settings_btn: Button = $Layout/MainPanel/ButtonColumn/SettingsBtn
@onready var keys_btn: Button = $Layout/MainPanel/ButtonColumn/KeysBtn
@onready var update_btn: Button = $Layout/MainPanel/ButtonColumn/UpdateBtn
@onready var qa_btn: Button = $Layout/MainPanel/ButtonColumn/QaBtn
@onready var modal_overlay: ColorRect = $ModalOverlay
@onready var modal_title: Label = $ModalOverlay/ModalCard/VBox/ModalTitle
@onready var modal_body: VBoxContainer = $ModalOverlay/ModalCard/VBox/ModalScroll/ModalBody
@onready var modal_close_btn: Button = $ModalOverlay/ModalCard/VBox/ModalCloseBtn
@onready var ghost_sprite: TextureRect = $GhostSilhouette


func _ready() -> void:
	modal_overlay.visible = false
	continue_btn.disabled = not get_node("/root/GameSession").has_real_save()
	continue_btn.pressed.connect(_on_continue_pressed)
	new_game_btn.pressed.connect(_on_new_game_pressed)
	endings_btn.pressed.connect(_on_endings_pressed)
	settings_btn.pressed.connect(_on_settings_pressed)
	if keys_btn != null:
		keys_btn.pressed.connect(_on_keys_pressed)
	if update_btn != null:
		update_btn.pressed.connect(_on_update_check_pressed)
	if qa_btn != null:
		qa_btn.visible = OS.is_debug_build() or OS.get_environment("RED_DRESS_ENABLE_QA") == "1"
		qa_btn.pressed.connect(_on_qa_pressed)
	modal_close_btn.pressed.connect(_close_modal)
	_focus_primary_menu_button()

	if ghost_sprite != null:
		var tw := create_tween().set_loops()
		tw.tween_property(ghost_sprite, "modulate:a", 0.28, 2.2).set_trans(Tween.TRANS_SINE)
		tw.tween_property(ghost_sprite, "modulate:a", 0.14, 2.2).set_trans(Tween.TRANS_SINE)
	var se := get_node_or_null("/root/SoundEngine")
	if se != null:
		se.start_title_bgm()


func _on_continue_pressed() -> void:
	var se := get_node_or_null("/root/SoundEngine")
	if se != null:
		se.fade_out_bgm()
	get_node("/root/GameSession").continue_real_game()


func _on_new_game_pressed() -> void:
	var se := get_node_or_null("/root/SoundEngine")
	if se != null:
		se.fade_out_bgm()
	get_node("/root/GameSession").start_new_game()


func _focus_primary_menu_button() -> void:
	if continue_btn != null and not continue_btn.disabled:
		continue_btn.grab_focus()
	elif new_game_btn != null:
		new_game_btn.grab_focus()


func _close_modal() -> void:
	modal_overlay.visible = false
	_focus_primary_menu_button()


func _unhandled_input(event: InputEvent) -> void:
	if modal_overlay.visible and event.is_action_pressed("pause_menu"):
		_close_modal()
		get_viewport().set_input_as_handled()


func _make_label(text_vi: String, font_sz: int = 8) -> Label:
	var lbl := Label.new()
	lbl.text = text_vi
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_font_size_override("font_size", font_sz)
	return lbl


func _make_button(text_vi: String, font_sz: int = 8) -> Button:
	var btn := Button.new()
	btn.text = text_vi
	btn.add_theme_font_size_override("font_size", font_sz)
	return btn


func _clear_modal_body() -> void:
	for child in modal_body.get_children():
		child.queue_free()


func _on_endings_pressed() -> void:
	_clear_modal_body()
	modal_title.text = "DANH SÁCH KẾT THÚC ĐÃ MỞ"
	var unlocked := Endings.get_visible_ending_names(get_node("/root/GameSession").endings_history)
	if unlocked.is_empty():
		modal_body.add_child(_make_label("Chưa có kết thúc nào được mở khóa."))
	else:
		for title in unlocked:
			modal_body.add_child(_make_label("• " + String(title)))
	modal_overlay.visible = true
	modal_close_btn.grab_focus()


func _on_keys_pressed() -> void:
	_clear_modal_body()
	modal_title.text = "BẢNG TRA PHÍM (CHƠI 100% BÀN PHÍM)"
	for line in [
		"• WASD / Phím mũi tên: Di chuyển & chọn nút",
		"• Giữ Shift: Chạy nhanh (tốn sức chạy ban đêm)",
		"• E / Space: Nghe máy, nói chuyện, nhặt đồ, nấp, mở đố",
		"• F: Bật / tắt đèn pin",
		"• Tab: Mở Danh sách hàng hóa, Sổ tay & Ghép 3 mảnh",
		"• Esc: Đóng bảng đố / Mở menu Tạm dừng",
		"• 0–9 / Backspace / Enter: Nhập mã Két điện tử",
	]:
		modal_body.add_child(_make_label(line))
	modal_overlay.visible = true
	modal_close_btn.grab_focus()


func _on_settings_pressed() -> void:
	_clear_modal_body()
	modal_title.text = "CÀI ĐẶT"
	var gs := get_node("/root/GameSession")
	var s: Dictionary = gs.settings

	var is_full := String(s.get("displayMode", "fullscreen")) == "fullscreen"
	var mode_btn := _make_button("Chế độ màn hình: Toàn màn hình" if is_full else "Chế độ màn hình: Cửa sổ")
	mode_btn.pressed.connect(func() -> void:
		var now_full := String(gs.settings.get("displayMode", "fullscreen")) == "fullscreen"
		gs.settings["displayMode"] = "windowed" if now_full else "fullscreen"
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if now_full else DisplayServer.WINDOW_MODE_FULLSCREEN)
		gs.save_manager.save_settings(gs.settings)
		_on_settings_pressed()
	)
	modal_body.add_child(mode_btn)

	if not s.has("volume") or typeof(s["volume"]) != TYPE_DICTIONARY:
		s["volume"] = {"master": 0.8, "music": 0.7, "sfx": 0.85}
	var vol: Dictionary = s["volume"]
	for ch in [
		{"key": "master", "label": "Âm lượng tổng", "def": 0.8},
		{"key": "music", "label": "Âm lượng nhạc", "def": 0.7},
		{"key": "sfx", "label": "Âm lượng hiệu ứng", "def": 0.85},
	]:
		var key := String(ch["key"])
		var label_prefix := String(ch["label"])
		var cur := float(vol.get(key, float(ch["def"])))
		var vol_lbl := _make_label("%s: %d%%" % [label_prefix, int(round(cur * 100.0))])
		modal_body.add_child(vol_lbl)

		var slider := HSlider.new()
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.05
		slider.value = cur
		slider.value_changed.connect(func(v: float) -> void:
			gs.settings["volume"][key] = v
			vol_lbl.text = "%s: %d%%" % [label_prefix, int(round(v * 100.0))]
			gs.save_manager.save_settings(gs.settings)
			var se := get_node_or_null("/root/SoundEngine")
			if se != null:
				se.refresh_bgm_volume()
		)
		modal_body.add_child(slider)

	modal_overlay.visible = true
	mode_btn.grab_focus()


func _on_update_check_pressed() -> void:
	_clear_body_and_show_update_status()


func _clear_body_and_show_update_status() -> void:
	_clear_modal_body()
	var ver := String(ProjectSettings.get_setting("application/config/version", "0.1.0"))
	modal_title.text = "KIỂM TRA CẬP NHẬT (v%s)" % ver
	var info := _make_label("Thư mục lưu cục bộ:\n%s\n\nĐang kiểm tra release-manifest.json..." % OS.get_user_data_dir())
	modal_body.add_child(info)
	modal_overlay.visible = true
	modal_close_btn.grab_focus()

	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(func(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
		http.queue_free()
		var gs := get_node("/root/GameSession")
		var decision: Dictionary
		if result != HTTPRequest.RESULT_SUCCESS or response_code < 200 or response_code >= 300:
			decision = UpdaterClient.evaluate_startup_update(gs.save_manager, ver, {"isOnline": false})
		else:
			var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
			decision = UpdaterClient.evaluate_startup_update(gs.save_manager, ver, {
				"isOnline": true,
				"manifestResult": {"ok": parsed != null, "rawManifest": parsed},
			})
		info.text = "Phiên bản đang cài: v%s\nThư mục lưu: %s\n\n%s" % [ver, OS.get_user_data_dir(), String(decision.get("messageVi", ""))]
		if String(decision.get("status", "")) == "update_required":
			var dl_btn := _make_button("Cập nhật ngay (Mở link tải)")
			var url := String(decision.get("downloadUrl", ""))
			dl_btn.pressed.connect(func() -> void: OS.shell_open(url))
			modal_body.add_child(dl_btn)
	)
	var err := http.request(UpdaterClient.DEFAULT_MANIFEST_URL)
	if err != OK:
		http.queue_free()
		info.text = "Không khởi tạo được yêu cầu mạng lúc này."


func _on_qa_pressed() -> void:
	_clear_modal_body()
	modal_title.text = "MENU NHẢY 5 CHẶNG (NỘI BỘ)"
	modal_body.add_child(_make_label("Dùng ngăn lưu tạm qa_temp_slot.json — không ảnh hưởng ô lưu thật."))

	var first_btn: Button = null
	for stage in QAJump.QA_STAGES:
		var btn := _make_button(String(stage["labelVi"]))
		var stage_id := String(stage["id"])
		btn.pressed.connect(func() -> void:
			get_node("/root/GameSession").start_qa_stage(stage_id)
		)
		modal_body.add_child(btn)
		if first_btn == null:
			first_btn = btn
	modal_overlay.visible = true
	if first_btn != null:
		first_btn.grab_focus()
	else:
		modal_close_btn.grab_focus()
