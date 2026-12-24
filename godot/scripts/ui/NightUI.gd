extends CanvasLayer

signal panel_closed
signal ending_action_selected(action_name: String)

@onready var vignette: ColorRect = $Root/HeartbeatVignette
@onready var bars_box: PanelContainer = $Root/SurvivalBars
@onready var sanity_bar: ProgressBar = $Root/SurvivalBars/VBox/SanityBar
@onready var stamina_row: VBoxContainer = $Root/SurvivalBars/VBox/StaminaRow
@onready var stamina_bar: ProgressBar = $Root/SurvivalBars/VBox/StaminaRow/StaminaBar
@onready var breath_label: Label = $Root/SurvivalBars/VBox/StaminaRow/BreathLabel

@onready var panel_overlay: ColorRect = $Root/PuzzleOverlay
@onready var panel_title: Label = $Root/PuzzleOverlay/Card/VBox/Title
@onready var panel_status: Label = $Root/PuzzleOverlay/Card/VBox/Status
@onready var panel_body: VBoxContainer = $Root/PuzzleOverlay/Card/VBox/BodyScroll/Body
@onready var panel_hint_btn: Button = $Root/PuzzleOverlay/Card/VBox/FooterRow/HintBtn
@onready var panel_close_btn: Button = $Root/PuzzleOverlay/Card/VBox/FooterRow/CloseBtn

@onready var ending_overlay: ColorRect = $Root/EndingOverlay
@onready var fullscreen_jumpscare: TextureRect = $Root/FullscreenJumpscare
@onready var red_fade_overlay: ColorRect = $Root/RedFadeOverlay
@onready var ending_title: Label = $Root/EndingOverlay/Card/VBox/EndingTitle
@onready var flashback_image: TextureRect = $Root/EndingOverlay/Card/VBox/FlashbackImage
@onready var ending_body: Label = $Root/EndingOverlay/Card/VBox/EndingBody
@onready var ending_tbc: Label = $Root/EndingOverlay/Card/VBox/ToBeContinue
@onready var ending_buttons: VBoxContainer = $Root/EndingOverlay/Card/VBox/Buttons
@onready var tbc_overlay: ColorRect = $Root/ToBeContinueOverlay
@onready var tbc_skip_btn: Button = $Root/ToBeContinueOverlay/CenterBox/TbcSkipBtn

const FRAG_PAPER_PATHS := {
	"frag_1": "res://assets/sprites/frag_1_paper.png",
	"frag_2": "res://assets/sprites/frag_2_paper.png",
	"frag_3": "res://assets/sprites/frag_3_paper.png",
}

const FLASHBACK_2002_FRAMES := [
	{
		"img": "res://assets/sprites/flashback_2002_1.png",
		"captionVi": "[HỒI TƯỞNG 2002 · KHUNG 1/3]\nNữ công nhân may lâu năm hiền lành, từng hay nán lại vá áo giúp người mới dưới ánh đèn xưởng cũ...",
	},
	{
		"img": "res://assets/sprites/flashback_2002_2.png",
		"captionVi": "[HỒI TƯỞNG 2002 · KHUNG 2/3]\nĐêm xảy ra ẩu đả, cô lao vào can ngăn và bị đâm chí mạng; máu nhuộm đỏ áo nhưng không ai gọi cấp cứu...",
	},
	{
		"img": "res://assets/sprites/flashback_2002_3.png",
		"captionVi": "[HỒI TƯỞNG 2002 · KHUNG 3/3]\nNgười chứng kiến nấp sau kệ vải run rẩy ghi lại toàn bộ sự thật vào cuốn sổ tay rồi giấu kín trong tủ cũ...",
	},
]

var _runtime: Dictionary = {}
var _combo_digits: Array = [0, 0, 0]
var _safe_input: String = ""
var _safe_disp_lbl: Label = null
var _safe_submit_btn: Button = null
var _tbc_pending_action: String = ""
var _tbc_nonce: int = 0


