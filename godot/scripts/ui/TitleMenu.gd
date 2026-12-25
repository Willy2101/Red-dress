extends Control

@onready var layout_root: CenterContainer = $Layout
@onready var continue_btn: Button = $Layout/MainPanel/ButtonColumn/ContinueBtn
@onready var new_game_btn: Button = $Layout/MainPanel/ButtonColumn/NewGameBtn
@onready var endings_btn: Button = $Layout/MainPanel/ButtonColumn/EndingsBtn
@onready var settings_btn: Button = $Layout/MainPanel/ButtonColumn/SettingsBtn
@onready var keys_btn: Button = $Layout/MainPanel/ButtonColumn/KeysBtn
@onready var update_btn: Button = $Layout/MainPanel/ButtonColumn/UpdateBtn
@onready var qa_btn: Button = $Layout/MainPanel/ButtonColumn/QaBtn
@onready var modal_overlay: ColorRect = $ModalOverlay
@onready var modal_card: PanelContainer = $ModalOverlay/ModalCard
@onready var modal_title: Label = $ModalOverlay/ModalCard/VBox/ModalTitle
@onready var modal_body: VBoxContainer = $ModalOverlay/ModalCard/VBox/ModalScroll/ModalBodyMargin/ModalBody
@onready var modal_close_btn: Button = $ModalOverlay/ModalCard/VBox/FooterMargin/ModalCloseBtn
@onready var settings_modal: ColorRect = $SettingsModal
@onready var ghost_sprite: TextureRect = $GhostSilhouette

var _return_focus_btn: Control = null
var _update_request_nonce: int = 0


func _ready() -> void:
	modal_overlay.visible = false
	var gs := get_node_or_null("/root/GameSession")
	var has_save: bool = gs != null and bool(gs.has_real_save())
	continue_btn.disabled = not has_save
	if has_save:
		continue_btn.theme_type_variation = &"PrimaryButton"
		new_game_btn.theme_type_variation = &""
	else:
		continue_btn.theme_type_variation = &""
		new_game_btn.theme_type_variation = &"PrimaryButton"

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
	if settings_modal != null and settings_modal.has_signal("closed"):
		settings_modal.closed.connect(_on_settings_closed)

	_wire_main_menu_focus_loop()
	_focus_primary_menu_button()

	if ghost_sprite != null and DisplayServer.get_name().to_lower() != "headless":
		var tw := create_tween().set_loops()
		tw.tween_property(ghost_sprite, "modulate:a", 0.28, 2.2).set_trans(Tween.TRANS_SINE)
		tw.tween_property(ghost_sprite, "modulate:a", 0.14, 2.2).set_trans(Tween.TRANS_SINE)
	var se := get_node_or_null("/root/SoundEngine")
	if se != null and DisplayServer.get_name().to_lower() != "headless":
		se.start_title_bgm()


func _wire_main_menu_focus_loop() -> void:
	var btns: Array[Control] = []
	for b in [continue_btn, new_game_btn, endings_btn, settings_btn, keys_btn, update_btn, qa_btn]:
		if b != null and b.visible and not b.disabled:
			btns.append(b)
	for i in range(btns.size()):
		var prev_b := btns[(i - 1 + btns.size()) % btns.size()]
		var next_b := btns[(i + 1) % btns.size()]
		btns[i].focus_neighbor_top = prev_b.get_path()
		btns[i].focus_neighbor_bottom = next_b.get_path()
		btns[i].focus_previous = prev_b.get_path()
		btns[i].focus_next = next_b.get_path()


func _set_background_focus_enabled(enabled: bool) -> void:
	if layout_root == null:
		return
	layout_root.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED if enabled else Control.FOCUS_BEHAVIOR_DISABLED
	layout_root.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_INHERITED if enabled else Control.MOUSE_BEHAVIOR_DISABLED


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
	var target: Control = null
	if continue_btn != null and not continue_btn.disabled:
		target = continue_btn
	elif new_game_btn != null:
		target = new_game_btn
	if target != null:
		target.grab_focus()
		target.call_deferred("grab_focus")


