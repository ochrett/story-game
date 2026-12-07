extends Node3D

## One furnished room shell. The exterior builder instances these eight scenes
## at the origin and shows exactly one at a time; photography never sees the
## assembly hall. Everything is local to the room root.

const L = preload("res://scripts/village_layout.gd")
const K = preload("res://scripts/village_kit.gd")

@export var room_id: String = "indah_home"
@export var kind: String = "home"
@export var width: float = 11.0
@export var depth: float = 8.0
@export var height: float = 2.9

var _fans: Array[Node3D] = []
var _rng := RandomNumberGenerator.new()
var _wall_mat: Material
var _floor_mat: Material
var _trim_mat: Material
var _ceiling_mat: Material
var _dark_mat: Material
var _glass_mat: Material

func _ready() -> void:
	set_meta("interior_root", true)
	set_meta("room_id", room_id)
	set_meta("curve_strength", 0.0)
	# Loaded as the running scene an interior owns the world curve; nested inside
	# main.tscn the exterior builder decides instead.
	if get_parent() == get_tree().root:
		RenderingServer.global_shader_parameter_set("curve_strength", 0.0)
	_rng.seed = hash(room_id)
	_make_materials()
	_build_shell()
	match kind:
		"home": _build_home()
		"classroom": _build_classroom()
		"corridor": _build_corridor()
		"staff": _build_staff_room()
		"bk": _build_bk_room()
		"lab": _build_science_lab()
		"warehouse": _build_warehouse()
		"shed": _build_ewaste_shed()
		"church": _build_church()
	_build_fans_if_needed()
	_add_door_frames()
	_add_anchors()
	_build_lights()
	_place_characters()

func _process(delta: float) -> void:
	for fan in _fans:
		if is_instance_valid(fan):
			fan.rotation.y += delta * 0.85

# ---------------------------------------------------------------------------
# Materials and architectural shell
# ---------------------------------------------------------------------------

func _make_materials() -> void:
	var wall_tex := "school_plaster.png" if kind in ["classroom", "corridor", "staff", "bk", "lab", "warehouse"] else "plaster.png"
	_wall_mat = K.interior_mat(wall_tex, Color("#F4EAD8"), Vector2(2.0, 2.0))
	var floor_tex := "plaza.png"
	var floor_tint := Color("#D9CBB4")
	if kind in ["classroom", "corridor", "lab", "warehouse"]:
		floor_tex = "cement_floor.png"
		floor_tint = Color("#D8D0BD")
	elif kind == "shed":
		floor_tex = "cement_floor.png"
		floor_tint = Color("#BDB5A4")
	elif kind == "bk":
		floor_tint = Color("#CBB693")
	elif kind == "church":
		floor_tex = "wood_floor.png"
		floor_tint = Color("#C9AE8A")
	_floor_mat = K.interior_mat(floor_tex, floor_tint, Vector2(4.0, 3.0))
	_trim_mat = K.interior_mat("door_wood.png", Color("#A98258"), Vector2(1.0, 2.0))
	_ceiling_mat = K.interior_mat("plaster.png", Color("#EFE6D4"), Vector2(3.0, 3.0))
	_dark_mat = K.flat(Color("#3E3A32"))
	_glass_mat = K.interior_mat("plaster.png", Color("#B9D8E5"), Vector2(1.0, 1.0))

func _build_shell() -> void:
	# floor top stays at y = 0 exactly, like the exterior deck
	var floor_mi := K.add_box(self, "Floor", Vector3(width, 0.10, depth), Vector3(0, -0.05, 0), _floor_mat, Vector3.ZERO, 2.0)
	floor_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var floor_body := K.make_static_body(self, "FloorCollider", 1, 0)
	K.add_collision_box(floor_body, Vector3(width, 0.10, depth), Vector3(0, -0.05, 0))
	var ceil := K.add_box(self, "Ceiling", Vector3(width, 0.12, depth), Vector3(0, height + 0.06, 0), _ceiling_mat, Vector3.ZERO, 2.0)
	ceil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# solid walls behind the camera axis
	_add_wall("NorthWall", Vector3(width, height, 0.18), Vector3(0, height * 0.5, -depth * 0.5 - 0.09))
	_add_wall("EastWall", Vector3(0.18, height, depth), Vector3(width * 0.5 + 0.09, height * 0.5, 0))
	var door := _room_door()
	var door_in_west := false
	if not door.is_empty():
		door_in_west = absf(float(door["pos"].x) + width * 0.5) < 0.25
	if door_in_west:
		_add_west_wall_with_gap(door)
	else:
		_add_wall("WestWall", Vector3(0.18, height, depth), Vector3(-width * 0.5 - 0.09, height * 0.5, 0))
	if not door.is_empty() and not door_in_west:
		_add_north_wall_with_gap(door)
	_add_cutaway_south()
	_add_windows()
	_add_baseboards()

func _add_wall(node_name: String, size: Vector3, pos: Vector3) -> void:
	K.add_box(self, node_name, size, pos, _wall_mat, Vector3.ZERO, 2.0)
	var body := K.make_static_body(self, node_name + "Body", 1, 0)
	K.add_collision_box(body, size, pos)

func _add_wall_piece(node_name: String, size: Vector3, pos: Vector3) -> void:
	if size.x <= 0.05 or size.z <= 0.05:
		return
	_add_wall(node_name, size, pos)

func _add_west_wall_with_gap(door: Dictionary) -> void:
	var gap := float(door["pos"].z)
	var hw := 0.72
	var north_len := (gap - hw) - (-depth * 0.5)
	var south_len := depth * 0.5 - (gap + hw)
	if north_len > 0.02:
		_add_wall_piece("WestWall_N", Vector3(0.18, height, north_len), Vector3(-width * 0.5 - 0.09, height * 0.5, -depth * 0.5 + north_len * 0.5))
	if south_len > 0.02:
		_add_wall_piece("WestWall_S", Vector3(0.18, height, south_len), Vector3(-width * 0.5 - 0.09, height * 0.5, depth * 0.5 - south_len * 0.5))
	_add_wall_piece("WestLintel", Vector3(0.18, height - 2.2, 1.44), Vector3(-width * 0.5 - 0.09, (height + 2.2) * 0.5, gap))
	_add_door_gap_blocker("WestDoorGap", Vector3(0.16, 2.2, 1.44), Vector3(-width * 0.5 - 0.09, 1.1, gap))

func _add_north_wall_with_gap(door: Dictionary) -> void:
	var gap := float(door["pos"].x)
	var hw := 0.72
	var west_len := (gap - hw) - (-width * 0.5)
	var east_len := width * 0.5 - (gap + hw)
	if west_len > 0.02:
		_add_wall_piece("NorthWall_W", Vector3(west_len, height, 0.18), Vector3(-width * 0.5 + west_len * 0.5, height * 0.5, -depth * 0.5 - 0.09))
	if east_len > 0.02:
		_add_wall_piece("NorthWall_E", Vector3(east_len, height, 0.18), Vector3(width * 0.5 - east_len * 0.5, height * 0.5, -depth * 0.5 - 0.09))
	_add_wall_piece("NorthLintel", Vector3(1.44, height - 2.2, 0.18), Vector3(gap, (height + 2.2) * 0.5, -depth * 0.5 - 0.09))
	_add_door_gap_blocker("NorthDoorGap", Vector3(1.44, 2.2, 0.16), Vector3(gap, 1.1, -depth * 0.5 - 0.09))

## The doorway is an interaction marker, not a walk-through opening. Without
## this invisible barrier the player can walk through the gap and fall off the
## room floor: the same bug was reported in the classroom, corridor and lab.
func _add_door_gap_blocker(node_name: String, size: Vector3, pos: Vector3) -> void:
	var body := K.make_static_body(self, node_name, 1, 0)
	K.add_collision_box(body, size, pos)

func _add_cutaway_south() -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(width, height)
	var mi := MeshInstance3D.new()
	mi.name = "SouthCutaway"
	mi.mesh = quad
	mi.material_override = _wall_mat
	mi.position = Vector3(0.0, height * 0.5, depth * 0.5)
	# Face the wall inward so the south side is a true cutaway opening for the
	# detached interior camera; the wall is still visible from inside the room.
	mi.rotation_degrees.y = 180.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	# only layer 2, so the 6.1 m camera boom can pass through the missing wall
	var body := K.make_static_body(self, "SouthWallCollider", 2, 0)
	K.add_collision_box(body, Vector3(width, height, 0.12), Vector3(0.0, height * 0.5, depth * 0.5 + 0.06))

func _add_baseboards() -> void:
	var h := 0.13
	K.add_box(self, "Baseboard_N", Vector3(width - 0.20, h, 0.045), Vector3(0, h * 0.5, -depth * 0.5 + 0.025), _trim_mat, Vector3.ZERO, 0.0)
	K.add_box(self, "Baseboard_E", Vector3(0.045, h, depth - 0.20), Vector3(width * 0.5 - 0.025, h * 0.5, 0), _trim_mat, Vector3.ZERO, 0.0)
	K.add_box(self, "Baseboard_W", Vector3(0.045, h, depth - 0.20), Vector3(-width * 0.5 + 0.025, h * 0.5, 0), _trim_mat, Vector3.ZERO, 0.0)

