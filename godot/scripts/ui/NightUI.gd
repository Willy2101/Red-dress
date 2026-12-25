extends CanvasLayer

signal panel_closed
signal ending_action_selected(action_name: String)

@onready var locker_overlay: ColorRect = $LockerLayer/LockerOverlay
@onready var vignette: ColorRect = $Root/HeartbeatVignette
@onready var bars_box: VBoxContainer = $Root/SurvivalBars
@onready var sanity_bar: ProgressBar = $Root/SurvivalBars/SanityBorder/SanityBg/SanityBar
@onready var stamina_row: HBoxContainer = $Root/SurvivalBars/StaminaRow
@onready var stamina_bar: ProgressBar = $Root/SurvivalBars/StaminaRow/StaminaBorder/StaminaBg/StaminaBar
@onready var breath_label: Label = $Root/SurvivalBars/StaminaRow/BreathLabel

@onready var panel_overlay: ColorRect = $Root/PuzzleOverlay
@onready var panel_card: PanelContainer = $Root/PuzzleOverlay/Card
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
@onready var ending_body: Label = $Root/EndingOverlay/Card/VBox/EndingScroll/EndingBody
@onready var ending_tbc: Label = $Root/EndingOverlay/Card/VBox/ToBeContinue
@onready var ending_buttons: VBoxContainer = $Root/EndingOverlay/Card/VBox/Buttons
@onready var tbc_overlay: ColorRect = $Root/ToBeContinueOverlay
@onready var tbc_skip_btn: Button = $Root/ToBeContinueOverlay/CenterBox/TbcSkipBtn

const FRAG_PAPER_PATHS := {
	"frag_1": "res://assets/sprites/frag_1_paper.png",
	"frag_2": "res://assets/sprites/frag_2_paper.png",
	"frag_3": "res://assets/sprites/frag_3_paper.png",
}