func _open_modal(return_btn: Control, focus_target: Control = null) -> void:
	_return_focus_btn = return_btn
	_set_background_focus_enabled(false)
	modal_overlay.visible = true
	if modal_card != null and DisplayServer.get_name().to_lower() != "headless":
		modal_card.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(modal_card, "modulate:a", 1.0, 0.14).set_trans(Tween.TRANS_SINE)
	var target: Control = focus_target if focus_target != null else modal_close_btn
	if target != null:
		target.grab_focus()
		target.call_deferred("grab_focus")


func _close_modal() -> void:
	if not modal_overlay.visible:
		return
	_update_request_nonce += 1
	modal_overlay.visible = false
	_set_background_focus_enabled(true)
	if _return_focus_btn != null and is_instance_valid(_return_focus_btn) and _return_focus_btn.visible and not (_return_focus_btn is BaseButton and (_return_focus_btn as BaseButton).disabled):
		_return_focus_btn.grab_focus()
		_return_focus_btn.call_deferred("grab_focus")
	else:
		_focus_primary_menu_button()


func _on_settings_closed() -> void:
	_set_background_focus_enabled(true)
	if settings_btn != null:
		settings_btn.grab_focus()
		settings_btn.call_deferred("grab_focus")
	else:
		_focus_primary_menu_button()