func _add_windows() -> void:
	var windows := Node3D.new()
	windows.name = "Windows"
	add_child(windows)
	match kind:
		"home":
			_window(windows, Vector3(-2.8, 1.72, -depth * 0.5 + 0.015), Vector2(1.25, 0.95), 0.0)
			_window(windows, Vector3(2.6, 1.72, -depth * 0.5 + 0.015), Vector2(1.15, 0.95), 0.0)
			_window(windows, Vector3(width * 0.5 - 0.015, 1.85, -2.25), Vector2(1.05, 0.85), -90.0)
		"classroom":
			# The front wall belongs to the blackboard, map and clock, so the
			# classroom windows sit on the east wall instead of behind them.
			for z in [-2.35, 0.0, 2.35]:
				_window(windows, Vector3(width * 0.5 - 0.015, 2.20, z), Vector2(1.55, 0.82), -90.0)
		"corridor":
			for i in range(6):
				_window(windows, Vector3(-15.0 + float(i) * 6.0, 2.12, -depth * 0.5 + 0.015), Vector2(2.0, 0.82), 0.0)
		"staff":
			for x in [-3.6, 0.0, 3.6]:
				_window(windows, Vector3(x, 1.9, -depth * 0.5 + 0.015), Vector2(1.35, 1.0), 0.0)
			_window(windows, Vector3(width * 0.5 - 0.015, 1.9, -1.9), Vector2(1.15, 1.0), -90.0)
		"bk":
			_window(windows, Vector3(-1.2, 1.9, -depth * 0.5 + 0.015), Vector2(1.1, 0.95), 0.0)
			_window(windows, Vector3(width * 0.5 - 0.015, 1.9, 0.6), Vector2(1.35, 1.0), -90.0)
		"lab":
			for x in [-3.0, 0.0, 3.0]:
				_window(windows, Vector3(x, 2.35, -depth * 0.5 + 0.015), Vector2(1.6, 0.8), 0.0)
		"warehouse":
			for x in [-2.6, 2.6]:
				_window(windows, Vector3(x, 3.25, -depth * 0.5 + 0.015), Vector2(1.6, 0.75), 0.0)
		"shed":
			for x in [-3.0, 3.0]:
				_window(windows, Vector3(x, 2.7, -depth * 0.5 + 0.015), Vector2(1.7, 0.8), 0.0)
		"church":
			for x in [-3.4, 3.4]:
				_window(windows, Vector3(x, 2.25, -depth * 0.5 + 0.015), Vector2(1.05, 2.2), 0.0)

func _window(parent: Node3D, pos: Vector3, size: Vector2, yaw: float) -> void:
	var root := Node3D.new()
	root.name = "Window"
	root.position = pos
	root.rotation_degrees.y = yaw
	parent.add_child(root)
	K.add_box(root, "WindowFrame", Vector3(size.x + 0.16, size.y + 0.16, 0.045), Vector3.ZERO, _trim_mat, Vector3.ZERO, 0.0)
	K.add_box(root, "WindowGlass", Vector3(size.x, size.y, 0.035), Vector3(0, 0, 0.025), _glass_mat, Vector3.ZERO, 0.0)
	K.add_box(root, "WindowMullionV", Vector3(0.035, size.y, 0.055), Vector3(0, 0, 0.035), _trim_mat, Vector3.ZERO, 0.0)
	K.add_box(root, "WindowMullionH", Vector3(size.x, 0.030, 0.055), Vector3(0, 0.05, 0.035), _trim_mat, Vector3.ZERO, 0.0)
	K.add_box(root, "WindowSill", Vector3(size.x + 0.24, 0.06, 0.14), Vector3(0, -size.y * 0.5 - 0.08, 0.045), _trim_mat, Vector3.ZERO, 0.0)

func _room_door() -> Dictionary:
	for d in L.DOORS:
		if String(d["room"]) == room_id:
			return d
	return {}

func _add_door_frames() -> void:
	var door := _room_door()
	if door.is_empty():
		return
	K.build_door_frame(self, "DoorFrame", door["pos"], float(door["width"]), float(door["height"]), float(door["yaw"]), String(door["to"]), String(door["spawn"]), String(door["name"]))

func _add_anchors() -> void:
	for spot in L.SPOTS:
		if String(spot["room"]) != room_id:
			continue
		var m := Marker3D.new()
		m.name = String(spot["name"])
		m.position = spot["pos"]
		if String(spot["name"]).begins_with("Spawn_") or String(spot["name"]).begins_with("Spot_"):
			m.add_to_group("village_anchor")
		add_child(m)

func _build_lights() -> void:
	for side in [-1.0, 1.0]:
		var light := OmniLight3D.new()
		light.name = "InteriorLight_%s" % ("A" if side < 0.0 else "B")
		light.position = Vector3(side * width * 0.25, height - 0.4, 0.0)
		light.light_color = Color("#FFF0D6")
		light.light_energy = 0.9
		light.omni_range = 7.5
		light.shadow_enabled = false
		add_child(light)

func _place_characters() -> void:
	for spot in L.SPOTS:
		if String(spot["room"]) != room_id:
			continue
		var nm := String(spot["name"])
		if nm == "Spot_NPC_BuRatna_Class":
			K.place_character(self, "bu_ratna", spot["pos"], Vector3(0, 180, 0), "NPC_BuRatnaClass", true)
		elif nm == "Spot_NPC_Sinta_Class":
			K.place_character(self, "sinta", spot["pos"], Vector3(0, 0, 0), "NPC_SintaClass", true)
	# Indah's parents are part of the house, not cutscene-only ghosts.
	if room_id == "indah_home":
		K.place_character(self, "pak_darto", Vector3(-1.90, 0.0, -2.15), Vector3(0, 170, 0), "NPC_PakDartoHome", true)
		K.place_character(self, "ibu_sri", Vector3(0.75, 0.0, -2.25), Vector3(0, 190, 0), "NPC_IbuSriHome", true)
	if room_id == "science_lab":
		K.place_character(self, "pak_hendra", Vector3(-1.35, 0.0, -2.15), Vector3(0, 180, 0), "NPC_PakHendraLab", true)

# ---------------------------------------------------------------------------
# Small common builders
# ---------------------------------------------------------------------------

