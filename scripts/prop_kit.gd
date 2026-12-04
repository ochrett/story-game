class_name PropKit
extends RefCounted

## Prop-local helpers for the asset pass. `sign_label()` here is the same
## name, signature and behaviour as the brief's `VillageKit.sign_label()`;
## Branch B keeps its own copy in `scripts/village_kit.gd`, so the two files
## can be merged without either side importing the other.

const PLATE_TEX := "metal_brushed.png"
const PLATE_TINT := Color("#EFE3C8")
const PLATE_THICK := 0.03
const PIXEL_SIZE := 0.004

## A non-billboard sign. `pos` is the centre of the plate in `parent` space,
## `height` is the cap height of the lettering in metres, `yaw` is the plate
## rotation in degrees, and the sign faces its own local +Z.
static func sign_label(parent: Node3D, text: String, pos: Vector3, height: float, yaw: float,
		colour: Color, node_name: String) -> Label3D:
	var plate := Node3D.new()
	plate.name = node_name + "_Plate" if node_name != "" else "SignPlate"
	plate.position = pos
	plate.rotation_degrees = Vector3(0.0, yaw, 0.0)
	parent.add_child(plate)

	var font_px := maxi(8, int(round(maxf(height, 0.02) / (PIXEL_SIZE * 0.72))))
	var width := maxf(0.12, float(text.length()) * font_px * PIXEL_SIZE * 0.60 + 0.06)
	var h := maxf(height, 0.02) + 0.05
	Style.add_mesh(plate, Props.box(Vector3(width, h, PLATE_THICK)),
			Props.material(PLATE_TEX, PLATE_TINT, Vector2(width, h) * 1.4),
			Vector3.ZERO, Vector3.ZERO, Vector3.ONE, node_name + "_Board")

	return sign_text(plate, text, Vector3(0.0, 0.0, PLATE_THICK * 0.5 + 0.002), height, 0.0, colour, node_name)

## The lettering on its own, for callers that already own the plate (the INDAH
## name tag is a 0.095 m white box, not a metal sign).
static func sign_text(parent: Node3D, text: String, pos: Vector3, height: float, yaw: float,
		colour: Color, node_name: String) -> Label3D:
	var font_px := maxi(4, int(round(maxf(height, 0.004) / (PIXEL_SIZE * 0.72))))
	var label := Label3D.new()
	label.name = node_name if node_name != "" else "SignText"
	label.text = text
	label.font_size = font_px
	label.pixel_size = PIXEL_SIZE
	label.modulate = colour
	label.outline_size = 0
	label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	label.double_sided = false
	label.no_depth_test = false
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	label.position = pos
	label.rotation_degrees = Vector3(0.0, yaw, 0.0)
	parent.add_child(label)
	return label

## Same call, but the plate is a warm plank instead of brushed metal.
static func sign_plank(parent: Node3D, text: String, pos: Vector3, height: float, yaw: float,
		colour: Color, node_name: String) -> Label3D:
	var label := sign_label(parent, text, pos, height, yaw, colour, node_name)
	var board := label.get_parent().get_node_or_null(NodePath(node_name + "_Board")) as MeshInstance3D
	if board != null:
		board.material_override = Props.material("wood_desk.png", Color("#E4D2B4"), Vector2(1.6, 0.8))
	return label

## Rounded cuboid built from the shared superellipsoid, so prop bodies read as
## soft toy shapes rather than hard boxes. `radii` are half-extents.
static func round_box(radii: Vector3, roundness: float = 0.42, seg: int = 28, rings: int = 16) -> ArrayMesh:
	return Style.superellipsoid(radii, roundness, seg, rings)

## A thin plate for back panels, lids and signs.
static func plate(size: Vector2, thick: float = 0.03) -> BoxMesh:
	return Props.box(Vector3(size.x, size.y, thick))

## Disc for dials, lids, tape reels and platter tops.
static func disc(radius: float, thick: float = 0.04, seg: int = 28) -> CylinderMesh:
	return Style.cylinder(radius, radius, thick, seg)

## Knob, cap or button.
static func knob(radius: float, height: float = -1.0, seg: int = 20) -> CapsuleMesh:
	return Style.capsule(radius, height if height > 0.0 else radius * 2.0, seg, 8)

## Cylinder spanning two points in `parent` space: cable runs, wire coils, pipes.
static func tube(parent: Node3D, a: Vector3, b: Vector3, radius: float, tex: String,
		tint: Color, node_name: String, uv: Vector2 = Vector2(1, 1)) -> MeshInstance3D:
	var mid := (a + b) * 0.5
	var d := b - a
	var span := d.length()
	var mi: MeshInstance3D = Style.add_mesh(parent, Style.cylinder(radius, radius, maxf(span, 0.01), 10),
			Props.material(tex, tint, uv), mid, Vector3.ZERO, Vector3.ONE, node_name)
	if span > 0.0001:
		var up := Vector3.UP
		var axis := up.cross(d).normalized()
		if axis.length() < 0.001:
			if d.dot(up) < 0.0:
				mi.rotation_degrees = Vector3(180, 0, 0)
		else:
			mi.quaternion = Quaternion(axis, up.angle_to(d.normalized()))
	return mi

## Small soft shadow for a prop that stands on the ground (G6 keeps y >= 0.085).
static func ground_shadow(parent: Node3D, radius: float, y: float = 0.085) -> MeshInstance3D:
	return Style.blob_shadow(parent, Vector3.ZERO, radius * 2.0, y)

## Grid of small bumpers, used for keyboard rows and button banks.
static func button_row(parent: Node3D, count: int, spacing: float, size: Vector2,
		y: float, z: float, tex: String, tint: Color, prefix: String) -> void:
	var x0 := -spacing * float(count - 1) * 0.5
	for i in count:
		Style.add_mesh(parent, plate(size, 0.012), Props.material(tex, tint, Vector2(0.4, 0.4)),
				Vector3(x0 + spacing * float(i), y, z), Vector3.ZERO, Vector3.ONE, "%s_%d" % [prefix, i + 1])
