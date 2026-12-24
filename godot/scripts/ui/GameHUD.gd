extends CanvasLayer

signal dialogue_finished
signal cutscene_finished

@onready var header_panel: PanelContainer = $Root/TopLeftHud
@onready var title_label: Label = $Root/TopLeftHud/VBox/TitleLabel
@onready var objectives_label: Label = $Root/TopLeftHud/VBox/ObjectivesLabel
@onready var prompt_pill: PanelContainer = $Root/PromptPill
@onready var prompt_label: Label = $Root/PromptPill/PromptLabel
@onready var bubble_panel: PanelContainer = $Root/OverheadBubble
@onready var bubble_label: Label = $Root/OverheadBubble/BubbleLabel

@onready var dialogue_panel: PanelContainer = $Root/DialoguePanel
@onready var speaker_label: Label = $Root/DialoguePanel/VBox/SpeakerLabel
@onready var dialogue_text: Label = $Root/DialoguePanel/VBox/DialogueText

@onready var cutscene_overlay: ColorRect = $Root/CutsceneOverlay
@onready var cutscene_title: Label = $Root/CutsceneOverlay/Card/VBox/CutsceneTitle
@onready var cutscene_body: Label = $Root/CutsceneOverlay/Card/VBox/CutsceneBody
@onready var cutscene_image: TextureRect = $Root/CutsceneOverlay/Card/VBox/CutsceneImage
@onready var cutscene_btn: Button = $Root/CutsceneOverlay/Card/VBox/CutsceneBtn

@onready var choice_overlay: ColorRect = $Root/ChoiceOverlay
@onready var choice_title: Label = $Root/ChoiceOverlay/Card/VBox/ChoiceTitle
@onready var choice_body: Label = $Root/ChoiceOverlay/Card/VBox/ChoiceBody
@onready var choice_buttons: VBoxContainer = $Root/ChoiceOverlay/Card/VBox/ChoiceButtons

@onready var tab_overlay: ColorRect = $Root/TabOverlay
@onready var tab_body: Label = $Root/TabOverlay/Card/VBox/TabScroll/TabBody
@onready var tab_close_btn: Button = $Root/TabOverlay/Card/VBox/TabCloseBtn

@onready var pause_overlay: ColorRect = $Root/PauseOverlay
@onready var pause_resume_btn: Button = $Root/PauseOverlay/Card/VBox/ResumeBtn
@onready var pause_save_btn: Button = $Root/PauseOverlay/Card/VBox/SaveBtn
@onready var pause_hint_btn: Button = $Root/PauseOverlay/Card/VBox/HintBtn
@onready var pause_keys_btn: Button = $Root/PauseOverlay/Card/VBox/KeysBtn
@onready var pause_settings_btn: Button = $Root/PauseOverlay/Card/VBox/SettingsBtn
@onready var pause_menu_btn: Button = $Root/PauseOverlay/Card/VBox/MenuBtn
@onready var toast_label: Label = $Root/ToastLabel

var _dialogue_queue: Array = []
var _dialogue_idx: int = 0
var _dialogue_cb: Callable = Callable()
var _cutscene_cb: Callable = Callable()
var _bubble_timer: float = 0.0
var _toast_timer: float = 0.0
var _hud_was_visible: bool = false


func _ready() -> void:
	dialogue_panel.visible = false
	cutscene_overlay.visible = false
	choice_overlay.visible = false
	tab_overlay.visible = false
	pause_overlay.visible = false
	prompt_pill.visible = false
	bubble_panel.visible = false
	toast_label.visible = false

	cutscene_btn.pressed.connect(_finish_cutscene)
	tab_close_btn.pressed.connect(func() -> void: tab_overlay.visible = false)
	pause_resume_btn.pressed.connect(func() -> void: pause_overlay.visible = false)
	pause_save_btn.pressed.connect(_on_pause_save)
	if pause_hint_btn != null:
		pause_hint_btn.pressed.connect(_on_pause_hint)
	if pause_keys_btn != null:
		pause_keys_btn.pressed.connect(_on_pause_keys)
	if pause_settings_btn != null:
		pause_settings_btn.pressed.connect(_on_pause_settings)
	pause_menu_btn.pressed.connect(_on_pause_return_menu)


func _process(delta: float) -> void:
	if _bubble_timer > 0.0:
		_bubble_timer -= delta
		if _bubble_timer <= 0.0:
			bubble_panel.visible = false
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			toast_label.visible = false


func show_gameplay_hud(title_vi: String, lines: Array) -> void:
	title_label.text = title_vi
	objectives_label.text = "\n".join(PackedStringArray(lines))
	if cutscene_overlay.visible:
		_hud_was_visible = true
	else:
		header_panel.visible = true


