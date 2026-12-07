class_name UpdaterClient
extends RefCounted

const DEFAULT_MANIFEST_URL := "https://raw.githubusercontent.com/OWNER/RED-DRESS-2005/main/release-manifest.json"


static func compare_semver(a: String, b: String) -> int:
	var pa := a.split(".")
	var pb := b.split(".")
	var max_len := maxi(pa.size(), pb.size())
	for i in range(max_len):
		var va := int(pa[i]) if i < pa.size() else 0
		var vb := int(pb[i]) if i < pb.size() else 0
		if va != vb:
			return 1 if va > vb else -1
	return 0


static func _is_valid_manifest(raw: Variant) -> bool:
	if typeof(raw) != TYPE_DICTIONARY:
		return false
	var m := raw as Dictionary
	return (
		m.has("latestVersion")
		and m.has("allowedVersions") and typeof(m["allowedVersions"]) == TYPE_ARRAY
		and m.has("recalledVersions") and typeof(m["recalledVersions"]) == TYPE_ARRAY
		and m.has("downloadUrl") and String(m["downloadUrl"]).begins_with("http")
		and m.has("sha256") and String(m["sha256"]) != ""
	)


static func evaluate_startup_update(storage: SaveManager, installed_version: String, input: Dictionary) -> Dictionary:
	var state: Dictionary = storage.load_updater_state(installed_version)
	state["installedVersion"] = installed_version
	var sticky: Variant = state.get("stickyRequiredVersion", null)

	if not bool(input.get("isOnline", false)):
		if sticky != null:
			return {
				"status": "blocked_update_retry",
				"targetVersion": String(sticky),
				"buttonsVi": ["Thử cập nhật lại", "Thoát game"],
				"messageVi": "Game cần hoàn tất bản cập nhật bắt buộc đã phát hiện trước đó. Hãy kết nối mạng và thử cập nhật lại.",
			}
		return {
			"status": "blocked_offline",
			"buttonsVi": ["Kiểm tra lại", "Thoát game"],
			"messageVi": "Cần kết nối Internet lúc mở game để kiểm tra phiên bản mới.",
		}

	var manifest_res: Dictionary = input.get("manifestResult", {"ok": false})
	if not bool(manifest_res.get("ok", false)):
		if sticky != null:
			return {
				"status": "blocked_update_retry",
				"targetVersion": String(sticky),
				"buttonsVi": ["Thử cập nhật lại", "Thoát game"],
				"messageVi": "Chưa thể kết nối lại nơi kiểm tra cập nhật trong khi đã có bản cập nhật bắt buộc.",
			}
		return {
			"status": "manifest_error_allow_current",
			"buttonsVi": ["Chơi bản hiện tại", "Thử kiểm tra lại"],
			"messageVi": "Không thể kiểm tra bản cập nhật lúc này. Bạn có thể thử lại hoặc tiếp tục chơi bản hiện tại.",
		}

	var raw_manifest: Variant = manifest_res.get("rawManifest", null)
	if not _is_valid_manifest(raw_manifest):
		if sticky != null:
			return {
				"status": "blocked_update_retry",
				"targetVersion": String(sticky),
				"buttonsVi": ["Thử cập nhật lại", "Thoát game"],
				"messageVi": "Dữ liệu phiên bản không hợp lệ trong khi đang chờ bản cập nhật bắt buộc.",
			}
		return {
			"status": "manifest_error_allow_current",
			"buttonsVi": ["Chơi bản hiện tại", "Thử kiểm tra lại"],
			"messageVi": "Dữ liệu kiểm tra cập nhật tạm thời lỗi. Bạn có thể chơi bản hiện tại hoặc thử lại.",
		}

	var manifest := raw_manifest as Dictionary
	state["lastSuccessfulManifestAt"] = String(input.get("nowIso", Time.get_datetime_string_from_system(true, true) + "Z"))

	var allowed: Array = manifest["allowedVersions"]
	var recalled: Array = manifest["recalledVersions"]
	var installed_is_allowed := allowed.has(installed_version) and not recalled.has(installed_version)
	var latest := String(manifest["latestVersion"])
	var has_newer := compare_semver(latest, installed_version) > 0

	if installed_is_allowed and not has_newer:
		state["stickyRequiredVersion"] = null
		storage.save_updater_state(state)
		return {
			"status": "allow_enter_game",
			"buttonsVi": [],
			"messageVi": "Phiên bản hiện tại đã hợp lệ — sẵn sàng vào RED-DRESS.",
		}

	state["stickyRequiredVersion"] = latest
	storage.save_updater_state(state)
	return {
		"status": "update_required",
		"targetVersion": latest,
		"downloadUrl": String(manifest["downloadUrl"]),
		"sha256": String(manifest["sha256"]),
		"buttonsVi": ["Cập nhật ngay", "Thoát game"],
		"messageVi": "Đã có phiên bản %s. Bấm cập nhật 1 lần để tiếp tục (file lưu của bạn được giữ nguyên)." % latest,
	}


static func apply_update_outcome(storage: SaveManager, installed_version: String, target_version: String, succeeded: bool) -> Dictionary:
	var state := storage.load_updater_state(installed_version)
	if succeeded:
		state["installedVersion"] = target_version
		state["stickyRequiredVersion"] = null
		storage.save_updater_state(state)
		return {
			"status": "allow_enter_game",
			"buttonsVi": [],
			"messageVi": "Cập nhật lên %s thành công! Toàn bộ ô lưu vẫn nguyên vẹn." % target_version,
		}
	state["stickyRequiredVersion"] = target_version
	storage.save_updater_state(state)
	return {
		"status": "blocked_update_retry",
		"targetVersion": target_version,
		"buttonsVi": ["Thử cập nhật lại", "Thoát game"],
		"messageVi": "Quá trình tải/cài bản cập nhật bị gián đoạn. Bấm thử lại để tiếp tục.",
	}
