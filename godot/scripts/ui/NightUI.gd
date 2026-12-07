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
@onready var panel_body: VBoxContainer = $Root/PuzzleOverlay/Card/VBox/Body
@onready var panel_close_btn: Button = $Root/PuzzleOverlay/Card/VBox/CloseBtn

@onready var ending_overlay: ColorRect = $Root/EndingOverlay
@onready var ending_title: Label = $Root/EndingOverlay/Card/VBox/EndingTitle
@onready var ending_body: Label = $Root/EndingOverlay/Card/VBox/EndingBody
@onready var ending_tbc: Label = $Root/EndingOverlay/Card/VBox/ToBeContinue
@onready var ending_buttons: VBoxContainer = $Root/EndingOverlay/Card/VBox/Buttons

var _runtime: Dictionary = {}
var _combo_digits: Array = [0, 0, 0]
var _safe_input: String = ""


func _ready() -> void:
	panel_overlay.visible = false
	ending_overlay.visible = false
	stamina_row.visible = false
	vignette.color = Color(0.65, 0.04, 0.06, 0.0)
	panel_close_btn.pressed.connect(close_active_panel)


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
	return ending_overlay.visible


func close_active_panel() -> void:
	panel_overlay.visible = false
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
	var digit_labels: Array = []
	for idx in range(3):
		var col := VBoxContainer.new()
		var up := Button.new()
		up.text = "+"
		var lbl := Label.new()
		lbl.text = str(_combo_digits[idx])
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var dn := Button.new()
		dn.text = "-"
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
		digit_labels.append(lbl)
	panel_body.add_child(row)

	var confirm := Button.new()
	confirm.text = "Mở khóa tủ điện"
	confirm.pressed.connect(func() -> void:
		var res := Puzzles.set_combo_lock_digits(_runtime, _combo_digits)
		panel_status.text = String(res["messageVi"])
		if bool(res["ok"]):
			get_node("/root/GameSession").has_unsaved_changes = true
	)
	panel_body.add_child(confirm)
	panel_overlay.visible = true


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
	for sw in ["I", "II", "III", "IV", "V", "VI", "VII", "VIII"]:
		var btn := Button.new()
		btn.text = sw
		var sw_id: String = String(sw)
		btn.pressed.connect(func() -> void:
			var res := Puzzles.pull_breaker_switch(_runtime, sw_id)
			panel_status.text = String(res["messageVi"])
			if bool(res["ok"]):
				get_node("/root/GameSession").has_unsaved_changes = true
		)
		grid.add_child(btn)
	panel_body.add_child(grid)

	var power_btn := Button.new()
	power_btn.text = "Bật / Tắt điện các khu chính"
	power_btn.pressed.connect(func() -> void:
		var res := Puzzles.toggle_factory_power(_runtime)
		panel_status.text = String(res["messageVi"])
		if bool(res["ok"]):
			get_node("/root/GameSession").has_unsaved_changes = true
	)
	panel_body.add_child(power_btn)
	panel_overlay.visible = true


func open_safe_panel() -> void:
	if _runtime.is_empty():
		return
	_runtime["activePuzzlePanel"] = "safe"
	_safe_input = ""
	_clear_body()
	panel_title.text = "KÉT ĐIỆN TỬ PHÒNG CHỦ XƯỞNG"
	var inv: Dictionary = _runtime["save"]["inventory"]
	panel_status.text = "Gợi ý trong sổ: 1 ? ? 3 5 ?" if bool(inv["hasDestinyNotebook"]) else "Có vẻ mình cần mật mã gì đó!"

	var disp := Label.new()
	disp.text = "_ _ _ _ _ _"
	disp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel_body.add_child(disp)

	var grid := GridContainer.new()
	grid.columns = 5
	for d in range(10):
		var btn := Button.new()
		btn.text = str(d)
		var digit := str(d)
		btn.pressed.connect(func() -> void:
			if _safe_input.length() < 6:
				_safe_input += digit
				disp.text = _safe_input
		)
		grid.add_child(btn)
	panel_body.add_child(grid)

	var actions := HBoxContainer.new()
	var clr := Button.new()
	clr.text = "Xóa"
	clr.pressed.connect(func() -> void:
		_safe_input = ""
		disp.text = "_ _ _ _ _ _"
	)
	var ok := Button.new()
	ok.text = "Mở két"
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


