extends Node

var save_manager: SaveManager
var active_save: Dictionary = {}
var runtime: Dictionary = {}
var endings_history: Dictionary = {}
var settings: Dictionary = {}
var qa_mode: bool = false
var has_unsaved_changes: bool = false

var _fade_layer: CanvasLayer = null
var _fade_rect: ColorRect = null
var _flash_rect: ColorRect = null
var _chapter_card: CenterContainer = null
var _chapter_sub: Label = null
var _chapter_line: ColorRect = null
var _chapter_title: Label = null
var _chapter_desc: Label = null
var _chapter_hint: Label = null
var _is_transitioning: bool = false
var _chapter_skippable: bool = false
var _chapter_skip_requested: bool = false

const SCENE_PATHS := {
	"title": "res://scenes/TitleMenu.tscn",
	"map1_ptit": "res://scenes/Map1Ptit.tscn",
	"map2_gate": "res://scenes/Map2Gate.tscn",
	"map3_day": "res://scenes/Map3Day.tscn",
	"map3_night": "res://scenes/Map3Night.tscn",
}


func _ready() -> void:
	save_manager = SaveManager.new("user://", false)
	endings_history = save_manager.load_endings_history()
	settings = save_manager.load_settings()
	active_save = GameState.create_initial_save_slot()
	apply_display_mode()
	_setup_fade_transition()


func _is_headless() -> bool:
	return DisplayServer.get_name().to_lower() == "headless" or OS.has_feature("dedicated_server")


func apply_display_mode() -> void:
	if _is_headless():
		return
	var is_full := String(settings.get("displayMode", "fullscreen")) == "fullscreen"
	var target_mode := DisplayServer.WINDOW_MODE_FULLSCREEN if is_full else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != target_mode:
		DisplayServer.window_set_mode(target_mode)


