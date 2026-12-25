extends Node2D

@onready var hud: CanvasLayer = $GameHUD
@onready var player: CharacterBody2D = $Player
@onready var player_sprite: Sprite2D = $Player/Sprite2D
@onready var points_node: Node2D = $Points

var _day2_exclaimed := false
var _day2_delivered_food := false
var _day3_handover_done := false
var _day3_outage_triggered := false
var _step_timer := 0.0
var _anim_state: Dictionary = {"row": 0, "timer": 0.0}


func _ready() -> void:
	var ch := String(get_node("/root/GameSession").active_save.get("chapter", "map3_day1"))
	if ch != "map3_day1" and ch != "map3_day2" and ch != "map3_day3_afternoon":
		ch = "map3_day1"
		get_node("/root/GameSession").active_save["chapter"] = ch

	var spawn_key := "spawn_sang_day1" if ch == "map3_day1" else "spawn_sang_manager"
	var spawn := _get_point(spawn_key, Vector2(496, 624))
	player.position = spawn

	_setup_day_opening()
	var se_st := get_node_or_null("/root/SoundEngine")
	if se_st != null:
		se_st.play_scene_stinger(false)


func _get_point(point_name: String, fallback: Vector2 = Vector2.ZERO) -> Vector2:
	var m := points_node.get_node_or_null(point_name) as Marker2D
	if m != null:
		return m.position
	return fallback


func _near_point(point_name: String, radius: float = 44.0) -> bool:
	var m := points_node.get_node_or_null(point_name) as Marker2D
	if m == null:
		return false
	return player.position.distance_to(m.position) <= radius


func _setup_day_opening() -> void:
	var ch := String(get_node("/root/GameSession").active_save["chapter"])
	var chu_bay := get_node_or_null("NPCs/ChuBay") as Sprite2D
	if ch == "map3_day1":
		_refresh_hud()
		hud.start_dialogue([
			{
				"speaker": "Chú Bảy (Bảo vệ)",
				"text": "Chào cháu Sang mới vô làm! Cháu cầm cuốn Danh sách hàng hóa này (bấm Tab xem bất cứ lúc nào). Hôm nay cháu tự đi kiểm kê đủ Khu Máy may với Kho Vải rồi ra cổng chào chú tan ca nghe!",
			}
		])
	elif ch == "map3_day2":
		if chu_bay != null and ResourceLoader.exists("res://assets/sprites/chu_bay_d2.png"):
			chu_bay.texture = load("res://assets/sprites/chu_bay_d2.png")
		hud.show_cutscene({
			"titleVi": "NGÀY 2 · PHÒNG QUẢN LÝ",
			"bodyVi": "Sáng Ngày 2, Sang ký sổ đầu ca tại bàn Phòng Quản lý rồi chuẩn bị ra Sảnh vào chào Chú Bảy.",
			"buttonLabelVi": "Bắt đầu ca làm Ngày 2",
			"onDone": func() -> void: _refresh_hud(),
		})
	else:
		if chu_bay != null and ResourceLoader.exists("res://assets/sprites/chu_bay_d2.png"):
			chu_bay.texture = load("res://assets/sprites/chu_bay_d2.png")
		_refresh_hud()
		if not _day3_handover_done:
			_day3_handover_done = true
			get_node("/root/GameSession").active_save["notebookEntries"] = [
				"Phòng Điện nằm ở cuối Hành lang Kính (góc Tây Bắc), có khóa số & cầu dao.",
				"Tờ hướng dẫn mở khóa điện để ở Chốt Chú Bảy; sơ đồ thứ tự cầu dao treo ở Khu Máy may.",
				"Chú Bảy dặn: ánh đèn mạnh dễ làm lộ vị trí người trong đêm — nhớ đề phòng.",
			]
			get_node("/root/GameSession").has_unsaved_changes = true
			hud.start_dialogue([
				{"speaker": "Chú Bảy (Xin nghỉ ổn định tinh thần)", "text": "Sang ơi, chú còn run tay quá chắc xin phép nghỉ một bữa... Cháu chịu khó trực giùm chú ca đêm nay nghe. Xưởng này hồi xưa từng có «tai nạn», chú cũng không rành đầu đuôi, chỉ nhớ cúp điện thì ra Phòng Điện góc Tây Bắc kiểm tra."},
				{"speaker": "Chú Bảy", "text": "Hướng dẫn khóa điện chú để ở bàn chốt, còn sơ đồ cầu dao treo bên Khu Máy may. Nhớ kỹ nha cháu: ban đêm đừng đứng lộ dưới ánh đèn quá lâu... Chú ghi hết vô Sổ tay cho cháu xem lại bằng Tab rồi đó."},
			], func() -> void:
				var cb := get_node_or_null("NPCs/ChuBay") as Sprite2D
				if cb != null:
					cb.visible = false
			)
		elif chu_bay != null:
			chu_bay.visible = false