func _ready() -> void:
	panel_overlay.visible = false
	ending_overlay.visible = false
	tbc_overlay.visible = false
	flashback_image.visible = false
	fullscreen_jumpscare.visible = false
	red_fade_overlay.visible = false
	stamina_row.visible = false
	vignette.color = Color(0.65, 0.04, 0.06, 0.0)
	panel_close_btn.pressed.connect(close_active_panel)
	if panel_hint_btn != null:
		panel_hint_btn.pressed.connect(_on_panel_hint_pressed)
	if tbc_skip_btn != null:
		tbc_skip_btn.pressed.connect(_finish_to_be_continue)


func _on_panel_hint_pressed() -> void:
	if _runtime.is_empty():
		return
	panel_status.text = "Gợi ý: " + GameState.get_contextual_hint_vi(_runtime)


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


func _unhandled_input(event: InputEvent) -> void:
	if tbc_overlay.visible and event.is_action_pressed("interact"):
		_finish_to_be_continue()
		get_viewport().set_input_as_handled()
		return
	if not panel_overlay.visible or _runtime.is_empty():
		return
	if str(_runtime.get("activePuzzlePanel", "")) != "safe":
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var kc := (event as InputEventKey).keycode
		var digit := -1
		if kc >= KEY_0 and kc <= KEY_9:
			digit = kc - KEY_0
		elif kc >= KEY_KP_0 and kc <= KEY_KP_9:
			digit = kc - KEY_KP_0
		if digit >= 0:
			if _safe_input.length() < 6:
				_safe_input += str(digit)
				if _safe_disp_lbl != null:
					_safe_disp_lbl.text = _safe_input
			get_viewport().set_input_as_handled()
		elif kc == KEY_BACKSPACE:
			if _safe_input.length() > 0:
				_safe_input = _safe_input.substr(0, _safe_input.length() - 1)
				if _safe_disp_lbl != null:
					_safe_disp_lbl.text = _safe_input if _safe_input != "" else "_ _ _ _ _ _"
			get_viewport().set_input_as_handled()
		elif kc == KEY_ENTER or kc == KEY_KP_ENTER:
			if _safe_submit_btn != null:
				_safe_submit_btn.emit_signal("pressed")
			get_viewport().set_input_as_handled()


func attach_runtime(rt: Dictionary) -> void:
	_runtime = rt
	if not rt.is_empty():
		var saved_digits: Array = rt["save"]["puzzles"]["comboLockDigits"]
		_combo_digits = [int(saved_digits[0]), int(saved_digits[1]), int(saved_digits[2])]


func update_survival_hud(sanity: float, stamina: float, show_stamina: bool, heavy_breath: bool, heartbeat: float, highlight_sanity: bool) -> void:
	sanity_bar.value = sanity
	sanity_bar.modulate = Color(1.0, 0.35, 0.35, 1.0) if highlight_sanity else Color(1.0, 1.0, 1.0, 1.0)
	stamina_row.visible = show_stamina
	stamina_bar.value = stamina
	breath_label.visible = heavy_breath
	vignette.color = Color(0.65, 0.04, 0.06, clampf(heartbeat * 0.45, 0.0, 0.45))


func is_panel_open() -> bool:
	return panel_overlay.visible


func is_ending_open() -> bool:
	return ending_overlay.visible or tbc_overlay.visible


func close_active_panel() -> void:
	panel_overlay.visible = false
	_safe_disp_lbl = null
	_safe_submit_btn = null
	if not _runtime.is_empty():
		_runtime["activePuzzlePanel"] = null
		_runtime["isTabOpen"] = false
	panel_closed.emit()


func _clear_body() -> void:
	for c in panel_body.get_children():
		c.queue_free()