# UI-03: Neutral fragment display labels (not revealing top/middle/bottom order).
const FRAG_NEUTRAL_ORDER := ["frag_2", "frag_3", "frag_1"]
const FRAG_NEUTRAL_LABELS := {
	"frag_2": "Mảnh A",
	"frag_3": "Mảnh B",
	"frag_1": "Mảnh C",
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

const TBC_COOLDOWN_MSEC := 600

var _runtime: Dictionary = {}
var _combo_digits: Array = [0, 0, 0]
var _combo_auto_nonce: int = 0
var _safe_input: String = ""
var _safe_disp_lbl: Label = null
var _safe_submit_btn: Button = null
var _tbc_pending_action: String = ""
var _tbc_nonce: int = 0
var _tbc_opened_msec: int = 0
var _last_esc_close_msec: int = -1000
var _heartbeat_intensity: float = 0.0
var _heartbeat_phase: float = 0.0
var _locker_vis: float = 0.0
var _show_stamina_state: bool = false


func _ready() -> void:
	panel_overlay.visible = false
	ending_overlay.visible = false
	tbc_overlay.visible = false
	flashback_image.visible = false
	fullscreen_jumpscare.visible = false
	red_fade_overlay.visible = false
	stamina_row.visible = false
	locker_overlay.visible = false
	_apply_vignette_shader(0.0, 0.0)
	_apply_locker_shader(0.0)
	panel_close_btn.pressed.connect(close_active_panel)
	if panel_hint_btn != null:
		panel_hint_btn.pressed.connect(_on_panel_hint_pressed)
	if tbc_skip_btn != null:
		tbc_skip_btn.pressed.connect(_on_tbc_skip_requested)


func was_recently_closed_by_esc(window_msec: int = 160) -> bool:
	return (Time.get_ticks_msec() - _last_esc_close_msec) <= window_msec


func _apply_vignette_shader(intensity_val: float, pulse_val: float) -> void:
	var mat := vignette.material as ShaderMaterial
	if mat != null:
		mat.set_shader_parameter("intensity", clampf(intensity_val, 0.0, 1.0))
		mat.set_shader_parameter("pulse", clampf(pulse_val, 0.0, 1.0))
	vignette.visible = intensity_val > 0.005


func _apply_locker_shader(vis_val: float) -> void:
	var mat := locker_overlay.material as ShaderMaterial
	if mat != null:
		mat.set_shader_parameter("visibility", clampf(vis_val, 0.0, 1.0))
	locker_overlay.visible = vis_val > 0.01


func _sync_hud_overlays_visibility() -> void:
	var parent_node := get_parent()
	var hud := parent_node.get_node_or_null("GameHUD") if parent_node != null else null
	var hud_blocking := false
	if hud != null and hud.has_method("is_blocking_input"):
		hud_blocking = bool(hud.call("is_blocking_input"))

	# UI-12: Hide bottom-left SurvivalBars whenever any modal, dialogue, cutscene, or ending is open.
	var hide_hud := (
		panel_overlay.visible
		or ending_overlay.visible
		or tbc_overlay.visible
		or fullscreen_jumpscare.visible
		or hud_blocking
	)
	bars_box.visible = not hide_hud
	stamina_row.visible = _show_stamina_state and not hide_hud


func _process(delta: float) -> void:
	_sync_hud_overlays_visibility()
	if _heartbeat_intensity > 0.01:
		var freq := lerpf(1.4, 3.8, _heartbeat_intensity)
		_heartbeat_phase += delta * freq * TAU
		var pulse := 0.5 + 0.5 * sin(_heartbeat_phase)
		_apply_vignette_shader(_heartbeat_intensity, pulse)
	else:
		_heartbeat_phase = 0.0
		_apply_vignette_shader(0.0, 0.0)

	# UI-14: Smooth 2D locker louver slats overlay when Sang is hiding.
	var want_locker := (
		not _runtime.is_empty()
		and bool(_runtime.get("isHiding", false))
		and not panel_overlay.visible
		and not ending_overlay.visible
		and not tbc_overlay.visible
		and not fullscreen_jumpscare.visible
	)
	var target_vis := 1.0 if want_locker else 0.0
	if absf(_locker_vis - target_vis) > 0.005:
		_locker_vis = move_toward(_locker_vis, target_vis, delta * 7.0)
		_apply_locker_shader(_locker_vis)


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


func _safe_focus(ctrl: Control) -> void:
	if ctrl == null or not is_instance_valid(ctrl) or not ctrl.is_inside_tree():
		return
	ctrl.grab_focus()
	var weak: WeakRef = weakref(ctrl)
	call_deferred("_apply_deferred_focus", weak)


func _apply_deferred_focus(weak: WeakRef) -> void:
	var obj: Variant = weak.get_ref()
	if obj is Control:
		var ctrl := obj as Control
		if ctrl.is_inside_tree() and ctrl.is_visible_in_tree():
			ctrl.grab_focus()


func _make_button(text_vi: String, font_sz: int = 8, is_primary: bool = false) -> Button:
	var btn := Button.new()
	btn.text = text_vi
	btn.add_theme_font_size_override("font_size", font_sz)
	if is_primary:
		btn.theme_type_variation = &"PrimaryButton"
	return btn


func _fade_in_panel() -> void:
	if panel_card == null or DisplayServer.get_name().to_lower() == "headless":
		return
	panel_card.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(panel_card, "modulate:a", 1.0, 0.14).set_trans(Tween.TRANS_SINE)


func _shake_panel_card() -> void:
	if panel_card == null or DisplayServer.get_name().to_lower() == "headless":
		return
	var base_x := panel_card.position.x
	var tw := create_tween()
	tw.tween_property(panel_card, "position:x", base_x - 5.0, 0.035)
	tw.tween_property(panel_card, "position:x", base_x + 5.0, 0.035)
	tw.tween_property(panel_card, "position:x", base_x - 3.0, 0.035)
	tw.tween_property(panel_card, "position:x", base_x + 2.0, 0.035)
	tw.tween_property(panel_card, "position:x", base_x, 0.035)


func _notify_parent_refresh() -> void:
	var parent_node := get_parent()
	if parent_node == null:
		return
	if parent_node.has_method("_refresh_hud"):
		parent_node.call("_refresh_hud")
	if parent_node.has_method("_refresh_powered_lights"):
		parent_node.call("_refresh_powered_lights")


func _input(event: InputEvent) -> void:
	# UI-13: ToBeContinueOverlay cooldown guard (0.6s) against accidental Space/E skip.
	if tbc_overlay.visible:
		var elapsed := Time.get_ticks_msec() - _tbc_opened_msec
		if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel"):
			if elapsed >= TBC_COOLDOWN_MSEC:
				_finish_to_be_continue()
			get_viewport().set_input_as_handled()
		return

	if ending_overlay.visible:
		if event is InputEventKey and event.pressed and not event.echo:
			var kc_e := (event as InputEventKey).keycode
			var pkc_e := (event as InputEventKey).physical_keycode
			if kc_e == KEY_ENTER or kc_e == KEY_KP_ENTER or pkc_e == KEY_ENTER or pkc_e == KEY_KP_ENTER:
				var focused_e := get_viewport().gui_get_focus_owner()
				if focused_e is BaseButton and focused_e.is_visible_in_tree() and not (focused_e as BaseButton).disabled:
					(focused_e as BaseButton).emit_signal("pressed")
					get_viewport().set_input_as_handled()
		return

	if not panel_overlay.visible:
		return

	# UI-11: Esc always closes active puzzle / night Tab panel reliably.
	if event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel"):
		_last_esc_close_msec = Time.get_ticks_msec()
		close_active_panel()
		get_viewport().set_input_as_handled()
		return

	# UI-01: Safe Keypad captures 0-9 / Backspace / Enter in _input() before focused digit buttons eat Enter.
	if not _runtime.is_empty() and str(_runtime.get("activePuzzlePanel", "")) == "safe":
		if event is InputEventKey and event.pressed and not event.echo:
			var kc := (event as InputEventKey).keycode
			var pkc := (event as InputEventKey).physical_keycode
			var key_val := kc if kc != 0 else pkc
			var digit := -1
			if key_val >= KEY_0 and key_val <= KEY_9:
				digit = key_val - KEY_0
			elif key_val >= KEY_KP_0 and key_val <= KEY_KP_9:
				digit = key_val - KEY_KP_0
			if digit >= 0:
				if _safe_input.length() < 6:
					_safe_input += str(digit)
					if _safe_disp_lbl != null:
						_safe_disp_lbl.text = _format_safe_display(_safe_input)
				get_viewport().set_input_as_handled()
				return
			elif key_val == KEY_BACKSPACE:
				if _safe_input.length() > 0:
					_safe_input = _safe_input.substr(0, _safe_input.length() - 1)
					if _safe_disp_lbl != null:
						_safe_disp_lbl.text = _format_safe_display(_safe_input)
				get_viewport().set_input_as_handled()
				return
			elif key_val == KEY_ENTER or key_val == KEY_KP_ENTER:
				if _safe_submit_btn != null:
					_safe_submit_btn.emit_signal("pressed")
				get_viewport().set_input_as_handled()
				return

	# Ensure Enter always activates focused button in other puzzle panels
	if event is InputEventKey and event.pressed and not event.echo:
		var kc_p := (event as InputEventKey).keycode
		var pkc_p := (event as InputEventKey).physical_keycode
		if kc_p == KEY_ENTER or kc_p == KEY_KP_ENTER or pkc_p == KEY_ENTER or pkc_p == KEY_KP_ENTER:
			var focused_p := get_viewport().gui_get_focus_owner()
			if focused_p is BaseButton and focused_p.is_visible_in_tree() and not (focused_p as BaseButton).disabled:
				(focused_p as BaseButton).emit_signal("pressed")
				get_viewport().set_input_as_handled()


func attach_runtime(rt: Dictionary) -> void:
	_runtime = rt
	if not rt.is_empty():
		var saved_digits: Array = rt["save"]["puzzles"]["comboLockDigits"]
		_combo_digits = [int(saved_digits[0]), int(saved_digits[1]), int(saved_digits[2])]


func update_survival_hud(sanity: float, stamina: float, show_stamina: bool, heavy_breath: bool, heartbeat: float, highlight_sanity: bool) -> void:
	sanity_bar.value = sanity
	sanity_bar.modulate = Color(1.0, 0.42, 0.42, 1.0) if highlight_sanity else Color(0.937255, 0.266667, 0.266667, 1.0)
	_show_stamina_state = show_stamina
	stamina_bar.value = stamina
	breath_label.visible = heavy_breath
	_heartbeat_intensity = clampf(heartbeat, 0.0, 1.0)
	_sync_hud_overlays_visibility()


func is_panel_open() -> bool:
	return panel_overlay.visible


func is_ending_open() -> bool:
	return ending_overlay.visible or tbc_overlay.visible


func close_active_panel() -> void:
	_combo_auto_nonce += 1
	panel_overlay.visible = false
	_safe_disp_lbl = null
	_safe_submit_btn = null
	if not _runtime.is_empty():
		_runtime["activePuzzlePanel"] = null
		_runtime["isTabOpen"] = false
	_sync_hud_overlays_visibility()
	panel_closed.emit()


func _clear_body() -> void:
	for c in panel_body.get_children():
		c.queue_free()
		panel_body.remove_child(c)


func _format_safe_display(raw: String) -> String:
	var chars: PackedStringArray = []
	for i in range(6):
		if i < raw.length():
			chars.append(raw.substr(i, 1))
		else:
			chars.append("_")
	return " ".join(chars)


func _set_puzzle_backdrop_mode(is_realtime_puzzle: bool) -> void:
	panel_overlay.color = Color(0.0156863, 0.0196078, 0.0313726, 0.42 if is_realtime_puzzle else 0.86)
	if panel_card != null:
		var half_w := 152.0 if is_realtime_puzzle else 194.0
		panel_card.offset_left = -half_w
		panel_card.offset_right = half_w


func open_combo_lock() -> void:
	if _runtime.is_empty():
		return
	_combo_auto_nonce += 1
	_runtime["activePuzzlePanel"] = "combo_lock"
	_set_puzzle_backdrop_mode(true)
	_clear_body()
	panel_title.text = "KHÓA SỐ TỦ ĐIỆN (3 SỐ)"
	panel_status.text = "Bấm + / - để xoay từng số (số đang xoay tự lưu khi thoát Esc)."

	var saved_digits: Array = _runtime["save"]["puzzles"]["comboLockDigits"]
	_combo_digits = [int(saved_digits[0]), int(saved_digits[1]), int(saved_digits[2])]

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	var first_up: Button = null
	for idx in range(3):
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 3)
		var up := _make_button("+", 9)
		up.custom_minimum_size = Vector2(36, 0)
		var box := PanelContainer.new()
		box.theme_type_variation = &"DigitBox"
		var lbl := _make_label(str(_combo_digits[idx]), 12)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(lbl)
		var dn := _make_button("-", 9)
		dn.custom_minimum_size = Vector2(36, 0)
		var i := idx
		up.pressed.connect(func() -> void:
			_combo_digits[i] = (_combo_digits[i] + 1) % 10
			lbl.text = str(_combo_digits[i])
			# UI-06: Persist partial digits immediately so Esc never loses progress.
			_runtime["save"]["puzzles"]["comboLockDigits"] = [int(_combo_digits[0]), int(_combo_digits[1]), int(_combo_digits[2])]
		)
		dn.pressed.connect(func() -> void:
			_combo_digits[i] = (_combo_digits[i] + 9) % 10
			lbl.text = str(_combo_digits[i])
			_runtime["save"]["puzzles"]["comboLockDigits"] = [int(_combo_digits[0]), int(_combo_digits[1]), int(_combo_digits[2])]
		)
		col.add_child(up)
		col.add_child(box)
		col.add_child(dn)
		row.add_child(col)
		if first_up == null:
			first_up = up
	panel_body.add_child(row)

	var confirm := _make_button("Mở khóa tủ điện", 8, true)
	confirm.pressed.connect(func() -> void:
		var res := Puzzles.set_combo_lock_digits(_runtime, _combo_digits)
		if bool(res["ok"]):
			panel_status.text = String(res["messageVi"]) + " Đang mở Bảng Cầu dao..."
			confirm.disabled = true
			var gs := get_node_or_null("/root/GameSession")
			if gs != null:
				gs.has_unsaved_changes = true
			_notify_parent_refresh()
			# UI-13: Auto-transition straight to Breaker Panel after unlocking 112.
			_combo_auto_nonce += 1
			var my_nonce := _combo_auto_nonce
			if DisplayServer.get_name().to_lower() == "headless":
				open_breaker_panel()
			else:
				get_tree().create_timer(0.35).timeout.connect(func() -> void:
					if _combo_auto_nonce == my_nonce and panel_overlay.visible and str(_runtime.get("activePuzzlePanel", "")) == "combo_lock":
						open_breaker_panel()
				, CONNECT_ONE_SHOT)
		else:
			panel_status.text = String(res["messageVi"])
			_shake_panel_card()
	)
	panel_body.add_child(confirm)
	panel_overlay.visible = true
	_sync_hud_overlays_visibility()
	_fade_in_panel()
	if first_up != null:
		_safe_focus(first_up)


