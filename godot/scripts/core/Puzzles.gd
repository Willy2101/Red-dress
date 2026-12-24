class_name Puzzles
extends RefCounted

const FRAGMENT_DISPLAY_NAMES := {
	"frag_1": "Mảnh ký ức (góc trên)",
	"frag_2": "Mảnh ký ức (giữa trang)",
	"frag_3": "Mảnh ký ức (mép dưới)",
}

const FRAGMENT_TEAR_CLUES := {
	"frag_1": "Mảnh 1 (Mép trên thẳng, có tiêu đề «HỒ SƠ 2002», rách răng cưa ở cạnh dưới)",
	"frag_2": "Mảnh 2 (Rách cả cạnh trên lẫn cạnh dưới, ghi «...can ngăn ẩu đả và bị đâm...»)",
	"frag_3": "Mảnh 3 (Cạnh dưới phẳng có chữ ký nhân chứng, rách khớp cạnh trên)",
}

const EXPECTED_BOARD_ORDER := ["frag_1", "frag_2", "frag_3"]


static func pickup_memory_fragment(runtime: Dictionary, fragment_id: String) -> Dictionary:
	var inv: Dictionary = runtime["save"]["inventory"]
	var collected: Array = inv["memoryFragmentsCollected"]
	if collected.has(fragment_id):
		return {"ok": false, "messageVi": "Bạn đã nhặt mẩu giấy này rồi."}

	collected.append(fragment_id)
	runtime["hasUnsavedChanges"] = true
	return {
		"ok": true,
		"messageVi": "Đã nhặt một Mảnh ký ức.",
		"toastVi": FRAGMENT_DISPLAY_NAMES.get(fragment_id, "Mảnh ký ức"),
	}


static func can_open_fragment_assembly(runtime: Dictionary) -> Dictionary:
	if bool(runtime["isBeingChased"]):
		return {"ok": false, "messageVi": "Đang bị truy đuổi — không thể mở tài liệu lúc này!"}
	var collected: Array = runtime["save"]["inventory"]["memoryFragmentsCollected"]
	if collected.size() < 3:
		return {"ok": false, "messageVi": "Chưa đủ mảnh giấy để ghép lại."}
	return {"ok": true, "messageVi": "Đã mở bàn ghép Mảnh ký ức (Ma áo đỏ tạm dừng)."}


static func place_fragment_in_slot(runtime: Dictionary, slot_index: int, fragment_id: String) -> Dictionary:
	var open_check := can_open_fragment_assembly(runtime)
	if not bool(open_check["ok"]):
		return open_check

	var inv: Dictionary = runtime["save"]["inventory"]
	var slots: Array = inv["fragmentBoardSlots"]
	var existing_index := slots.find(fragment_id)
	if existing_index != -1 and existing_index != slot_index:
		var displaced: Variant = slots[slot_index]
		slots[slot_index] = fragment_id
		slots[existing_index] = displaced
	else:
		slots[slot_index] = fragment_id

	runtime["hasUnsavedChanges"] = true

	var is_solved: bool = (
		str(slots[0]) == EXPECTED_BOARD_ORDER[0]
		and str(slots[1]) == EXPECTED_BOARD_ORDER[1]
		and str(slots[2]) == EXPECTED_BOARD_ORDER[2]
	)
	if is_solved:
		inv["fragmentsAssembled"] = true
		return {
			"ok": true,
			"messageVi": "Đã ghép khớp cả ba Mảnh ký ức! Mặt sau hiện chỉ dẫn cố định: tủ đồ cũ của Cô Ba ở Khu Vệ sinh Đông Bắc.",
		}

	return {
		"ok": true,
		"messageVi": "Đã đặt mảnh vào ô. Bạn có thể đổi chỗ các mảnh hoặc đóng bảng giữ phần xếp dở.",
	}