func _setup_fade_transition() -> void:
	_fade_layer = CanvasLayer.new()
	_fade_layer.name = "SceneTransitionLayer"
	_fade_layer.layer = 100
	_fade_rect = ColorRect.new()
	_fade_rect.name = "FadeRect"
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.color = Color(0.0235, 0.0314, 0.051, 0.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.visible = false
	_fade_layer.add_child(_fade_rect)

	_flash_rect = ColorRect.new()
	_flash_rect.name = "BlackoutFlashRect"
	_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash_rect.color = Color(0.85, 0.92, 1.0, 0.0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash_rect.visible = false
	_fade_layer.add_child(_flash_rect)

	_chapter_card = CenterContainer.new()
	_chapter_card.name = "ChapterCard"
	_chapter_card.set_anchors_preset(Control.PRESET_FULL_RECT)
	_chapter_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chapter_card.visible = false

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 5)

	_chapter_sub = Label.new()
	_chapter_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chapter_sub.add_theme_color_override("font_color", Color(0.9725, 0.4431, 0.4431, 1.0))
	_chapter_sub.add_theme_font_size_override("font_size", 8)
	if ResourceLoader.exists("res://assets/ui/BeVietnamPro-SemiBold.ttf"):
		_chapter_sub.add_theme_font_override("font", load("res://assets/ui/BeVietnamPro-SemiBold.ttf"))
	vbox.add_child(_chapter_sub)

	var line_wrap := CenterContainer.new()
	_chapter_line = ColorRect.new()
	_chapter_line.color = Color(0.8627, 0.149, 0.149, 1.0)
	_chapter_line.custom_minimum_size = Vector2(0, 2)
	line_wrap.add_child(_chapter_line)
	vbox.add_child(line_wrap)

	_chapter_title = Label.new()
	_chapter_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chapter_title.add_theme_color_override("font_color", Color(0.9529, 0.9373, 0.902, 1.0))
	_chapter_title.add_theme_font_size_override("font_size", 13)
	if ResourceLoader.exists("res://assets/ui/BeVietnamPro-Bold.ttf"):
		_chapter_title.add_theme_font_override("font", load("res://assets/ui/BeVietnamPro-Bold.ttf"))
	vbox.add_child(_chapter_title)

	_chapter_desc = Label.new()
	_chapter_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chapter_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_chapter_desc.custom_minimum_size = Vector2(300, 0)
	_chapter_desc.add_theme_color_override("font_color", Color(0.7961, 0.8353, 0.8824, 1.0))
	_chapter_desc.add_theme_font_size_override("font_size", 8)
	if ResourceLoader.exists("res://assets/ui/BeVietnamPro-Regular.ttf"):
		_chapter_desc.add_theme_font_override("font", load("res://assets/ui/BeVietnamPro-Regular.ttf"))
	vbox.add_child(_chapter_desc)

	_chapter_hint = Label.new()
	_chapter_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chapter_hint.text = "[E / Space] Tiếp tục"
	_chapter_hint.add_theme_color_override("font_color", Color(0.58, 0.64, 0.72, 1.0))
	_chapter_hint.add_theme_font_size_override("font_size", 7)
	_chapter_hint.visible = false
	vbox.add_child(_chapter_hint)

	_chapter_card.add_child(vbox)
	_fade_layer.add_child(_chapter_card)
	add_child(_fade_layer)


func is_transitioning() -> bool:
	return _is_transitioning


func _input(event: InputEvent) -> void:
	if _chapter_skippable and (event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")):
		_chapter_skip_requested = true
		get_viewport().set_input_as_handled()


func has_real_save() -> bool:
	if save_manager == null:
		return false
	return save_manager.load_real_save() != null


func start_new_game() -> void:
	qa_mode = false
	active_save = GameState.create_initial_save_slot()
	has_unsaved_changes = false
	go_to_scene("map1_ptit")


func continue_real_game() -> bool:
	var loaded: Variant = save_manager.load_real_save()
	if loaded == null:
		return false
	qa_mode = false
	active_save = loaded as Dictionary
	has_unsaved_changes = false
	var ch := String(active_save.get("chapter", "map1_ptit"))
	if ch == "map1_ptit":
		go_to_scene("map1_ptit")
	elif ch == "map2_bus_gate":
		go_to_scene("map2_gate")
	elif ch == "map3_night3":
		go_to_scene("map3_night")
	else:
		go_to_scene("map3_day")
	return true


func start_qa_stage(stage_id: String) -> void:
	qa_mode = true
	active_save = QAJump.build_qa_stage_save(stage_id)
	has_unsaved_changes = false
	for s in QAJump.QA_STAGES:
		if String(s["id"]) == stage_id:
			go_to_scene(String(s["sceneKey"]))
			return
	go_to_scene("map1_ptit")


func save_progress(confirm_overwrite: bool = false) -> Dictionary:
	active_save["savedAtIso"] = Time.get_datetime_string_from_system(true, true) + "Z"
	var res := save_manager.save_real_slot(active_save, confirm_overwrite, qa_mode)
	if bool(res.get("saved", false)):
		has_unsaved_changes = false
	return res


func go_to_scene(scene_key: String) -> void:
	transition_to_scene(scene_key, {})


func transition_to_scene(scene_key: String, transition_meta: Dictionary = {}) -> void:
	var path: String = SCENE_PATHS.get(scene_key, SCENE_PATHS["title"])
	if _is_headless() or _fade_rect == null:
		get_tree().change_scene_to_file(path)
		return
	if _is_transitioning:
		return
	_is_transitioning = true
	if transition_meta.is_empty():
		_transition_with_fade(path)
	else:
		_run_cinematic_transition(path, transition_meta)


func _run_cinematic_transition(path: String, meta: Dictionary) -> void:
	_fade_rect.visible = true
	_fade_rect.color.a = 0.0

	if bool(meta.get("is_blackout", false)) and _flash_rect != null:
		_flash_rect.visible = true
		_flash_rect.color.a = 0.0
		var fl := create_tween()
		fl.tween_property(_flash_rect, "color:a", 0.72, 0.05)
		fl.tween_property(_flash_rect, "color:a", 0.0, 0.07)
		fl.tween_property(_flash_rect, "color:a", 0.52, 0.05)
		fl.tween_property(_flash_rect, "color:a", 0.0, 0.06)
		await fl.finished
		_flash_rect.visible = false

	var tw_out := create_tween()
	tw_out.tween_property(_fade_rect, "color:a", 1.0, 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await tw_out.finished

	var title_vi := String(meta.get("titleVi", ""))
	if title_vi != "" and _chapter_card != null:
		_chapter_sub.text = String(meta.get("subtitleVi", "LONG AN · NĂM 2005"))
		_chapter_title.text = title_vi
		var desc_vi := String(meta.get("descVi", ""))
		_chapter_desc.text = desc_vi
		_chapter_desc.visible = desc_vi != ""
		_chapter_line.custom_minimum_size = Vector2(0, 2)
		_chapter_hint.visible = false
		_chapter_card.modulate.a = 0.0
		_chapter_card.visible = true
		_chapter_skip_requested = false
		_chapter_skippable = false

		var tw_card := create_tween().set_parallel(true)
		tw_card.tween_property(_chapter_card, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_SINE)
		tw_card.tween_property(_chapter_line, "custom_minimum_size:x", 180.0, 0.30).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		await tw_card.finished

		await get_tree().create_timer(0.32).timeout
		_chapter_skippable = true
		_chapter_hint.visible = true
		var elapsed := 0.0
		while elapsed < 0.85 and not _chapter_skip_requested:
			await get_tree().process_frame
			elapsed += get_process_delta_time()
		_chapter_skippable = false

		var tw_hide := create_tween()
		tw_hide.tween_property(_chapter_card, "modulate:a", 0.0, 0.20).set_trans(Tween.TRANS_SINE)
		await tw_hide.finished
		_chapter_card.visible = false

	get_tree().change_scene_to_file(path)
	await get_tree().process_frame

	var cur_scene := get_tree().current_scene
	var cam := cur_scene.get_node_or_null("Player/Camera2D") as Camera2D if cur_scene != null else null
	if cam != null:
		cam.zoom = Vector2(1.28, 1.28)
		var tw_cam := create_tween()
		tw_cam.tween_property(cam, "zoom", Vector2(1.38, 1.38), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	var tw_in := create_tween()
	tw_in.tween_property(_fade_rect, "color:a", 0.0, 0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await tw_in.finished
	_fade_rect.visible = false
	_is_transitioning = false


func _transition_with_fade(path: String) -> void:
	_fade_rect.visible = true
	_fade_rect.color.a = 0.0
	var tw_out := create_tween()
	tw_out.tween_property(_fade_rect, "color:a", 1.0, 0.09).set_trans(Tween.TRANS_SINE)
	await tw_out.finished
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	var tw_in := create_tween()
	tw_in.tween_property(_fade_rect, "color:a", 0.0, 0.09).set_trans(Tween.TRANS_SINE)
	await tw_in.finished
	_fade_rect.visible = false
	_is_transitioning = false