func _refresh_breaker_btn_visual(btn: Button, sw_id: String, done_arr: Array) -> void:
	if done_arr.has(sw_id):
		btn.text = "✓ " + sw_id
		btn.modulate = Color(0.55, 1.0, 0.72, 1.0)
	else:
		btn.text = sw_id
		btn.modulate = Color(1.0, 1.0, 1.0, 1.0)


func _format_breaker_progress(done_arr: Array) -> String:
	var bal := BalanceConfig.load_balance()
	var order: Array = bal["puzzles"]["breakerOrder"]
	var parts: PackedStringArray = []
	for step_sw in order:
		var sid := String(step_sw)
		if done_arr.has(sid):
			parts.append("%s ✓" % sid)
		else:
			parts.append("%s ○" % sid)
	return "Tiến trình: " + "  →  ".join(parts)


func open_breaker_panel() -> void:
	if _runtime.is_empty():
		return
	_runtime["activePuzzlePanel"] = "breaker"
	_set_puzzle_backdrop_mode(true)
	_clear_body()
	panel_title.text = "BẢNG CẦU DAO PHÒNG ĐIỆN"
	var puz: Dictionary = _runtime["save"]["puzzles"]
	panel_status.text = "Gạt đúng thứ tự trên biển sơ đồ điện." if not bool(puz["breakerSolved"]) else "Cầu dao đã xong — có thể bật/tắt nguồn."

	# UI-09: Live visual progress strip III ○ -> V ○ -> VIII ○
	var prog_lbl := _make_label(_format_breaker_progress(puz.get("breakerStepsDone", [])), 8)
	prog_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prog_lbl.add_theme_color_override("font_color", Color(0.52549, 0.937255, 0.67451, 1.0) if bool(puz["breakerSolved"]) else Color(0.996078, 0.941176, 0.541176, 1.0))
	panel_body.add_child(prog_lbl)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 4)
	var sw_buttons: Dictionary = {}
	var first_sw: Button = null
	for sw in ["I", "II", "III", "IV", "V", "VI", "VII", "VIII"]:
		var sw_id: String = String(sw)
		var btn := _make_button(sw_id, 8)
		btn.custom_minimum_size = Vector2(54, 0)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_refresh_breaker_btn_visual(btn, sw_id, puz.get("breakerStepsDone", []))
		sw_buttons[sw_id] = btn
		btn.pressed.connect(func() -> void:
			var se_b := get_node_or_null("/root/SoundEngine")
			if se_b != null:
				se_b.play_breaker_clunk()
			var res := Puzzles.pull_breaker_switch(_runtime, sw_id)
			panel_status.text = String(res["messageVi"])
			var cur_done: Array = _runtime["save"]["puzzles"].get("breakerStepsDone", [])
			prog_lbl.text = _format_breaker_progress(cur_done)
			if bool(_runtime["save"]["puzzles"].get("breakerSolved", false)):
				prog_lbl.add_theme_color_override("font_color", Color(0.52549, 0.937255, 0.67451, 1.0))
			for k in sw_buttons.keys():
				_refresh_breaker_btn_visual(sw_buttons[k], String(k), cur_done)
			if bool(res["ok"]):
				var gs := get_node_or_null("/root/GameSession")
				if gs != null:
					gs.has_unsaved_changes = true
				# UI-13: Immediately refresh parent objectives HUD & powered lights!
				_notify_parent_refresh()
			else:
				_shake_panel_card()
		)
		grid.add_child(btn)
		if first_sw == null:
			first_sw = btn
	panel_body.add_child(grid)

	var power_btn := _make_button("Bật / Tắt điện các khu chính", 8, true)
	power_btn.pressed.connect(func() -> void:
		var se_p := get_node_or_null("/root/SoundEngine")
		if se_p != null:
			se_p.play_breaker_clunk()
		var res := Puzzles.toggle_factory_power(_runtime)
		panel_status.text = String(res["messageVi"])
		if bool(res["ok"]):
			var se_k := get_node_or_null("/root/SoundEngine")
			if se_k != null:
				se_k.play_sfx("pickup_chime", 0.85)
			var gs := get_node_or_null("/root/GameSession")
			if gs != null:
				gs.has_unsaved_changes = true
			_notify_parent_refresh()
		else:
			_shake_panel_card()
	)
	panel_body.add_child(power_btn)
	panel_overlay.visible = true
	_sync_hud_overlays_visibility()
	_fade_in_panel()
	if first_sw != null:
		_safe_focus(first_sw)