func open_combo_lock() -> void:
	if _runtime.is_empty():
		return
	_runtime["activePuzzlePanel"] = "combo_lock"
	_clear_body()
	panel_title.text = "KHÓA SỐ TỦ ĐIỆN (3 SỐ)"
	panel_status.text = "Bấm + / - để xoay từng số rồi bấm Mở khóa."

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	var first_up: Button = null
	for idx in range(3):
		var col := VBoxContainer.new()
		var up := _make_button("+", 8)
		up.custom_minimum_size = Vector2(28, 0)
		var lbl := _make_label(str(_combo_digits[idx]), 10)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var dn := _make_button("-", 8)
		dn.custom_minimum_size = Vector2(28, 0)
		var i := idx
		up.pressed.connect(func() -> void:
			_combo_digits[i] = (_combo_digits[i] + 1) % 10
			lbl.text = str(_combo_digits[i])
		)
		dn.pressed.connect(func() -> void:
			_combo_digits[i] = (_combo_digits[i] + 9) % 10
			lbl.text = str(_combo_digits[i])
		)
		col.add_child(up)
		col.add_child(lbl)
		col.add_child(dn)
		row.add_child(col)
		if first_up == null:
			first_up = up
	panel_body.add_child(row)

	var confirm := _make_button("Mở khóa tủ điện", 8)
	confirm.pressed.connect(func() -> void:
		var res := Puzzles.set_combo_lock_digits(_runtime, _combo_digits)
		panel_status.text = String(res["messageVi"])
		if bool(res["ok"]):
			get_node("/root/GameSession").has_unsaved_changes = true
	)
	panel_body.add_child(confirm)
	panel_overlay.visible = true
	if first_up != null:
		first_up.grab_focus()


func _refresh_breaker_btn_visual(btn: Button, sw_id: String, done_arr: Array) -> void:
	if done_arr.has(sw_id):
		btn.text = "✓ " + sw_id
		btn.modulate = Color(0.6, 1.0, 0.72, 1.0)
	else:
		btn.text = sw_id
		btn.modulate = Color(1.0, 1.0, 1.0, 1.0)


func open_breaker_panel() -> void:
	if _runtime.is_empty():
		return
	_runtime["activePuzzlePanel"] = "breaker"
	_clear_body()
	panel_title.text = "BẢNG CẦU DAO PHÒNG ĐIỆN"
	var puz: Dictionary = _runtime["save"]["puzzles"]
	panel_status.text = "Gạt đúng thứ tự trên biển sơ đồ điện." if not bool(puz["breakerSolved"]) else "Cầu dao đã xong — có thể bật/tắt nguồn."

	var grid := GridContainer.new()
	grid.columns = 4
	var sw_buttons: Dictionary = {}
	var first_sw: Button = null
	for sw in ["I", "II", "III", "IV", "V", "VI", "VII", "VIII"]:
		var sw_id: String = String(sw)
		var btn := _make_button(sw_id, 8)
		btn.custom_minimum_size = Vector2(48, 0)
		_refresh_breaker_btn_visual(btn, sw_id, puz.get("breakerStepsDone", []))
		sw_buttons[sw_id] = btn
		btn.pressed.connect(func() -> void:
			var se_b := get_node_or_null("/root/SoundEngine")
			if se_b != null:
				se_b.play_breaker_clunk()
			var res := Puzzles.pull_breaker_switch(_runtime, sw_id)
			panel_status.text = String(res["messageVi"])
			var cur_done: Array = _runtime["save"]["puzzles"].get("breakerStepsDone", [])
			for k in sw_buttons.keys():
				_refresh_breaker_btn_visual(sw_buttons[k], String(k), cur_done)
			if bool(res["ok"]):
				get_node("/root/GameSession").has_unsaved_changes = true
		)
		grid.add_child(btn)
		if first_sw == null:
			first_sw = btn
	panel_body.add_child(grid)

	var power_btn := _make_button("Bật / Tắt điện các khu chính", 8)
	power_btn.pressed.connect(func() -> void:
		var se_p := get_node_or_null("/root/SoundEngine")
		if se_p != null:
			se_p.play_breaker_clunk()
		var res := Puzzles.toggle_factory_power(_runtime)
		panel_status.text = String(res["messageVi"])
		if bool(res["ok"]):
			get_node("/root/GameSession").has_unsaved_changes = true
	)
	panel_body.add_child(power_btn)
	panel_overlay.visible = true
	if first_sw != null:
		first_sw.grab_focus()


