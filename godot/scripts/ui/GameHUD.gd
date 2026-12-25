extends CanvasLayer

signal dialogue_finished
signal cutscene_finished

@onready var header_panel: PanelContainer = $Root/TopLeftHud
@onready var title_label: Label = $Root/TopLeftHud/VBox/TitleLabel
@onready var objectives_label: Label = $Root/TopLeftHud/VBox/ObjectivesLabel
@onready var top_right_panel: PanelContainer = $Root/TopRightHud
@onready var top_right_title: Label = $Root/TopRightHud/VBox/TopRightTitle
@onready var top_right_body: Label = $Root/TopRightHud/VBox/TopRightBody
@onready var mission_widget: Control = $Root/MissionWidget
@onready var mission_toggle_btn: Button = $Root/MissionWidget/MissionToggleBtn
@onready var mission_dot: ColorRect = $Root/MissionWidget/MissionToggleBtn/MissionDot
@onready var mission_drawer: PanelContainer = $Root/MissionWidget/MissionDrawer
@onready var drawer_title: Label = $Root/MissionWidget/MissionDrawer/VBox/DrawerTitle
@onready var drawer_body: Label = $Root/MissionWidget/MissionDrawer/VBox/DrawerBody
@onready var prompt_pill: PanelContainer = $Root/PromptPill
@onready var prompt_label: Label = $Root/PromptPill/PromptLabel
@onready var bubble_panel: PanelContainer = $Root/OverheadBubble
@onready var bubble_label: Label = $Root/OverheadBubble/BubbleLabel

@onready var dialogue_panel: PanelContainer = $Root/DialoguePanel
@onready var speaker_label: Label = $Root/DialoguePanel/VBox/SpeakerLabel
@onready var dialogue_text: Label = $Root/DialoguePanel/VBox/DialogueScroll/DialogueText
@onready var dialogue_hint_next: Label = $Root/DialoguePanel/VBox/HintNext

@onready var cutscene_overlay: ColorRect = $Root/CutsceneOverlay
@onready var cutscene_card: PanelContainer = $Root/CutsceneOverlay/Card
@onready var cutscene_title: Label = $Root/CutsceneOverlay/Card/VBox/CutsceneTitle
@onready var cutscene_body: Label = $Root/CutsceneOverlay/Card/VBox/CutsceneScroll/CutsceneBody
@onready var cutscene_image: TextureRect = $Root/CutsceneOverlay/Card/VBox/CutsceneImage
@onready var letterbox_top: ColorRect = $Root/CutsceneOverlay/LetterboxTop
@onready var letterbox_bottom: ColorRect = $Root/CutsceneOverlay/LetterboxBottom
@onready var cutscene_btn: Button = $Root/CutsceneOverlay/Card/VBox/FooterMargin/FooterVBox/CutsceneBtn
@onready var cutscene_skip_btn: Button = $Root/CutsceneOverlay/Card/VBox/FooterMargin/FooterVBox/CutsceneSkipBtn

@onready var choice_overlay: ColorRect = $Root/ChoiceOverlay
@onready var choice_card: PanelContainer = $Root/ChoiceOverlay/Card
@onready var choice_title: Label = $Root/ChoiceOverlay/Card/VBox/ChoiceTitle
@onready var choice_body: Label = $Root/ChoiceOverlay/Card/VBox/ChoiceScroll/ChoiceMargin/ChoiceInner/ChoiceBody
@onready var choice_buttons: VBoxContainer = $Root/ChoiceOverlay/Card/VBox/ChoiceScroll/ChoiceMargin/ChoiceInner/ChoiceButtons

@onready var tab_overlay: ColorRect = $Root/TabOverlay
@onready var tab_card: PanelContainer = $Root/TabOverlay/Card
@onready var tab_hint_label: Label = $Root/TabOverlay/Card/VBox/TabHintLabel
@onready var tab_body: Label = $Root/TabOverlay/Card/VBox/TabScroll/TabBody
@onready var tab_hint_btn: Button = $Root/TabOverlay/Card/VBox/FooterMargin/FooterRow/TabHintBtn
@onready var tab_close_btn: Button = $Root/TabOverlay/Card/VBox/FooterMargin/FooterRow/TabCloseBtn

