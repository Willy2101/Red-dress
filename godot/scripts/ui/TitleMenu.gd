extends Control

@onready var continue_btn: Button = $Layout/MainPanel/ButtonColumn/ContinueBtn
@onready var new_game_btn: Button = $Layout/MainPanel/ButtonColumn/NewGameBtn
@onready var endings_btn: Button = $Layout/MainPanel/ButtonColumn/EndingsBtn
@onready var settings_btn: Button = $Layout/MainPanel/ButtonColumn/SettingsBtn
@onready var update_btn: Button = $Layout/MainPanel/ButtonColumn/UpdateBtn
@onready var qa_btn: Button = $Layout/MainPanel/ButtonColumn/QaBtn
@onready var modal_overlay: ColorRect = $ModalOverlay
@onready var modal_title: Label = $ModalOverlay/ModalCard/VBox/ModalTitle
@onready var modal_body: VBoxContainer = $ModalOverlay/ModalCard/VBox/ModalBody
@onready var modal_close_btn: Button = $ModalOverlay/ModalCard/VBox/ModalCloseBtn
@onready var ghost_sprite: TextureRect = $GhostSilhouette


func _ready() -> void:
	modal_overlay.visible = false
	continue_btn.disabled = not get_node("/root/GameSession").has_real_save()
	continue_btn.pressed.connect(_on_continue_pressed)
	new_game_btn.pressed.connect(_on_new_game_pressed)
	endings_btn.pressed.connect(_on_endings_pressed)
	settings_btn.pressed.connect(_on_settings_pressed)
	if update_btn != null:
		update_btn.pressed.connect(_on_update_check_pressed)
	qa_btn.pressed.connect(_on_qa_pressed)
	modal_close_btn.pressed.connect(func() -> void: modal_overlay.visible = false)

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


func _clear_modal_body() -> void:
	for child in modal_body.get_children():
		child.queue_free()


func _on_endings_pressed() -> void:
	_clear_modal_body()
	modal_title.text = "DANH SÁCH KẾT THÚC ĐÃ MỞ"
	var unlocked := Endings.get_visible_ending_names(get_node("/root/GameSession").endings_history)
	if unlocked.is_empty():
		var lbl := Label.new()
		lbl.text = "Chưa có kết thúc nào được mở khóa."
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		modal_body.add_child(lbl)
	else:
		for title in unlocked:
			var lbl := Label.new()
			lbl.text = "• " + String(title)
			modal_body.add_child(lbl)
	modal_overlay.visible = true


func _on_settings_pressed() -> void:
	_clear_modal_body()
	modal_title.text = "CÀI ĐẶT"
	var s: Dictionary = get_node("/root/GameSession").settings

	var mode_btn := Button.new()
	var is_full := String(s.get("displayMode", "fullscreen")) == "fullscreen"
	mode_btn.text = "Chế độ màn hình: Toàn màn hình" if is_full else "Chế độ màn hình: Cửa sổ"
	mode_btn.pressed.connect(func() -> void:
		var now_full := String(get_node("/root/GameSession").settings.get("displayMode", "fullscreen")) == "fullscreen"
		get_node("/root/GameSession").settings["displayMode"] = "windowed" if now_full else "fullscreen"
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if now_full else DisplayServer.WINDOW_MODE_FULLSCREEN)
		get_node("/root/GameSession").save_manager.save_settings(get_node("/root/GameSession").settings)
		_on_settings_pressed()
	)
	modal_body.add_child(mode_btn)

	var vol: Dictionary = s.get("volume", {"master": 0.8, "music": 0.7, "sfx": 0.85})
	var vol_lbl := Label.new()
	vol_lbl.text = "Âm lượng tổng: %d%%" % int(round(float(vol.get("master", 0.8)) * 100.0))
	modal_body.add_child(vol_lbl)

	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = float(vol.get("master", 0.8))
	slider.value_changed.connect(func(v: float) -> void:
		get_node("/root/GameSession").settings["volume"]["master"] = v
		vol_lbl.text = "Âm lượng tổng: %d%%" % int(round(v * 100.0))
		get_node("/root/GameSession").save_manager.save_settings(get_node("/root/GameSession").settings)
	)
	modal_body.add_child(slider)
	modal_overlay.visible = true


func _on_update_check_pressed() -> void:
	_clear_body_and_show_update_status()


func _clear_body_and_show_update_status() -> void:
	_clear_modal_body()
	var ver := String(ProjectSettings.get_setting("application/config/version", "0.1.0"))
	modal_title.text = "KIỂM TRA CẬP NHẬT (v%s)" % ver
	var info := Label.new()
	info.text = "Thư mục lưu cục bộ:\n%s\n\nĐang kiểm tra release-manifest.json..." % OS.get_user_data_dir()
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	modal_body.add_child(info)
	modal_overlay.visible = true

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
			var dl_btn := Button.new()
			dl_btn.text = "Cập nhật ngay (Mở link tải)"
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
	var note := Label.new()
	note.text = "Dùng ngăn lưu tạm qa_temp_slot.json — không ảnh hưởng ô lưu thật."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	modal_body.add_child(note)

	for stage in QAJump.QA_STAGES:
		var btn := Button.new()
		btn.text = String(stage["labelVi"])
		var stage_id := String(stage["id"])
		btn.pressed.connect(func() -> void:
			get_node("/root/GameSession").start_qa_stage(stage_id)
		)
		modal_body.add_child(btn)
	modal_overlay.visible = true