func open_fragment_assembly_or_notebook() -> void:
	if _runtime.is_empty():
		return
	_clear_body()
	var inv: Dictionary = _runtime["save"]["inventory"]
	var collected: Array = inv["memoryFragmentsCollected"]
	panel_title.text = "TÀI LIỆU & MẢNH KÝ ỨC"

	if collected.size() < 3:
		panel_status.text = "Đã nhặt %d mảnh giấy rời. Hãy tìm thêm trong xưởng." % collected.size()
	else:
		panel_status.text = "Xếp đúng thứ tự 3 mảnh để hiện chỉ dẫn mặt sau:"
		var slots: Array = inv["fragmentBoardSlots"]
		var slots_lbl := Label.new()
		slots_lbl.text = "Ô 1: %s | Ô 2: %s | Ô 3: %s" % [str(slots[0]), str(slots[1]), str(slots[2])]
		slots_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		panel_body.add_child(slots_lbl)

		for s_idx in range(3):
			var row := HBoxContainer.new()
			var lbl := Label.new()
			lbl.text = "Đặt vào Ô %d:" % (s_idx + 1)
			row.add_child(lbl)
			for fid in ["frag_1", "frag_2", "frag_3"]:
				var b := Button.new()
				b.text = fid.replace("frag_", "Mảnh ")
				var slot_i := s_idx
				var f_id: String = String(fid)
				b.pressed.connect(func() -> void:
					var res := Puzzles.place_fragment_in_slot(_runtime, slot_i, f_id)
					panel_status.text = String(res["messageVi"])
					slots_lbl.text = "Ô 1: %s | Ô 2: %s | Ô 3: %s" % [str(slots[0]), str(slots[1]), str(slots[2])]
					if bool(res["ok"]):
						get_node("/root/GameSession").has_unsaved_changes = true
				)
				row.add_child(b)
			panel_body.add_child(row)

	if bool(inv["hasDestinyNotebook"]):
		var nb := Label.new()
		nb.text = "✓ Cuốn sổ định mệnh: Dãy số mật mã két là 112358 (gợi ý 1 ? ? 3 5 ?)."
		nb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		panel_body.add_child(nb)

	var entries: Array = _runtime["save"].get("notebookEntries", [])
	for e in entries:
		var l := Label.new()
		l.text = "• " + String(e)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		panel_body.add_child(l)

	panel_overlay.visible = true


func show_ending_sequence(outcome: Dictionary) -> void:
	panel_overlay.visible = false
	ending_title.text = String(outcome.get("displayTitleVi", "KẾT THÚC"))
	var body_text := String(outcome.get("summaryVi", ""))
	if bool(outcome.get("show2002WitnessFlashback", false)):
		body_text = "[HỒI TƯỞNG NĂM 2002 — GÓC NHÌN NHÂN CHỨNG]\nSự thật về vụ việc năm 2002 hiện lên rõ ràng...\n\n" + body_text
	ending_body.text = body_text
	ending_tbc.visible = bool(outcome.get("showToBeContinueScreen", false))

	for c in ending_buttons.get_children():
		c.queue_free()
	for b_label in outcome.get("buttonsVi", ["Về menu RED-DRESS"]):
		var btn := Button.new()
		btn.text = String(b_label)
		var act := String(b_label)
		btn.pressed.connect(func() -> void:
			ending_overlay.visible = false
			ending_action_selected.emit(act)
		)
		ending_buttons.add_child(btn)

	ending_overlay.visible = true