@onready var pause_overlay: ColorRect = $Root/PauseOverlay
@onready var pause_card: PanelContainer = $Root/PauseOverlay/Card
@onready var pause_resume_btn: Button = $Root/PauseOverlay/Card/VBox/ResumeBtn
@onready var pause_save_btn: Button = $Root/PauseOverlay/Card/VBox/SaveBtn
@onready var pause_hint_btn: Button = $Root/PauseOverlay/Card/VBox/HintBtn
@onready var pause_keys_btn: Button = $Root/PauseOverlay/Card/VBox/KeysBtn
@onready var pause_settings_btn: Button = $Root/PauseOverlay/Card/VBox/SettingsBtn
@onready var pause_menu_btn: Button = $Root/PauseOverlay/Card/VBox/MenuBtn
@onready var settings_modal: ColorRect = $Root/SettingsModal
@onready var toast_label: Label = $Root/ToastLabel

const TYPEWRITER_CHARS_PER_SEC := 52.0

var _dialogue_queue: Array = []
var _dialogue_idx: int = 0
var _dialogue_cb: Callable = Callable()
var _dialogue_typing: bool = false
var _dialogue_char_accum: float = 0.0
var _dialogue_tick_accum: float = 0.0
var _dialogue_total_chars: int = 0

var _cutscene_cb: Callable = Callable()
var _choice_esc_cb: Callable = Callable()
var _bubble_timer: float = 0.0
var _toast_timer: float = 0.0
var _hud_active: bool = false
var _is_night_hud: bool = false
var _mission_drawer_open: bool = false
var _last_mission_signature: String = ""
var _current_prompt: String = ""
var _esc_handled_msec: int = -1000
var _pause_return_btn: Control = null


func _ready() -> void:
	dialogue_panel.visible = false
	cutscene_overlay.visible = false
	choice_overlay.visible = false
	tab_overlay.visible = false
	pause_overlay.visible = false
	prompt_pill.visible = false
	bubble_panel.visible = false
	toast_label.visible = false
	header_panel.visible = false
	top_right_panel.visible = false
	if mission_widget != null:
		mission_widget.visible = false
	if mission_drawer != null:
		mission_drawer.visible = false
	if mission_toggle_btn != null:
		mission_toggle_btn.pressed.connect(toggle_mission_drawer)
	if tab_hint_label != null:
		tab_hint_label.visible = false
	if cutscene_skip_btn != null:
		cutscene_skip_btn.visible = false

	cutscene_btn.pressed.connect(_finish_cutscene)
	if cutscene_skip_btn != null:
		cutscene_skip_btn.pressed.connect(_finish_cutscene)
	tab_close_btn.pressed.connect(_close_tab_modal)
	if tab_hint_btn != null:
		tab_hint_btn.pressed.connect(_on_tab_hint_pressed)
	pause_resume_btn.pressed.connect(_close_pause_overlay)
	pause_save_btn.pressed.connect(_on_pause_save)
	if pause_hint_btn != null:
		pause_hint_btn.pressed.connect(_on_pause_hint)
	if pause_keys_btn != null:
		pause_keys_btn.pressed.connect(_on_pause_keys)
	if pause_settings_btn != null:
		pause_settings_btn.pressed.connect(_on_pause_settings)
	pause_menu_btn.pressed.connect(_on_pause_return_menu)
	if settings_modal != null and settings_modal.has_signal("closed"):
		settings_modal.closed.connect(_on_settings_modal_closed)

	_wire_pause_focus_loop()
	_wire_tab_focus_loop()


func _wire_pause_focus_loop() -> void:
	var btns: Array[Control] = []
	for b in [pause_resume_btn, pause_save_btn, pause_hint_btn, pause_keys_btn, pause_settings_btn, pause_menu_btn]:
		if b != null:
			btns.append(b)
	for i in range(btns.size()):
		var prev_b := btns[(i - 1 + btns.size()) % btns.size()]
		var next_b := btns[(i + 1) % btns.size()]
		btns[i].focus_neighbor_top = prev_b.get_path()
		btns[i].focus_neighbor_bottom = next_b.get_path()
		btns[i].focus_previous = prev_b.get_path()
		btns[i].focus_next = next_b.get_path()


