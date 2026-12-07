class_name Endings
extends RefCounted

const ENDING_DISPLAY_TITLES := {
	"bad_ending": "Kết thúc xấu",
	"thoat_than_trong_dem": "Thoát thân trong đêm",
	"ho_so_dang_do": "Hồ sơ dang dở",
	"chan_tuong_1": "Chân tướng 1",
	"chan_tuong_2": "Chân tướng 2",
}


static func evaluate_bad_ending(cause: String) -> Dictionary:
	return {
		"endingId": "bad_ending",
		"displayTitleVi": ENDING_DISPLAY_TITLES["bad_ending"],
		"variant": cause,
		"show2002WitnessFlashback": false,
		"showToBeContinueScreen": false,
		"buttonsVi": ["Trở về menu chính", "Quay lại trước đó"],
		"summaryVi": "Ma áo đỏ áp sát và bắt được Sang." if cause == "caught" else "Tinh thần của Sang sụp đổ hoàn toàn trước cú hù.",
	}


static func evaluate_escape_ending(runtime: Dictionary, exit_door: String) -> Dictionary:
	var inv: Dictionary = runtime["save"]["inventory"]
	var doors: Dictionary = runtime["save"]["doors"]
	var fragment_count: int = (inv["memoryFragmentsCollected"] as Array).size()
	var has_notebook := bool(inv["hasDestinyNotebook"])

	if exit_door == "side_gate":
		if (
			fragment_count < 3
			or not bool(inv["fragmentsAssembled"])
			or not has_notebook
			or not bool(inv["hasSideGateKey"])
			or not bool(doors["sideGateUnlocked"])
		):
			push_error("Không thể kích hoạt Chân tướng 2 khi thiếu điều kiện Cổng phụ.")
			return {"error": "Không thể kích hoạt Chân tướng 2 khi thiếu điều kiện Cổng phụ."}
		return {
			"endingId": "chan_tuong_2",
			"displayTitleVi": ENDING_DISPLAY_TITLES["chan_tuong_2"],
			"variant": "with_notebook",
			"show2002WitnessFlashback": true,
			"showToBeContinueScreen": true,
			"buttonsVi": ["Về menu RED-DRESS"],
			"summaryVi": "Thoát qua Cổng phụ với đủ 3 Mảnh ký ức và Cuốn sổ định mệnh; chiếu hồi tưởng năm 2002 từ góc nhìn nhân chứng, Sang giữ riêng sổ và ở lại xưởng tự tìm hiểu thêm.",
		}

	if not bool(doors["mainDoorUnlocked"]):
		push_error("Cửa chính chưa mở khóa.")
		return {"error": "Cửa chính chưa mở khóa."}

	if fragment_count == 0:
		return {
			"endingId": "thoat_than_trong_dem",
			"displayTitleVi": ENDING_DISPLAY_TITLES["thoat_than_trong_dem"],
			"show2002WitnessFlashback": false,
			"showToBeContinueScreen": true,
			"buttonsVi": ["Về menu RED-DRESS"],
			"summaryVi": "Sang báo công an nhưng hiện trường trống; anh chỉ có lời kể, xin nghỉ lý do «cá nhân» và về thành phố.",
		}

	if fragment_count == 1 or fragment_count == 2:
		return {
			"endingId": "ho_so_dang_do",
			"displayTitleVi": ENDING_DISPLAY_TITLES["ho_so_dang_do"],
			"show2002WitnessFlashback": false,
			"showToBeContinueScreen": true,
			"buttonsVi": ["Về menu RED-DRESS"],
			"summaryVi": "Công an nhận ra dấu của bộ hồ sơ cũ về vụ việc năm 2002, nhưng Sang chưa hiểu chuyện gì đã xảy ra nên xin nghỉ và về thành phố.",
		}

	if has_notebook:
		return {
			"endingId": "chan_tuong_1",
			"displayTitleVi": ENDING_DISPLAY_TITLES["chan_tuong_1"],
			"variant": "with_notebook",
			"show2002WitnessFlashback": false,
			"showToBeContinueScreen": true,
			"buttonsVi": ["Về menu RED-DRESS"],
			"summaryVi": "Đối chiếu 3 mảnh cho biết vụ «tai nạn» cũ; Sang giữ Cuốn sổ định mệnh, chỉ chiếu cảnh đọc sổ và quyết định ở lại xưởng để tìm hiểu thêm.",
		}

	return {
		"endingId": "chan_tuong_1",
		"displayTitleVi": ENDING_DISPLAY_TITLES["chan_tuong_1"],
		"variant": "without_notebook",
		"show2002WitnessFlashback": false,
		"showToBeContinueScreen": true,
		"buttonsVi": ["Về menu RED-DRESS"],
		"summaryVi": "Đối chiếu 3 mảnh cho biết từng xảy ra «tai nạn», xưởng đóng cửa rồi đổi chủ; không có sổ nên Sang xin nghỉ và về thành phố.",
	}


static func can_skip_cutscene(history: Dictionary, cutscene_id: String) -> bool:
	return (history.get("seenCutscenes", []) as Array).has(cutscene_id)


static func resolve_broken_window_cutscene_end(runtime: Dictionary) -> Dictionary:
	if not bool(runtime["save"]["dayProgress"]["tutorialChaseCompleted"]):
		runtime["inTutorialChase"] = true
		runtime["isBeingChased"] = true
		return {"enterTutorialChase": true}
	return {"enterTutorialChase": false}


static func get_visible_ending_names(history: Dictionary) -> Array:
	var names: Array = []
	for id in history.get("unlockedEndings", []):
		if ENDING_DISPLAY_TITLES.has(id):
			names.append(ENDING_DISPLAY_TITLES[id])
	return names