static func pickup_destiny_notebook(runtime: Dictionary) -> Dictionary:
	var inv: Dictionary = runtime["save"]["inventory"]
	if not bool(inv["fragmentsAssembled"]):
		return {
			"ok": false,
			"messageVi": "Tủ đồ cũ bám bụi — Sang chưa thấy lý do gì để lục kỹ bên trong.",
		}
	if bool(inv["hasDestinyNotebook"]):
		return {"ok": false, "messageVi": "Bạn đã cầm Cuốn sổ định mệnh rồi."}

	inv["hasDestinyNotebook"] = true
	runtime["hasUnsavedChanges"] = true
	return {
		"ok": true,
		"messageVi": "Đã tìm thấy Cuốn sổ định mệnh!",
		"toastVi": "Cuốn sổ định mệnh",
	}


static func set_combo_lock_digits(runtime: Dictionary, digits: Array, balance: Dictionary = {}) -> Dictionary:
	var bal := balance if not balance.is_empty() else BalanceConfig.load_balance()
	var puzzles: Dictionary = runtime["save"]["puzzles"]
	puzzles["comboLockDigits"] = [int(digits[0]), int(digits[1]), int(digits[2])]
	runtime["hasUnsavedChanges"] = true

	var target: Array = bal["puzzles"]["comboLockCode"]
	if int(digits[0]) == int(target[0]) and int(digits[1]) == int(target[1]) and int(digits[2]) == int(target[2]):
		puzzles["comboLockSolved"] = true
		return {"ok": true, "messageVi": "Khóa số tủ điện đã mở!"}

	return {
		"ok": false,
		"messageVi": "Khóa số chưa khớp. Số bạn xoay vẫn được giữ nguyên nếu thoát ra bằng Esc.",
	}


static func pull_breaker_switch(runtime: Dictionary, switch_id: String, balance: Dictionary = {}) -> Dictionary:
	var bal := balance if not balance.is_empty() else BalanceConfig.load_balance()
	var puzzles: Dictionary = runtime["save"]["puzzles"]
	if not bool(puzzles["comboLockSolved"]):
		return {"ok": false, "messageVi": "Hộp cầu dao vẫn đang bị khóa bằng khóa số."}
	if bool(puzzles["breakerSolved"]):
		return {"ok": true, "messageVi": "Cầu dao đã giải xong; dùng công tắc chính để bật hoặc tắt điện."}

	var done: Array = puzzles["breakerStepsDone"]
	var order: Array = bal["puzzles"]["breakerOrder"]
	var expected_next := String(order[done.size()])
	if switch_id != expected_next:
		return {
			"ok": false,
			"messageVi": "Cần gạt %s chưa đúng thứ tự — các bước gạt đúng trước đó vẫn được giữ nguyên." % switch_id,
		}

	done.append(switch_id)
	runtime["hasUnsavedChanges"] = true

	if done.size() == order.size():
		puzzles["breakerSolved"] = true
		puzzles["powerEnabled"] = true
		runtime["save"]["doors"]["mainDoorUnlocked"] = true
		return {
			"ok": true,
			"messageVi": "Đã cấp điện lại cho các khu chính! Chốt điện Cửa chính đã mở và Két điện tử Phòng Chủ xưởng đã có nguồn.",
		}

	return {
		"ok": true,
		"messageVi": "Đã gạt đúng cần %s (%d/%d)." % [switch_id, done.size(), order.size()],
	}


static func toggle_factory_power(runtime: Dictionary) -> Dictionary:
	var puzzles: Dictionary = runtime["save"]["puzzles"]
	if not bool(puzzles["breakerSolved"]):
		return {"ok": false, "messageVi": "Chưa hoàn thành thứ tự cầu dao để bật/tắt nguồn điện."}

	puzzles["powerEnabled"] = not bool(puzzles["powerEnabled"])
	runtime["hasUnsavedChanges"] = true
	return {
		"ok": true,
		"messageVi": "Đã bật lại điện các khu chính." if bool(puzzles["powerEnabled"]) else "Đã tắt điện để ẩn mình trong bóng tối (tiến độ cầu dao vẫn giữ nguyên).",
	}