func _wire_tab_focus_loop() -> void:
	if tab_hint_btn == null or tab_close_btn == null:
		return
	tab_hint_btn.focus_neighbor_right = tab_close_btn.get_path()
	tab_hint_btn.focus_neighbor_left = tab_close_btn.get_path()
	tab_close_btn.focus_neighbor_left = tab_hint_btn.get_path()
	tab_close_btn.focus_neighbor_right = tab_hint_btn.get_path()


func _fade_in_card(card: Control) -> void:
	if card == null or DisplayServer.get_name().to_lower() == "headless":
		return
	card.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(card, "modulate:a", 1.0, 0.14).set_trans(Tween.TRANS_SINE)


func _is_night_ui_blocking() -> bool:
	var parent_node := get_parent()
	if parent_node == null:
		return false
	var nui := parent_node.get_node_or_null("NightUI")
	if nui == null:
		return false
	var panel_open := bool(nui.call("is_panel_open")) if nui.has_method("is_panel_open") else false
	var ending_open := bool(nui.call("is_ending_open")) if nui.has_method("is_ending_open") else false
	return panel_open or ending_open


func _is_fullscreen_modal_open() -> bool:
	return (
		cutscene_overlay.visible
		or choice_overlay.visible
		or tab_overlay.visible
		or pause_overlay.visible
		or (settings_modal != null and settings_modal.visible)
		or _is_night_ui_blocking()
	)


func _sync_hud_visibility() -> void:
	var modal_open := _is_fullscreen_modal_open()
	var blocking := is_blocking_input() or _is_night_ui_blocking()
	# TASK-009: Minimal HUD hides both top corner boxes completely; only left-edge Mission icon remains in active play.
	header_panel.visible = false
	top_right_panel.visible = false
	if mission_widget != null:
		var show_mission := _hud_active and not modal_open and not dialogue_panel.visible
		mission_widget.visible = show_mission
		if mission_drawer != null:
			mission_drawer.visible = show_mission and _mission_drawer_open
	# UI-12: Hide bottom [E] prompt whenever dialogue or any modal is open.
	prompt_pill.visible = (_current_prompt != "" and not blocking)


func _process(delta: float) -> void:
	if _bubble_timer > 0.0:
		_bubble_timer -= delta
		_position_overhead_bubble()
		if _bubble_timer <= 0.0:
			bubble_panel.visible = false
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			toast_label.visible = false
	if dialogue_panel.visible and _dialogue_typing:
		_dialogue_char_accum += delta * TYPEWRITER_CHARS_PER_SEC
		_dialogue_tick_accum += delta
		var next_chars := int(floor(_dialogue_char_accum))
		if next_chars >= _dialogue_total_chars:
			dialogue_text.visible_characters = -1
			_dialogue_typing = false
			if dialogue_hint_next != null:
				dialogue_hint_next.text = "[E / Space] Tiếp tục"
		elif next_chars > dialogue_text.visible_characters:
			dialogue_text.visible_characters = next_chars
			if _dialogue_tick_accum >= 0.07:
				_dialogue_tick_accum = 0.0
				var se := get_node_or_null("/root/SoundEngine")
				if se != null:
					se.play_sfx("dialogue_tick", 0.42)
	_sync_hud_visibility()


