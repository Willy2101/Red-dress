extends SceneTree

const COLLIDING_TILE_IDS := [7, 8, 9, 10, 12, 13, 14, 15, 16, 17, 18, 19, 20, 24, 29]
const TILESET_PATH := "res://assets/maps/red_dress_tileset.tres"
const TILESET_IMG := "res://assets/maps/red_dress_tileset.png"


func _init() -> void:
	var tileset := _build_tileset()
	ResourceSaver.save(tileset, TILESET_PATH)

	_build_map1(tileset)
	_build_map2(tileset)
	_build_map3_day(tileset)
	_build_map3_night(tileset)

	print("GENERATED_GODOT_MAP_SCENES_OK")
	quit(0)


func _build_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(16, 16)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 1)

	var atlas := TileSetAtlasSource.new()
	atlas.texture = load(TILESET_IMG)
	atlas.texture_region_size = Vector2i(16, 16)
	ts.add_source(atlas, 0)

	var poly := PackedVector2Array([
		Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)
	])
	for y in range(4):
		for x in range(16):
			var coords := Vector2i(x, y)
			atlas.create_tile(coords)
			var tile_id := y * 16 + x
			if COLLIDING_TILE_IDS.has(tile_id):
				var td := atlas.get_tile_data(coords, 0)
				td.add_collision_polygon(0)
				td.set_collision_polygon_points(0, 0, poly)
	return ts


func _load_tmj(path: String) -> Dictionary:
	var txt := FileAccess.get_file_as_string(path)
	return JSON.parse_string(txt) as Dictionary


func _populate_tile_layers(root: Node2D, tmj: Dictionary, tileset: TileSet) -> void:
	for layer in tmj.get("layers", []):
		if String(layer.get("type", "")) != "tilelayer":
			continue
		var layer_name := String(layer.get("name", "Layer"))
		var tml := TileMapLayer.new()
		tml.name = layer_name.capitalize().replace(" ", "") + "Layer"
		tml.tile_set = tileset
		if layer_name == "props_high":
			tml.z_index = 900
		elif layer_name == "props_low":
			tml.z_index = 10
		root.add_child(tml)
		tml.owner = root

		var w := int(layer.get("width", 0))
		var data: Array = layer.get("data", [])
		for i in range(data.size()):
			var gid := int(data[i])
			if gid <= 0:
				continue
			var tile_id := gid - 1
			var tx := i % w
			var ty := i / w
			var atlas_coords := Vector2i(tile_id % 16, tile_id / 16)
			tml.set_cell(Vector2i(tx, ty), 0, atlas_coords)


func _populate_points(root: Node2D, tmj: Dictionary, include_room_labels: bool = false) -> Node2D:
	var points_node := Node2D.new()
	points_node.name = "Points"
	root.add_child(points_node)
	points_node.owner = root

	var labels_node: Node2D = null
	if include_room_labels:
		labels_node = Node2D.new()
		labels_node.name = "RoomLabels"
		labels_node.z_index = 950
		root.add_child(labels_node)
		labels_node.owner = root

	for layer in tmj.get("layers", []):
		if String(layer.get("type", "")) != "objectgroup":
			continue
		for obj in layer.get("objects", []):
			var obj_name := String(obj.get("name", ""))
			if obj_name == "":
				continue
			var ox := float(obj.get("x", 0.0))
			var oy := float(obj.get("y", 0.0))
			var ow := float(obj.get("width", 16.0))
			var oh := float(obj.get("height", 16.0))
			if ow <= 0.0:
				ow = 16.0
			if oh <= 0.0:
				oh = 16.0

			if not points_node.has_node(obj_name):
				var marker := Marker2D.new()
				marker.name = obj_name
				marker.position = Vector2(ox + ow * 0.5, oy + oh * 0.5)
				marker.set_meta("layer_name", String(layer.get("name", "")))
				points_node.add_child(marker)
				marker.owner = root

			if include_room_labels and String(obj.get("type", "")) == "room_zone":
				var label_vi := ""
				for prop in obj.get("properties", []):
					if String(prop.get("name", "")) == "labelVi":
						label_vi = String(prop.get("value", ""))
				if label_vi != "":
					var lbl := Label.new()
					lbl.name = "Lbl_" + obj_name
					lbl.text = label_vi
					lbl.position = Vector2(ox + ow * 0.5 - 60.0, oy + 8.0)
					lbl.add_theme_font_size_override("font_size", 7)
					lbl.add_theme_color_override("font_color", Color(0.95, 0.94, 0.90, 1))
					labels_node.add_child(lbl)
					lbl.owner = root
	return points_node


