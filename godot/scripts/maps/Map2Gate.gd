extends Node2D

@onready var hud: CanvasLayer = $GameHUD
@onready var player: CharacterBody2D = $Player
@onready var player_sprite: Sprite2D = $Player/Sprite2D
@onready var tien_sprite: Sprite2D = $NPCs/Tien
@onready var owner_sprite: Sprite2D = $NPCs/Owner

var _has_moved := false
var _lag_timer := 0.0
var _step_timer := 0.0
var _greeted_owner := false
var _owner_pos := Vector2(320, 208)
var _anim_state: Dictionary = {"row": 0, "timer": 0.0}


func _ready() -> void:
	get_node("/root/GameSession").active_save["chapter"] = "map2_bus_gate"
	var spawn := get_node_or_null("Points/spawn_sang") as Marker2D
	var tien_pt := get_node_or_null("Points/npc_tien") as Marker2D
	var owner_pt := get_node_or_null("Points/npc_owner") as Marker2D

	if spawn != null:
		player.position = spawn.position
	if tien_pt != null and tien_sprite != null:
		tien_sprite.position = tien_pt.position
	if owner_pt != null:
		_owner_pos = owner_pt.position
		if owner_sprite != null:
			owner_sprite.position = _owner_pos

	var se_st := get_node_or_null("/root/SoundEngine")
	if se_st != null:
		se_st.play_scene_stinger(false)

	hud.show_cutscene({
		"titleVi": "BẾN XE MIỀN TÂY → BẾN LỨC, LONG AN (2005)",
		"bodyVi": "Sáng hôm sau, Sang xách ba lô lên chuyến xe khách sớm về Bến Lức. Tiến đón Sang ngay đầu đường nhựa dẫn vào cổng xưởng may của chú mình.",
		"buttonLabelVi": "Xuống xe tới cổng xưởng",
		"imagePath": "res://assets/sprites/cutscene_bus_2005.png",
		"useLetterbox": true,
		"onDone": func() -> void:
			hud.show_gameplay_hud("MAP 2 · CỔNG XƯỞNG MAY BẾN LỨC", [
				"• Theo Tiến tới cổng gặp Chủ xưởng",
			])
			hud.set_prompt("WASD hoặc phím mũi tên để đi")
	})


func _physics_process(delta: float) -> void:
	var gs := get_node_or_null("/root/GameSession")
	if gs != null and gs.has_method("is_transitioning") and gs.is_transitioning():
		player.velocity = Vector2.ZERO
		return

	if Input.is_action_just_pressed("pause_menu"):
		hud.handle_esc()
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
		if not _has_moved:
			_has_moved = true
			hud.set_prompt("")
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

	var dist_owner := player.position.distance_to(_owner_pos)
	if not _greeted_owner and dist_owner > 64.0:
		_lag_timer += delta
		if _lag_timer > 7.5:
			_lag_timer = 0.0
			hud.show_overhead_bubble("Tiến: «Đi lẹ lên Sang ơi, chú tao đứng đợi trước cổng kìa!»", 2.8)

	if not _greeted_owner and dist_owner <= 54.0:
		hud.set_prompt("[E] Chào chủ xưởng")
		if Input.is_action_just_pressed("interact"):
			_greeted_owner = true
			hud.set_prompt("")
			hud.start_dialogue([
				{"speaker": "Tiến", "text": "Chú ơi, đây là Sang — bạn thân con mới tốt nghiệp PTIT ngành Quản trị Nhân sự nè chú!"},
				{"speaker": "Chủ xưởng (Tóc muối tiêu, đeo kính)", "text": "Chào cháu Sang! Xưởng này chú mới mua lại ít lâu, đang cần người lanh lợi lo quản lý anh chị em công nhân với kiểm kê kho, máy móc. Làm tốt cuối tháng chú thưởng thêm hậu hĩnh nha!"},
				{"speaker": "Sang", "text": "Dạ con cảm ơn chú tin tưởng! Con sẽ ráng làm đàng hoàng, kiểm kê rõ ràng từng khu một ạ."},
				{"speaker": "Tiến", "text": "Rồi tao bàn giao bạn vàng lại cho chú nha. Tao tranh thủ bắt xe về lại thành phố đây, có gì gọi tao nghe Sang!"},
			], func() -> void:
				var gs_next := get_node("/root/GameSession")
				gs_next.active_save["chapter"] = "map3_day1"
				gs_next.has_unsaved_changes = true
				if gs_next.has_method("transition_to_scene"):
					gs_next.transition_to_scene("map3_day", {
						"subtitleVi": "XƯỞNG MAY BẾN LỨC · 2005",
						"titleVi": "NGÀY 1 — NHẬN VIỆC & KIỂM KÊ",
						"descVi": "Sang bắt đầu ngày làm việc đầu tiên tại xưởng may.",
					})
				else:
					gs_next.go_to_scene("map3_day")
			)
	elif _has_moved and not _greeted_owner:
		hud.set_prompt("")
