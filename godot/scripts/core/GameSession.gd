extends Node

var save_manager: SaveManager
var active_save: Dictionary = {}
var runtime: Dictionary = {}
var endings_history: Dictionary = {}
var settings: Dictionary = {}
var qa_mode: bool = false
var has_unsaved_changes: bool = false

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


func has_real_save() -> bool:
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
	var path: String = SCENE_PATHS.get(scene_key, SCENE_PATHS["title"])
	get_tree().change_scene_to_file(path)