func open_safe_panel() -> void:
	if _runtime.is_empty():
		return
	_runtime["activePuzzlePanel"] = "safe"
	_safe_input = ""
	_set_puzzle_backdrop_mode(true)
	_clear_body()
	panel_title.text = "KÉT ĐIỆN TỬ PHÒNG CHỦ XƯỞNG"
	var inv: Dictionary = _runtime["save"]["inventory"]
	panel_status.text = "Gợi ý nhòe trong sổ: 1 ? ? 3 5 ? (bấm nút hoặc gõ 0–9, Backspace, Enter)" if bool(inv["hasDestinyNotebook"]) else "Có vẻ mình cần mật mã gì đó!"

	var disp_box := PanelContainer.new()
	disp_box.theme_type_variation = &"DigitBox"
	var disp := _make_label("_ _ _ _ _ _", 11)
	disp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	disp_box.add_child(disp)
	_safe_disp_lbl = disp
	panel_body.add_child(disp_box)

	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	var first_digit_btn: Button = null
	for d in range(10):
		var digit := str(d)
		var btn := _make_button(digit, 8)
		btn.custom_minimum_size = Vector2(36, 0)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.pressed.connect(func() -> void:
			if _safe_input.length() < 6:
				_safe_input += digit
				disp.text = _format_safe_display(_safe_input)
		)
		grid.add_child(btn)
		if first_digit_btn == null:
			first_digit_btn = btn
	panel_body.add_child(grid)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 6)
	var clr := _make_button("Xóa [Backspace]", 8)
	clr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clr.pressed.connect(func() -> void:
		_safe_input = ""
		disp.text = "_ _ _ _ _ _"
	)
	var ok := _make_button("Mở két [Enter]", 8, true)
	ok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_safe_submit_btn = ok
	ok.pressed.connect(func() -> void:
		var res := Puzzles.inspect_or_unlock_safe(_runtime, _safe_input if _safe_input != "" else null)
		panel_status.text = String(res["messageVi"])
		if bool(res["ok"]):
			var se_k := get_node_or_null("/root/SoundEngine")
			if se_k != null:
				se_k.play_sfx("pickup_chime", 0.85)
			var gs := get_node_or_null("/root/GameSession")
			if gs != null:
				gs.has_unsaved_changes = true
			_notify_parent_refresh()
		else:
			_shake_panel_card()
	)
	actions.add_child(clr)
	actions.add_child(ok)
	panel_body.add_child(actions)
	panel_overlay.visible = true
	_sync_hud_overlays_visibility()
	_fade_in_panel()
	if first_digit_btn != null:
		_safe_focus(first_digit_btn)