static func inspect_or_unlock_safe(runtime: Dictionary, code_attempt: Variant = null, balance: Dictionary = {}) -> Dictionary:
	var bal := balance if not balance.is_empty() else BalanceConfig.load_balance()
	var puzzles: Dictionary = runtime["save"]["puzzles"]
	var inv: Dictionary = runtime["save"]["inventory"]

	if bool(puzzles["safeSolved"]):
		return {"ok": true, "messageVi": "Két đã mở và bạn đã lấy Chìa khóa Cổng phụ."}
	if code_attempt == null:
		return {"ok": false, "messageVi": "Có vẻ mình cần mật mã gì đó!"}
	if not bool(puzzles["comboLockSolved"]) or not bool(puzzles["breakerSolved"]) or not bool(puzzles["powerEnabled"]):
		return {"ok": false, "messageVi": "Bảng số két điện tử chưa có nguồn — cần cấp điện ở Phòng Điện trước."}
	if not bool(inv["hasDestinyNotebook"]):
		return {"ok": false, "messageVi": "Có vẻ mình cần mật mã gì đó! Sang chưa có manh mối nào về dãy số này."}
	if String(code_attempt) != String(bal["puzzles"]["safeCode"]):
		return {"ok": false, "messageVi": "Mật mã két không đúng."}

	puzzles["safeSolved"] = true
	inv["hasSideGateKey"] = true
	runtime["hasUnsavedChanges"] = true
	return {
		"ok": true,
		"messageVi": "Két điện tử đã mở! Bạn lấy được Chìa khóa Cổng phụ.",
		"toastVi": "Chìa khóa Cổng phụ",
	}


static func unlock_side_gate(runtime: Dictionary) -> Dictionary:
	var doors: Dictionary = runtime["save"]["doors"]
	var inv: Dictionary = runtime["save"]["inventory"]
	if bool(doors["sideGateUnlocked"]):
		return {"ok": true, "messageVi": "Cổng phụ đã mở khóa. Bấm «Rời xưởng» khi bạn sẵn sàng thoát."}
	if not bool(inv["hasSideGateKey"]):
		return {"ok": false, "messageVi": "Cổng phụ đang khóa chặt — cần chìa khóa mới mở được."}
	if not bool(inv["hasDestinyNotebook"]) or (inv["memoryFragmentsCollected"] as Array).size() < 3:
		return {"ok": false, "messageVi": "Chưa đủ điều kiện mở Cổng phụ."}

	doors["sideGateUnlocked"] = true
	runtime["hasUnsavedChanges"] = true
	return {
		"ok": true,
		"messageVi": "Đã mở khóa Cổng phụ! Mở cửa chưa kết thúc lượt — bấm «Rời xưởng» để thoát.",
	}


static func can_leave_through_exit(runtime: Dictionary, exit_door: String) -> Dictionary:
	if bool(runtime["inTutorialChase"]):
		return {"ok": false, "messageVi": "Hãy hoàn thành đoạn chạy và nấp đầu tiên trước!"}
	var doors: Dictionary = runtime["save"]["doors"]
	if exit_door == "main_door":
		if not bool(doors["mainDoorUnlocked"]):
			return {"ok": false, "messageVi": "Cửa chính đang bị khóa chốt — Sang chưa rõ vì sao chưa mở được."}
		return {"ok": true, "messageVi": "Sẵn sàng bấm «Rời xưởng» qua Cửa chính."}
	if not bool(doors["sideGateUnlocked"]):
		return {"ok": false, "messageVi": "Cổng phụ vẫn đang khóa — cần mở khóa trước khi rời xưởng."}
	return {"ok": true, "messageVi": "Sẵn sàng bấm «Rời xưởng» qua Cổng phụ."}
