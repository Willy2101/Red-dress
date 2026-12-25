class_name CutsceneDirector
extends RefCounted

const DEFAULT_ZOOM := Vector2(1.38, 1.38)


static func _is_headless() -> bool:
	return DisplayServer.get_name().to_lower() == "headless" or OS.has_feature("dedicated_server")


static func _make_letterbox_layer(host: Node) -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.name = "DirectorLetterbox"
	layer.layer = 9
	for is_top in [true, false]:
		var bar := ColorRect.new()
		bar.color = Color(0.0, 0.0, 0.0, 1.0)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.anchor_left = 0.0
		bar.anchor_right = 1.0
		if is_top:
			bar.anchor_top = 0.0
			bar.anchor_bottom = 0.0
			bar.offset_bottom = 20.0
		else:
			bar.anchor_top = 1.0
			bar.anchor_bottom = 1.0
			bar.offset_top = -20.0
		layer.add_child(bar)
	host.add_child(layer)
	return layer


static func _get_cam(player_node: Node2D) -> Camera2D:
	if player_node == null:
		return null
	return player_node.get_node_or_null("Camera2D") as Camera2D


static func play_chubay_flashback(host: Node, player_node: Node2D, chu_bay_node: Node2D, hud: CanvasLayer, on_after_jumpscare: Callable) -> void:
	var cam := _get_cam(player_node)
	var lb := _make_letterbox_layer(host)
	if not _is_headless() and cam != null and chu_bay_node != null:
		var target_off := chu_bay_node.global_position - player_node.global_position
		var tw := host.create_tween().set_parallel(true)
		tw.tween_property(cam, "offset", target_off, 0.95).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(cam, "zoom", Vector2(1.72, 1.72), 0.95).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		await tw.finished
	var se_js := host.get_node_or_null("/root/SoundEngine")
	if se_js != null:
		se_js.play_sfx("jumpscare_sting", 0.85)
	hud.show_cutscene({
		"titleVi": "HỒI TƯỞNG CỦA CHÚ BẢY",
		"bodyVi": "Dưới bóng đèn cổng lập lòe, gương mặt khó nhận nét người sau làn tóc đen dài áp sát lại...",
		"isJumpscare": true,
		"spritePath": "res://assets/sprites/jumpscare_red_dress.png",
		"autoAdvanceSec": 2.0,
		"onDone": func() -> void:
			if cam != null:
				cam.offset = Vector2.ZERO
				cam.zoom = DEFAULT_ZOOM
			if is_instance_valid(lb):
				lb.queue_free()
			if on_after_jumpscare.is_valid():
				on_after_jumpscare.call()
	})


static func play_day2_eavesdrop_pan(host: Node, player_node: Node2D, worker_group: Node2D, hud: CanvasLayer, on_start_dialogue: Callable) -> void:
	var cam := _get_cam(player_node)
	var lb := _make_letterbox_layer(host)
	if not _is_headless() and cam != null and worker_group != null:
		var target_off := (worker_group.global_position - player_node.global_position) * 0.75
		var tw := host.create_tween().set_parallel(true)
		tw.tween_property(cam, "offset", target_off, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(cam, "zoom", Vector2(1.48, 1.48), 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await tw.finished
		hud.show_overhead_bubble("Nhóm công nhân: «Ê tụi bay nghe chuyện hồi tối chưa...»", 1.8)
		await host.get_tree().create_timer(0.55).timeout
	var cleanup := func() -> void:
		if cam != null:
			cam.offset = Vector2.ZERO
			cam.zoom = DEFAULT_ZOOM
		if is_instance_valid(lb):
			lb.queue_free()
	if on_start_dialogue.is_valid():
		on_start_dialogue.call(cleanup)


static func play_night3_glass_break_live(host: Node, player_node: Node2D, ghost_body: Node2D, win_pt: Vector2, hud: CanvasLayer, on_done: Callable) -> void:
	var se_win := host.get_node_or_null("/root/SoundEngine")
	if se_win != null:
		se_win.play_sfx("glass_shatter_scream", 0.90)
	if ghost_body != null:
		ghost_body.position = win_pt + Vector2(0, -36)
		ghost_body.visible = true

	var cam := _get_cam(player_node)
	if not _is_headless():
		var lb := _make_letterbox_layer(host)
		var flash := ColorRect.new()
		flash.color = Color(0.88, 0.95, 1.0, 0.0)
		flash.set_anchors_preset(Control.PRESET_FULL_RECT)
		flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lb.add_child(flash)

		var tw_fl := host.create_tween()
		tw_fl.tween_property(flash, "color:a", 0.85, 0.05)
		tw_fl.tween_property(flash, "color:a", 0.0, 0.10)
		tw_fl.tween_property(flash, "color:a", 0.55, 0.05)
		tw_fl.tween_property(flash, "color:a", 0.0, 0.14)

		if ghost_body != null:
			var tw_g := host.create_tween()
			tw_g.tween_property(ghost_body, "position", win_pt + Vector2(0, 14), 1.1).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)

		if cam != null:
			var tw_cam := host.create_tween()
			tw_cam.tween_property(cam, "zoom", Vector2(1.46, 1.46), 0.15)
			for i in range(10):
				tw_cam.tween_property(cam, "offset", Vector2(randf_range(-7.0, 7.0), randf_range(-5.0, 5.0)), 0.06)
			tw_cam.tween_property(cam, "offset", Vector2.ZERO, 0.12)
			tw_cam.parallel().tween_property(cam, "zoom", DEFAULT_ZOOM, 0.25)
			await tw_cam.finished
		if is_instance_valid(lb):
			lb.queue_free()

	hud.show_toast("CHẠY! Giữ [Shift] tới Tủ nấp góc cua!", 3.8)
	if on_done.is_valid():
		on_done.call()