func _format_slot_label(val: Variant) -> String:
	if val == null:
		return "Trống"
	return String(FRAG_NEUTRAL_LABELS.get(String(val), "Mảnh"))


func _make_frag_tex_rect(fid: Variant, min_sz: Vector2 = Vector2(118, 28)) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.custom_minimum_size = min_sz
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
			board_box.add_child(_make_frag_tex_rect(val, Vector2(124, 28)))
		else:
			var empty_box := PanelContainer.new()
			empty_box.theme_type_variation = &"DigitBox"
			empty_box.custom_minimum_size = Vector2(124, 28)
			var empty_lbl := _make_label("Ô %d · Trống" % (i + 1), 7)
			empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			empty_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			empty_lbl.add_theme_color_override("font_color", Color(0.796078, 0.835294, 0.882353, 1.0))
			empty_box.add_child(empty_lbl)
			board_box.add_child(empty_box)


func _refresh_frag_selector_styles(btn_rows: Array, slots: Array) -> void:
	for s_idx in range(btn_rows.size()):
		var row_map: Dictionary = btn_rows[s_idx]
		var placed: Variant = slots[s_idx] if s_idx < slots.size() else null
		for fid in row_map.keys():
			var b: Button = row_map[fid]
			if placed != null and String(placed) == String(fid):
				b.theme_type_variation = &"PrimaryButton"
			else:
				b.theme_type_variation = &""