func _add_player(root: Node2D, sprite_path: String, map_px_w: int, map_px_h: int) -> void:
	var body := CharacterBody2D.new()
	body.name = "Player"
	body.z_index = 50
	body.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	root.add_child(body)
	body.owner = root

	var sp := Sprite2D.new()
	sp.name = "Sprite2D"
	sp.texture = load(sprite_path)
	if sprite_path.ends_with("sang_walk_sheet.png"):
		sp.hframes = 4
		sp.vframes = 8
		sp.frame_coords = Vector2i(0, 0)
		sp.scale = Vector2(1.0, 1.0)
		sp.offset = Vector2(0, -22)
	else:
		sp.offset = Vector2(0, -16)
	body.add_child(sp)
	sp.owner = root

	var col := CollisionShape2D.new()
	col.name = "CollisionShape2D"
	var circ := CircleShape2D.new()
	circ.radius = 4.5
	col.shape = circ
	col.position = Vector2(0, -2)
	body.add_child(col)
	col.owner = root

	var cam := Camera2D.new()
	cam.name = "Camera2D"
	cam.zoom = Vector2(1.38, 1.38)
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = map_px_w
	cam.limit_bottom = map_px_h
	cam.position_smoothing_enabled = true
	body.add_child(cam)
	cam.owner = root


func _add_npc(npcs_node: Node2D, root: Node2D, node_name: String, texture_path: String, point_name: String) -> void:
	var sp := Sprite2D.new()
	sp.name = node_name
	sp.texture = load(texture_path)
	sp.offset = Vector2(0, -16)
	sp.z_index = 45
	var m := root.get_node_or_null("Points/" + point_name) as Marker2D
	if m != null:
		sp.position = m.position
	npcs_node.add_child(sp)
	sp.owner = root


func _add_hud(root: Node2D) -> void:
	var hud_scene := load("res://scenes/ui/GameHUD.tscn") as PackedScene
	var hud := hud_scene.instantiate()
	hud.name = "GameHUD"
	root.add_child(hud)
	hud.owner = root


func _save_scene(root: Node2D, out_path: String) -> void:
	var packed := PackedScene.new()
	packed.pack(root)
	ResourceSaver.save(packed, out_path)
	root.free()


func _build_map1(tileset: TileSet) -> void:
	var tmj := _load_tmj("res://assets/maps/map1_ptit.tmj")
	var root := Node2D.new()
	root.name = "Map1Ptit"
	root.set_script(load("res://scripts/maps/Map1Ptit.gd"))
	_populate_tile_layers(root, tmj, tileset)
	_populate_points(root, tmj, false)

	var map_art := Sprite2D.new()
	map_art.name = "MapArt"
	map_art.texture = load("res://assets/maps/map1_ptit_art.png")
	map_art.centered = false
	map_art.z_index = 20
	root.add_child(map_art)
	map_art.owner = root

	var banner := PanelContainer.new()
	banner.name = "StageBanner"
	banner.position = Vector2(220, 14)
	banner.custom_minimum_size = Vector2(200, 20)
	banner.z_index = 25
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.62, 0.08, 0.1, 0.96)
	sb.border_color = Color(0.98, 0.82, 0.22, 1.0)
	sb.set_border_width_all(1)
	banner.add_theme_stylebox_override("panel", sb)
	root.add_child(banner)
	banner.owner = root

	var banner_lbl := Label.new()
	banner_lbl.name = "BannerText"
	banner_lbl.text = "LỄ TỐT NGHIỆP"
	banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	banner_lbl.add_theme_color_override("font_color", Color(0.996, 0.941, 0.541, 1.0))
	banner_lbl.add_theme_font_size_override("font_size", 10)
	banner.add_child(banner_lbl)
	banner_lbl.owner = root

	var mw := int(tmj.get("width", 40)) * 16
	var mh := int(tmj.get("height", 30)) * 16
	_add_player(root, "res://assets/sprites/sang_walk_sheet.png", mw, mh)

	var npcs := Node2D.new()
	npcs.name = "NPCs"
	root.add_child(npcs)
	npcs.owner = root

	var phone := ColorRect.new()
	phone.name = "PhoneIndicator"
	phone.color = Color(0.996, 0.941, 0.541, 1)
	phone.size = Vector2(8, 12)
	phone.z_index = 999
	root.add_child(phone)
	phone.owner = root

	_add_hud(root)
	_save_scene(root, "res://scenes/Map1Ptit.tscn")