func _refresh_hud() -> void:
	var ch := String(get_node("/root/GameSession").active_save["chapter"])
	var p: Dictionary = get_node("/root/GameSession").active_save["dayProgress"]

	if ch == "map3_day1":
		var lines := [
			"%s Kiểm kê Khu Máy may chính" % ("✓" if bool(p["day1CheckedSewing"]) else "○"),
			"%s Kiểm kê Kho Vải & Thành phẩm" % ("✓" if bool(p["day1CheckedStorage"]) else "○"),
		]
		if bool(p["day1CheckedSewing"]) and bool(p["day1CheckedStorage"]):
			lines.append("• Lưu Danh sách (Phòng Quản lý) rồi ra cổng gặp Chú Bảy «Tan ca»")
		hud.show_gameplay_hud("MAP 3 · NGÀY 1 (XƯỞNG MAY BẾN LỨC)", lines)
	elif ch == "map3_day2":
		var lines := []
		if not bool(p["day2MetChuBay"]):
			lines.append("• Ra Sảnh vào gặp Chú Bảy")
		elif not bool(p["day2Eavesdropped"]):
			lines.append("• Về lại chỗ làm (đi ngang lối Kho Vải phía Đông Nam)")
		else:
			lines.append("✓ Đã xong Ngày 2 — ra Phòng Quản lý hoặc gặp Chú Bảy để Lưu / Sang Ngày 3")
		hud.show_gameplay_hud("MAP 3 · NGÀY 2 (ĐIỀM BÁO)", lines)
	else:
		var lines := ["• Kiểm một điểm hàng chiều tại Kho Vải (Đông Nam)"] if not bool(p["day3PreOutageChecked"]) else ["• Bắt buộc lưu Danh sách hàng hóa tại Phòng Quản lý trước khi trời tối"]
		hud.show_gameplay_hud("MAP 3 · CHIỀU NGÀY 3 (TRƯỚC KHI CÚP ĐIỆN)", lines)