func _inline_box(node_name: String, size: Vector3, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	return K.add_box(self, node_name, size, pos, mat, rot, 2.0)

func _planter(pos: Vector3, radius: float = 0.26) -> void:
	K.add_cylinder(self, "PlantPot", radius, 0.38, pos + Vector3(0, 0.19, 0), K.flat(Color("#B9784E")), Vector3.ZERO, radius * 0.78)
	var leaf_mat := K.foliage_material("leaf.png", Color("#6C9B53"), Vector2(1.0, 1.0))
	for i in range(5):
		var a := TAU * float(i) / 5.0
		K.add_soft_box(self, "PlantLeaf", Vector3(0.18, 0.05, 0.38), pos + Vector3(cos(a) * 0.2, 0.52, sin(a) * 0.2), leaf_mat, Vector3(0, rad_to_deg(a), -35.0), 0.5)
	K.add_soft_box(self, "PlantHeart", Vector3(0.26, 0.22, 0.26), pos + Vector3(0, 0.6, 0), leaf_mat, Vector3.ZERO, 0.5)

func _chair(pos: Vector3, yaw: float, color: Color) -> void:
	var root := Node3D.new()
	root.name = "Chair"
	root.position = pos
	root.rotation_degrees.y = yaw
	add_child(root)
	var fabric := K.flat(color)
	K.add_soft_box(root, "Seat", Vector3(0.24, 0.055, 0.23), Vector3(0, 0.46, 0), fabric, Vector3.ZERO, 0.35)
	K.add_soft_box(root, "Back", Vector3(0.23, 0.25, 0.05), Vector3(0, 0.72, 0.20), fabric, Vector3.ZERO, 0.30)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			K.add_box(root, "ChairLeg", Vector3(0.04, 0.44, 0.04), Vector3(sx * 0.18, 0.22, sz * 0.17), _trim_mat, Vector3.ZERO, 0.0)

func _small_table(pos: Vector3, size: Vector2, top_y: float, top_mat: Material) -> void:
	K.add_box(self, "TableTop", Vector3(size.x, 0.065, size.y), pos + Vector3(0, top_y, 0), top_mat, Vector3.ZERO, 0.0)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			K.add_box(self, "TableLeg", Vector3(0.06, top_y, 0.06), pos + Vector3(sx * size.x * 0.38, top_y * 0.5, sz * size.y * 0.38), _trim_mat, Vector3.ZERO, 0.0)

func _desk(pos: Vector3, yaw: float, color: Color) -> void:
	var root := Node3D.new()
	root.name = "Desk"
	root.position = pos
	root.rotation_degrees.y = yaw
	add_child(root)
	var top_mat := K.interior_mat("bark.png", color, Vector2(1.5, 1.0))
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			K.add_box(root, "DeskLeg", Vector3(0.055, 0.72, 0.055), Vector3(sx * 0.62, 0.36, sz * 0.32), _dark_mat, Vector3.ZERO, 0.0)
	K.add_box(root, "DeskTop", Vector3(1.45, 0.07, 0.76), Vector3(0, 0.745, 0), top_mat, Vector3.ZERO, 0.0)
	K.add_box(root, "DeskDrawer", Vector3(0.44, 0.16, 0.58), Vector3(0.40, 0.61, 0), top_mat, Vector3.ZERO, 0.0)
	for i in range(2):
		K.add_box(root, "Paper", Vector3(0.32, 0.006, 0.23), Vector3(-0.25 + float(i) * 0.22, 0.786, 0.04), K.flat(Color("#FBF4E4")), Vector3(0, -8.0 + float(i) * 7.0, 0), 0.0)

func _shelf(pos: Vector3, size: Vector2, levels: int, tint: Color) -> void:
	var wood := K.interior_mat("bark.png", tint, Vector2(1, 2))
	K.add_box(self, "ShelfBack", Vector3(size.x, 1.9, 0.08), pos + Vector3(0, 0.95, -size.y * 0.5 + 0.04), wood, Vector3.ZERO, 0.0)
	for i in range(levels):
		var y := 0.24 + float(i) * (1.55 / float(maxi(1, levels - 1)))
		K.add_box(self, "ShelfPlank", Vector3(size.x, 0.06, size.y), pos + Vector3(0, y, 0), wood, Vector3.ZERO, 0.0)
	for sx in [-1.0, 1.0]:
		K.add_box(self, "ShelfSide", Vector3(0.06, 1.85, size.y), pos + Vector3(sx * size.x * 0.5, 0.94, 0), wood, Vector3.ZERO, 0.0)

func _sofa(pos: Vector3, yaw: float, tint: Color) -> void:
	var root := Node3D.new()
	root.name = "Sofa"
	root.position = pos
	root.rotation_degrees.y = yaw
	add_child(root)
	var fabric := K.flat(tint)
	var dark := K.flat(tint.darkened(0.12))
	K.add_soft_box(root, "SofaBase", Vector3(1.18, 0.18, 0.46), Vector3(0, 0.27, 0), dark, Vector3.ZERO, 0.35)
	K.add_soft_box(root, "SofaSeat", Vector3(1.10, 0.16, 0.38), Vector3(0, 0.40, 0.04), fabric, Vector3.ZERO, 0.30)
	K.add_soft_box(root, "SofaBack", Vector3(1.12, 0.44, 0.13), Vector3(0, 0.66, 0.38), dark, Vector3.ZERO, 0.30)
	for sx in [-1.0, 1.0]:
		K.add_soft_box(root, "SofaArm", Vector3(0.12, 0.26, 0.44), Vector3(sx * 1.10, 0.48, 0), fabric, Vector3.ZERO, 0.25)
		K.add_box(root, "SofaFoot", Vector3(0.05, 0.10, 0.05), Vector3(sx * 1.0, 0.05, 0.35), _dark_mat, Vector3.ZERO, 0.0)
	for i in range(2):
		K.add_soft_box(root, "Cushion", Vector3(0.36, 0.10, 0.28), Vector3(-0.55 + float(i) * 1.1, 0.54, 0.38), K.flat(tint.lightened(0.12)), Vector3(0, -8.0, 12.0), 0.3)

func _tv_stand(pos: Vector3) -> void:
	K.add_box(self, "TVStandTop", Vector3(1.55, 0.07, 0.52), pos + Vector3(0, 0.58, 0), K.interior_mat("bark.png", Color("#A37D58"), Vector2(1.5, 1.0)), Vector3.ZERO, 0.0)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			K.add_box(self, "TVStandLeg", Vector3(0.055, 0.55, 0.055), pos + Vector3(sx * 0.68, 0.275, sz * 0.20), _trim_mat, Vector3.ZERO, 0.0)

func _round_table(pos: Vector3, radius: float, top_y: float, top_mat: Material) -> void:
	K.add_cylinder(self, "RoundTableTop", radius, 0.07, pos + Vector3(0, top_y, 0), top_mat, Vector3.ZERO, radius)
	K.add_cylinder(self, "RoundTablePedestal", 0.10, top_y - 0.05, pos + Vector3(0, (top_y - 0.05) * 0.5, 0), _trim_mat, Vector3.ZERO, 0.10)
	K.add_cylinder(self, "RoundTableFoot", radius * 0.48, 0.045, pos + Vector3(0, 0.0225, 0), _trim_mat, Vector3.ZERO, radius * 0.48)

func _ceiling_fan_pivot(node_name: String, pos: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = node_name
	pivot.position = pos
	add_child(pivot)
	K.place_prop(pivot, "prop_ceiling_fan.tscn", Vector3.ZERO, Vector3.ZERO, node_name + "_Blades")
	_fans.append(pivot)
	return pivot

func _build_fans_if_needed() -> void:
	if kind != "classroom":
		return
	_ceiling_fan_pivot("FanPivot_A", Vector3(-2.6, height - 0.08, -0.6))
	_ceiling_fan_pivot("FanPivot_B", Vector3(2.6, height - 0.08, -0.6))

func _curtain(x_side: float, z: float, y: float) -> void:
	# Two narrow panels flanking the window, never a stack of folds over the glass.
	var mat := K.flat(Color("#D8C5AE"))
	var fold_mat := K.flat(Color("#C6B096"))
	var inward := -0.03 if x_side > 0.0 else 0.03
	for side: float in [-1.0, 1.0]:
		K.add_box(self, "CurtainPanel", Vector3(0.06, 0.94, 0.36), Vector3(x_side, y, z + side * 0.50), mat, Vector3.ZERO, 0.0)
		K.add_box(self, "CurtainFold", Vector3(0.045, 0.90, 0.04), Vector3(x_side + inward, y, z + side * 0.61), fold_mat, Vector3.ZERO, 0.0)
	K.add_box(self, "CurtainRod", Vector3(0.05, 0.05, 1.60), Vector3(x_side + inward, y + 0.53, z), K.flat(Color("#7F6B53")), Vector3.ZERO, 0.0)

func _wall_poster(pos: Vector3, yaw: float, text: String, tint: Color) -> void:
	var root := Node3D.new()
	root.name = "WallPoster"
	root.position = pos
	root.rotation_degrees.y = yaw
	add_child(root)
	K.add_box(root, "Poster", Vector3(1.25, 0.9, 0.035), Vector3.ZERO, K.flat(tint), Vector3.ZERO, 0.0)
	K.sign_label(root, text, Vector3(0, 0.0, 0.025), 0.0, Vector2(1.05, 0.30), tint.lightened(0.12), "PosterText")

func _place_prop(prop_name: String, pos: Vector3, yaw: float = 0.0, node_name: String = "") -> Node3D:
	return K.place_prop(self, prop_name, pos, Vector3(0, yaw, 0), node_name)

func _place_at(prop_name: String, anchor: String, yaw: float = 0.0, node_name: String = "") -> Node3D:
	var p := _anchor_pos(anchor)
	return _place_prop(prop_name, p, yaw, node_name)

func _anchor_pos(anchor: String) -> Vector3:
	for spot in L.SPOTS:
		if String(spot["room"]) == room_id and String(spot["name"]) == anchor:
			return spot["pos"]
	return Vector3.ZERO

func _anchor_exists(anchor: String) -> bool:
	for spot in L.SPOTS:
		if String(spot["room"]) == room_id and String(spot["name"]) == anchor:
			return true
	return false
# ---------------------------------------------------------------------------
# Indah's home
# ---------------------------------------------------------------------------

func _build_home() -> void:
	var fabric := Color("#8FA9A6")
	K.subdivided_plane(self, Vector2(4.2, 3.0), Vector2i(2, 1), "plaster.png", Color("#D9C8B2"), Vector3(0.0, 0.012, 0.25), "LivingRug")
	_sofa(Vector3(0.0, 0.0, 1.05), 180.0, fabric)
	_small_table(Vector3(-1.1, 0.0, -0.7), Vector2(1.6, 0.9), 0.44, K.interior_mat("bark.png", Color("#B58E63"), Vector2(2.0, 1.0)))
	_tv_stand(Vector3(-2.2, 0.0, -3.0))
	# family-photo shelf and books, clear of the front door
	_shelf(Vector3(-3.85, 0.0, -3.74), Vector2(1.7, 0.34), 2, Color("#A98258"))
	for i in range(5):
		K.add_box(self, "ShelfBook", Vector3(0.07, 0.24 + float(i % 3) * 0.035, 0.20), Vector3(-4.45 + float(i) * 0.17, 0.38, -3.72), K.flat([Color("#C46A45"), Color("#6E8E7D"), Color("#C9A84C"), Color("#7C6FA0"), Color("#AFC2B0")][i]), Vector3(0, float(i % 2) * 8.0 - 3.0, 0), 0.0)
	K.add_box(self, "FamilyPhoto", Vector3(0.48, 0.36, 0.035), Vector3(-3.85, 1.10, -3.55), K.flat(Color("#8B6E4E")), Vector3(0, 180, 0), 0.0)
	K.add_box(self, "FamilyPhotoInner", Vector3(0.38, 0.26, 0.012), Vector3(-3.85, 1.10, -3.53), K.flat(Color("#DDE3D2")), Vector3.ZERO, 0.0)
	# card table by the east wall
	_small_table(Vector3(1.6, 0.0, 2.35), Vector2(1.6, 1.0), 0.72, K.interior_mat("bark.png", Color("#B48B62"), Vector2(2.0, 1.0)))
	# kitchen nook along the west wall
	K.add_box(self, "KitchenCounter", Vector3(0.62, 0.86, 2.6), Vector3(-5.18, 0.43, 1.0), K.interior_mat("bark.png", Color("#C4A77C"), Vector2(1.0, 3.0)), Vector3.ZERO, 1.0)
	K.add_box(self, "KitchenTop", Vector3(0.70, 0.06, 2.66), Vector3(-5.18, 0.89, 1.0), K.flat(Color("#EFE4CE")), Vector3.ZERO, 0.0)
	K.add_box(self, "Sink", Vector3(0.38, 0.05, 0.42), Vector3(-5.15, 0.925, 1.0), K.flat(Color("#B8C4C1")), Vector3.ZERO, 0.0)
	K.add_cylinder(self, "Tap", 0.020, 0.32, Vector3(-5.17, 1.06, 0.72), K.flat(Color("#9AA4A0")), Vector3(0, 0, 90), 0.020)
	K.add_box(self, "UpperKitchen", Vector3(0.34, 0.52, 1.9), Vector3(-5.30, 1.85, 1.0), K.interior_mat("bark.png", Color("#8D6B4A"), Vector2(1.0, 2.0)), Vector3.ZERO, 0.0)
	# rice cooker, kettle and dish rack
	K.add_cylinder(self, "RiceCookerBody", 0.16, 0.26, Vector3(-5.12, 1.05, 1.75), K.flat(Color("#EDE0CE")), Vector3.ZERO, 0.16)
	K.add_cylinder(self, "RiceCookerLid", 0.14, 0.06, Vector3(-5.12, 1.21, 1.75), K.flat(Color("#8A9C96")), Vector3.ZERO, 0.11)
	K.add_cylinder(self, "KettleBody", 0.11, 0.19, Vector3(-5.12, 1.02, 0.62), K.flat(Color("#B65F49")), Vector3.ZERO, 0.10)
	K.add_cylinder(self, "KettleSpout", 0.026, 0.18, Vector3(-5.03, 1.09, 0.62), K.flat(Color("#B65F49")), Vector3(0, 0, 60), 0.020)
	K.add_box(self, "DishRack", Vector3(0.40, 0.26, 0.28), Vector3(-5.15, 1.04, 2.20), K.flat(Color("#A8AAA0")), Vector3.ZERO, 0.0)
	for i in range(3):
		K.add_cylinder(self, "Plate", 0.11, 0.012, Vector3(-5.15, 1.10 + float(i) * 0.04, 2.20), K.flat(Color("#F3EBD9")), Vector3.ZERO, 0.11)
	# The bedroom is part of the open living room. It used to be boxed in by a
	# west wall and a south wall, and the house camera sat on the far side of
	# them: the player's room filled the frame with plaster and the cutscene
	# pushed into Indah's head. In a plush diorama the bed, wardrobe and desk
	# read perfectly well as one open room, so the dividing walls are gone.
	# wardrobe on the north wall, away from the bedroom door
	K.add_box(self, "Wardrobe", Vector3(1.10, 2.00, 0.50), Vector3(4.55, 1.00, -3.65), K.interior_mat("bark.png", Color("#8E6A49"), Vector2(1, 2)), Vector3.ZERO, 1.0)
	K.add_box(self, "WardrobeDoorLine", Vector3(0.015, 1.78, 0.42), Vector3(4.00, 1.02, -3.38), K.flat(Color("#6E5438")), Vector3.ZERO, 0.0)
	var wardrobe_body := K.make_static_body(self, "WardrobeCollider", 1, 0)
	K.add_collision_box(wardrobe_body, Vector3(1.10, 2.00, 0.50), Vector3(4.55, 1.00, -3.65))
	var bed_mat := K.flat(Color("#E9E0D1"))
	var blanket := K.flat(Color("#7D9A94"))
	K.add_soft_box(self, "BedBase", Vector3(0.80, 0.17, 1.12), Vector3(2.75, 0.24, -2.75), K.flat(Color("#9C7956")), Vector3.ZERO, 0.25)
	K.add_soft_box(self, "Mattress", Vector3(0.78, 0.15, 1.10), Vector3(2.75, 0.40, -2.75), bed_mat, Vector3.ZERO, 0.30)
	K.add_soft_box(self, "Blanket", Vector3(0.78, 0.055, 0.72), Vector3(2.75, 0.49, -2.38), blanket, Vector3.ZERO, 0.30)
	K.add_soft_box(self, "Pillow", Vector3(0.34, 0.09, 0.22), Vector3(2.75, 0.50, -3.55), K.flat(Color("#F8F2E5")), Vector3(0, 4, 4), 0.4)
	K.add_box(self, "BedHead", Vector3(1.70, 0.78, 0.08), Vector3(2.75, 0.55, -3.88), K.interior_mat("bark.png", Color("#9A7553"), Vector2(2, 1)), Vector3.ZERO, 0.0)
	# study desk under the east window
	K.add_box(self, "StudyDeskTop", Vector3(1.45, 0.07, 0.72), Vector3(4.55, 0.715, -2.4), K.interior_mat("bark.png", Color("#B58C61"), Vector2(2, 1)), Vector3.ZERO, 0.0)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			K.add_box(self, "StudyDeskLeg", Vector3(0.055, 0.68, 0.055), Vector3(4.55 + sx * 0.64, 0.34, -2.4 + sz * 0.28), _dark_mat, Vector3.ZERO, 0.0)
	_chair(Vector3(4.20, 0.0, -1.48), 0.0, Color("#A9AF97"))
	K.add_box(self, "StudyShelf", Vector3(1.05, 0.055, 0.26), Vector3(4.82, 1.45, -2.38), _trim_mat, Vector3.ZERO, 0.0)
	for i in range(4):
		K.add_box(self, "StudyBook", Vector3(0.055, 0.22, 0.18), Vector3(4.45 + float(i) * 0.17, 1.62, -2.38), K.flat([Color("#C46A45"), Color("#6E8E7D"), Color("#C9A84C"), Color("#7C6FA0")][i]), Vector3(0, 0, 0), 0.0)
	K.add_box(self, "BedroomPoster", Vector3(0.02, 0.64, 0.48), Vector3(5.39, 1.92, -1.20), K.flat(Color("#E6C9A8")), Vector3.ZERO, 0.0)
	K.add_cylinder(self, "BackpackHook", 0.022, 0.16, Vector3(1.72, 1.32, -0.62), K.flat(Color("#83705A")), Vector3(90, 0, 0), 0.022)
	# the requested A-owned props, each at its exact contract anchor
	if _anchor_exists("Spot_TV"):
		_place_at("prop_tv.tscn", "Spot_TV", 0.0, "Prop_TV")
	if _anchor_exists("Spot_Newspaper"):
		_place_at("prop_newspaper.tscn", "Spot_Newspaper", 12.0, "Prop_Newspaper")
	if _anchor_exists("Spot_BoxUnmarked") and not bool(GameState.flag("ch1_box_opened", false)):
		_place_at("prop_box_unmarked.tscn", "Spot_BoxUnmarked", 8.0, "Prop_BoxUnmarked")
	if _anchor_exists("Spot_Notebook"):
		_place_at("prop_notebook.tscn", "Spot_Notebook", -6.0, "Prop_Notebook")
	# The pencil case used to be an interaction with no model, so "Pack the
	# pencil case" pointed at bare tabletop. It is now a real prop that can be
	# hidden once it is in the bag.
	if _anchor_exists("Spot_PencilCase"):
		var case_root := Node3D.new()
		case_root.name = "Prop_PencilCase"
		case_root.position = _anchor_pos("Spot_PencilCase")
		case_root.rotation_degrees.y = -8.0
		add_child(case_root)
		K.add_soft_box(case_root, "CaseBody", Vector3(0.24, 0.055, 0.10), Vector3(0.0, 0.0275, 0.0), K.flat(Color("#C46A45")), Vector3.ZERO, 0.03)
		K.add_box(case_root, "CaseZip", Vector3(0.245, 0.010, 0.014), Vector3(0.0, 0.056, 0.012), K.flat(Color("#6E5438")), Vector3.ZERO, 0.0)
		K.add_box(case_root, "CasePull", Vector3(0.030, 0.008, 0.020), Vector3(0.100, 0.056, 0.020), K.flat(Color("#D9CBB2")), Vector3.ZERO, 0.0)
	if _anchor_exists("Spot_Laptop") and (GameState.chapter > 1 or bool(GameState.flag("ch1_laptop_gifted", false))):
		_place_at("prop_laptop_old.tscn", "Spot_Laptop", 180.0, "Prop_Laptop")
	if _anchor_exists("Spot_HDD"):
		_place_at("prop_hdd_exploded.tscn", "Spot_HDD", 90.0, "Prop_HDD")
	if _anchor_exists("Spot_Bag"):
		_place_at("prop_school_bag.tscn", "Spot_Bag", -20.0, "Prop_Bag")

# ---------------------------------------------------------------------------
# Classroom X-4
# ---------------------------------------------------------------------------

func _build_classroom() -> void:
	K.add_box(self, "TeacherPlatform", Vector3(6.2, 0.10, 1.45), Vector3(0.0, 0.05, -3.10), K.interior_mat("bark.png", Color("#A98B64"), Vector2(4, 1)), Vector3.ZERO, 1.0)
	# Pushed tight against the east wall so the side aisle to Indah's desk is
	# wide enough to walk through.
	K.add_box(self, "Cupboard", Vector3(0.52, 1.85, 1.60), Vector3(5.55, 0.925, 1.80), K.interior_mat("bark.png", Color("#8E6A49"), Vector2(1, 2)), Vector3.ZERO, 1.0)
	for i in range(2):
		K.add_box(self, "CupboardDoor", Vector3(0.035, 1.55, 0.70), Vector3(5.28, 0.95, 1.45 + float(i) * 0.74), K.interior_mat("bark.png", Color("#A17D57"), Vector2(1, 2)), Vector3.ZERO, 0.0)
		K.add_cylinder(self, "CupboardHandle", 0.018, 0.10, Vector3(5.24, 0.98, 1.78 + float(i) * 0.74), K.flat(Color("#C7B37A")), Vector3(90, 0, 0), 0.018)
	K.add_box(self, "TeacherChairSeat", Vector3(0.48, 0.07, 0.46), Vector3(0.0, 0.46, -3.58), K.flat(Color("#8E9C8B")), Vector3.ZERO, 0.0)
	K.add_box(self, "TeacherChairBack", Vector3(0.46, 0.45, 0.06), Vector3(0.0, 0.72, -3.82), K.flat(Color("#8E9C8B")), Vector3.ZERO, 0.0)
	for sx in [-1.0, 1.0]:
		K.add_box(self, "TeacherChairLeg", Vector3(0.045, 0.44, 0.045), Vector3(sx * 0.20, 0.22, -3.58), K.flat(Color("#6E6253")), Vector3.ZERO, 0.0)
	# a big class-rules poster on the west wall
	_wall_poster(Vector3(-5.88, 1.80, -1.05), 90.0, "CLASS RULES", Color("#F0E1C2"))
	# the fans are architectural and always present
	# the A-owned room dressing
	if _anchor_exists("Spot_Blackboard"):
		_place_at("prop_blackboard.tscn", "Spot_Blackboard", 0.0, "Prop_Blackboard")
	if _anchor_exists("Spot_TeacherDesk"):
		_place_at("prop_teacher_desk.tscn", "Spot_TeacherDesk", 180.0, "Prop_TeacherDesk")
	if _anchor_exists("Spot_WallMap"):
		_place_at("prop_wall_map.tscn", "Spot_WallMap", 0.0, "Prop_WallMap")
	if _anchor_exists("Spot_NoticeBoard"):
		_place_at("prop_notice_board.tscn", "Spot_NoticeBoard", 90.0, "Prop_ClassNoticeBoard")
	if _anchor_exists("Spot_ShoeRack"):
		_place_at("prop_shoe_rack.tscn", "Spot_ShoeRack", 90.0, "Prop_ShoeRack")
	if _anchor_exists("Spot_Router"):
		_place_at("prop_router.tscn", "Spot_Router", -90.0, "Prop_Router")
	_place_prop("prop_wall_clock.tscn", Vector3(4.25, 2.35, -3.88), 0.0, "Prop_WallClock")
	# class desks on the shared contract grid; a clear cross-aisle keeps her seat reachable
	for r in range(L.DESK_ROWS.size()):
		for c in range(L.DESK_COLUMNS.size()):
			var x: float = L.DESK_COLUMNS[c]
			var z: float = L.DESK_ROWS[r]
			K.place_prop(self, "prop_school_desk.tscn", Vector3(x, 0.0, z), Vector3.ZERO, "Prop_SchoolDesk_R%d_C%d" % [r + 1, c + 1])
			var anchor := Marker3D.new()
			anchor.name = "Anchor_DeskTop_Seat_R%d_C%d" % [r + 1, c + 1]
			anchor.position = Vector3(x, 0.75, z)
			anchor.add_to_group("village_anchor")
			add_child(anchor)
	if _anchor_exists("Spot_Laptop"):
		_place_at("prop_laptop_good.tscn", "Spot_Laptop", 180.0, "Prop_ClassLaptop")
	if _anchor_exists("Spot_HDD"):
		_place_at("prop_hdd_assembled.tscn", "Spot_HDD", 90.0, "Prop_ClassHDD")
	if _anchor_exists("Spot_Notebook"):
		_place_at("prop_notebook.tscn", "Spot_Notebook", -6.0, "Prop_ClassNotebook")
	if _anchor_exists("Spot_Bag"):
		_place_at("prop_school_bag.tscn", "Spot_Bag", 160.0, "Prop_ClassBag")

# ---------------------------------------------------------------------------
# School corridor
# ---------------------------------------------------------------------------

func _build_corridor() -> void:
	# open colonnade on the cutaway side
	for i in range(11):
		var x := -18.0 + float(i) * 3.6
		K.add_cylinder(self, "CorridorColumn", 0.13, height, Vector3(x, height * 0.5, depth * 0.5 - 0.20), K.interior_mat("school_plaster.png", Color("#F3E8D6"), Vector2(1, 3)), Vector3.ZERO, 0.13)
	for x in [-8.0, 8.0]:
		K.add_box(self, "CorridorNoticeBoard", Vector3(2.2, 1.0, 0.05), Vector3(x, 1.62, -depth * 0.5 + 0.035), K.interior_mat("bark.png", Color("#6C5038"), Vector2(2, 1)), Vector3.ZERO, 0.0)
		K.add_box(self, "CorridorNoticePaper", Vector3(1.75, 0.72, 0.012), Vector3(x, 1.62, -depth * 0.5 + 0.070), K.flat(Color("#EFE1C7")), Vector3.ZERO, 0.0)
	# long low bench and two shoe shelves
	K.add_box(self, "CorridorBench", Vector3(2.3, 0.10, 0.45), Vector3(-6.0, 0.46, 0.70), K.interior_mat("bark.png", Color("#B28C62"), Vector2(2, 1)), Vector3.ZERO, 0.0)
	for sx in [-1.0, 1.0]:
		K.add_box(self, "BenchLeg", Vector3(0.12, 0.42, 0.38), Vector3(-6.0 + sx * 0.90, 0.21, 0.70), _trim_mat, Vector3.ZERO, 0.0)
	for x in [-10.0, 10.0]:
		_place_prop("prop_shoe_rack.tscn", Vector3(x, 0.0, -depth * 0.5 + 0.36), 0.0, "Prop_CorridorShoeRack")
	_place_prop("prop_wall_clock.tscn", Vector3(0.0, 2.28, -depth * 0.5 + 0.026), 0.0, "Prop_CorridorClock")
	# drinking-water station
	K.add_box(self, "WaterStationCabinet", Vector3(0.55, 0.86, 0.58), Vector3(16.0, 0.43, -depth * 0.5 + 0.36), K.flat(Color("#E7E0D1")), Vector3.ZERO, 0.0)
	K.add_cylinder(self, "WaterStationTank", 0.30, 0.84, Vector3(16.0, 1.30, -depth * 0.5 + 0.36), K.interior_mat("plaster.png", Color("#8FB6C6"), Vector2(1, 2)), Vector3.ZERO, 0.11)
	K.add_box(self, "WaterTap", Vector3(0.045, 0.06, 0.16), Vector3(16.0, 0.69, -depth * 0.5 + 0.62), K.flat(Color("#8C9894")), Vector3.ZERO, 0.0)
	for x in [-16.0, -3.0, 3.0, 16.0]:
		_planter(Vector3(x, 0.0, -depth * 0.5 + 0.48), 0.22)
	# six high windows already come from the shell; no props crowd the corridor walk

# ---------------------------------------------------------------------------
# Staff room
# ---------------------------------------------------------------------------

func _build_staff_room() -> void:
	var desk_color := Color("#B58E63")
	for spec in [[Vector3(-4.4, 0, -2.0), 0.0], [Vector3(0.0, 0, -2.0), 0.0], [Vector3(4.0, 0, -2.0), 0.0], [Vector3(-4.6, 0, 1.7), 180.0]]:
		_desk(Vector3(spec[0]), float(spec[1]), desk_color)
		_chair(Vector3(spec[0]) + Vector3(0, 0, 0.68 if float(spec[1]) == 0.0 else -0.68), float(spec[1]), Color("#9E9D8A"))
	# filing cabinet and shelf
	K.add_box(self, "FilingCabinet", Vector3(1.05, 1.38, 0.58), Vector3(5.72, 0.69, -3.05), K.world_material("metal_brushed.png", Color("#9BA09B"), Vector2(1, 2)), Vector3.ZERO, 1.0)
	for i in range(3):
		K.add_box(self, "FilingDrawer", Vector3(0.92, 0.34, 0.03), Vector3(5.72, 0.28 + float(i) * 0.40, -2.75), K.flat(Color("#B6B9B2")), Vector3.ZERO, 0.0)
		K.add_box(self, "FilingHandle", Vector3(0.22, 0.035, 0.035), Vector3(5.72, 0.28 + float(i) * 0.40, -2.72), K.flat(Color("#6C6F69")), Vector3.ZERO, 0.0)
	_shelf(Vector3(0.0, 0.0, -3.76), Vector2(3.2, 0.36), 3, Color("#A98258"))
	for i in range(6):
		K.add_box(self, "ShelfFolder", Vector3(0.30, 0.30, 0.06), Vector3(-1.2 + float(i) * 0.46, 0.50, -3.70), K.flat([Color("#C8B78C"), Color("#9FB19B"), Color("#D0A38A"), Color("#A8B7C4"), Color("#C8B78C"), Color("#B9A98A")][i]), Vector3(0, 90, 0), 0.0)
	# kettle corner
	K.add_box(self, "KettleCabinet", Vector3(0.75, 0.86, 0.60), Vector3(5.65, 0.43, 1.55), K.interior_mat("bark.png", Color("#B48B62"), Vector2(1, 1)), Vector3.ZERO, 0.0)
	K.add_cylinder(self, "Kettle", 0.12, 0.22, Vector3(5.55, 0.99, 1.55), K.flat(Color("#B65F49")), Vector3.ZERO, 0.10)
	K.add_cylinder(self, "KettleLid", 0.10, 0.04, Vector3(5.55, 1.11, 1.55), K.flat(Color("#3E3A32")), Vector3.ZERO, 0.08)
	# round mediation table (2.2 m) with four chairs by the east window
	var table_pos := _anchor_pos("Spot_MediationTable")
	if table_pos == Vector3.ZERO:
		table_pos = Vector3(3.2, 0.0, 0.4)
	_round_table(table_pos, 1.10, 0.74, K.interior_mat("bark.png", Color("#B58E63"), Vector2(3.0, 3.0)))
	for i in range(4):
		var a := deg_to_rad(45.0 + float(i) * 90.0)
		var chair_pos := table_pos + Vector3(cos(a) * 1.46, 0.0, sin(a) * 1.46)
		_chair(chair_pos, -rad_to_deg(a) + 180.0, Color("#8FA29B"))
	K.add_box(self, "MediationPapers", Vector3(0.38, 0.008, 0.26), table_pos + Vector3(-0.25, 0.786, 0.05), K.flat(Color("#FBF4E4")), Vector3(0, 12, 0), 0.0)
	K.add_cylinder(self, "MediationGlass", 0.055, 0.12, table_pos + Vector3(0.42, 0.82, -0.20), K.interior_mat("plaster.png", Color("#B9D8E5"), Vector2(1, 1)), Vector3.ZERO, 0.055)
	_curtain(width * 0.5 - 0.06, -1.9, 1.78)
	K.add_box(self, "StaffPoster", Vector3(0.02, 0.72, 0.54), Vector3(-6.38, 1.78, -2.4), K.flat(Color("#E8D6B6")), Vector3.ZERO, 0.0)

# ---------------------------------------------------------------------------
# BK room
# ---------------------------------------------------------------------------

func _build_bk_room() -> void:
	var calm := Color("#D8CFC0")
	K.subdivided_plane(self, Vector2(3.0, 2.2), Vector2i(2, 1), "plaster.png", Color("#E2D6C2"), Vector3(0.0, 0.012, 0.4), "CounsellingRug")
	# counsellor desk against the north wall
	_desk(Vector3(0.0, 0.0, -2.20), 0.0, Color("#B58E63"))
	_chair(Vector3(0.0, 0.0, -1.45), 0.0, Color("#96A096"))
	# two soft chairs facing each other beside the low table
	_chair(Vector3(-0.90, 0.0, 0.40), -90.0, calm)
	_chair(Vector3(0.90, 0.0, 0.40), 90.0, calm)
	_small_table(Vector3(0.0, 0.0, 0.40), Vector2(1.05, 0.68), 0.46, K.interior_mat("bark.png", Color("#B58E63"), Vector2(2, 1)))
	K.add_box(self, "TissueBox", Vector3(0.24, 0.12, 0.13), Vector3(0.0, 0.55, 0.40), K.flat(Color("#F2EDE1")), Vector3.ZERO, 0.0)
	K.add_cylinder(self, "TissueTuft", 0.045, 0.055, Vector3(0.0, 0.64, 0.40), K.flat(Color("#FBF7EC")), Vector3.ZERO, 0.05)
	_shelf(Vector3(-3.62, 0.0, -1.7), Vector2(2.0, 0.34), 3, Color("#A98258"))
	for i in range(5):
		K.add_box(self, "Folder", Vector3(0.26, 0.28, 0.055), Vector3(-4.05 + float(i) * 0.36, 0.52, -1.64), K.flat([Color("#C8B78C"), Color("#9FB19B"), Color("#D0A38A"), Color("#A8B7C4"), Color("#C8B78C")][i]), Vector3(0, 90, 0), 0.0)
	_planter(Vector3(3.2, 0.0, -2.42), 0.32)
	_curtain(width * 0.5 - 0.06, 0.6, 1.82)
	_wall_poster(Vector3(1.7, 1.88, -depth * 0.5 + 0.025), 0.0, "ASK FOR HELP", Color("#E7D7BC"))
	K.add_box(self, "BKLowShelf", Vector3(1.5, 0.78, 0.38), Vector3(2.9, 0.39, 1.65), K.interior_mat("bark.png", Color("#B58E63"), Vector2(2, 1)), Vector3.ZERO, 0.0)
	for i in range(3):
		K.add_box(self, "BKBook", Vector3(0.26, 0.32, 0.07), Vector3(2.45 + float(i) * 0.34, 0.89, 1.65), K.flat([Color("#B9A98A"), Color("#8FA29B"), Color("#C7A68D")][i]), Vector3.ZERO, 0.0)

# ---------------------------------------------------------------------------
# Science lab
# ---------------------------------------------------------------------------

func _build_science_lab() -> void:
	var bench_mat := K.interior_mat("bark.png", Color("#B58C61"), Vector2(2.5, 1.0))
	var bench_top := K.flat(Color("#DDD5C2"))
	var benches := [Vector3(-2.8, 0, -2.6), Vector3(2.8, 0, -2.6), Vector3(-2.8, 0, 1.8), Vector3(2.8, 0, 1.8)]
	for i in range(benches.size()):
		var p: Vector3 = benches[i]
		K.add_box(self, "LabBenchBase", Vector3(2.35, 0.78, 0.92), p + Vector3(0, 0.39, 0), bench_mat, Vector3.ZERO, 1.0)
		K.add_box(self, "LabBenchTop", Vector3(2.45, 0.06, 1.00), p + Vector3(0, 0.81, 0), bench_top, Vector3.ZERO, 0.0)
		K.add_box(self, "LabSink", Vector3(0.38, 0.035, 0.34), p + Vector3(0.75, 0.852, 0.0), K.flat(Color("#9EA9A5")), Vector3.ZERO, 0.0)
		K.add_cylinder(self, "GasTap", 0.022, 0.16, p + Vector3(-0.80, 0.91, 0.28), K.flat(Color("#9B7C4A")), Vector3(0, 0, 90), 0.022)
		for j in range(2):
			var stool_pos := p + Vector3(-0.58 + float(j) * 1.16, 0, 0.75)
			_stool(stool_pos)
	# demonstration bench under the fluid apparatus
	K.add_box(self, "DemoBenchBase", Vector3(2.1, 0.82, 0.86), Vector3(0.0, 0.41, -1.0), bench_mat, Vector3.ZERO, 1.0)
	K.add_box(self, "DemoBenchTop", Vector3(2.2, 0.08, 0.94), Vector3(0.0, 0.86, -1.0), bench_top, Vector3.ZERO, 0.0)
	# sink counter and tap
	K.add_box(self, "SinkCounter", Vector3(0.72, 0.88, 2.0), Vector3(4.39, 0.44, 0.4), bench_mat, Vector3.ZERO, 1.0)
	K.add_box(self, "SinkCounterTop", Vector3(0.80, 0.06, 2.06), Vector3(4.39, 0.91, 0.4), bench_top, Vector3.ZERO, 0.0)
	K.add_box(self, "SinkBasin", Vector3(0.42, 0.045, 0.42), Vector3(4.38, 0.935, 0.0), K.flat(Color("#9EA9A5")), Vector3.ZERO, 0.0)
	K.add_cylinder(self, "SinkTap", 0.024, 0.40, Vector3(4.64, 1.12, 0.0), K.flat(Color("#AAB2AE")), Vector3(0, 0, 0), 0.024)
	K.add_box(self, "SinkSpout", Vector3(0.28, 0.035, 0.035), Vector3(4.50, 1.30, 0.0), K.flat(Color("#AAB2AE")), Vector3.ZERO, 0.0)
	# jar shelf with hand-lettered labels
	_shelf(Vector3(-2.6, 0.0, -3.76), Vector2(2.8, 0.34), 2, Color("#A98258"))
	for i in range(7):
		var jx := -3.7 + float(i) * 0.37
		K.add_cylinder(self, "Jar", 0.075, 0.20, Vector3(jx, 0.55, -3.70), K.interior_mat("plaster.png", Color(["#B7D0DA", "#C9D8B0", "#E2C6A8", "#D5B9C8"][i % 4]), Vector2(1, 1)), Vector3.ZERO, 0.075)
		K.add_cylinder(self, "JarLid", 0.070, 0.035, Vector3(jx, 0.67, -3.70), K.flat(Color("#D8CBB4")), Vector3.ZERO, 0.065)
	# fume hood, closed
	K.add_box(self, "FumeHoodCabinet", Vector3(1.35, 1.50, 0.95), Vector3(-4.15, 0.75, -3.0), K.world_material("metal_brushed.png", Color("#C8CCC7"), Vector2(1, 1)), Vector3.ZERO, 1.0)
	K.add_box(self, "FumeHoodGlass", Vector3(1.15, 0.78, 0.035), Vector3(-4.15, 1.58, -2.50), K.interior_mat("plaster.png", Color("#B9D8E5"), Vector2(1, 1)), Vector3.ZERO, 0.0)
	K.add_box(self, "FumeHoodFrame", Vector3(1.28, 0.06, 0.08), Vector3(-4.15, 1.20, -2.48), _trim_mat, Vector3.ZERO, 0.0)
	K.add_cylinder(self, "FumeDuct", 0.14, 0.80, Vector3(-4.15, 2.40, -3.0), K.flat(Color("#AEB4AE")), Vector3.ZERO, 0.14)
	# eyewash and first aid
	K.add_cylinder(self, "EyewashPole", 0.035, 1.15, Vector3(4.62, 0.575, -1.15), K.flat(Color("#8C9894")), Vector3.ZERO, 0.035)
	K.add_cylinder(self, "EyewashBowl", 0.17, 0.05, Vector3(4.62, 1.16, -1.15), K.flat(Color("#AAB2AE")), Vector3.ZERO, 0.17)
	K.add_box(self, "FirstAidBox", Vector3(0.38, 0.34, 0.12), Vector3(4.62, 1.95, -3.86), K.flat(Color("#E8E3D7")), Vector3.ZERO, 0.0)
	K.add_box(self, "FirstAidCross", Vector3(0.15, 0.045, 0.02), Vector3(4.62, 1.98, -3.79), K.flat(Color("#B94B3F")), Vector3.ZERO, 0.0)
	K.add_box(self, "FirstAidCross", Vector3(0.045, 0.15, 0.02), Vector3(4.62, 1.98, -3.79), K.flat(Color("#B94B3F")), Vector3.ZERO, 0.0)
	if _anchor_exists("Spot_FluidDemo"):
		_place_at("prop_fluid_apparatus.tscn", "Spot_FluidDemo", 0.0, "Prop_FluidDemo")
	if _anchor_exists("Spot_PeriodicTable"):
		_place_at("prop_periodic_table.tscn", "Spot_PeriodicTable", 0.0, "Prop_PeriodicTable")
	K.add_box(self, "LabSafetyPoster", Vector3(0.02, 0.72, 0.52), Vector3(-4.88, 1.88, 1.20), K.flat(Color("#E5D9BF")), Vector3.ZERO, 0.0)

func _stool(pos: Vector3) -> void:
	K.add_cylinder(self, "StoolSeat", 0.22, 0.065, pos + Vector3(0, 0.60, 0), K.flat(Color("#8D7F66")), Vector3.ZERO, 0.22)
	K.add_cylinder(self, "StoolPost", 0.045, 0.58, pos + Vector3(0, 0.29, 0), K.flat(Color("#77796F")), Vector3.ZERO, 0.045)
	for i in range(3):
		var a := TAU * float(i) / 3.0
		K.add_box(self, "StoolFoot", Vector3(0.24, 0.035, 0.045), pos + Vector3(cos(a) * 0.16, 0.035, sin(a) * 0.16), K.flat(Color("#77796F")), Vector3(0, rad_to_deg(a), 0), 0.0)

# ---------------------------------------------------------------------------
# School warehouse
# ---------------------------------------------------------------------------

func _build_warehouse() -> void:
	var wood := Color("#9B7955")
	# heavy timber shelving on both sides of the north exit, leaving the door clear
	for sx: float in [-3.35, 3.35]:
		K.add_box(self, "WarehouseShelfBack", Vector3(3.0, 2.55, 0.10), Vector3(sx, 1.275, -3.30), K.interior_mat("bark.png", wood.darkened(0.18), Vector2(2, 3)), Vector3.ZERO, 2.0)
		for level in range(4):
			K.add_box(self, "WarehouseShelfPlank", Vector3(3.0, 0.08, 0.90), Vector3(sx, 0.35 + float(level) * 0.72, -2.88), K.interior_mat("bark.png", wood, Vector2(2, 1)), Vector3.ZERO, 1.0)
		for side in [-1.0, 1.0]:
			K.add_box(self, "WarehouseShelfUpright", Vector3(0.09, 2.55, 0.90), Vector3(sx + side * 1.50, 1.275, -2.88), K.interior_mat("bark.png", wood.darkened(0.22), Vector2(1, 3)), Vector3.ZERO, 0.0)
	var exit_sign := K.sign_label(self, "EXIT", Vector3(0.0, 2.58, -3.37), 0.0, Vector2(1.85, 0.46), Color("#8CF0A8"), "WarehouseExitSign")
	var exit_label := exit_sign.get_node_or_null("Label") as Label3D
	if exit_label:
		exit_label.font_size = 72
	var exit_light := OmniLight3D.new()
	exit_light.name = "WarehouseExitLight"
	exit_light.position = Vector3(0.0, 2.3, -2.65)
	exit_light.light_color = Color("#B8FFC8")
	exit_light.light_energy = 0.75
	exit_light.omni_range = 2.6
	self.add_child(exit_light)
	# Painted workshop mat: the chapter sends the class to this spot, so it has
	# to be visible from the doorway rather than an empty patch of floor. The
	# top sits 4 cm up so it reads as a mat on the floor, z-fighting free.
	Style.add_mesh(self, Style.cylinder(0.80, 0.80, 0.012, 24), K.flat(Color("#C7AE72")), Vector3(0.4, 0.038, -1.6), Vector3.ZERO, Vector3.ONE, "WorkshopMat")
	Style.add_mesh(self, Style.cylinder(0.86, 0.86, 0.008, 24), K.flat(Color("#7E6A46")), Vector3(0.4, 0.026, -1.6), Vector3.ZERO, Vector3.ONE, "WorkshopMatBacking")
	var ring := TorusMesh.new()
	ring.inner_radius = 0.82
	ring.outer_radius = 0.92
	ring.rings = 28
	ring.ring_segments = 8
	Style.add_mesh(self, ring, K.flat(Color("#D8AE55")), Vector3(0.4, 0.046, -1.6), Vector3.ZERO, Vector3.ONE, "WorkshopRing")
	var mat_label := Label3D.new()
	mat_label.text = "WORKSHOP"
	mat_label.font_size = 64
	mat_label.pixel_size = 0.004
	mat_label.modulate = Color("#F2DFA8")
	mat_label.rotation_degrees.x = -90.0
	mat_label.position = Vector3(0.4, 0.052, -1.6)
	add_child(mat_label)
	# A soft light above the mat so it stays readable in the shed's shade.
	var mat_light := OmniLight3D.new()
	mat_light.name = "WorkshopMatLight"
	mat_light.light_color = Color("#FFD79B")
	mat_light.light_energy = 1.1
	mat_light.omni_range = 3.2
	mat_light.position = Vector3(0.4, 2.1, -1.6)
	add_child(mat_light)
	# crates and rolled banners, requested from Branch A where they exist
	K.place_prop(self, "prop_crate.tscn", Vector3(-4.2, 0.0, -2.55), Vector3(0, 8, 0), "Prop_Crate_A")
	K.place_prop(self, "prop_crate.tscn", Vector3(-2.6, 0.0, -2.55), Vector3(0, -12, 0), "Prop_Crate_B")
	K.place_prop(self, "prop_crate.tscn", Vector3(2.25, 0.0, -2.40), Vector3(0, 20, 0), "Prop_Crate_C")
	K.place_prop(self, "prop_old_chair.tscn", Vector3(2.0, 0.0, 1.00), Vector3(0, 40, 0), "Prop_OldChair_A")
	K.place_prop(self, "prop_old_chair.tscn", Vector3(2.6, 0.0, 0.55), Vector3(0, -55, 0), "Prop_OldChair_B")
	for i in range(3):
		K.add_cylinder(self, "RolledBanner", 0.13, 1.85, Vector3(-4.55, 0.70, 1.55 + float(i) * 0.32), K.flat([Color("#C46A45"), Color("#7D8F6B"), Color("#C9A84C")][i]), Vector3(0, 0, 82 + float(i) * 4.0), 0.13)
	# two dead desktop PCs on a low work crate
	K.add_box(self, "PCBench", Vector3(1.65, 0.62, 0.72), Vector3(3.35, 0.31, -2.05), K.interior_mat("bark.png", Color("#9A7954"), Vector2(1, 1)), Vector3.ZERO, 1.0)
	for i in range(2):
		var px := 3.05 + float(i) * 0.62
		K.add_box(self, "DeadPCCase", Vector3(0.50, 0.42, 0.44), Vector3(px, 0.85, -2.02), K.flat(Color("#CFC6B6")), Vector3(0, float(i) * 4.0, 0), 0.0)
		K.add_box(self, "DeadPCScreen", Vector3(0.34, 0.24, 0.025), Vector3(px, 1.26, -1.83), K.flat(Color("#303532")), Vector3(0, float(i) * 4.0, 0), 0.0)
		K.add_box(self, "DeadPCNeck", Vector3(0.06, 0.14, 0.06), Vector3(px, 1.10, -1.90), K.flat(Color("#B9B2A4")), Vector3.ZERO, 0.0)
	# a light shaft and dust motes make the height legible
	var shaft_mesh := CylinderMesh.new()
	shaft_mesh.top_radius = 0.55
	shaft_mesh.bottom_radius = 2.1
	shaft_mesh.height = 3.2
	shaft_mesh.radial_segments = 18
	var shaft_mat := StandardMaterial3D.new()
	shaft_mat.albedo_color = Color(1.0, 0.95, 0.80, 0.075)
	shaft_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shaft_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shaft_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var shaft := MeshInstance3D.new()
	shaft.name = "LightShaft"
	shaft.mesh = shaft_mesh
	shaft.material_override = shaft_mat
	shaft.position = Vector3(-1.0, 1.9, 0.0)
	shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shaft)
	K.place_prop(self, "prop_hanging_bulb.tscn", Vector3(0.0, 3.05, 0.45), Vector3.ZERO, "Prop_WarehouseBulb")
	K.place_prop(self, "prop_dust_motes.tscn", Vector3(0.0, 2.2, 0.0), Vector3.ZERO, "Prop_DustMotes")
	# roof trusses
	for i in range(4):
		var z := -2.4 + float(i) * 1.65
		K.add_box(self, "RoofTruss", Vector3(width - 0.4, 0.09, 0.10), Vector3(0.0, height - 0.24, z), K.interior_mat("bark.png", Color("#8F7152"), Vector2(4, 1)), Vector3.ZERO, 0.0)

# ---------------------------------------------------------------------------
# E-waste shed
# ---------------------------------------------------------------------------

func _build_ewaste_shed() -> void:
	# roof trusses and a wide bench for the microscope
	for i in range(4):
		var z := -3.2 + float(i) * 2.2
		K.add_box(self, "ShedTruss", Vector3(width - 0.5, 0.10, 0.12), Vector3(0.0, height - 0.24, z), K.interior_mat("bark.png", Color("#8F7152"), Vector2(4, 1)), Vector3.ZERO, 0.0)
	K.add_box(self, "MicroscopeTableTop", Vector3(1.5, 0.07, 0.72), Vector3(3.4, 0.80, 0.0), K.interior_mat("bark.png", Color("#9B7955"), Vector2(2, 1)), Vector3.ZERO, 0.0)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			K.add_box(self, "MicroscopeTableLeg", Vector3(0.055, 0.77, 0.055), Vector3(3.4 + sx * 0.66, 0.385, 0.0 + sz * 0.28), K.flat(Color("#6B5B48")), Vector3.ZERO, 0.0)
	_stool(Vector3(3.4, 0.0, 0.86))
	# damp pallet and fungus boards
	K.add_box(self, "DampPallet", Vector3(1.6, 0.12, 1.0), Vector3(-2.8, 0.06, -3.35), K.interior_mat("bark.png", Color("#8C7558"), Vector2(2, 1)), Vector3.ZERO, 0.0)
	K.place_prop(self, "prop_fungus_rhizopus.tscn", Vector3(-2.8, 0.12, -3.35), Vector3(0, 8, 0), "Prop_ShedFungus")
	# sorting diagram, drawn as simple labelled geometry
	# Tucked between the west window (right edge -2.4) and the door casing (-0.72).
	K.add_box(self, "SortingDiagram", Vector3(1.5, 1.20, 0.05), Vector3(-1.62, 1.55, -depth * 0.5 + 0.035), K.flat(Color("#455B4D")), Vector3.ZERO, 0.0)
	K.sign_label(self, "SORTING DIAGRAM", Vector3(-1.62, 1.92, -depth * 0.5 + 0.068), 0.0, Vector2(1.42, 0.24), Color("#455B4D"), "SortingDiagramTitle")
	for i in range(3):
		K.add_box(self, "DiagramCard", Vector3(0.30, 0.22, 0.01), Vector3(-2.24 + float(i) * 0.62, 1.52, -depth * 0.5 + 0.065), K.flat([Color("#E5D7BD"), Color("#D5E2D7"), Color("#EAD7C4")][i]), Vector3.ZERO, 0.0)
		K.add_box(self, "DiagramArrow", Vector3(0.24, 0.035, 0.01), Vector3(-2.24 + float(i) * 0.62, 1.36, -depth * 0.5 + 0.066), K.flat(Color("#C9A84C")), Vector3(0, 0, -18 + float(i) * 18), 0.0)
	# gloves and goggles on the west hooks
	for i in range(2):
		K.add_cylinder(self, "SafetyHook", 0.018, 0.10, Vector3(-width * 0.5 + 0.05, 1.55, -1.0 + float(i) * 0.45), K.flat(Color("#8B7D66")), Vector3(90, 0, 0), 0.018)
		K.add_soft_box(self, "Gloves", Vector3(0.10, 0.16, 0.055), Vector3(-width * 0.5 + 0.12, 1.42, -1.0 + float(i) * 0.45), K.flat(Color("#D9C46A")), Vector3.ZERO, 0.35)
	K.add_soft_box(self, "Goggles", Vector3(0.18, 0.07, 0.08), Vector3(-width * 0.5 + 0.14, 1.80, -0.55), K.flat(Color("#8EB6C4")), Vector3.ZERO, 0.35)
	# A-owned machinery and stock, each requested at its anchor
	if _anchor_exists("Spot_Conveyor"):
		_place_at("prop_conveyor.tscn", "Spot_Conveyor", 0.0, "Prop_Conveyor")
	if _anchor_exists("Spot_Workbench"):
		_place_at("prop_workbench.tscn", "Spot_Workbench", 0.0, "Prop_Workbench")
	if _anchor_exists("Spot_SortingBins"):
		_place_at("prop_sorting_bins.tscn", "Spot_SortingBins", 0.0, "Prop_SortingBins")
	if _anchor_exists("Spot_Microscope"):
		_place_at("prop_microscope.tscn", "Spot_Microscope", 0.0, "Prop_Microscope")
	if _anchor_exists("Spot_ComponentCrates"):
		_place_at("prop_crate.tscn", "Spot_ComponentCrates", 0.0, "Prop_ShedCrates")
	if _anchor_exists("Spot_SortingTub"):
		_place_at("prop_sorting_tub.tscn", "Spot_SortingTub", 0.0, "Prop_SortingTub")
	_place_prop("prop_ewaste_pile.tscn", Vector3(-4.95, 0.0, -3.65), 20.0, "Prop_EWastePile")

# ---------------------------------------------------------------------------
# Church — the quiet place Indah retreats to
# ---------------------------------------------------------------------------

func _build_church() -> void:
	var pew_wood := K.interior_mat("wood_desk.png", Color("#C9A87E"), Vector2(1.0, 1.0))
	var pew_dark := K.interior_mat("wood_desk.png", Color("#A5825C"), Vector2(1.0, 1.0))
	var candle_wax := K.interior_mat("plaster.png", Color("#F4E8CE"), Vector2(1.0, 1.0))
	var brass := K.flat(Color("#C2A15C"))
	var flame := K.interior_mat("plaster.png", Color("#FFE9B8"), Vector2(1.0, 1.0))
	# central aisle runner
	K.subdivided_plane(self, Vector2(2.0, 9.4), Vector2i(1, 4), "fabric_navy.png", Color("#AAB4C4"), Vector3(0.0, 0.012, 0.6), "ChurchAisle")
	# raised chancel and altar
	K.add_box(self, "ChancelStep", Vector3(6.6, 0.20, 2.4), Vector3(0.0, 0.10, -depth * 0.5 + 1.35), pew_dark, Vector3.ZERO, 0.0)
	K.add_box(self, "ChancelTop", Vector3(5.2, 0.10, 1.6), Vector3(0.0, 0.25, -depth * 0.5 + 1.15), K.interior_mat("wood_floor.png", Color("#CBAE86"), Vector2(2.0, 1.0)), Vector3.ZERO, 0.0)
	K.add_box(self, "AltarTable", Vector3(2.2, 0.72, 0.72), Vector3(0.0, 0.66, -depth * 0.5 + 1.35), pew_wood, Vector3.ZERO, 0.0)
	K.add_box(self, "AltarCloth", Vector3(2.32, 0.06, 0.80), Vector3(0.0, 1.04, -depth * 0.5 + 1.35), K.interior_mat("plaster.png", Color("#F5EEDC"), Vector2(1.0, 1.0)), Vector3.ZERO, 0.0)
	# a soft wooden cross above the altar
	K.add_box(self, "CrossPost", Vector3(0.16, 1.50, 0.10), Vector3(0.0, 2.25, -depth * 0.5 + 0.14), pew_wood, Vector3.ZERO, 0.0)
	K.add_box(self, "CrossArm", Vector3(0.86, 0.16, 0.10), Vector3(0.0, 2.62, -depth * 0.5 + 0.14), pew_wood, Vector3.ZERO, 0.0)
	# two brass candlesticks on the altar
	for side in [-1.0, 1.0]:
		var cx: float = side * 0.78
		K.add_cylinder(self, "CandleStand", 0.07, 0.10, Vector3(cx, 1.09, -depth * 0.5 + 1.35), brass, Vector3.ZERO, 0.10)
		K.add_cylinder(self, "Candle", 0.035, 0.28, Vector3(cx, 1.28, -depth * 0.5 + 1.35), candle_wax, Vector3.ZERO, 0.035)
		Style.add_mesh(self, Style.sphere(0.038, 0.10, 10, 6), flame, Vector3(cx, 1.46, -depth * 0.5 + 1.35), Vector3.ZERO, Vector3.ONE, "Flame")
		var glow := OmniLight3D.new()
		glow.name = "CandleGlow"
		glow.position = Vector3(cx, 1.48, -depth * 0.5 + 1.45)
		glow.light_color = Color("#FFD79A")
		glow.light_energy = 0.55
		glow.omni_range = 2.1
		glow.shadow_enabled = false
		add_child(glow)
	# lectern
	K.add_box(self, "LecternPost", Vector3(0.10, 0.86, 0.10), Vector3(1.85, 0.68, -depth * 0.5 + 2.35), pew_dark, Vector3.ZERO, 0.0)
	K.add_box(self, "LecternTop", Vector3(0.56, 0.05, 0.40), Vector3(1.85, 1.13, -depth * 0.5 + 2.35), pew_wood, Vector3(-16, 0, 0), 0.0)
	K.add_box(self, "LecternBook", Vector3(0.40, 0.03, 0.30), Vector3(1.85, 1.17, -depth * 0.5 + 2.35), K.interior_mat("book_cover.png", Color("#EADFC6"), Vector2(1.0, 1.0)), Vector3(-16, 0, 0), 0.0)
	# pew banks: three rows on each side of the aisle
	for sign_side in [-1.0, 1.0]:
		for row in range(3):
			var px: float = sign_side * 2.55
			var pz := 0.4 + float(row) * 1.9
			K.add_box(self, "PewSeat", Vector3(2.9, 0.08, 0.42), Vector3(px, 0.46, pz), pew_wood, Vector3.ZERO, 0.0)
			K.add_box(self, "PewBack", Vector3(2.9, 0.52, 0.07), Vector3(px, 0.74, pz + 0.24), pew_wood, Vector3(-6, 0, 0), 0.0)
			K.add_box(self, "PewKneeler", Vector3(2.9, 0.05, 0.20), Vector3(px, 0.14, pz - 0.30), pew_dark, Vector3.ZERO, 0.0)
			for leg_side in [-1.0, 1.0]:
				K.add_box(self, "PewLeg", Vector3(0.09, 0.44, 0.40), Vector3(px + leg_side * 1.32, 0.22, pz), pew_dark, Vector3.ZERO, 0.0)
	# warm stained-glass panels over the two north windows
	for i in range(2):
		var gx := -3.4 + float(i) * 6.8
		var cols := [Color("#E4B76A"), Color("#8FB9C4"), Color("#C99BA0"), Color("#A9C08B")]
		for pane in range(4):
			var py := 1.45 + float(pane) * 0.52
			K.add_box(self, "StainedGlass", Vector3(0.46, 0.46, 0.02), Vector3(gx + (0.24 if pane % 2 == 0 else -0.24), py + 0.24, -depth * 0.5 + 0.055), K.interior_mat("plaster.png", cols[pane], Vector2(1.0, 1.0)), Vector3.ZERO, 0.0)
	# ceiling beams
	var beam := K.interior_mat("wood_floor.png", Color("#B08B62"), Vector2(3.0, 1.0))
	for i in range(6):
		var bz := -4.6 + float(i) * 1.9
		K.add_box(self, "CeilingBeam", Vector3(width - 0.3, 0.13, 0.14), Vector3(0.0, height - 0.22, bz), beam, Vector3.ZERO, 0.0)
	# wall sconces down both side walls: plate, arm, cup, candle, flame
	for side in [-1.0, 1.0]:
		for i in range(2):
			var sz := -2.6 + float(i) * 3.4
			var sx: float = side * (width * 0.5 - 0.035)
			K.add_box(self, "SconcePlate", Vector3(0.05, 0.34, 0.16), Vector3(sx, 2.30, sz), brass, Vector3.ZERO, 0.0)
			K.add_box(self, "SconceArm", Vector3(0.20, 0.05, 0.05), Vector3(side * (width * 0.5 - 0.14), 2.30, sz), brass, Vector3.ZERO, 0.0)
			K.add_cylinder(self, "SconceCup", 0.075, 0.055, Vector3(side * (width * 0.5 - 0.25), 2.33, sz), brass, Vector3.ZERO, 0.05)
			K.add_cylinder(self, "SconceCandle", 0.032, 0.17, Vector3(side * (width * 0.5 - 0.25), 2.43, sz), candle_wax, Vector3.ZERO, 0.032)
			Style.add_mesh(self, Style.sphere(0.036, 0.095, 10, 6), flame, Vector3(side * (width * 0.5 - 0.25), 2.54, sz), Vector3.ZERO, Vector3.ONE, "SconceFlame")