func _build_map2(tileset: TileSet) -> void:
	var tmj := _load_tmj("res://assets/maps/map2_gate.tmj")
	var root := Node2D.new()
	root.name = "Map2Gate"
	root.set_script(load("res://scripts/maps/Map2Gate.gd"))
	_populate_tile_layers(root, tmj, tileset)
	_populate_points(root, tmj, false)

	var map_art := Sprite2D.new()
	map_art.name = "MapArt"
	map_art.texture = load("res://assets/maps/map2_gate_art.png")
	map_art.centered = false
	map_art.z_index = 20
	root.add_child(map_art)
	map_art.owner = root

	var mw := int(tmj.get("width", 40)) * 16
	var mh := int(tmj.get("height", 30)) * 16
	_add_player(root, "res://assets/sprites/sang_walk_sheet.png", mw, mh)

	var npcs := Node2D.new()
	npcs.name = "NPCs"
	root.add_child(npcs)
	npcs.owner = root
	_add_npc(npcs, root, "Tien", "res://assets/sprites/tien.png", "npc_tien")
	_add_npc(npcs, root, "Owner", "res://assets/sprites/owner.png", "npc_owner")

	_add_hud(root)
	_save_scene(root, "res://scenes/Map2Gate.tscn")


func _build_map3_day(tileset: TileSet) -> void:
	var tmj := _load_tmj("res://assets/maps/map3_factory.tmj")
	var root := Node2D.new()
	root.name = "Map3Day"
	root.set_script(load("res://scripts/maps/Map3Day.gd"))
	_populate_tile_layers(root, tmj, tileset)
	_populate_points(root, tmj, false)

	var mw := int(tmj.get("width", 80)) * 16
	var mh := int(tmj.get("height", 60)) * 16
	_add_player(root, "res://assets/sprites/sang_walk_sheet.png", mw, mh)

	var npcs := Node2D.new()
	npcs.name = "NPCs"
	root.add_child(npcs)
	npcs.owner = root
	_add_npc(npcs, root, "ChuBay", "res://assets/sprites/chu_bay_d1.png", "npc_chu_bay")
	_add_npc(npcs, root, "ChiTu", "res://assets/sprites/chi_tu.png", "npc_chi_tu")
	_add_npc(npcs, root, "CoBa", "res://assets/sprites/co_ba.png", "npc_co_ba")
	_add_npc(npcs, root, "SenLei", "res://assets/sprites/sen_lei.png", "npc_sen_lei")
	_add_npc(npcs, root, "SuAn", "res://assets/sprites/su_an.png", "npc_su_an")
	_add_npc(npcs, root, "WorkerGroup", "res://assets/sprites/worker_group.png", "npc_worker_group")

	_add_hud(root)
	_save_scene(root, "res://scenes/Map3Day.tscn")