func open_fragment_assembly_or_notebook() -> void:
	if _runtime.is_empty():
		return
	_set_puzzle_backdrop_mode(false)
	_clear_body()
	var inv: Dictionary = _runtime["save"]["inventory"]
	var collected: Array = inv["memoryFragmentsCollected"]
	panel_title.text = "TÀI LIỆU & MẢNH KÝ ỨC"

	var focus_target: Control = panel_close_btn
	if collected.size() < 3:
		# Never reveal total number of fragments when collecting.
		panel_status.text = "Đã nhặt %d mảnh giấy rời. Hãy tiếp tục tìm kiếm trong xưởng." % collected.size() if collected.size() > 0 else "Chưa nhặt mảnh giấy cũ nào."
		for i in range(collected.size()):
			var fid: Variant = collected[i]
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 6)
			row.add_child(_make_frag_tex_rect(fid, Vector2(104, 26)))
			var info_lbl := _make_label("Mẩu giấy rời #%d — giữ lại để đối chiếu vết rách khi có đủ mảnh." % (i + 1), 7)
			info_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(info_lbl)
			panel_body.add_child(row)
	else:
		# UI-03: Compact 2-column layout with neutral labels (Mảnh A / B / C), no order spoilers.
		panel_status.text = "Quan sát vết rách ở cột trái và chọn mảnh đặt vào từng ô (Ô 1 → Ô 3):"
		var slots: Array = inv["fragmentBoardSlots"]

		var two_col := HBoxContainer.new()
		two_col.add_theme_constant_override("separation", 8)

		# Left column: Visual 3-slot torn paper stack
		var left_col := VBoxContainer.new()
		left_col.custom_minimum_size = Vector2(132, 0)
		left_col.add_theme_constant_override("separation", 2)
		var left_hdr := _make_label("KHUNG GHÉP (TRÊN → DƯỚI)", 7)
		left_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		left_hdr.add_theme_color_override("font_color", Color(0.996078, 0.941176, 0.541176, 1.0))
		left_col.add_child(left_hdr)

		var board_preview := VBoxContainer.new()
		board_preview.add_theme_constant_override("separation", 1)
		board_preview.alignment = BoxContainer.ALIGNMENT_CENTER
		_refresh_board_preview(board_preview, slots)
		left_col.add_child(board_preview)
		two_col.add_child(left_col)

		# Right column: Compact slot selectors with neutral labels A / B / C
		var right_col := VBoxContainer.new()
		right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		right_col.add_theme_constant_override("separation", 4)

		var slots_lbl := _make_label("Ô 1: %s · Ô 2: %s · Ô 3: %s" % [_format_slot_label(slots[0]), _format_slot_label(slots[1]), _format_slot_label(slots[2])], 7)
		slots_lbl.add_theme_color_override("font_color", Color(0.796078, 0.835294, 0.882353, 1.0))
		right_col.add_child(slots_lbl)

		var btn_rows: Array = []
		var first_frag_btn: Button = null
		for s_idx in range(3):
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 3)
			var lbl := _make_label("Ô %d:" % (s_idx + 1), 8)
			lbl.custom_minimum_size = Vector2(28, 0)
			lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
			row.add_child(lbl)
			var row_map: Dictionary = {}
			for fid in FRAG_NEUTRAL_ORDER:
				var f_id: String = String(fid)
				var b := _make_button(String(FRAG_NEUTRAL_LABELS[f_id]), 7)
				b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				var slot_i := s_idx
				b.pressed.connect(func() -> void:
					var res := Puzzles.place_fragment_in_slot(_runtime, slot_i, f_id)
					panel_status.text = String(res["messageVi"])
					slots_lbl.text = "Ô 1: %s · Ô 2: %s · Ô 3: %s" % [_format_slot_label(slots[0]), _format_slot_label(slots[1]), _format_slot_label(slots[2])]
					_refresh_board_preview(board_preview, slots)
					_refresh_frag_selector_styles(btn_rows, slots)
					if bool(res["ok"]):
						var gs := get_node_or_null("/root/GameSession")
						if gs != null:
							gs.has_unsaved_changes = true
				)
				row.add_child(b)
				row_map[f_id] = b
				if first_frag_btn == null:
					first_frag_btn = b
			btn_rows.append(row_map)
			right_col.add_child(row)

		_refresh_frag_selector_styles(btn_rows, slots)
		two_col.add_child(right_col)
		panel_body.add_child(two_col)
		if first_frag_btn != null:
			focus_target = first_frag_btn

	# UI-03: NEVER leak the safe password 112358 here; only show the blurred hint 1 ? ? 3 5 ?.
	if bool(inv["hasDestinyNotebook"]):
		var nb_lbl := _make_label("✓ Cuốn sổ định mệnh: Dãy số bị nhòe «1 ? ? 3 5 ?» — tìm ghi chú quy luật số tại bàn Phòng Chủ xưởng.", 7)
		nb_lbl.add_theme_color_override("font_color", Color(0.52549, 0.937255, 0.67451, 1.0))
		panel_body.add_child(nb_lbl)

	var entries: Array = _runtime["save"].get("notebookEntries", [])
	for e in entries:
		panel_body.add_child(_make_label("• " + String(e), 7))

	panel_overlay.visible = true
	_sync_hud_overlays_visibility()
	_fade_in_panel()
	if focus_target != null:
		_safe_focus(focus_target)