func open_safe_panel() -> void:
	if _runtime.is_empty():
		return
	_runtime["activePuzzlePanel"] = "safe"
	_safe_input = ""
	_clear_body()
	panel_title.text = "KÉT ĐIỆN TỬ PHÒNG CHỦ XƯỞNG"
	var inv: Dictionary = _runtime["save"]["inventory"]
	panel_status.text = "Gợi ý trong sổ: 1 ? ? 3 5 ? (bấm nút hoặc gõ phím số 0–9)" if bool(inv["hasDestinyNotebook"]) else "Có vẻ mình cần mật mã gì đó!"

	var disp := _make_label("_ _ _ _ _ _", 10)
	disp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_safe_disp_lbl = disp
	panel_body.add_child(disp)

	var grid := GridContainer.new()
	grid.columns = 5
	var first_digit_btn: Button = null
	for d in range(10):
		var digit := str(d)
		var btn := _make_button(digit, 8)
		btn.custom_minimum_size = Vector2(36, 0)
		btn.pressed.connect(func() -> void:
			if _safe_input.length() < 6:
				_safe_input += digit
				disp.text = _safe_input
		)
		grid.add_child(btn)
		if first_digit_btn == null:
			first_digit_btn = btn
	panel_body.add_child(grid)

	var actions := HBoxContainer.new()
	var clr := _make_button("Xóa", 8)
	clr.pressed.connect(func() -> void:
		_safe_input = ""
		disp.text = "_ _ _ _ _ _"
	)
	var ok := _make_button("Mở két", 8)
	_safe_submit_btn = ok
	ok.pressed.connect(func() -> void:
		var res := Puzzles.inspect_or_unlock_safe(_runtime, _safe_input if _safe_input != "" else null)
		panel_status.text = String(res["messageVi"])
		if bool(res["ok"]):
			get_node("/root/GameSession").has_unsaved_changes = true
	)
	actions.add_child(clr)
	actions.add_child(ok)
	panel_body.add_child(actions)
	panel_overlay.visible = true
	if first_digit_btn != null:
		first_digit_btn.grab_focus()


func _format_slot_label(val: Variant) -> String:
	if val == null:
		return "Trống"
	return str(val).replace("frag_", "Mảnh ")


func _make_frag_tex_rect(fid: Variant) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.custom_minimum_size = Vector2(126, 32)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if fid != null and FRAG_PAPER_PATHS.has(String(fid)) and ResourceLoader.exists(FRAG_PAPER_PATHS[String(fid)]):
		tr.texture = load(FRAG_PAPER_PATHS[String(fid)])
	return tr


func _refresh_board_preview(board_box: VBoxContainer, slots: Array) -> void:
	for c in board_box.get_children():
		c.queue_free()
	for i in range(3):
		var val: Variant = slots[i] if i < slots.size() else null
		if val != null and FRAG_PAPER_PATHS.has(String(val)):
			board_box.add_child(_make_frag_tex_rect(val))
		else:
			var empty_lbl := _make_label("[ Ô %d: Chưa đặt mảnh ]" % (i + 1), 7)
			empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			empty_lbl.modulate = Color(0.6, 0.62, 0.68, 0.9)
			board_box.add_child(empty_lbl)


