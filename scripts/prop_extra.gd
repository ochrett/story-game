extends Node3D

## Procedural stand-ins for the Phase 1 prop set that was never committed as a
## scene. Each one is assembled from the same rounded primitives and shared
## materials as every other prop, so the diorama language stays intact.

const K = preload("res://scripts/village_kit.gd")

@export var kind: String = "bench"

func _ready() -> void:
	set_meta("prop_kind", kind)
	match kind:
		"papaya_tree": build_papaya_tree(self)
		"plastic_chair": build_plastic_chair(self)
		"bicycle_rack": build_bicycle_rack(self)
		"bench": build_bench(self)
		"potted_plant": build_potted_plant(self)
		"sign": build_sign(self)

static func _blob(parent: Node, size: float) -> void:
	Style.blob_shadow(parent, Vector3.ZERO, size)

static func _collider(parent: Node3D, size: Vector3, pos: Vector3, node_name: String = "Collider") -> void:
	Props.add_collider(parent, size, pos, Vector3.ZERO, node_name)

# ---------------------------------------------------------------------------

static func build_papaya_tree(parent: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "PapayaTree"
	parent.add_child(root)
	var bark := K.world_material("bark.png", Color("#A8A073"), Vector2(1, 3))
	var bark_light := Style.flat_lit(Color("#B8B084"))
	var leaf := Style.foliage_material("leaf.png", Color("#6D9E4C"), Vector2(2, 3))
	var leaf_deep := Style.foliage_material("leaf.png", Color("#5C8C42"), Vector2(2, 3))
	var fruit := K.world_material("plaster.png", Color("#E2B85C"), Vector2(1, 1))
	var fruit_tip := K.world_material("plaster.png", Color("#C7983F"), Vector2(1, 1))
	var height := 3.05
	K.add_cylinder(root, "Trunk", 0.105, height, Vector3(0, height * 0.5, 0), bark, Vector3.ZERO, 0.155)
	# leaf scars make the papaya trunk read at a glance
	for i in range(2, 9):
		var t := float(i) / 10.0
		var r := lerpf(0.155, 0.105, t)
		var ring := K.add_cylinder(root, "TrunkRing", r + 0.013, 0.055, Vector3(0, height * t, 0), bark_light, Vector3.ZERO, r + 0.016)
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# eight broad palmate leaves fanning out of the crown
	for i in range(8):
		var a := TAU * float(i) / 8.0
		var dir := Vector3(cos(a), 0.0, sin(a))
		var mat := leaf if i % 2 == 0 else leaf_deep
		var blade := K.add_soft_box(root, "Leaf", Vector3(0.46, 0.035, 1.05), Vector3(0, height + 0.18, 0) + dir * 0.48, mat, Vector3(0, rad_to_deg(a), -14.0), 0.55)
		blade.rotation_degrees.z = -12.0
	for i in range(5):
		var a := TAU * float(i) / 5.0 + 0.35
		var dir := Vector3(cos(a), 0.0, sin(a))
		var upper := K.add_soft_box(root, "LeafUpper", Vector3(0.34, 0.03, 0.78), Vector3(0, height + 0.46, 0) + dir * 0.33, leaf_deep, Vector3(0, rad_to_deg(a), 22.0), 0.55)
		upper.rotation_degrees.z = 18.0
	# papaya fruit hanging just under the crown
	for i in range(4):
		var a := TAU * float(i) / 4.0 + 0.6
		var at := Vector3(cos(a) * 0.2, height - 0.26 - float(i % 2) * 0.18, sin(a) * 0.2)
		Style.add_mesh(root, Style.sphere(0.085, 0.30, 14, 9), fruit, at, Vector3(0, 0, 0), Vector3(1.0, 1.0, 1.0), "Fruit")
		Style.add_mesh(root, Style.sphere(0.052, 0.10, 10, 6), fruit_tip, at + Vector3(0, -0.15, 0), Vector3.ZERO, Vector3.ONE, "FruitTip")
	_blob(root, 2.0)
	_collider(root, Vector3(0.34, height, 0.34), Vector3(0, height * 0.5, 0))
	return root

static func build_plastic_chair(parent: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "PlasticChair"
	parent.add_child(root)
	var shell := K.world_material("plaster.png", Color("#C9DCC6"), Vector2(1.6, 1.6))
	var shell_edge := Style.flat_lit(Color("#B4CBAF"))
	Style.add_mesh(root, Style.superellipsoid(Vector3(0.235, 0.035, 0.225), 0.3, 24, 12), shell, Vector3(0, 0.42, 0), Vector3.ZERO, Vector3.ONE, "Seat")
	Style.add_mesh(root, Style.superellipsoid(Vector3(0.235, 0.026, 0.035), 0.3, 24, 12), shell_edge, Vector3(0, 0.408, 0.215), Vector3.ZERO, Vector3.ONE, "SeatLip")
	var back := Style.add_mesh(root, Style.superellipsoid(Vector3(0.235, 0.19, 0.032), 0.3, 24, 14), shell, Vector3(0, 0.63, -0.205), Vector3(-9, 0, 0), Vector3.ONE, "Back")
	back.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for x in [-0.185, 0.185]:
		K.add_cylinder(root, "LegFront", 0.022, 0.42, Vector3(x, 0.21, 0.165), shell_edge, Vector3.ZERO, 0.026)
		K.add_cylinder(root, "LegBack", 0.022, 0.44, Vector3(x, 0.22, -0.165), shell_edge, Vector3.ZERO, 0.026)
		K.add_box(root, "Arm", Vector3(0.03, 0.03, 0.20), Vector3(x, 0.60, 0.01), shell_edge, Vector3.ZERO, 0.0)
	_blob(root, 0.85)
	_collider(root, Vector3(0.5, 0.82, 0.5), Vector3(0, 0.41, 0))
	return root

static func build_bicycle_rack(parent: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "BicycleRack"
	parent.add_child(root)
	var metal := K.world_material("metal_brushed.png", Color("#B6B9BC"), Vector2(1, 2))
	var cap := Style.flat_lit(Color("#98A0A6"))
	K.add_box(root, "Rail", Vector3(3.2, 0.06, 0.07), Vector3(0, 0.60, 0), metal, Vector3.ZERO, 0.0)
	K.add_box(root, "BaseRail", Vector3(3.2, 0.05, 0.07), Vector3(0, 0.10, 0), cap, Vector3.ZERO, 0.0)
	for i in range(4):
		var x := -1.2 + float(i) * 0.8
		var front := K.add_box(root, "HopperFront", Vector3(0.055, 0.62, 0.055), Vector3(x - 0.16, 0.34, 0.06), metal, Vector3.ZERO, 0.0)
		front.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var back := K.add_box(root, "HopperBack", Vector3(0.055, 0.62, 0.055), Vector3(x + 0.16, 0.34, -0.06), metal, Vector3.ZERO, 0.0)
		back.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		K.add_box(root, "HopperLoop", Vector3(0.055, 0.045, 0.30), Vector3(x, 0.62, 0.0), metal, Vector3.ZERO, 0.0)
		Style.add_mesh(root, Style.sphere(0.055, 0.11, 10, 6), cap, Vector3(x - 0.16, 0.66, 0.06), Vector3.ZERO, Vector3.ONE, "CapA")
		Style.add_mesh(root, Style.sphere(0.055, 0.11, 10, 6), cap, Vector3(x + 0.16, 0.66, -0.06), Vector3.ZERO, Vector3.ONE, "CapB")
	for x in [-1.5, 1.5]:
		K.add_box(root, "Foot", Vector3(0.09, 0.08, 0.34), Vector3(x, 0.04, 0), cap, Vector3.ZERO, 0.0)
	_blob(root, 3.4)
	_collider(root, Vector3(3.3, 0.72, 0.36), Vector3(0, 0.36, 0))
	return root

static func build_bench(parent: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "Bench"
	parent.add_child(root)
	var wood := K.world_material("door_wood.png", Color("#C08A5E"), Vector2(2, 1))
	var metal := Style.flat_lit(Color("#5C6B62"))
	for i in range(3):
		K.add_box(root, "SeatSlat", Vector3(2.0, 0.07, 0.16), Vector3(0, 0.50, -0.19 + float(i) * 0.19), wood, Vector3.ZERO, 0.0)
	for i in range(3):
		K.add_box(root, "BackSlat", Vector3(2.0, 0.14, 0.06), Vector3(0, 0.72 + float(i) * 0.17, 0.30), wood, Vector3(-8, 0, 0), 0.0)
	for x in [-0.82, 0.82]:
		K.add_box(root, "Leg", Vector3(0.09, 0.50, 0.50), Vector3(x, 0.25, 0), metal, Vector3.ZERO, 0.0)
		K.add_box(root, "BackPost", Vector3(0.07, 0.56, 0.07), Vector3(x, 0.78, 0.30), metal, Vector3(-8, 0, 0), 0.0)
	_blob(root, 2.3)
	_collider(root, Vector3(2.1, 0.86, 0.72), Vector3(0, 0.43, 0))
	return root

static func build_potted_plant(parent: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "PottedPlant"
	parent.add_child(root)
	var pot := K.world_material("plaster.png", Color("#B98A63"), Vector2(1.4, 1.4))
	var pot_rim := Style.flat_lit(Color("#A97952"))
	var soil := Style.flat_lit(Color("#5B4636"))
	var leaf := Style.foliage_material("leaf.png", Color("#6FA95A"), Vector2(1.6, 2.4))
	var leaf_deep := Style.foliage_material("leaf.png", Color("#5B8F4B"), Vector2(1.6, 2.4))
	K.add_cylinder(root, "Pot", 0.20, 0.30, Vector3(0, 0.15, 0), pot, Vector3.ZERO, 0.145)
	K.add_cylinder(root, "PotRim", 0.225, 0.07, Vector3(0, 0.315, 0), pot_rim, Vector3.ZERO, 0.215)
	K.add_cylinder(root, "Soil", 0.175, 0.03, Vector3(0, 0.345, 0), soil, Vector3.ZERO, 0.175)
	for i in range(9):
		var a := TAU * float(i) / 9.0
		var dir := Vector3(cos(a), 0.0, sin(a))
		var tilt := 26.0 + float(i % 3) * 9.0
		var mat := leaf if i % 2 == 0 else leaf_deep
		var blade := K.add_soft_box(root, "Leaf", Vector3(0.13, 0.028, 0.42), Vector3(0, 0.60, 0) + dir * 0.14, mat, Vector3(0, rad_to_deg(a), tilt), 0.55)
		blade.rotation_degrees.z = tilt - 90.0
	for i in range(4):
		var a := TAU * float(i) / 4.0 + 0.4
		var dir := Vector3(cos(a), 0.0, sin(a))
		K.add_soft_box(root, "LeafUpright", Vector3(0.10, 0.024, 0.34), Vector3(0, 0.74, 0) + dir * 0.06, leaf_deep, Vector3(0, rad_to_deg(a), 8.0), 0.55)
	_blob(root, 0.72)
	_collider(root, Vector3(0.46, 0.72, 0.46), Vector3(0, 0.36, 0))
	return root

static func build_sign(parent: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "VillageSign"
	parent.add_child(root)
	var post := K.world_material("bark.png", Color("#A57F55"), Vector2(1, 2))
	# Posts stand clear of the board's ends (board half-width 0.97) so the logs
	# no longer slice through the sign face.
	for x in [-1.08, 1.08]:
		K.add_cylinder(root, "Post", 0.072, 2.05, Vector3(x, 1.02, 0), post, Vector3.ZERO, 0.088)
	K.add_cylinder(root, "PostCap", 0.055, 0.10, Vector3(-1.08, 2.10, 0), Style.flat_lit(Color("#8E6C48")), Vector3.ZERO, 0.072)
	K.add_cylinder(root, "PostCap", 0.055, 0.10, Vector3(1.08, 2.10, 0), Style.flat_lit(Color("#8E6C48")), Vector3.ZERO, 0.072)
	K.add_box(root, "PostRail", Vector3(2.20, 0.10, 0.07), Vector3(0, 1.36, -0.04), Style.flat_lit(Color("#9A7A52")), Vector3.ZERO, 0.0)
	K.add_box(root, "Board", Vector3(1.94, 0.72, 0.09), Vector3(0, 1.72, -0.02), K.world_material("door_wood.png", Color("#D2A87C"), Vector2(1.4, 1.0)), Vector3.ZERO, 0.0)
	# The trim wings start at the board edge; crossed over the face they read
	# as logs slicing through the lettering.
	K.add_box(root, "BoardTrim", Vector3(0.10, 0.06, 0.11), Vector3(-1.00, 1.42, -0.02), Style.flat_lit(Color("#B08657")), Vector3.ZERO, 0.0)
	K.add_box(root, "BoardTrim", Vector3(0.10, 0.06, 0.11), Vector3(1.00, 1.42, -0.02), Style.flat_lit(Color("#B08657")), Vector3.ZERO, 0.0)
	K.sign_label(root, "JALAN MELATI", Vector3(0, 1.72, 0.045), 0.0, Vector2(1.76, 0.52), Color("#F5EBD8"), "SignPlate")
	_blob(root, 1.9)
	_collider(root, Vector3(2.1, 2.1, 0.2), Vector3(0, 1.05, 0))
	return root
