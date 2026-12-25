extends ColorRect

signal closed

@onready var card: PanelContainer = $Card
@onready var display_mode_btn: Button = $Card/VBox/BodyScroll/Margin/Body/DisplayModeBtn
@onready var master_label: Label = $Card/VBox/BodyScroll/Margin/Body/MasterRow/MasterLabel
@onready var master_slider: HSlider = $Card/VBox/BodyScroll/Margin/Body/MasterRow/MasterSlider
@onready var music_label: Label = $Card/VBox/BodyScroll/Margin/Body/MusicRow/MusicLabel
@onready var music_slider: HSlider = $Card/VBox/BodyScroll/Margin/Body/MusicRow/MusicSlider
@onready var sfx_label: Label = $Card/VBox/BodyScroll/Margin/Body/SfxRow/SfxLabel
@onready var sfx_slider: HSlider = $Card/VBox/BodyScroll/Margin/Body/SfxRow/SfxSlider
@onready var close_btn: Button = $Card/VBox/FooterMargin/CloseBtn

var _syncing: bool = false
var _last_esc_close_msec: int = -1000


func _ready() -> void:
	visible = false
	display_mode_btn.pressed.connect(_on_toggle_display_mode)
	master_slider.value_changed.connect(_on_volume_changed.bind("master", "Âm lượng tổng", master_label))
	music_slider.value_changed.connect(_on_volume_changed.bind("music", "Âm lượng nhạc", music_label))
	sfx_slider.value_changed.connect(_on_volume_changed.bind("sfx", "Âm lượng hiệu ứng", sfx_label))
	close_btn.pressed.connect(close_modal)
	_wire_focus_loop()


func _wire_focus_loop() -> void:
	var chain: Array[Control] = [display_mode_btn, master_slider, music_slider, sfx_slider, close_btn]
	for i in range(chain.size()):
		var prev_ctrl := chain[(i - 1 + chain.size()) % chain.size()]
		var next_ctrl := chain[(i + 1) % chain.size()]
		chain[i].focus_neighbor_top = prev_ctrl.get_path()
		chain[i].focus_neighbor_bottom = next_ctrl.get_path()
		chain[i].focus_previous = prev_ctrl.get_path()
		chain[i].focus_next = next_ctrl.get_path()


func was_recently_closed_by_esc(window_msec: int = 160) -> bool:
	return (Time.get_ticks_msec() - _last_esc_close_msec) <= window_msec


func open_modal() -> void:
	_refresh_from_settings()
	visible = true
	if card != null and DisplayServer.get_name().to_lower() != "headless":
		card.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(card, "modulate:a", 1.0, 0.14).set_trans(Tween.TRANS_SINE)
	display_mode_btn.grab_focus()
	display_mode_btn.call_deferred("grab_focus")


func close_modal() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel"):
		_last_esc_close_msec = Time.get_ticks_msec()
		close_modal()
		get_viewport().set_input_as_handled()


func _refresh_from_settings() -> void:
	var gs := get_node_or_null("/root/GameSession")
	if gs == null:
		return
	var s: Dictionary = gs.settings
	if not s.has("volume") or typeof(s["volume"]) != TYPE_DICTIONARY:
		s["volume"] = {"master": 0.8, "music": 0.7, "sfx": 0.85}
	var is_full := String(s.get("displayMode", "fullscreen")) == "fullscreen"
	display_mode_btn.text = "Chế độ màn hình: Toàn màn hình" if is_full else "Chế độ màn hình: Cửa sổ"

	var vol: Dictionary = s["volume"]
	_syncing = true
	var v_master := float(vol.get("master", 0.8))
	var v_music := float(vol.get("music", 0.7))
	var v_sfx := float(vol.get("sfx", 0.85))
	master_slider.value = v_master
	music_slider.value = v_music
	sfx_slider.value = v_sfx
	master_label.text = "Âm lượng tổng: %d%%" % int(round(v_master * 100.0))
	music_label.text = "Âm lượng nhạc: %d%%" % int(round(v_music * 100.0))
	sfx_label.text = "Âm lượng hiệu ứng: %d%%" % int(round(v_sfx * 100.0))
	_syncing = false


func _on_toggle_display_mode() -> void:
	var gs := get_node_or_null("/root/GameSession")
	if gs == null:
		return
	var now_full := String(gs.settings.get("displayMode", "fullscreen")) == "fullscreen"
	gs.settings["displayMode"] = "windowed" if now_full else "fullscreen"
	if gs.has_method("apply_display_mode"):
		gs.apply_display_mode()
	elif DisplayServer.get_name().to_lower() != "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if now_full else DisplayServer.WINDOW_MODE_FULLSCREEN)
	gs.save_manager.save_settings(gs.settings)
	_refresh_from_settings()
	display_mode_btn.grab_focus()


func _on_volume_changed(val: float, key: String, label_prefix: String, lbl: Label) -> void:
	lbl.text = "%s: %d%%" % [label_prefix, int(round(val * 100.0))]
	if _syncing:
		return
	var gs := get_node_or_null("/root/GameSession")
	if gs == null:
		return
	if not gs.settings.has("volume") or typeof(gs.settings["volume"]) != TYPE_DICTIONARY:
		gs.settings["volume"] = {"master": 0.8, "music": 0.7, "sfx": 0.85}
	gs.settings["volume"][key] = val
	gs.save_manager.save_settings(gs.settings)
	var se := get_node_or_null("/root/SoundEngine")
	if se != null:
		se.refresh_bgm_volume()