func set_prompt(text_vi: String) -> void:
	if text_vi == "":
		prompt_pill.visible = false
	else:
		prompt_label.text = text_vi
		prompt_pill.visible = true


func show_overhead_bubble(text_vi: String, duration_sec: float = 3.0) -> void:
	bubble_label.text = text_vi
	bubble_panel.visible = true
	_bubble_timer = duration_sec


func show_toast(text_vi: String, duration_sec: float = 2.6) -> void:
	toast_label.text = text_vi
	toast_label.visible = true
	_toast_timer = duration_sec


func is_dialogue_open() -> bool:
	return dialogue_panel.visible


func is_blocking_input() -> bool:
	return (
		dialogue_panel.visible
		or cutscene_overlay.visible
		or choice_overlay.visible
		or tab_overlay.visible
		or pause_overlay.visible
	)


func start_dialogue(lines: Array, on_done: Callable = Callable()) -> void:
	if lines.is_empty():
		if on_done.is_valid():
			on_done.call()
		return
	_dialogue_queue = lines
	_dialogue_idx = 0
	_dialogue_cb = on_done
	_render_dialogue_line()
	dialogue_panel.visible = true


func advance_dialogue() -> void:
	if not dialogue_panel.visible:
		return
	_dialogue_idx += 1
	if _dialogue_idx >= _dialogue_queue.size():
		dialogue_panel.visible = false
		var cb := _dialogue_cb
		_dialogue_cb = Callable()
		dialogue_finished.emit()
		if cb.is_valid():
			cb.call()
	else:
		_render_dialogue_line()


func _render_dialogue_line() -> void:
	var line: Dictionary = _dialogue_queue[_dialogue_idx]
	speaker_label.text = String(line.get("speaker", ""))
	dialogue_text.text = String(line.get("text", ""))
	var se := get_node_or_null("/root/SoundEngine")
	if se != null:
		se.play_sfx("dialogue_tick", 0.65)


func show_cutscene(opts: Dictionary) -> void:
	cutscene_title.text = String(opts.get("titleVi", ""))
	cutscene_body.text = String(opts.get("bodyVi", ""))
	cutscene_btn.text = String(opts.get("buttonLabelVi", "Tiếp tục"))
	_cutscene_cb = opts.get("onDone", Callable())

	var sprite_path := String(opts.get("spritePath", ""))
	if sprite_path != "" and ResourceLoader.exists(sprite_path):
		cutscene_image.texture = load(sprite_path)
		cutscene_image.visible = true
	else:
		cutscene_image.visible = false

	var is_jumpscare := bool(opts.get("isJumpscare", false))
	cutscene_overlay.color = Color(0.0, 0.0, 0.0, 1.0) if is_jumpscare else Color(0.02, 0.02, 0.04, 0.94)
	var auto_sec := float(opts.get("autoAdvanceSec", 0.0))
	cutscene_btn.visible = auto_sec <= 0.0
	_hud_was_visible = header_panel.visible
	header_panel.visible = false
	cutscene_overlay.visible = true
	if cutscene_btn.visible:
		cutscene_btn.grab_focus()

	if is_jumpscare:
		_play_jumpscare_cutin_fx()

	if auto_sec > 0.0:
		get_tree().create_timer(auto_sec).timeout.connect(_finish_cutscene, CONNECT_ONE_SHOT)


func _play_jumpscare_cutin_fx() -> void:
	# Harsh crimson flash from pitch black
	var flash_tw := create_tween()
	flash_tw.tween_property(cutscene_overlay, "color", Color(0.88, 0.04, 0.06, 0.96), 0.06)
	flash_tw.tween_property(cutscene_overlay, "color", Color(0.14, 0.01, 0.02, 0.96), 0.22)

	if cutscene_image.visible:
		cutscene_image.pivot_offset = cutscene_image.size * 0.5
		cutscene_image.scale = Vector2(0.55, 0.55)
		cutscene_image.rotation = 0.0
		var zoom_tw := create_tween()
		zoom_tw.tween_property(cutscene_image, "scale", Vector2(1.42, 1.42), 0.14).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)

		# Aggressive shake burst
		var shake_tw := create_tween()
		for i in range(14):
			var dx := randf_range(-10.0, 10.0)
			var dy := randf_range(-8.0, 8.0)
			var rot := randf_range(-0.045, 0.045)
			shake_tw.tween_property(cutscene_image, "position", Vector2(dx, dy), 0.03)
			shake_tw.parallel().tween_property(cutscene_image, "rotation", rot, 0.03)
		shake_tw.tween_property(cutscene_image, "position", Vector2.ZERO, 0.04)
		shake_tw.parallel().tween_property(cutscene_image, "rotation", 0.0, 0.04)