func _input(event: InputEvent) -> void:
	if settings_modal != null and settings_modal.visible:
		return

	# Cutscene confirmation & skip (UI-01, UI-10)
	if cutscene_overlay.visible:
		if cutscene_skip_btn != null and cutscene_skip_btn.visible and (event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel")):
			_esc_handled_msec = Time.get_ticks_msec()
			_finish_cutscene()
			get_viewport().set_input_as_handled()
			return
		if cutscene_btn.visible and (event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")):
			_finish_cutscene()
			get_viewport().set_input_as_handled()
			return
		return

	# Esc closes ChoiceOverlay / TabOverlay / PauseOverlay / MissionDrawer directly (UI-01, UI-11, TASK-009)
	if event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel"):
		if choice_overlay.visible:
			_esc_handled_msec = Time.get_ticks_msec()
			choice_overlay.visible = false
			var esc_cb := _choice_esc_cb
			_choice_esc_cb = Callable()
			_sync_hud_visibility()
			if esc_cb.is_valid():
				esc_cb.call()
			get_viewport().set_input_as_handled()
			return
		if tab_overlay.visible:
			_esc_handled_msec = Time.get_ticks_msec()
			_close_tab_modal()
			get_viewport().set_input_as_handled()
			return
		if pause_overlay.visible:
			_esc_handled_msec = Time.get_ticks_msec()
			_close_pause_overlay()
			get_viewport().set_input_as_handled()
			return
		if _mission_drawer_open and _hud_active and not is_blocking_input() and not _is_night_ui_blocking():
			_esc_handled_msec = Time.get_ticks_msec()
			set_mission_drawer_open(false)
			get_viewport().set_input_as_handled()
			return

	# Q toggles the compact left-edge MissionDrawer during active gameplay (TASK-009)
	if event is InputEventKey and event.pressed and not event.echo:
		var kc_q := (event as InputEventKey).keycode
		var pkc_q := (event as InputEventKey).physical_keycode
		if (kc_q == KEY_Q or pkc_q == KEY_Q) and _hud_active and not is_blocking_input() and not _is_night_ui_blocking():
			toggle_mission_drawer()
			get_viewport().set_input_as_handled()
			return

	# Ensure Enter always activates focused button inside HUD overlays
	if (choice_overlay.visible or tab_overlay.visible or pause_overlay.visible) and event is InputEventKey and event.pressed and not event.echo:
		var kc := (event as InputEventKey).keycode
		var pkc := (event as InputEventKey).physical_keycode
		if kc == KEY_ENTER or kc == KEY_KP_ENTER or pkc == KEY_ENTER or pkc == KEY_KP_ENTER:
			var focused := get_viewport().gui_get_focus_owner()
			if focused is BaseButton and focused.is_visible_in_tree() and not (focused as BaseButton).disabled:
				(focused as BaseButton).emit_signal("pressed")
				get_viewport().set_input_as_handled()


func show_gameplay_hud(title_vi: String, lines: Array) -> void:
	_hud_active = true
	var parent_node := get_parent()
	_is_night_hud = title_vi.begins_with("ĐÊM") or (parent_node != null and parent_node.get_node_or_null("NightUI") != null)
	title_label.text = title_vi
	var joined := "\n".join(PackedStringArray(lines))
	objectives_label.text = joined
	top_right_body.text = joined
	if drawer_title != null:
		drawer_title.text = title_vi
	if drawer_body != null:
		drawer_body.text = joined
	if mission_dot != null and _last_mission_signature != "" and _last_mission_signature != joined and not _mission_drawer_open:
		mission_dot.visible = true
	_last_mission_signature = joined
	if _is_night_hud:
		top_right_title.text = "MỤC TIÊU HIỆN TẠI"
	elif title_vi.contains("MAP 3"):
		top_right_title.text = "DANH SÁCH HÀNG HÓA [Tab]"
	else:
		top_right_title.text = "MỤC TIÊU"
	_sync_hud_visibility()


func toggle_mission_drawer() -> void:
	set_mission_drawer_open(not _mission_drawer_open)


func set_mission_drawer_open(open: bool) -> void:
	_mission_drawer_open = open
	if open and mission_dot != null:
		mission_dot.visible = false
	_sync_hud_visibility()
	if open and mission_drawer != null and mission_drawer.visible:
		mission_drawer.reset_size()
		if DisplayServer.get_name().to_lower() != "headless":
			mission_drawer.modulate.a = 0.0
			mission_drawer.position.x = 18.0
			var tw := create_tween().set_parallel(true)
			tw.tween_property(mission_drawer, "modulate:a", 1.0, 0.14).set_trans(Tween.TRANS_SINE)
			tw.tween_property(mission_drawer, "position:x", 26.0, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func set_prompt(text_vi: String) -> void:
	_current_prompt = text_vi
	if text_vi != "":
		prompt_label.text = text_vi
	_sync_hud_visibility()


func _position_overhead_bubble() -> void:
	if not bubble_panel.visible:
		return
	bubble_panel.reset_size()
	var bw := clampf(bubble_panel.size.x, 180.0, 232.0)
	var bh := clampf(bubble_panel.size.y, 20.0, 56.0)
	bubble_panel.size = Vector2(bw, bh)
	var parent_node := get_parent()
	var player_node := parent_node.get_node_or_null("Player") as Node2D if parent_node != null else null
	if player_node != null:
		var screen_pos: Vector2 = player_node.get_global_transform_with_canvas().origin
		var x := clampf(screen_pos.x - bw * 0.5, 10.0, 470.0 - bw)
		var y := clampf(screen_pos.y - bh - 28.0, 46.0, 152.0)
		bubble_panel.position = Vector2(x, y)
	else:
		bubble_panel.position = Vector2((480.0 - bw) * 0.5, 52.0)


func show_overhead_bubble(text_vi: String, duration_sec: float = 3.0) -> void:
	bubble_label.text = text_vi
	bubble_panel.visible = true
	_bubble_timer = duration_sec
	_position_overhead_bubble()
	if DisplayServer.get_name().to_lower() != "headless":
		bubble_panel.pivot_offset = bubble_panel.size * 0.5
		bubble_panel.scale = Vector2(0.88, 0.88)
		bubble_panel.modulate.a = 0.0
		var tw := create_tween().set_parallel(true)
		tw.tween_property(bubble_panel, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(bubble_panel, "modulate:a", 1.0, 0.14)


func show_toast(text_vi: String, duration_sec: float = 2.6) -> void:
	toast_label.text = text_vi
	toast_label.visible = true
	_toast_timer = duration_sec


func is_dialogue_open() -> bool:
	return dialogue_panel.visible


func is_dialogue_typing() -> bool:
	return dialogue_panel.visible and _dialogue_typing


func is_blocking_input() -> bool:
	return (
		dialogue_panel.visible
		or cutscene_overlay.visible
		or choice_overlay.visible
		or tab_overlay.visible
		or pause_overlay.visible
		or (settings_modal != null and settings_modal.visible)
	)


func start_dialogue(lines: Array, on_done: Callable = Callable()) -> void:
	if lines.is_empty():
		if on_done.is_valid():
			on_done.call()
		return
	_dialogue_queue = lines
	_dialogue_idx = 0
	_dialogue_cb = on_done
	dialogue_panel.visible = true
	_render_dialogue_line()
	_sync_hud_visibility()


func advance_dialogue() -> void:
	if not dialogue_panel.visible:
		return
	# UI-08: First press finishes typewriter reveal; second press goes to next line.
	if _dialogue_typing:
		dialogue_text.visible_characters = -1
		_dialogue_typing = false
		if dialogue_hint_next != null:
			dialogue_hint_next.text = "[E / Space] Tiếp tục"
		return
	_dialogue_idx += 1
	if _dialogue_idx >= _dialogue_queue.size():
		dialogue_panel.visible = false
		_dialogue_typing = false
		var cb := _dialogue_cb
		_dialogue_cb = Callable()
		_sync_hud_visibility()
		dialogue_finished.emit()
		if cb.is_valid():
			cb.call()
	else:
		_render_dialogue_line()


func _render_dialogue_line() -> void:
	var line: Dictionary = _dialogue_queue[_dialogue_idx]
	speaker_label.text = String(line.get("speaker", ""))
	var full_text := String(line.get("text", ""))
	dialogue_text.text = full_text
	_dialogue_total_chars = full_text.length()
	_dialogue_char_accum = 1.0
	_dialogue_tick_accum = 0.0
	if _dialogue_total_chars > 0 and DisplayServer.get_name().to_lower() != "headless":
		dialogue_text.visible_characters = 1
		_dialogue_typing = true
		if dialogue_hint_next != null:
			dialogue_hint_next.text = "[E / Space] Hiện trọn câu"
	else:
		dialogue_text.visible_characters = -1
		_dialogue_typing = false
		if dialogue_hint_next != null:
			dialogue_hint_next.text = "[E / Space] Tiếp tục"
	var se := get_node_or_null("/root/SoundEngine")
	if se != null:
		se.play_sfx("dialogue_tick", 0.55)


func show_cutscene(opts: Dictionary) -> void:
	var title_vi := String(opts.get("titleVi", ""))
	cutscene_title.text = title_vi
	cutscene_body.text = String(opts.get("bodyVi", ""))
	cutscene_btn.text = String(opts.get("buttonLabelVi", "Tiếp tục"))
	_cutscene_cb = opts.get("onDone", Callable())

	var sprite_path := String(opts.get("imagePath", opts.get("spritePath", "")))
	if sprite_path != "" and ResourceLoader.exists(sprite_path):
		cutscene_image.texture = load(sprite_path)
		cutscene_image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		cutscene_image.visible = true
	else:
		cutscene_image.visible = false

	var is_jumpscare := bool(opts.get("isJumpscare", false))
	var use_letterbox := bool(opts.get("useLetterbox", false)) and not is_jumpscare
	if letterbox_top != null:
		letterbox_top.visible = use_letterbox
	if letterbox_bottom != null:
		letterbox_bottom.visible = use_letterbox
	if is_jumpscare:
		cutscene_overlay.color = Color(0.0, 0.0, 0.0, 1.0)
	elif use_letterbox:
		cutscene_overlay.color = Color(0.01, 0.012, 0.02, 1.0)
	else:
		cutscene_overlay.color = Color(0.0156863, 0.0196078, 0.0313726, 0.94)
	var auto_sec := float(opts.get("autoAdvanceSec", 0.0))
	cutscene_btn.visible = auto_sec <= 0.0

	# UI-10: Show skip button only for cutscenes already recorded in seenCutscenes.
	var cutscene_id := String(opts.get("cutsceneId", ""))
	if cutscene_id == "" and title_vi.contains("CỬA KÍNH VỠ TAN"):
		cutscene_id = "night3_window_break"
	var gs := get_node_or_null("/root/GameSession")
	var can_skip := (
		cutscene_id != ""
		and gs != null
		and Endings.can_skip_cutscene(gs.endings_history, cutscene_id)
		and not is_jumpscare
	)
	if cutscene_skip_btn != null:
		cutscene_skip_btn.visible = can_skip

	cutscene_overlay.visible = true
	_sync_hud_visibility()
	if not is_jumpscare:
		_fade_in_card(cutscene_card)
	if cutscene_btn.visible:
		cutscene_btn.grab_focus()
		cutscene_btn.call_deferred("grab_focus")
	elif cutscene_skip_btn != null and cutscene_skip_btn.visible:
		cutscene_skip_btn.grab_focus()
		cutscene_skip_btn.call_deferred("grab_focus")

	if is_jumpscare:
		_play_jumpscare_cutin_fx()

	if auto_sec > 0.0:
		get_tree().create_timer(auto_sec).timeout.connect(_finish_cutscene, CONNECT_ONE_SHOT)


func _play_jumpscare_cutin_fx() -> void:
	var flash_tw := create_tween()
	flash_tw.tween_property(cutscene_overlay, "color", Color(0.88, 0.04, 0.06, 0.96), 0.06)
	flash_tw.tween_property(cutscene_overlay, "color", Color(0.14, 0.01, 0.02, 0.96), 0.22)

	if cutscene_image.visible:
		cutscene_image.pivot_offset = cutscene_image.size * 0.5
		cutscene_image.scale = Vector2(0.55, 0.55)
		cutscene_image.rotation = 0.0
		var zoom_tw := create_tween()
		zoom_tw.tween_property(cutscene_image, "scale", Vector2(1.42, 1.42), 0.14).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)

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
	if letterbox_top != null:
		letterbox_top.visible = false
	if letterbox_bottom != null:
		letterbox_bottom.visible = false
	if cutscene_skip_btn != null:
		cutscene_skip_btn.visible = false
	_sync_hud_visibility()
	var cb := _cutscene_cb
	_cutscene_cb = Callable()
	cutscene_finished.emit()
	if cb.is_valid():
		cb.call()


func show_choice_modal(title_vi: String, body_vi: String, choices: Array, on_esc: Callable = Callable()) -> void:
	choice_title.text = title_vi
	choice_body.text = body_vi
	_choice_esc_cb = on_esc
	for child in choice_buttons.get_children():
		child.queue_free()
		choice_buttons.remove_child(child)
	var created: Array[Button] = []
	for idx in range(choices.size()):
		var c: Dictionary = choices[idx]
		var btn := Button.new()
		btn.text = String(c.get("labelVi", "Chọn"))
		btn.add_theme_font_size_override("font_size", 8)
		if idx == 0:
			btn.theme_type_variation = &"PrimaryButton"
		var cb: Callable = c.get("onPick", Callable())
		btn.pressed.connect(func() -> void:
			choice_overlay.visible = false
			_choice_esc_cb = Callable()
			_sync_hud_visibility()
			if cb.is_valid():
				cb.call()
		)
		choice_buttons.add_child(btn)
		created.append(btn)
	for i in range(created.size()):
		var prev_b := created[(i - 1 + created.size()) % created.size()]
		var next_b := created[(i + 1) % created.size()]
		created[i].focus_neighbor_top = prev_b.get_path()
		created[i].focus_neighbor_bottom = next_b.get_path()
	choice_overlay.visible = true
	_sync_hud_visibility()
	_fade_in_card(choice_card)
	if not created.is_empty():
		created[0].grab_focus()
		created[0].call_deferred("grab_focus")


func build_day_tab_text(save: Dictionary) -> String:
	var ch := String(save.get("chapter", "map3_day1"))
	var p: Dictionary = save.get("dayProgress", {})
	var lines: PackedStringArray = ["— DANH SÁCH HÀNG HÓA —"]
	if ch == "map1_ptit":
		lines.append("○ Nghe điện thoại của Tiến tại sân lễ PTIT")
	elif ch == "map2_bus_gate":
		lines.append("○ Đi cùng Tiến lên cổng chào Chủ xưởng")
	elif ch == "map3_day1":
		lines.append("%s Kiểm kê Khu Máy may chính" % ("✓" if bool(p.get("day1CheckedSewing", false)) else "○"))
		lines.append("%s Kiểm kê Kho Vải & Thành phẩm" % ("✓" if bool(p.get("day1CheckedStorage", false)) else "○"))
		var both := bool(p.get("day1CheckedSewing", false)) and bool(p.get("day1CheckedStorage", false))
		lines.append("%s Lưu sổ (Phòng Quản lý) & chào Chú Bảy tan ca" % ("•" if both else "○"))
	elif ch == "map3_day2":
		lines.append("%s Ra Sảnh vào hỏi thăm Chú Bảy" % ("✓" if bool(p.get("day2MetChuBay", false)) else "○"))
		lines.append("%s Đi ngang lối Kho Vải (Đông Nam) nghe chuyện công nhân" % ("✓" if bool(p.get("day2Eavesdropped", false)) else "○"))
		if bool(p.get("day2Eavesdropped", false)):
			lines.append("• Về Phòng Quản lý hoặc gặp Chú Bảy để Lưu / Sang Ngày 3")
	elif ch == "map3_day3_afternoon":
		lines.append("%s Kiểm điểm hàng chiều tại Kho Vải (Đông Nam)" % ("✓" if bool(p.get("day3PreOutageChecked", false)) else "○"))
		lines.append("○ Lưu bắt buộc Danh sách tại Phòng Quản lý trước khi trời tối")
	else:
		lines.append("• Đang trong ca đêm — xem mục tiêu ở góc trên phải.")

	lines.append("")
	lines.append("— SỔ TAY SANG —")
	var entries: Array = save.get("notebookEntries", [])
	if entries.is_empty():
		lines.append("• Chưa có ghi chú đặc biệt nào trong sổ tay.")
	else:
		for e in entries:
			lines.append("• " + String(e))
	return "\n".join(lines)


func toggle_tab_modal() -> void:
	if tab_overlay.visible:
		_close_tab_modal()
		return
	if choice_overlay.visible or cutscene_overlay.visible or dialogue_panel.visible or pause_overlay.visible or (settings_modal != null and settings_modal.visible):
		return
	var gs := get_node_or_null("/root/GameSession")
	var save: Dictionary = gs.active_save if gs != null else GameState.create_initial_save_slot()
	tab_body.text = build_day_tab_text(save)
	if tab_hint_label != null:
		tab_hint_label.visible = false
		tab_hint_label.text = ""
	tab_overlay.visible = true
	_sync_hud_visibility()
	_fade_in_card(tab_card)
	tab_close_btn.grab_focus()
	tab_close_btn.call_deferred("grab_focus")


func _close_tab_modal() -> void:
	tab_overlay.visible = false
	_sync_hud_visibility()


func _on_tab_hint_pressed() -> void:
	var gs := get_node_or_null("/root/GameSession")
	if gs == null or tab_hint_label == null:
		return
	tab_hint_label.text = "Gợi ý: " + GameState.get_day_hint_vi(gs.active_save)
	tab_hint_label.visible = true


func _close_pause_overlay() -> void:
	pause_overlay.visible = false
	_sync_hud_visibility()


func handle_esc() -> void:
	# Guard against double-handling in the same Esc press from _input + _physics_process
	if (Time.get_ticks_msec() - _esc_handled_msec) <= 160:
		return
	if settings_modal != null:
		if settings_modal.visible:
			settings_modal.close_modal()
			return
		if settings_modal.has_method("was_recently_closed_by_esc") and bool(settings_modal.call("was_recently_closed_by_esc")):
			return
	var parent_node := get_parent()
	if parent_node != null:
		var nui := parent_node.get_node_or_null("NightUI")
		if nui != null and nui.has_method("was_recently_closed_by_esc") and bool(nui.call("was_recently_closed_by_esc")):
			return
	if tab_overlay.visible:
		_close_tab_modal()
		return
	if choice_overlay.visible:
		choice_overlay.visible = false
		var esc_cb := _choice_esc_cb
		_choice_esc_cb = Callable()
		_sync_hud_visibility()
		if esc_cb.is_valid():
			esc_cb.call()
		return
	if cutscene_overlay.visible or dialogue_panel.visible:
		return
	if _mission_drawer_open:
		set_mission_drawer_open(false)
		return
	pause_overlay.visible = not pause_overlay.visible
	_sync_hud_visibility()
	if pause_overlay.visible:
		_fade_in_card(pause_card)
		pause_resume_btn.grab_focus()
		pause_resume_btn.call_deferred("grab_focus")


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
		],
		_cancel_overwrite_save.bind(on_done)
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
	_sync_hud_visibility()
	save_with_confirm_prompt()


func _reopen_pause(focus_btn: Control = null) -> void:
	pause_overlay.visible = true
	_sync_hud_visibility()
	_fade_in_card(pause_card)
	var target: Control = focus_btn if focus_btn != null else pause_resume_btn
	if target != null:
		target.grab_focus()
		target.call_deferred("grab_focus")


func _on_pause_hint() -> void:
	pause_overlay.visible = false
	_pause_return_btn = pause_hint_btn
	var gs := get_node("/root/GameSession")
	var cur := get_tree().current_scene
	var hint_text := ""
	if cur != null and cur.get("_runtime") != null and typeof(cur.get("_runtime")) == TYPE_DICTIONARY and not (cur.get("_runtime") as Dictionary).is_empty():
		hint_text = GameState.get_contextual_hint_vi(cur.get("_runtime") as Dictionary)
	else:
		hint_text = GameState.get_day_hint_vi(gs.active_save)
	show_choice_modal("GỢI Ý BƯỚC HIỆN TẠI", hint_text, [
		{"labelVi": "Đã hiểu [Esc]", "onPick": _reopen_pause.bind(pause_hint_btn)},
	], _reopen_pause.bind(pause_hint_btn))


func _on_pause_keys() -> void:
	pause_overlay.visible = false
	_pause_return_btn = pause_keys_btn
	var keys_text := "\n".join(PackedStringArray([
		"• WASD / Phím mũi tên: Di chuyển & chọn nút",
		"• Giữ Shift: Chạy nhanh (tốn sức chạy ban đêm)",
		"• E / Space / Enter: Tương tác, thoại, xác nhận",
		"• F: Bật / tắt đèn pin",
		"• Tab: Danh sách hàng hóa, Sổ tay & Ghép 3 mảnh",
		"• Esc: Đóng bảng / Tạm dừng",
		"• 0–9 / Backspace / Enter: Nhập mã Két điện tử",
	]))
	show_choice_modal("BẢNG TRA PHÍM", keys_text, [
		{"labelVi": "Quay lại [Esc]", "onPick": _reopen_pause.bind(pause_keys_btn)},
	], _reopen_pause.bind(pause_keys_btn))


func _on_pause_settings() -> void:
	pause_overlay.visible = false
	_pause_return_btn = pause_settings_btn
	_sync_hud_visibility()
	if settings_modal != null and settings_modal.has_method("open_modal"):
		settings_modal.open_modal()


func _on_settings_modal_closed() -> void:
	_reopen_pause(_pause_return_btn if _pause_return_btn != null else pause_settings_btn)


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
		],
		_reopen_pause.bind(pause_menu_btn)
	)


func _confirm_leave_to_menu() -> void:
	get_node("/root/GameSession").go_to_scene("title")