func _enter_to_be_continue(act: String) -> void:
	ending_overlay.visible = false
	flashback_image.visible = false
	_tbc_pending_action = act
	_tbc_nonce += 1
	_tbc_opened_msec = Time.get_ticks_msec()
	var my_nonce := _tbc_nonce
	tbc_overlay.visible = true
	_sync_hud_overlays_visibility()

	# UI-13: 0.6s anti-skip cooldown so Space/E from "Tiếp tục" cannot skip to be continue...
	if tbc_skip_btn != null:
		tbc_skip_btn.disabled = true
		tbc_skip_btn.modulate.a = 0.25
		get_tree().create_timer(0.6).timeout.connect(func() -> void:
			if _tbc_nonce == my_nonce and tbc_overlay.visible and tbc_skip_btn != null:
				tbc_skip_btn.disabled = false
				tbc_skip_btn.modulate.a = 1.0
				_safe_focus(tbc_skip_btn)
		, CONNECT_ONE_SHOT)

	get_tree().create_timer(3.8).timeout.connect(func() -> void:
		if _tbc_nonce == my_nonce and tbc_overlay.visible:
			_finish_to_be_continue()
	, CONNECT_ONE_SHOT)


func _on_tbc_skip_requested() -> void:
	if (Time.get_ticks_msec() - _tbc_opened_msec) < TBC_COOLDOWN_MSEC:
		return
	_finish_to_be_continue()