func _finish_cutscene() -> void:
	if not cutscene_overlay.visible:
		return
	cutscene_overlay.visible = false
	if _hud_was_visible:
		header_panel.visible = true
	var cb := _cutscene_cb
	_cutscene_cb = Callable()
	cutscene_finished.emit()
	if cb.is_valid():
		cb.call()


func show_choice_modal(title_vi: String, body_vi: String, choices: Array) -> void:
	choice_title.text = title_vi
	choice_body.text = body_vi
	for child in choice_buttons.get_children():
		child.queue_free()
	var first_btn: Button = null
	for c in choices:
		var btn := Button.new()
		btn.text = String(c.get("labelVi", "Chọn"))
		btn.add_theme_font_size_override("font_size", 8)
		var cb: Callable = c.get("onPick", Callable())
		btn.pressed.connect(func() -> void:
			choice_overlay.visible = false
			if cb.is_valid():
				cb.call()
		)
		choice_buttons.add_child(btn)
		if first_btn == null:
			first_btn = btn
	choice_overlay.visible = true
	if first_btn != null:
		first_btn.grab_focus()


func toggle_tab_modal() -> void:
	if tab_overlay.visible:
		tab_overlay.visible = false
		return
	if choice_overlay.visible or cutscene_overlay.visible or dialogue_panel.visible or pause_overlay.visible:
		return
	var save: Dictionary = get_node("/root/GameSession").active_save
	var entries: Array = save.get("notebookEntries", [])
	var lines: PackedStringArray = ["--- DANH SÁCH HÀNG HÓA & SỔ TAY ---"]
	if entries.is_empty():
		lines.append("• Chưa có ghi chú đặc biệt nào trong sổ tay.")
	else:
		for e in entries:
			lines.append("• " + String(e))
	tab_body.text = "\n".join(lines)
	tab_overlay.visible = true
	tab_close_btn.grab_focus()


func handle_esc() -> void:
	if tab_overlay.visible:
		tab_overlay.visible = false
		return
	if choice_overlay.visible or cutscene_overlay.visible or dialogue_panel.visible:
		return
	pause_overlay.visible = not pause_overlay.visible
	if pause_overlay.visible:
		pause_resume_btn.grab_focus()


func save_with_confirm_prompt(on_done: Callable = Callable()) -> void:
	var gs := get_node("/root/GameSession")
	var res: Dictionary = gs.save_progress(false)
	if bool(res.get("saved", false)):
		show_toast(String(res.get("reasonVi", "Đã lưu.")))
		if on_done.is_valid():
			on_done.call(true)
		return
	show_choice_modal(
		"XÁC NHẬN GHI ĐÈ Ô LƯU",
		"Đã có dữ liệu lưu trước đó. Bạn muốn ghi đè tiến độ mới lên không?",
		[
			{"labelVi": "Ghi đè và lưu", "onPick": _confirm_overwrite_save.bind(on_done)},
			{"labelVi": "Giữ nguyên ô lưu cũ", "onPick": _cancel_overwrite_save.bind(on_done)},
		]
	)


func _confirm_overwrite_save(on_done: Callable) -> void:
	var gs := get_node("/root/GameSession")
	var r2: Dictionary = gs.save_progress(true)
	show_toast(String(r2.get("reasonVi", "Đã lưu.")))
	if on_done.is_valid():
		on_done.call(true)


func _cancel_overwrite_save(on_done: Callable) -> void:
	if on_done.is_valid():
		on_done.call(false)


func _on_pause_save() -> void:
	pause_overlay.visible = false
	save_with_confirm_prompt()


func _reopen_pause() -> void:
	pause_overlay.visible = true
	pause_resume_btn.grab_focus()


func _on_pause_hint() -> void:
	pause_overlay.visible = false
	var gs := get_node("/root/GameSession")
	var cur := get_tree().current_scene
	var hint_text := ""
	if cur != null and cur.get("_runtime") != null and typeof(cur.get("_runtime")) == TYPE_DICTIONARY and not (cur.get("_runtime") as Dictionary).is_empty():
		hint_text = GameState.get_contextual_hint_vi(cur.get("_runtime") as Dictionary)
	else:
		hint_text = GameState.get_day_hint_vi(gs.active_save)
	show_choice_modal("GỢI Ý BƯỚC HIỆN TẠI", hint_text, [
		{"labelVi": "Đã hiểu", "onPick": _reopen_pause},
	])