func _physics_process(delta: float) -> void:
	var gs := get_node_or_null("/root/GameSession")
	if gs != null and gs.has_method("is_transitioning") and gs.is_transitioning():
		player.velocity = Vector2.ZERO
		return

	if Input.is_action_just_pressed("pause_menu"):
		hud.handle_esc()
		return
	if Input.is_action_just_pressed("tab_menu"):
		hud.toggle_tab_modal()
		return

	if hud.is_dialogue_open():
		player.velocity = Vector2.ZERO
		if Input.is_action_just_pressed("interact"):
			hud.advance_dialogue()
		return
	if hud.is_blocking_input():
		player.velocity = Vector2.ZERO
		return

	var move_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var bal := BalanceConfig.load_balance()
	var is_sprinting := Input.is_action_pressed("sprint")
	var speed := float(bal["player"]["sprintSpeedPxPerSec"]) if is_sprinting else float(bal["player"]["walkSpeedPxPerSec"])
	if move_dir.length() > 0.0:
		player.velocity = move_dir.normalized() * speed
		player.move_and_slide()
		_step_timer += delta
		if _step_timer >= (0.24 if is_sprinting else 0.36):
			_step_timer = 0.0
			var se := get_node_or_null("/root/SoundEngine")
			if se != null:
				se.play_footstep(is_sprinting)
	else:
		player.velocity = Vector2.ZERO
	PlayerAnimator.update_sprite_walk(player_sprite, move_dir, is_sprinting, delta, _anim_state)

	var ch := String(get_node("/root/GameSession").active_save["chapter"])
	var prog: Dictionary = get_node("/root/GameSession").active_save["dayProgress"]

	if ch == "map3_day2" and not _day2_exclaimed and _near_point("south_west_junction", 48.0):
		_day2_exclaimed = true
		hud.show_overhead_bubble("«XƯỞNG GÌ MÀ RỘNG DỮ THẰNNN!!??»", 3.6)

	if ch == "map3_day2" and _day2_delivered_food and not bool(prog["day2Eavesdropped"]) and _near_point("zone_eavesdrop_day2", 46.0):
		_trigger_day2_eavesdrop()
		return

	var action := _find_nearest_action()
	if action.is_empty():
		hud.set_prompt("")
	else:
		hud.set_prompt(String(action["promptVi"]))
		if Input.is_action_just_pressed("interact"):
			var cb: Callable = action["run"]
			cb.call()


func _show_day2_complete_choice() -> void:
	hud.show_choice_modal(
		"DANH SÁCH BÁO XONG NGÀY 2",
		"Bạn đã hoàn tất diễn biến Ngày 2. Hãy chọn lưu tiến độ hoặc chuyển thẳng sang Ngày 3:",
		[
			{
				"labelVi": "Lưu game",
				"onPick": func() -> void:
					get_node("/root/GameSession").active_save["checkpointId"] = "day2_complete"
					get_node("/root/GameSession").active_save["savePointId"] = "save_checklist_manager"
					hud.save_with_confirm_prompt(func(_ok: bool) -> void: _ask_advance_to_day3()),
			},
			{
				"labelVi": "Sang Ngày 3",
				"onPick": func() -> void: _advance_to_day3(),
			},
		]
	)


func _trigger_day2_eavesdrop() -> void:
	get_node("/root/GameSession").active_save["dayProgress"]["day2Eavesdropped"] = true
	get_node("/root/GameSession").has_unsaved_changes = true
	hud.set_prompt("")
	hud.start_dialogue([
		{"speaker": "Công nhân mới 1 (Nói khẽ)", "text": "Ê mấy bà nghe chưa? Hồi tối thằng Hùng về trễ ngoài hẻm thấy một bà mặc áo đỏ ngồi cúi gầm như đang ăn thứ gì đó, mặt dính thứ giống máu đỏ lòm..."},
		{"speaker": "Công nhân mới 2", "text": "Trời đất ơi nghe nổi da gà! Nó nói bên cạnh còn thấy nguyên cái bóng có dáng người nằm dưới đất trong ánh đèn mờ nữa đó!"},
		{"speaker": "Sang (Tự nhủ trong lòng)", "text": "Chắc trời tối tụi họ nhìn nhầm thôi... Mà sao trùng hợp với chuyện Chú Bảy kể vậy trời..."},
	], func() -> void:
		_refresh_hud()
		_show_day2_complete_choice()
	)


func _ask_advance_to_day3() -> void:
	hud.show_choice_modal(
		"ĐÃ LƯU NGÀY 2",
		"Tiến độ đã ghi vào Danh sách hàng hóa. Bạn sẵn sàng sang Ngày 3 chưa?",
		[{"labelVi": "Sang Ngày 3", "onPick": func() -> void: _advance_to_day3()}]
	)


