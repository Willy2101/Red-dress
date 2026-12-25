extends Node2D

@onready var hud: CanvasLayer = $GameHUD
@onready var player: CharacterBody2D = $Player
@onready var player_sprite: Sprite2D = $Player/Sprite2D
@onready var phone_indicator: Control = $PhoneIndicator

var _answered := false
var _blink_t := 0.0
var _step_timer := 0.0
var _anim_state: Dictionary = {"row": 0, "timer": 0.0}


func _ready() -> void:
	get_node("/root/GameSession").active_save["chapter"] = "map1_ptit"
	var spawn := get_node_or_null("Points/spawn_sang") as Marker2D
	if spawn != null and player != null:
		player.position = spawn.position

	hud.show_gameplay_hud("MAP 1 · LỄ TỐT NGHIỆP PTIT (2005)", [
		"• Đi dạo quanh sân lễ (WASD) hoặc bấm [E] nghe máy",
	])
	hud.set_prompt("[E] Nghe máy  ·  [WASD] Đi lại tự do")
	var se := get_node_or_null("/root/SoundEngine")
	if se != null:
		se.play_scene_stinger(false)
		se.start_phone_ring()


func _physics_process(delta: float) -> void:
	var gs := get_node_or_null("/root/GameSession")
	if gs != null and gs.has_method("is_transitioning") and gs.is_transitioning():
		player.velocity = Vector2.ZERO
		return

	if not _answered and phone_indicator != null and player != null:
		_blink_t += delta * 8.0
		phone_indicator.position = player.position + Vector2(-9.0, -48.0 + sin(_blink_t) * 2.5)
		phone_indicator.pivot_offset = phone_indicator.size * 0.5
		var pulse := 1.0 + 0.08 * sin(_blink_t * 1.4)
		phone_indicator.scale = Vector2(pulse, pulse)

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
		player.velocity = move_dir.normalized() * speed
		player.move_and_slide()
		_step_timer += delta
		if _step_timer >= (0.24 if is_sprinting else 0.36):
			_step_timer = 0.0
			var se_step := get_node_or_null("/root/SoundEngine")
			if se_step != null:
				se_step.play_footstep(is_sprinting)
	else:
		player.velocity = Vector2.ZERO
	PlayerAnimator.update_sprite_walk(player_sprite, move_dir, is_sprinting, delta, _anim_state)

	if not _answered and Input.is_action_just_pressed("interact"):
		_answered = true
		var se_ring := get_node_or_null("/root/SoundEngine")
		if se_ring != null:
			se_ring.stop_phone_ring()
		if phone_indicator != null:
			phone_indicator.visible = false
		hud.set_prompt("")
		hud.start_dialogue([
			{
				"speaker": "Sang (Tân cử nhân Quản trị Nhân sự — PTIT)",
				"text": "Alô, Tiến hả mày? Tao mới nhận bằng xong còn đang rầu thúi ruột chưa biết xin việc ở đâu đây...",
			},
			{
				"speaker": "Tiến (Qua điện thoại)",
				"text": "Ê mừng quá còn rầu gì nữa! Chú tao mới mua lại cái xưởng may dưới Bến Lức, đang thiếu gấp quản lý nhân công kiêm kiểm kê kho. Lương khá, lại gần quê tiện thăm ba mẹ mày lắm!",
			},
			{
				"speaker": "Sang",
				"text": "Thiệt hôn đó? Gần nhà mà lương ổn vậy thì tao nhận liền! Mai tao bắt xe khách về Bến Lức liền nha mày!",
			},
		], func() -> void:
			var gs_next := get_node("/root/GameSession")
			gs_next.active_save["chapter"] = "map2_bus_gate"
			gs_next.has_unsaved_changes = true
			if gs_next.has_method("transition_to_scene"):
				gs_next.transition_to_scene("map2_gate", {
					"subtitleVi": "LONG AN · NĂM 2005",
					"titleVi": "BẾN XE MIỀN TÂY → BẾN LỨC",
					"descVi": "Sang rời sân lễ PTIT, bắt chuyến xe sớm về xưởng may Bến Lức.",
				})
			else:
				gs_next.go_to_scene("map2_gate")
		)