func open_fragment_assembly_or_notebook() -> void:
	if _runtime.is_empty():
		return
	_clear_body()
	var inv: Dictionary = _runtime["save"]["inventory"]
	var collected: Array = inv["memoryFragmentsCollected"]
	panel_title.text = "TÀI LIỆU & MẢNH KÝ ỨC"

	var focus_target: Control = panel_close_btn
	if collected.size() < 3:
		panel_status.text = "Đã nhặt %d mảnh giấy rời. Hãy tìm thêm trong xưởng." % collected.size()
		for fid in collected:
			var tex_row := HBoxContainer.new()
			tex_row.add_child(_make_frag_tex_rect(fid))
			panel_body.add_child(tex_row)
			var clue_txt := String(Puzzles.FRAGMENT_TEAR_CLUES.get(String(fid), Puzzles.FRAGMENT_DISPLAY_NAMES.get(String(fid), String(fid))))
			panel_body.add_child(_make_label("• " + clue_txt, 7))
	else:
		panel_status.text = "Xếp đúng thứ tự 3 mảnh theo vết rách để hiện chỉ dẫn mặt sau:"
		var slots: Array = inv["fragmentBoardSlots"]
		var slots_lbl := _make_label("Ô 1: %s | Ô 2: %s | Ô 3: %s" % [_format_slot_label(slots[0]), _format_slot_label(slots[1]), _format_slot_label(slots[2])], 8)
		panel_body.add_child(slots_lbl)

		var board_preview := VBoxContainer.new()
		board_preview.add_theme_constant_override("separation", 0)
		board_preview.alignment = BoxContainer.ALIGNMENT_CENTER
		_refresh_board_preview(board_preview, slots)
		panel_body.add_child(board_preview)

		for fid in ["frag_1", "frag_2", "frag_3"]:
			var clue_lbl := _make_label("• " + String(Puzzles.FRAGMENT_TEAR_CLUES.get(fid, fid)), 7)
			panel_body.add_child(clue_lbl)

		var first_frag_btn: Button = null
		for s_idx in range(3):
			var row := HBoxContainer.new()
			var lbl := _make_label("Ô %d:" % (s_idx + 1), 8)
			lbl.custom_minimum_size = Vector2(32, 0)
			lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
			row.add_child(lbl)
			for fid in ["frag_1", "frag_2", "frag_3"]:
				var b := _make_button(fid.replace("frag_", "Mảnh "), 8)
				var slot_i := s_idx
				var f_id: String = String(fid)
				b.pressed.connect(func() -> void:
					var res := Puzzles.place_fragment_in_slot(_runtime, slot_i, f_id)
					panel_status.text = String(res["messageVi"])
					slots_lbl.text = "Ô 1: %s | Ô 2: %s | Ô 3: %s" % [_format_slot_label(slots[0]), _format_slot_label(slots[1]), _format_slot_label(slots[2])]
					_refresh_board_preview(board_preview, slots)
					if bool(res["ok"]):
						get_node("/root/GameSession").has_unsaved_changes = true
				)
				row.add_child(b)
				if first_frag_btn == null:
					first_frag_btn = b
			panel_body.add_child(row)
		if first_frag_btn != null:
			focus_target = first_frag_btn

	if bool(inv["hasDestinyNotebook"]):
		panel_body.add_child(_make_label("✓ Cuốn sổ định mệnh: Dãy số mật mã két là 112358 (gợi ý 1 ? ? 3 5 ?).", 7))

	var entries: Array = _runtime["save"].get("notebookEntries", [])
	for e in entries:
		panel_body.add_child(_make_label("• " + String(e), 7))

	panel_overlay.visible = true
	if focus_target != null:
		focus_target.grab_focus()


func _enter_to_be_continue(act: String) -> void:
	ending_overlay.visible = false
	flashback_image.visible = false
	_tbc_pending_action = act
	_tbc_nonce += 1
	var my_nonce := _tbc_nonce
	tbc_overlay.visible = true
	if tbc_skip_btn != null:
		tbc_skip_btn.grab_focus()
	get_tree().create_timer(3.8).timeout.connect(func() -> void:
		if _tbc_nonce == my_nonce and tbc_overlay.visible:
			_finish_to_be_continue()
	, CONNECT_ONE_SHOT)


func _finish_to_be_continue() -> void:
	if not tbc_overlay.visible:
		return
	tbc_overlay.visible = false
	var act := _tbc_pending_action if _tbc_pending_action != "" else "Về menu RED-DRESS"
	_tbc_pending_action = ""
	ending_action_selected.emit(act)


func _render_ending_summary(outcome: Dictionary) -> void:
	flashback_image.visible = false
	ending_title.text = String(outcome.get("displayTitleVi", "KẾT THÚC"))
	ending_body.text = String(outcome.get("summaryVi", ""))
	ending_tbc.visible = false

	for c in ending_buttons.get_children():
		c.queue_free()
	var show_tbc := bool(outcome.get("showToBeContinueScreen", false))
	var first_end_btn: Button = null
	for b_label in outcome.get("buttonsVi", ["Về menu RED-DRESS"]):
		var act := String(b_label)
		var btn := _make_button("Tiếp tục" if show_tbc else act, 9)
		btn.pressed.connect(func() -> void:
			if show_tbc:
				_enter_to_be_continue(act)
			else:
				ending_overlay.visible = false
				ending_action_selected.emit(act)
		)
		ending_buttons.add_child(btn)
		if first_end_btn == null:
			first_end_btn = btn
	if first_end_btn != null:
		first_end_btn.grab_focus()