func _finish_to_be_continue() -> void:
	if not tbc_overlay.visible:
		return
	tbc_overlay.visible = false
	_sync_hud_overlays_visibility()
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
	var btns: Array = outcome.get("buttonsVi", ["Về menu RED-DRESS"])
	for idx in range(btns.size()):
		var act := String(btns[idx])
		var btn := _make_button("Tiếp tục" if show_tbc else act, 9, idx == 0)
		btn.pressed.connect(func() -> void:
			if show_tbc:
				_enter_to_be_continue(act)
			else:
				ending_overlay.visible = false
				_sync_hud_overlays_visibility()
				ending_action_selected.emit(act)
		)
		ending_buttons.add_child(btn)
		if first_end_btn == null:
			first_end_btn = btn
	if first_end_btn != null:
		_safe_focus(first_end_btn)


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
	var next_btn := _make_button("Tiếp theo (%d/%d)" % [step_idx + 1, FLASHBACK_2002_FRAMES.size()], 9, true)
	next_btn.pressed.connect(func() -> void:
		_render_flashback_step(outcome, step_idx + 1)
	)
	ending_buttons.add_child(next_btn)
	_safe_focus(next_btn)


func show_ending_sequence(outcome: Dictionary) -> void:
	panel_overlay.visible = false
	tbc_overlay.visible = false
	fullscreen_jumpscare.visible = false
	red_fade_overlay.visible = false
	ending_overlay.color = Color(0.0156863, 0.0117647, 0.0196078, 0.96)
	ending_overlay.visible = true
	_sync_hud_overlays_visibility()
	if bool(outcome.get("show2002WitnessFlashback", false)):
		_render_flashback_step(outcome, 0)
	else:
		_render_ending_summary(outcome)


func play_fullscreen_jumpscare_then_game_over(outcome: Dictionary) -> void:
	panel_overlay.visible = false
	ending_overlay.visible = false
	bars_box.visible = false
	stamina_row.visible = false
	_apply_locker_shader(0.0)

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

	ending_overlay.color = Color(0.22, 0.01, 0.02, 0.96)
	ending_title.text = "GAME OVER"
	ending_body.text = String(outcome.get("summaryVi", "Ma áo đỏ đã bắt được bạn."))
	ending_tbc.visible = false

	for c in ending_buttons.get_children():
		c.queue_free()
	# UI-09: Exact bad-ending button labels per REQUIREMENTS.md & DECISIONS.md ADR-003.
	var game_over_buttons := ["Quay lại trước đó", "Trở về menu chính"]
	var first_go_btn: Button = null
	for idx in range(game_over_buttons.size()):
		var act := String(game_over_buttons[idx])
		var btn := _make_button(act, 9, idx == 0)
		btn.pressed.connect(func() -> void:
			ending_overlay.visible = false
			_sync_hud_overlays_visibility()
			ending_action_selected.emit(act)
		)
		ending_buttons.add_child(btn)
		if first_go_btn == null:
			first_go_btn = btn

	ending_overlay.visible = true
	_sync_hud_overlays_visibility()
	if first_go_btn != null:
		_safe_focus(first_go_btn)
