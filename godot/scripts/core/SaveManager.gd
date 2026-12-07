class_name SaveManager
extends RefCounted

const STORAGE_FILES := {
	"real_save": "save_slot.json",
	"endings_history": "endings_history.json",
	"settings": "settings.json",
	"updater_state": "updater_state.json",
	"qa_temp_slot": "qa_temp_slot.json",
}

const DEFAULT_SETTINGS := {
	"schemaVersion": 1,
	"displayMode": "fullscreen",
	"volume": {"master": 0.8, "music": 0.7, "sfx": 0.85},
}

const DEFAULT_ENDINGS_HISTORY := {
	"schemaVersion": 1,
	"unlockedEndings": [],
	"seenCutscenes": [],
}

var _base_dir: String
var _memory_only: bool
var _memory_files: Dictionary = {}


func _init(base_dir: String = "user://", memory_only: bool = false) -> void:
	_base_dir = base_dir
	_memory_only = memory_only


func _resolve_path(filename: String) -> String:
	if _base_dir.ends_with("/"):
		return _base_dir + filename
	return _base_dir + "/" + filename


func _read_raw(filename: String) -> Variant:
	if _memory_only:
		return _memory_files.get(filename, null)
	var path := _resolve_path(filename)
	if not FileAccess.file_exists(path):
		return null
	return FileAccess.get_file_as_string(path)


func _write_raw(filename: String, content: String) -> bool:
	if _memory_only:
		_memory_files[filename] = content
		return true
	var path := _resolve_path(filename)
	var dir_path := path.get_base_dir()
	if dir_path != "" and not dir_path.begins_with("user://"):
		DirAccess.make_dir_recursive_absolute(dir_path)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("Cannot write storage file: %s" % path)
		return false
	f.store_string(content)
	f.close()
	return true


func load_real_save() -> Variant:
	var raw: Variant = _read_raw(STORAGE_FILES["real_save"])
	if raw == null:
		return null
	var parsed: Variant = JSON.parse_string(String(raw))
	if typeof(parsed) != TYPE_DICTIONARY:
		return null
	return parsed


func save_real_slot(slot: Dictionary, confirm_overwrite: bool, qa_mode: bool) -> Dictionary:
	var json_str := JSON.stringify(slot, "\t")
	if qa_mode:
		_write_raw(STORAGE_FILES["qa_temp_slot"], json_str)
		return {
			"saved": true,
			"reasonVi": "Đã lưu vào ngăn dữ liệu kiểm thử tạm (ô lưu thật giữ nguyên vẹn).",
		}

	var existing: Variant = _read_raw(STORAGE_FILES["real_save"])
	if existing != null and not confirm_overwrite:
		return {
			"saved": false,
			"reasonVi": "Đã có ô lưu trước đó — cần xác nhận ghi đè trước khi lưu.",
		}

	_write_raw(STORAGE_FILES["real_save"], json_str)
	return {"saved": true, "reasonVi": "Đã lưu tiến độ vào Danh sách hàng hóa."}


func load_qa_temp_slot() -> Variant:
	var raw: Variant = _read_raw(STORAGE_FILES["qa_temp_slot"])
	if raw == null:
		return null
	var parsed: Variant = JSON.parse_string(String(raw))
	if typeof(parsed) != TYPE_DICTIONARY:
		return null
	return parsed


func load_endings_history() -> Dictionary:
	var raw: Variant = _read_raw(STORAGE_FILES["endings_history"])
	if raw == null:
		return DEFAULT_ENDINGS_HISTORY.duplicate(true)
	var parsed: Variant = JSON.parse_string(String(raw))
	if typeof(parsed) != TYPE_DICTIONARY:
		return DEFAULT_ENDINGS_HISTORY.duplicate(true)
	return parsed as Dictionary


func record_ending_and_cutscene(ending_id: String = "", cutscene_id: String = "", qa_mode: bool = false) -> Dictionary:
	if qa_mode:
		return {"recorded": false}

	var history := load_endings_history()
	var changed := false
	var unlocked: Array = history["unlockedEndings"]
	var seen: Array = history["seenCutscenes"]

	if ending_id != "" and not unlocked.has(ending_id):
		unlocked.append(ending_id)
		changed = true
	if cutscene_id != "" and not seen.has(cutscene_id):
		seen.append(cutscene_id)
		changed = true

	if changed:
		_write_raw(STORAGE_FILES["endings_history"], JSON.stringify(history, "\t"))
	return {"recorded": changed}


func load_settings() -> Dictionary:
	var raw: Variant = _read_raw(STORAGE_FILES["settings"])
	if raw == null:
		return DEFAULT_SETTINGS.duplicate(true)
	var parsed: Variant = JSON.parse_string(String(raw))
	if typeof(parsed) != TYPE_DICTIONARY:
		return DEFAULT_SETTINGS.duplicate(true)
	return parsed as Dictionary


func save_settings(settings: Dictionary) -> void:
	_write_raw(STORAGE_FILES["settings"], JSON.stringify(settings, "\t"))


func load_updater_state(fallback_installed_version: String) -> Dictionary:
	var raw: Variant = _read_raw(STORAGE_FILES["updater_state"])
	if raw == null:
		return {
			"schemaVersion": 1,
			"installedVersion": fallback_installed_version,
			"stickyRequiredVersion": null,
			"lastSuccessfulManifestAt": null,
		}
	var parsed: Variant = JSON.parse_string(String(raw))
	if typeof(parsed) != TYPE_DICTIONARY:
		return {
			"schemaVersion": 1,
			"installedVersion": fallback_installed_version,
			"stickyRequiredVersion": null,
			"lastSuccessfulManifestAt": null,
		}
	return parsed as Dictionary


func save_updater_state(state: Dictionary) -> void:
	_write_raw(STORAGE_FILES["updater_state"], JSON.stringify(state, "\t"))


func check_leave_run_prompt(has_unsaved_changes: bool) -> Dictionary:
	if not has_unsaved_changes:
		return {"requiresConfirm": false, "buttonsVi": []}
	return {
		"requiresConfirm": true,
		"buttonsVi": ["Tiếp tục chơi", "Rời đi không lưu"],
	}
