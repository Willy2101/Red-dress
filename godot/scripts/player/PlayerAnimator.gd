class_name PlayerAnimator
extends RefCounted

const ROW_DOWN := 0
const ROW_UP := 1
const ROW_LEFT := 2
const ROW_RIGHT := 3
const ROW_DOWN_LEFT := 4
const ROW_DOWN_RIGHT := 5
const ROW_UP_LEFT := 6
const ROW_UP_RIGHT := 7


static func update_sprite_walk(
	sprite: Sprite2D,
	move_dir: Vector2,
	is_sprinting: bool,
	delta: float,
	anim_state: Dictionary,
	supports_diagonals: bool = true
) -> void:
	if sprite == null:
		return

	var row: int = int(anim_state.get("row", ROW_DOWN))
	if move_dir.length_squared() > 0.01:
		var dir := move_dir.normalized()
		if supports_diagonals and absf(dir.x) > 0.38 and absf(dir.y) > 0.38:
			if dir.y > 0.0:
				row = ROW_DOWN_LEFT if dir.x < 0.0 else ROW_DOWN_RIGHT
			else:
				row = ROW_UP_LEFT if dir.x < 0.0 else ROW_UP_RIGHT
		elif absf(dir.x) > absf(dir.y):
			row = ROW_RIGHT if dir.x > 0.0 else ROW_LEFT
		else:
			row = ROW_DOWN if dir.y > 0.0 else ROW_UP
		anim_state["row"] = row

		var step_rate := 11.0 if is_sprinting else 7.5
		var prev_timer := float(anim_state.get("timer", 0.0))
		var timer := (1.0 if prev_timer <= 0.0 else prev_timer) + delta * step_rate
		anim_state["timer"] = timer
		var col := int(floor(timer)) % 4
		sprite.frame_coords = Vector2i(col, row)
	else:
		anim_state["timer"] = 0.0
		sprite.frame_coords = Vector2i(0, row)