func _advance_to_day3() -> void:
	var gs := get_node("/root/GameSession")
	gs.active_save["chapter"] = "map3_day3_afternoon"
	gs.has_unsaved_changes = true
	gs.transition_to_scene("map3_day", {
		"subtitleVi": "XƯỞNG MAY BẾN LỨC · 2005",
		"titleVi": "CHIỀU NGÀY 3 — BÀN GIAO CA ĐÊM",
		"descVi": "Chú Bảy vẫn chưa hết bàng hoàng sau chuyện đêm qua.",
	})


func _add_action_candidate(candidates: Array, point_name: String, radius: float, prompt_vi: String, cb: Callable) -> void:
	var m := points_node.get_node_or_null(point_name) as Marker2D
	if m == null:
		return
	var dist := player.position.distance_to(m.position)
	if dist <= radius:
		candidates.append({"dist": dist, "promptVi": prompt_vi, "run": cb})


func _find_nearest_action() -> Dictionary:
	var ch := String(get_node("/root/GameSession").active_save["chapter"])
	var p: Dictionary = get_node("/root/GameSession").active_save["dayProgress"]
	var candidates: Array = []

	if ch == "map3_day1" and not bool(p["day1CheckedSewing"]):
		_add_action_candidate(candidates, "audit_sewing_hall", 46.0, "[E] Kiểm kê Khu Máy may chính", func() -> void:
			p["day1CheckedSewing"] = true
			get_node("/root/GameSession").has_unsaved_changes = true
			_refresh_hud()
			var done_both := bool(p["day1CheckedSewing"]) and bool(p["day1CheckedStorage"])
			hud.start_dialogue([{
				"speaker": "Sang",
				"text": "Xong hết Khu Máy may lẫn Kho Vải rồi! Giờ mình ghé Phòng Quản lý thử ghi lưu Danh sách hàng hóa rồi ra cổng chào Chú Bảy tan ca thôi." if done_both else "Đã kiểm kê xong 2 dãy máy may! Giờ sang Kho Vải phía Đông Nam kiểm nốt hạng mục còn lại.",
			}])
		)

	if ch == "map3_day1" and not bool(p["day1CheckedStorage"]):
		_add_action_candidate(candidates, "audit_fabric_storage", 46.0, "[E] Kiểm kê Kho Vải & Thành phẩm", func() -> void:
			p["day1CheckedStorage"] = true
			get_node("/root/GameSession").has_unsaved_changes = true
			_refresh_hud()
			var done_both := bool(p["day1CheckedSewing"]) and bool(p["day1CheckedStorage"])
			hud.start_dialogue([{
				"speaker": "Sang",
				"text": "Đủ cả hai khu kho với máy may rồi! Giờ ghé bàn Phòng Quản lý lưu Danh sách hàng hóa rồi ra cổng gặp Chú Bảy tan ca." if done_both else "Kho vải kiểm kê xong xuôi! Còn Khu Máy may ở giữa xưởng nữa thôi.",
			}])
		)

	if ch == "map3_day3_afternoon" and not bool(p["day3PreOutageChecked"]):
		_add_action_candidate(candidates, "audit_fabric_storage", 48.0, "[E] Kiểm điểm hàng chiều Ngày 3", func() -> void:
			p["day3PreOutageChecked"] = true
			get_node("/root/GameSession").has_unsaved_changes = true
			_refresh_hud()
			hud.start_dialogue([{
				"speaker": "Sang",
				"text": "Trời bắt đầu tối sầm với nổi gió rồi... Về Phòng Quản lý lưu Danh sách hàng hóa lại cái đã trước khi trực ca đêm.",
			}])
		)

	if ch == "map3_day3_afternoon" and bool(p["day3PreOutageChecked"]) and not _day3_outage_triggered:
		_add_action_candidate(candidates, "save_checklist_manager", 44.0, "[E] Lưu bắt buộc Danh sách hàng hóa (Trước khi cúp điện)", func() -> void:
			get_node("/root/GameSession").active_save["checkpointId"] = "day3_pre_outage_saved"
			get_node("/root/GameSession").active_save["savePointId"] = "save_checklist_manager"
			hud.save_with_confirm_prompt(func(saved: bool) -> void:
				if not saved:
					return
				_day3_outage_triggered = true
				get_node("/root/GameSession").active_save["chapter"] = "map3_night3"
				hud.show_cutscene({
					"titleVi": "CÚP ĐIỆN — ĐÊM NGÀY 3 BẮT ĐẦU",
					"bodyVi": "BỤP! Toàn bộ đèn xưởng chợt tắt ngấm giữa cơn mưa gió. Sang bật đèn pin hướng về Hành lang Kính kiểm tra Phòng Điện...",
					"buttonLabelVi": "Bật đèn pin bước ra hành lang",
					"imagePath": "res://assets/sprites/cutscene_blackout_2005.png",
					"useLetterbox": true,
					"onDone": func() -> void:
						var gs_n := get_node("/root/GameSession")
						if gs_n.has_method("transition_to_scene"):
							gs_n.transition_to_scene("map3_night", {
								"subtitleVi": "MẤT ĐIỆN TOÀN XƯỞNG",
								"titleVi": "ĐÊM NGÀY 3 — SINH TỒN",
								"descVi": "Bóng tối bao trùm xưởng may. Hãy bật đèn pin và tìm Phòng Điện.",
								"is_blackout": true,
							})
						else:
							gs_n.go_to_scene("map3_night"),
				})
			)
		)
	elif ch == "map3_day2" and bool(p["day2Eavesdropped"]):
		_add_action_candidate(candidates, "save_checklist_manager", 44.0, "[E] Hoàn tất Ngày 2 (Lưu hoặc Sang Ngày 3)", func() -> void: _show_day2_complete_choice())
	else:
		_add_action_candidate(candidates, "save_checklist_manager", 44.0, "[E] Lưu tiến độ qua Danh sách hàng hóa", func() -> void:
			get_node("/root/GameSession").active_save["savePointId"] = "save_checklist_manager"
			hud.save_with_confirm_prompt()
		)

	if ch == "map3_day1" and bool(p["day1CheckedSewing"]) and bool(p["day1CheckedStorage"]):
		_add_action_candidate(candidates, "npc_chu_bay", 44.0, "[E] Chào Chú Bảy — Tan ca Ngày 1", func() -> void:
			hud.start_dialogue([
				{"speaker": "Sang", "text": "Chú Bảy ơi con kiểm kê đủ hai khu rồi, con xin phép tan ca về nha chú!"},
				{"speaker": "Chú Bảy", "text": "Ừa giỏi quá! Về nghỉ sớm mai vô xưởng tiếp nghe cháu!"},
			], func() -> void:
				var gs_d2 := get_node("/root/GameSession")
				gs_d2.active_save["chapter"] = "map3_day2"
				gs_d2.has_unsaved_changes = true
				gs_d2.transition_to_scene("map3_day", {
					"subtitleVi": "XƯỞNG MAY BẾN LỨC · 2005",
					"titleVi": "NGÀY 2 — ĐIỀM BÁO",
					"descVi": "Sáng hôm sau, Sang ký sổ đầu ca tại Phòng Quản lý.",
				})
			)
		)
	elif ch == "map3_day2" and not bool(p["day2MetChuBay"]):
		_add_action_candidate(candidates, "npc_chu_bay", 44.0, "[E] Hỏi thăm Chú Bảy", func() -> void:
			p["day2MetChuBay"] = true
			get_node("/root/GameSession").has_unsaved_changes = true
			hud.start_dialogue([
				{"speaker": "Sang", "text": "Trời ơi Chú Bảy! Sao hôm nay mặt chú tái nhợt, mắt thâm quầng hết vậy chú?!"},
				{"speaker": "Chú Bảy (Giọng run run)", "text": "Chiều qua cháu vừa tan ca thì có một bà mặc bộ đồ đỏ tới xin việc... Chú thấy ớn lạnh sao đó nên nói xưởng tuyển đủ rồi. Ai dè bả ngẩng lên để lộ cái mặt..."},
			], func() -> void:
				var se_js := get_node_or_null("/root/SoundEngine")
				if se_js != null:
					se_js.play_sfx("jumpscare_sting", 0.85)
				hud.show_cutscene({
					"titleVi": "HỒI TƯỞNG CỦA CHÚ BẢY",
					"bodyVi": "Dưới bóng đèn cổng lập lòe, gương mặt khó nhận nét người sau làn tóc đen dài áp sát lại...",
					"isJumpscare": true,
					"spritePath": "res://assets/sprites/jumpscare_red_dress.png",
					"autoAdvanceSec": 2.2,
					"onDone": func() -> void:
						hud.show_cutscene({
							"titleVi": "SANG MUA ĐỒ ĂN CHO CHÚ BẢY",
							"bodyVi": "Thấy chú Bảy vẫn còn hoàn hồn sau cú ngất tối qua, Sang chạy ra mua phần đồ ăn nóng mang về cho chú rồi để chú ngồi nghỉ tại chốt.",
							"buttonLabelVi": "Quay lại chỗ làm",
							"onDone": func() -> void:
								_day2_delivered_food = true
								_refresh_hud()
						})
				})
			)
		)
	elif ch == "map3_day2" and bool(p["day2Eavesdropped"]):
		_add_action_candidate(candidates, "npc_chu_bay", 44.0, "[E] Sang Ngày 3 (Hoàn tất Ngày 2)", func() -> void: _show_day2_complete_choice())
	elif ch != "map3_day3_afternoon":
		_add_action_candidate(candidates, "npc_chu_bay", 44.0, "[E] Nói chuyện với Chú Bảy", func() -> void:
			hud.start_dialogue([{
				"speaker": "Chú Bảy",
				"text": "Cháu nhớ kiểm đủ cả Khu Máy may lẫn Kho Vải rồi hẵng ra đây tan ca nghe!" if ch == "map3_day1" else "Cháu cứ vô trong làm việc đi, chú ngồi đây thở chút là đỡ liền...",
			}])
		)

	_add_action_candidate(candidates, "npc_chi_tu", 42.0, "[E] Trò chuyện với Chị Tư (Tổ trưởng)", func() -> void:
		hud.start_dialogue([{"speaker": "Chị Tư (Áo xanh ngọc, tóc búi)", "text": "Chào quản lý mới nha! Tụi chị bên tổ may làm quen tay hết rồi, có điều xưởng cũ hay cúp điện ngang hông lắm, cháu nhớ ngó bảng sơ đồ điện treo trên tường sẵn đi."}])
	)
	_add_action_candidate(candidates, "npc_co_ba", 42.0, "[E] Trò chuyện với Cô Ba (Vệ sinh)", func() -> void:
		hud.start_dialogue([{"speaker": "Cô Ba (Áo bà ba màu mận)", "text": "Cháu Sang nè, mấy bữa nay cô quét dọc góc tủ cũ cứ thấy vương mấy sợi chỉ đỏ sẫm lạ lắm... Mà tổ may tuần này đâu có cắt vải màu đỏ đó đâu ta?"}])
	)
	_add_action_candidate(candidates, "npc_sen_lei", 42.0, "[E] Trò chuyện với Anh Sen Lei", func() -> void:
		hud.start_dialogue([{"speaker": "Anh Sen Lei", "text": "Chào cậu quản lý! Vợ chồng tui làm may lâu năm rồi, xưởng này hồi đổi chủ mới thấy yên ổn làm ăn được lắm."}])
	)
	_add_action_candidate(candidates, "npc_su_an", 42.0, "[E] Trò chuyện với Chị Su Ân", func() -> void:
		hud.start_dialogue([{"speaker": "Chị Su Ân (Cài trâm)", "text": "Trời Bến Lức mùa này chiều hay mưa lớn lắm cậu Sang, nhớ giữ sức khỏe nghe."}])
	)

	if candidates.is_empty():
		return {}
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["dist"]) < float(b["dist"]))
	return candidates[0]