func _input(event: InputEvent) -> void:
	if settings_modal != null and settings_modal.visible:
		return
	if modal_overlay.visible and (event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel")):
		_close_modal()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var kc := (event as InputEventKey).keycode
		var pkc := (event as InputEventKey).physical_keycode
		if kc == KEY_ENTER or kc == KEY_KP_ENTER or pkc == KEY_ENTER or pkc == KEY_KP_ENTER:
			var focused := get_viewport().gui_get_focus_owner()
			if focused is BaseButton and focused.is_visible_in_tree() and not (focused as BaseButton).disabled:
				(focused as BaseButton).emit_signal("pressed")
				get_viewport().set_input_as_handled()


func _make_label(text_vi: String, font_sz: int = 8) -> Label:
	var lbl := Label.new()
	lbl.text = text_vi
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_font_size_override("font_size", font_sz)
	return lbl


func _make_button(text_vi: String, font_sz: int = 8, is_primary: bool = false) -> Button:
	var btn := Button.new()
	btn.text = text_vi
	btn.add_theme_font_size_override("font_size", font_sz)
	if is_primary:
		btn.theme_type_variation = &"PrimaryButton"
	return btn


func _clear_modal_body() -> void:
	for child in modal_body.get_children():
		child.queue_free()
		modal_body.remove_child(child)


func _on_endings_pressed() -> void:
	_clear_modal_body()
	modal_title.text = "DANH SÁCH KẾT THÚC ĐÃ MỞ"
	# UI-15: Strictly list only unlocked ending names; never reveal total or remaining count.
	var gs := get_node_or_null("/root/GameSession")
	var unlocked: Array = Endings.get_visible_ending_names(gs.endings_history) if gs != null else []
	if unlocked.is_empty():
		modal_body.add_child(_make_label("Chưa có kết thúc nào được mở khóa."))
	else:
		for title in unlocked:
			modal_body.add_child(_make_label("• " + String(title)))
	_open_modal(endings_btn, modal_close_btn)


func _on_keys_pressed() -> void:
	_clear_modal_body()
	modal_title.text = "BẢNG TRA PHÍM (CHƠI 100% BÀN PHÍM)"
	for line in [
		"• WASD / Phím mũi tên: Di chuyển & chọn nút",
		"• Giữ Shift: Chạy nhanh (tốn sức chạy ban đêm)",
		"• E / Space / Enter: Nghe máy, nói chuyện, nhặt đồ, nấp, xác nhận",
		"• F: Bật / tắt đèn pin",
		"• Tab: Mở Danh sách hàng hóa, Sổ tay & Ghép 3 mảnh",
		"• Esc: Đóng bảng đố / Đóng hộp thoại / Mở Tạm dừng",
		"• 0–9 / Backspace / Enter: Nhập mã Két điện tử",
	]:
		modal_body.add_child(_make_label(line))
	_open_modal(keys_btn, modal_close_btn)


func _on_settings_pressed() -> void:
	if settings_modal != null and settings_modal.has_method("open_modal"):
		_set_background_focus_enabled(false)
		settings_modal.open_modal()


func _on_update_check_pressed() -> void:
	_clear_body_and_show_update_status()


func render_updater_decision(decision: Dictionary, ver: String) -> Control:
	_clear_modal_body()
	var info := _make_label("Phiên bản đang cài: v%s\nThư mục lưu: %s\n\n%s" % [ver, OS.get_user_data_dir(), String(decision.get("messageVi", ""))])
	modal_body.add_child(info)

	var first_action_btn: Button = null
	var url := String(decision.get("downloadUrl", ""))
	var buttons_vi: Array = decision.get("buttonsVi", [])
	for raw_lbl in buttons_vi:
		var lbl := String(raw_lbl)
		var is_pri := lbl == "Cập nhật ngay" or lbl == "Chơi bản hiện tại"
		var btn := _make_button(lbl, 8, is_pri)
		if lbl == "Kiểm tra lại" or lbl == "Thử kiểm tra lại" or lbl == "Thử cập nhật lại":
			btn.pressed.connect(_clear_body_and_show_update_status)
		elif lbl == "Chơi bản hiện tại":
			btn.pressed.connect(_close_modal)
		elif lbl == "Cập nhật ngay":
			btn.pressed.connect(func() -> void:
				if url != "":
					OS.shell_open(url)
			)
		elif lbl == "Thoát game":
			btn.pressed.connect(func() -> void: get_tree().quit())
		modal_body.add_child(btn)
		if first_action_btn == null:
			first_action_btn = btn
	return first_action_btn if first_action_btn != null else modal_close_btn


func _clear_body_and_show_update_status() -> void:
	_clear_modal_body()
	_update_request_nonce += 1
	var req_nonce := _update_request_nonce
	var ver := String(ProjectSettings.get_setting("application/config/version", "0.1.0"))
	modal_title.text = "KIỂM TRA CẬP NHẬT (v%s)" % ver
	var info := _make_label("Thư mục lưu cục bộ:\n%s\n\nĐang kiểm tra release-manifest.json..." % OS.get_user_data_dir())
	modal_body.add_child(info)
	_open_modal(update_btn, modal_close_btn)

	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(func(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
		http.queue_free()
		if req_nonce != _update_request_nonce or not modal_overlay.visible:
			return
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
		var next_focus := render_updater_decision(decision, ver)
		if next_focus != null:
			next_focus.grab_focus()
			next_focus.call_deferred("grab_focus")
	)
	var err := http.request(UpdaterClient.DEFAULT_MANIFEST_URL)
	if err != OK:
		http.queue_free()
		var gs := get_node("/root/GameSession")
		var fallback := UpdaterClient.evaluate_startup_update(gs.save_manager, ver, {"isOnline": false})
		var next_focus := render_updater_decision(fallback, ver)
		if next_focus != null:
			next_focus.grab_focus()
			next_focus.call_deferred("grab_focus")


func _on_qa_pressed() -> void:
	_clear_modal_body()
	modal_title.text = "MENU NHẢY 5 CHẶNG (NỘI BỘ)"
	modal_body.add_child(_make_label("Dùng ngăn lưu tạm qa_temp_slot.json — không ảnh hưởng ô lưu thật."))

	var first_btn: Button = null
	for stage in QAJump.QA_STAGES:
		var btn := _make_button(String(stage["labelVi"]))
		var stage_id := String(stage["id"])
		btn.pressed.connect(func() -> void:
			var se := get_node_or_null("/root/SoundEngine")
			if se != null:
				se.fade_out_bgm()
			get_node("/root/GameSession").start_qa_stage(stage_id)
		)
		modal_body.add_child(btn)
		if first_btn == null:
			first_btn = btn
	_open_modal(qa_btn, first_btn if first_btn != null else modal_close_btn)