func _render_flashback_step(outcome: Dictionary, step_idx: int) -> void:
	if step_idx >= FLASHBACK_2002_FRAMES.size():
		_render_ending_summary(outcome)
		return
	var frame: Dictionary = FLASHBACK_2002_FRAMES[step_idx]
	ending_title.text = "CHÂN TƯỚNG 2 — HỒI TƯỞNG NĂM 2002"
	var img_path := String(frame["img"])
	if ResourceLoader.exists(img_path):
		flashback_image.texture = load(img_path)
		flashback_image.visible = true
	else:
		flashback_image.visible = false
	ending_body.text = String(frame["captionVi"])
	ending_tbc.visible = false

	for c in ending_buttons.get_children():
		c.queue_free()
	var next_btn := _make_button("Tiếp theo (%d/%d)" % [step_idx + 1, FLASHBACK_2002_FRAMES.size()], 9)
	next_btn.pressed.connect(func() -> void:
		_render_flashback_step(outcome, step_idx + 1)
	)
	ending_buttons.add_child(next_btn)
	next_btn.grab_focus()


func show_ending_sequence(outcome: Dictionary) -> void:
	panel_overlay.visible = false
	tbc_overlay.visible = false
	fullscreen_jumpscare.visible = false
	red_fade_overlay.visible = false
	ending_overlay.color = Color(0.02, 0.01, 0.02, 0.96)
	ending_overlay.visible = true
	if bool(outcome.get("show2002WitnessFlashback", false)):
		_render_flashback_step(outcome, 0)
	else:
		_render_ending_summary(outcome)


func play_fullscreen_jumpscare_then_game_over(outcome: Dictionary) -> void:
	panel_overlay.visible = false
	ending_overlay.visible = false
	bars_box.visible = false

	var tex := load("res://assets/sprites/jumpscare_red_dress.png")
	if tex is Texture2D:
		fullscreen_jumpscare.texture = tex
	fullscreen_jumpscare.visible = true
	fullscreen_jumpscare.pivot_offset = fullscreen_jumpscare.size * 0.5
	fullscreen_jumpscare.scale = Vector2(1.04, 1.04)
	fullscreen_jumpscare.position = Vector2.ZERO

	var shake_tween := create_tween()
	shake_tween.tween_property(fullscreen_jumpscare, "scale", Vector2(1.16, 1.16), 0.14).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	for i in 8:
		var ox := randf_range(-10.0, 10.0)
		var oy := randf_range(-7.0, 7.0)
		shake_tween.tween_property(fullscreen_jumpscare, "position", Vector2(ox, oy), 0.07)
	shake_tween.tween_property(fullscreen_jumpscare, "position", Vector2.ZERO, 0.08)
	await shake_tween.finished

	red_fade_overlay.color = Color(0.55, 0.02, 0.04, 0.0)
	red_fade_overlay.visible = true
	var fade_tween := create_tween()
	fade_tween.tween_property(red_fade_overlay, "color:a", 0.94, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await fade_tween.finished

	fullscreen_jumpscare.visible = false
	fullscreen_jumpscare.scale = Vector2.ONE
	fullscreen_jumpscare.position = Vector2.ZERO
	red_fade_overlay.visible = false

	ending_overlay.color = Color(0.28, 0.01, 0.02, 0.96)
	ending_title.text = "GAME OVER"
	ending_body.text = String(outcome.get("summaryVi", "Ma áo đỏ đã bắt được bạn."))
	ending_tbc.visible = false

	for c in ending_buttons.get_children():
		c.queue_free()
	var game_over_buttons := ["Quay về nơi đã lưu", "Trở về menu chính"]
	var first_go_btn: Button = null
	for b_label in game_over_buttons:
		var btn := _make_button(String(b_label), 9)
		var act := String(b_label)
		btn.pressed.connect(func() -> void:
			ending_overlay.visible = false
			ending_action_selected.emit(act)
		)
		ending_buttons.add_child(btn)
		if first_go_btn == null:
			first_go_btn = btn

	ending_overlay.visible = true
	if first_go_btn != null:
		first_go_btn.grab_focus()