func _on_pause_keys() -> void:
	pause_overlay.visible = false
	var keys_text := "\n".join(PackedStringArray([
		"WASD / Mũi tên: Di chuyển  |  Giữ Shift: Chạy",
		"E / Space: Tương tác / Thoại  |  F: Đèn pin",
		"Tab: Danh sách & Ghép mảnh  |  Esc: Đóng / Tạm dừng",
		"0–9 / Backspace / Enter: Nhập mã Két điện tử",
	]))
	show_choice_modal("BẢNG TRA PHÍM", keys_text, [
		{"labelVi": "Quay lại", "onPick": _reopen_pause},
	])


func _on_pause_settings() -> void:
	pause_overlay.visible = false
	var gs := get_node("/root/GameSession")
	var s: Dictionary = gs.settings
	if not s.has("volume") or typeof(s["volume"]) != TYPE_DICTIONARY:
		s["volume"] = {"master": 0.8, "music": 0.7, "sfx": 0.85}

	choice_title.text = "CÀI ĐẶT NHANH"
	choice_body.text = "Điều chỉnh hiển thị & âm lượng (tự động lưu):"
	for child in choice_buttons.get_children():
		child.queue_free()

	var is_full := String(s.get("displayMode", "fullscreen")) == "fullscreen"
	var mode_btn := Button.new()
	mode_btn.text = "Màn hình: Toàn màn hình" if is_full else "Màn hình: Cửa sổ"
	mode_btn.add_theme_font_size_override("font_size", 8)
	mode_btn.pressed.connect(func() -> void:
		var now_full := String(gs.settings.get("displayMode", "fullscreen")) == "fullscreen"
		gs.settings["displayMode"] = "windowed" if now_full else "fullscreen"
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if now_full else DisplayServer.WINDOW_MODE_FULLSCREEN)
		gs.save_manager.save_settings(gs.settings)
		_on_pause_settings()
	)
	choice_buttons.add_child(mode_btn)

	var vol: Dictionary = s["volume"]
	for ch in [
		{"key": "master", "label": "Tổng", "def": 0.8},
		{"key": "music", "label": "Nhạc", "def": 0.7},
		{"key": "sfx", "label": "Hiệu ứng", "def": 0.85},
	]:
		var key := String(ch["key"])
		var lbl_name := String(ch["label"])
		var cur_v := float(vol.get(key, float(ch["def"])))
		var row := HBoxContainer.new()
		var lbl := Label.new()
		lbl.text = "%s: %d%%" % [lbl_name, int(round(cur_v * 100.0))]
		lbl.custom_minimum_size = Vector2(72, 0)
		lbl.add_theme_font_size_override("font_size", 7)
		var sl := HSlider.new()
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sl.min_value = 0.0
		sl.max_value = 1.0
		sl.step = 0.05
		sl.value = cur_v
		sl.value_changed.connect(func(v: float) -> void:
			gs.settings["volume"][key] = v
			lbl.text = "%s: %d%%" % [lbl_name, int(round(v * 100.0))]
			gs.save_manager.save_settings(gs.settings)
			var se := get_node_or_null("/root/SoundEngine")
			if se != null:
				se.refresh_bgm_volume()
		)
		row.add_child(lbl)
		row.add_child(sl)
		choice_buttons.add_child(row)

	var back_btn := Button.new()
	back_btn.text = "Quay lại Tạm dừng"
	back_btn.add_theme_font_size_override("font_size", 8)
	back_btn.pressed.connect(func() -> void:
		choice_overlay.visible = false
		_reopen_pause()
	)
	choice_buttons.add_child(back_btn)
	choice_overlay.visible = true
	mode_btn.grab_focus()


func _on_pause_return_menu() -> void:
	pause_overlay.visible = false
	var gs := get_node("/root/GameSession")
	var check: Dictionary = gs.save_manager.check_leave_run_prompt(gs.has_unsaved_changes)
	if not bool(check.get("requiresConfirm", false)):
		gs.go_to_scene("title")
		return
	show_choice_modal(
		"CHƯA LƯU TIẾN ĐỘ",
		"Bạn có thay đổi chưa lưu. Rời về Menu chính sẽ mất phần vừa chơi.",
		[
			{"labelVi": "Tiếp tục chơi", "onPick": Callable()},
			{"labelVi": "Rời đi không lưu", "onPick": _confirm_leave_to_menu},
		]
	)


func _confirm_leave_to_menu() -> void:
	get_node("/root/GameSession").go_to_scene("title")