func _make_radial_light_tex(size_px: int = 128) -> GradientTexture2D:
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 1, 1, 1))
	grad.set_color(1, Color(1, 1, 1, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = size_px
	tex.height = size_px
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	return tex


func _build_map3_night(tileset: TileSet) -> void:
	var tmj := _load_tmj("res://assets/maps/map3_factory.tmj")
	var root := Node2D.new()
	root.name = "Map3Night"
	root.set_script(load("res://scripts/maps/Map3Night.gd"))
	_populate_tile_layers(root, tmj, tileset)
	_populate_points(root, tmj, false)

	var dark := CanvasModulate.new()
	dark.name = "NightDarkness"
	dark.color = Color(0.0, 0.0, 0.0, 1.0)
	root.add_child(dark)
	dark.owner = root

	var mw := int(tmj.get("width", 80)) * 16
	var mh := int(tmj.get("height", 60)) * 16
	_add_player(root, "res://assets/sprites/sang_walk_sheet.png", mw, mh)

	var player := root.get_node("Player")
	var light_tex := _make_radial_light_tex(128)

	var feet := PointLight2D.new()
	feet.name = "FeetGlow"
	feet.texture = light_tex
	feet.texture_scale = 0.85
	feet.energy = 0.55
	feet.position = Vector2(0, -10)
	player.add_child(feet)
	feet.owner = root

	var cone := PointLight2D.new()
	cone.name = "FlashlightCone"
	cone.texture = light_tex
	cone.texture_scale = 2.4
	cone.energy = 1.25
	cone.offset = Vector2(68, 0)
	cone.position = Vector2(0, -12)
	cone.shadow_enabled = true
	player.add_child(cone)
	cone.owner = root

	var powered := Node2D.new()
	powered.name = "PoweredLights"
	powered.visible = false
	root.add_child(powered)
	powered.owner = root
	for layer in tmj.get("layers", []):
		if String(layer.get("type", "")) == "objectgroup" and String(layer.get("name", "")) == "zones":
			for obj in layer.get("objects", []):
				var is_lit := false
				for prop in obj.get("properties", []):
					if String(prop.get("name", "")) == "isPoweredLightZone":
						is_lit = bool(prop.get("value", false))
				if is_lit:
					var pl := PointLight2D.new()
					pl.name = "Lit_" + String(obj.get("name", "room"))
					pl.texture = light_tex
					pl.texture_scale = 2.5
					pl.energy = 0.85
					pl.position = Vector2(float(obj.get("x", 0)) + float(obj.get("width", 16)) * 0.5, float(obj.get("y", 0)) + float(obj.get("height", 16)) * 0.5)
					powered.add_child(pl)
					pl.owner = root

	var frags := Node2D.new()
	frags.name = "FragmentMarkers"
	root.add_child(frags)
	frags.owner = root
	for fid in ["frag_1", "frag_2", "frag_3"]:
		var m := root.get_node_or_null("Points/clue_" + fid) as Marker2D
		var paper := ColorRect.new()
		paper.name = fid
		paper.size = Vector2(10, 12)
		paper.color = Color(0.996, 0.976, 0.765, 1)
		paper.z_index = 40
		if m != null:
			paper.position = m.position - Vector2(5, 6)
		frags.add_child(paper)
		paper.owner = root

	var ghost := CharacterBody2D.new()
	ghost.name = "Ghost"
	ghost.z_index = 55
	ghost.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	ghost.collision_layer = 0
	ghost.collision_mask = 1
	root.add_child(ghost)
	ghost.owner = root
	var g_col := CollisionShape2D.new()
	g_col.name = "CollisionShape2D"
	var g_circ := CircleShape2D.new()
	g_circ.radius = 4.5
	g_col.shape = g_circ
	g_col.position = Vector2(0, -2)
	ghost.add_child(g_col)
	g_col.owner = root
	var g_sp := Sprite2D.new()
	g_sp.name = "Sprite2D"
	g_sp.texture = load("res://assets/sprites/red_dress_walk_sheet.png")
	g_sp.hframes = 4
	g_sp.vframes = 4
	g_sp.frame_coords = Vector2i(0, 0)
	g_sp.offset = Vector2(0, -22)
	ghost.add_child(g_sp)
	g_sp.owner = root
	var g_ray := RayCast2D.new()
	g_ray.name = "LineOfSight"
	g_ray.enabled = true
	g_ray.collision_mask = 1
	ghost.add_child(g_ray)
	g_ray.owner = root

	_add_hud(root)
	var nui_scene := load("res://scenes/ui/NightUI.tscn") as PackedScene
	var nui := nui_scene.instantiate()
	nui.name = "NightUI"
	root.add_child(nui)
	nui.owner = root

	_save_scene(root, "res://scenes/Map3Night.tscn")
