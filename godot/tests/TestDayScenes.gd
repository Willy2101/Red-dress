extends SceneTree

var _passed := 0
var _failed := 0


func _init() -> void:
	_verify_scene("res://scenes/TitleMenu.tscn", [])
	_verify_scene("res://scenes/ui/GameHUD.tscn", [])
	_verify_scene("res://scenes/Map1Ptit.tscn", [
		"FloorLayer", "WallsLayer", "PropsLowLayer",
		"Points/spawn_sang", "Player", "Player/Sprite2D", "GameHUD",
	])
	_verify_scene("res://scenes/Map2Gate.tscn", [
		"FloorLayer", "WallsLayer", "PropsLowLayer",
		"Player", "NPCs/Tien", "NPCs/Owner", "Points/npc_owner", "GameHUD",
	])
	_verify_scene("res://scenes/Map3Day.tscn", [
		"FloorLayer", "WallsLayer", "PropsLowLayer", "PropsHighLayer",
		"RoomLabels", "Player",
		"NPCs/ChuBay", "NPCs/ChiTu", "NPCs/CoBa", "NPCs/SenLei", "NPCs/SuAn", "NPCs/WorkerGroup",
		"Points/spawn_sang_day1", "Points/spawn_sang_manager",
		"Points/audit_sewing_hall", "Points/audit_fabric_storage",
		"Points/save_checklist_manager", "Points/zone_eavesdrop_day2",
		"GameHUD",
	])
	print("GODOT_DAY_SCENES_TESTS: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _assert(cond: bool, name: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		push_error("SCENE TEST FAILED: " + name)


func _verify_scene(path: String, required_nodes: Array) -> void:
	var packed := load(path) as PackedScene
	_assert(packed != null, "load " + path)
	if packed == null:
		return
	var inst := packed.instantiate()
	_assert(inst != null, "instantiate " + path)
	if inst == null:
		return
	for node_path in required_nodes:
		_assert(inst.get_node_or_null(String(node_path)) != null, path + " has " + String(node_path))
	inst.free()
