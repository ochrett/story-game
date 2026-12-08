class_name Props
extends RefCounted

## Procedural town props. Every shape is a rounded primitive textured with the
## hand-painted atlas, so the cottage, trees and plaza share one toy-like look.

const CREAM := Color("#F7EFDF")
const WALL := Color("#F8F1E4")
const TRIM := Color("#FFF8EA")
const WOOD := Color("#9B6444")
const DARK_WOOD := Color("#5F4130")
const STONE := Color("#C9BCA6")
const LEAF_DARK := Color("#3F8C4C")
const LEAF_MID := Color("#5AA457")
const LEAF_LIGHT := Color("#7CBE68")
const BLUE := Color("#4D86C4")
const SHUTTER := Color("#6E9FCB")
const ROOF_BLUE := Color("#3F78D2")

static func box(size: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	return m

static func add_collider(parent: Node3D, size: Vector3, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO, node_name: String = "Collider") -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = size
	shape.shape = box_shape
	body.add_child(shape)
	body.position = pos
	body.rotation_degrees = rot_deg
	parent.add_child(body)
	return body

static func material(tex: String, tint: Color, uv: Vector2 = Vector2(2, 2)) -> ShaderMaterial:
	return Style.world_material(tex, tint, uv)

# ---------------------------------------------------------------- cottage ----

static func build_house(parent: Node3D, pos: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "Cottage"
	root.position = pos
	parent.add_child(root)

	var plaster := Style.flat_lit(WALL)
	var trim := Style.flat_material(TRIM, Vector2(1, 1))
	var roof := Style.flat_lit(ROOF_BLUE)
	var roof_edge := Style.flat_lit(Color("#3F6FBE"))
	var wood := material("door_wood.png", Color.WHITE, Vector2(1.4, 1.4))
	var glass := Style.flat_lit(ROOF_BLUE)
	var shutter := Style.flat_lit(SHUTTER)
	var gold := Style.flat_material(Color("#E9BC4E"), Vector2(1, 1))
	var brick := Style.flat_lit(Color("#C08A78"))

	# body, skirting and corner boards
	Style.add_mesh(root, box(Vector3(6.4, 3.15, 5.4)), plaster, Vector3(0, 1.58, 0), Vector3.ZERO, Vector3.ONE, "Walls")
	Style.add_mesh(root, box(Vector3(6.55, 0.24, 5.55)), trim, Vector3(0, 0.14, 0), Vector3.ZERO, Vector3.ONE, "Skirting")
	for x in [-3.2, 3.2]:
		for z in [-2.7, 2.7]:
			Style.add_mesh(root, box(Vector3(0.14, 3.15, 0.14)), trim, Vector3(x, 1.58, z))
	for z in [-2.74, 2.74]:
		Style.add_mesh(root, box(Vector3(6.52, 0.18, 0.12)), trim, Vector3(0, 3.1, z))
	for x in [-3.24, 3.24]:
		Style.add_mesh(root, box(Vector3(0.12, 0.18, 5.5)), trim, Vector3(x, 3.1, 0))

	# gable wall and round window
	Style.add_mesh(root, prism(Vector3(6.4, 1.65, 0.24)), plaster, Vector3(0, 3.93, 2.7), Vector3.ZERO, Vector3.ONE, "Gable")
	Style.add_mesh(root, Style.cylinder(0.46, 0.46, 0.10, 28), trim, Vector3(0, 3.93, 2.80), Vector3(90, 0, 0))
	Style.add_mesh(root, Style.cylinder(0.34, 0.34, 0.06, 28), glass, Vector3(0, 3.93, 2.87), Vector3(90, 0, 0))
	Style.add_mesh(root, box(Vector3(0.05, 0.66, 0.05)), trim, Vector3(0, 3.93, 2.92))
	Style.add_mesh(root, box(Vector3(0.64, 0.05, 0.05)), trim, Vector3(0, 3.93, 2.92))

	# roof planes and ridge
	for side in [-1.0, 1.0]:
		Style.add_mesh(root, box(Vector3(4.22, 0.17, 6.1)), roof, Vector3(1.78 * side, 4.07, 0), Vector3(0, 0, -22.3 * side))
	Style.add_mesh(root, Style.cylinder(0.15, 0.15, 6.16, 12), roof_edge, Vector3(0, 4.94, 0), Vector3(90, 0, 0))
	for side in [-1.0, 1.0]:
		Style.add_mesh(root, box(Vector3(3.82, 0.12, 0.12)), trim, Vector3(1.61 * side, 3.99, 2.84), Vector3(0, 0, -24.2 * side))

	# chimney with banded brick
	var chimney := Vector3(2.15, 4.35, -1.25)
	Style.add_mesh(root, Style.superellipsoid(Vector3(0.42, 0.72, 0.42), 0.3, 20, 12), brick, chimney)
	for i in range(3):
		Style.add_mesh(root, box(Vector3(0.50, 0.05, 0.50)), Style.flat_material(Color("#E4C0A8")), chimney + Vector3(0, -0.42 + i * 0.32, 0))
	Style.add_mesh(root, box(Vector3(0.58, 0.12, 0.58)), Style.flat_material(STONE), chimney + Vector3(0, 0.78, 0))
	Style.add_mesh(root, box(Vector3(0.34, 0.05, 0.34)), Style.flat_material(Color("#3A2A24")), chimney + Vector3(0, 0.85, 0))

	# arched door: a boxed base with a soft semicircular cap, white trim behind
	Style.add_mesh(root, box(Vector3(1.28, 1.62, 0.08)), trim, Vector3(0.55, 0.81, 2.71))
	Style.add_mesh(root, Style.sphere(0.64, 1.28, 26, 14), trim, Vector3(0.55, 1.59, 2.71), Vector3.ZERO, Vector3(1.0, 1.0, 0.13))
	Style.add_mesh(root, box(Vector3(1.04, 1.32, 0.10)), wood, Vector3(0.55, 0.70, 2.80))
	Style.add_mesh(root, Style.sphere(0.52, 1.04, 28, 16), wood, Vector3(0.55, 1.34, 2.80), Vector3.ZERO, Vector3(1.0, 1.0, 0.15))
	for x in [0.28, 0.82]:
		Style.add_mesh(root, box(Vector3(0.014, 1.18, 0.02)), Style.flat_material(Color("#6D3B26")), Vector3(x, 0.72, 2.90))
	Style.add_mesh(root, Style.sphere(0.068, 0.136, 12, 8), gold, Vector3(0.97, 1.05, 2.91))
	Style.add_mesh(root, box(Vector3(1.70, 0.10, 0.76)), Style.flat_material(STONE), Vector3(0.55, 0.05, 3.02))

	# small flat porch awning, tilted just enough to shed rain
	Style.add_mesh(root, box(Vector3(1.92, 0.09, 0.82)), roof, Vector3(0.55, 2.56, 3.02), Vector3(9, 0, 0))
	Style.add_mesh(root, box(Vector3(2.00, 0.10, 0.07)), trim, Vector3(0.55, 2.48, 3.42))
	for bx in [-0.36, 1.46]:
		Style.add_mesh(root, box(Vector3(0.07, 0.56, 0.07)), trim, Vector3(bx, 2.28, 3.31))
		Style.add_mesh(root, box(Vector3(0.07, 0.07, 0.62)), trim, Vector3(bx, 2.56, 3.08))

	# windows with blue shutters and flower boxes
	for wx in [-1.85, 2.15]:
		Style.add_mesh(root, box(Vector3(0.95, 1.05, 0.10)), trim, Vector3(wx, 1.88, 2.73))
		Style.add_mesh(root, box(Vector3(0.72, 0.82, 0.05)), glass, Vector3(wx, 1.88, 2.80))
		Style.add_mesh(root, box(Vector3(0.055, 0.82, 0.04)), trim, Vector3(wx, 1.88, 2.83))
		Style.add_mesh(root, box(Vector3(0.72, 0.055, 0.04)), trim, Vector3(wx, 1.88, 2.83))
		Style.add_mesh(root, box(Vector3(1.10, 0.10, 0.24)), trim, Vector3(wx, 1.37, 2.84))
		Style.add_mesh(root, box(Vector3(0.98, 0.16, 0.26)), material("bark.png", Color("#8A5A3B"), Vector2(1, 1)), Vector3(wx, 1.25, 2.92))
		for side in [-1.0, 1.0]:
			Style.add_mesh(root, box(Vector3(0.25, 1.00, 0.06)), shutter, Vector3(wx + 0.63 * side, 1.88, 2.75))
			for i in range(3):
				Style.add_mesh(root, box(Vector3(0.19, 0.025, 0.02)), Style.flat_material(Color("#5C89B2")), Vector3(wx + 0.63 * side, 1.62 + i * 0.22, 2.79))
		for i in range(4):
			var fx: float = wx - 0.33 + i * 0.22
			Style.add_mesh(root, Style.sphere(0.055, 0.11, 10, 6), Style.flat_material([Color("#E86A64"), Color("#F2C34B"), Color("#F4EEE2")][i % 3]), Vector3(fx, 1.37, 2.94))
			Style.add_mesh(root, Style.sphere(0.03, 0.06, 8, 6), Style.flat_material(Color("#4E8C4A")), Vector3(fx + 0.05, 1.33, 2.91))

	# warm wall lantern by the door
	Style.add_mesh(root, box(Vector3(0.05, 0.05, 0.22)), Style.flat_material(DARK_WOOD), Vector3(1.42, 2.18, 2.82))
	Style.add_mesh(root, box(Vector3(0.16, 0.20, 0.16)), Style.flat_material(Color("#FFD98F")), Vector3(1.42, 2.07, 2.95))
	Style.add_mesh(root, box(Vector3(0.21, 0.05, 0.21)), Style.flat_material(DARK_WOOD), Vector3(1.42, 2.18, 2.95))

	# a couple of foundation shrubs soften the corners
	for spec in [[Vector3(-2.85, 0.36, 2.95), 0.55], [Vector3(3.0, 0.33, 2.75), 0.48]]:
		Style.add_mesh(root, Style.superellipsoid(Vector3(spec[1], spec[1] * 0.8, spec[1]), 0.6, 20, 12), material("grass.png", LEAF_DARK, Vector2(1, 1)), spec[0])
	Style.blob_shadow(root, Vector3(0, 0, 0.2), 9.4, 0.045)
	add_collider(root, Vector3(6.4, 3.2, 5.4), Vector3(0, 1.6, 0), Vector3.ZERO, "CottageBody")
	return root

static func prism(size: Vector3) -> PrismMesh:
	var m := PrismMesh.new()
	m.size = size
	return m

static func build_fence_run(parent: Node3D, a: Vector3, b: Vector3) -> Node3D:
	var delta := b - a
	var length := delta.length()
	if length < 0.2:
		return null
	var root := Node3D.new()
	root.name = "PicketFence"
	root.position = (a + b) * 0.5
	root.rotation_degrees.y = rad_to_deg(atan2(-delta.z, delta.x))
	parent.add_child(root)
	var white := Style.flat_material(TRIM, Vector2(1, 1))
	for y in [0.42, 0.76]:
		Style.add_mesh(root, box(Vector3(length, 0.075, 0.06)), white, Vector3(0, y, 0))
	var pickets := maxi(2, int(length / 0.55))
	for i in range(pickets):
		var x := -length * 0.5 + 0.28 + i * (length - 0.56) / float(maxi(1, pickets - 1))
		Style.add_mesh(root, box(Vector3(0.10, 0.84, 0.065)), white, Vector3(x, 0.50, 0))
		Style.add_mesh(root, Style.cylinder(0.0, 0.085, 0.15, 4), white, Vector3(x, 0.985, 0), Vector3(0, 45, 0))
	var posts := maxi(2, int(length / 2.2) + 1)
	for i in range(posts):
		var x := -length * 0.5 + i * length / float(maxi(1, posts - 1))
		Style.add_mesh(root, box(Vector3(0.13, 1.02, 0.13)), white, Vector3(x, 0.51, 0))
		Style.add_mesh(root, Style.cylinder(0.10, 0.10, 0.06, 12), white, Vector3(x, 1.04, 0))
	Style.blob_shadow(root, Vector3.ZERO, length * 1.05, 0.04)
	add_collider(root, Vector3(length, 1.1, 0.12), Vector3(0, 0.55, 0), Vector3.ZERO, "FenceBody")
	return root

static func build_mailbox(parent: Node3D, pos: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "Mailbox"
	root.position = pos
	parent.add_child(root)
	var wood := material("bark.png", Color("#8E5F3F"), Vector2(1, 2))
	var red := Style.flat_material(Color("#D9443E"), Vector2(1, 1))
	var white := Style.flat_material(Color("#F7F1E4"), Vector2(1, 1))
	Style.add_mesh(root, Style.cylinder(0.075, 0.10, 1.05, 10), wood, Vector3(0, 0.52, 0))
	Style.add_mesh(root, Style.superellipsoid(Vector3(0.26, 0.24, 0.48), 0.34, 20, 12), red, Vector3(0, 1.24, 0))
	Style.add_mesh(root, Style.superellipsoid(Vector3(0.22, 0.16, 0.42), 0.3, 18, 10), Style.flat_material(Color("#E86A5E")), Vector3(0, 1.31, 0))
	Style.add_mesh(root, box(Vector3(0.08, 0.30, 0.04)), white, Vector3(0.30, 1.34, 0.18))
	Style.add_mesh(root, box(Vector3(0.20, 0.08, 0.04)), red, Vector3(0.31, 1.48, 0.18))
	Style.add_mesh(root, Style.sphere(0.027, 0.054, 10, 6), white, Vector3(0, 1.25, -0.49))
	Style.blob_shadow(root, Vector3.ZERO, 0.9, 0.04)
	add_collider(root, Vector3(0.28, 1.1, 0.28), Vector3(0, 0.55, 0), Vector3.ZERO, "MailboxPost")
	return root

# ------------------------------------------------------------------ trees ----

static func build_tree(parent: Node3D, pos: Vector3, kind: String = "cedar", seed_value: int = 1) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var root := Node3D.new()
	root.name = "Tree_" + kind
	root.position = pos
	root.rotation_degrees.y = rng.randf_range(-180, 180)
	parent.add_child(root)
	var bark := material("bark.png", Color("#9B6C48"), Vector2(2, 3))
	var leaves := Style.flat_lit(LEAF_MID)
	var leaves_dark := Style.flat_lit(LEAF_DARK)
	var leaves_light := Style.flat_lit(LEAF_LIGHT)

	if kind == "cedar":
		# Round, banded evergreen: stacked rounded discs, never sharp cones.
		var height := rng.randf_range(1.9, 2.2)
		Style.add_mesh(root, Style.cylinder(0.20, 0.30, height, 14), bark, Vector3(0, height * 0.5, 0))
		var levels := 4
		for i in range(levels):
			var t := float(i) / float(levels - 1)
			var radius := lerpf(1.42, 0.46, t * t * 0.9 + t * 0.1)
			var h := lerpf(1.15, 0.80, t)
			var y := height * 0.55 + i * 0.60 + h * 0.5
			var m := leaves if i % 2 == 0 else leaves_dark
			var tilt := Vector3(rng.randf_range(-4, 4), 0.0, rng.randf_range(-4, 4))
			Style.add_mesh(root, Style.sphere(radius, h, 22, 12), m, Vector3(0, y, 0), tilt, Vector3(1.0, 1.0, 1.0))
		Style.add_mesh(root, Style.sphere(0.50, 0.80, 16, 10), leaves_light, Vector3(0.03, height * 0.55 + 3 * 0.60 + 0.70, 0.02))
		Style.blob_shadow(root, Vector3.ZERO, 3.0, 0.045)
		add_collider(root, Vector3(0.5, height, 0.5), Vector3(0, height * 0.5, 0), Vector3.ZERO, "Trunk")
	else:
		var height := rng.randf_range(2.25, 2.65)
		Style.add_mesh(root, Style.cylinder(0.22, 0.36, height, 12), bark, Vector3(0, height * 0.5, 0))
		# branches stay hidden under the crown, like the reference art
		var blobs := [
			[Vector3(0, height + 0.85, 0), Vector3(2.05, 1.25, 1.95), 0],
			[Vector3(1.25, height + 0.60, 0.30), Vector3(1.15, 0.90, 1.10), 1],
			[Vector3(-1.20, height + 0.65, -0.25), Vector3(1.20, 0.90, 1.15), 2],
			[Vector3(0.18, height + 1.55, 0.08), Vector3(1.35, 0.95, 1.30), 1],
			[Vector3(-0.08, height + 0.35, 1.15), Vector3(1.05, 0.78, 1.00), 2],
			[Vector3(0.10, height + 0.40, -1.10), Vector3(0.98, 0.75, 0.95), 0],
		]
		for blobs_spec in blobs:
			var b: Array = blobs_spec
			var m: Material = leaves if b[2] == 0 else (leaves_light if b[2] == 1 else leaves_dark)
			var lump: ArrayMesh = Style.superellipsoid(b[1], 0.85, 26, 14)
			# hand-painted look: shade the underside down and lift the sunlit top
			var cols := PackedColorArray()
			var verts := lump.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array
			var horizon: float = float(b[0].y)
			var top: float = horizon + float(b[1].y) * 1.25
			for v in verts:
				var k := clampf((v.y + horizon - (horizon - b[1].y)) / maxf(0.001, top - (horizon - b[1].y)), 0.0, 1.0)
				var shade := Color(0.76, 0.80, 0.72).lerp(Color(1.14, 1.16, 1.08), smoothstep(0.0, 1.0, k))
				cols.push_back(Color(shade.r, shade.g, shade.b, 1.0))
			var arrays := lump.surface_get_arrays(0)
			arrays[Mesh.ARRAY_COLOR] = cols
			lump.surface_remove(0)
			lump.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			Style.add_mesh(root, lump, m, b[0], Vector3(0, rng.randf_range(-20, 20), 0))
		if kind == "fruit":
			for i in range(7):
				var a := rng.randf_range(0, TAU)
				var rr := rng.randf_range(0.6, 1.2)
				Style.add_mesh(root, Style.sphere(0.12, 0.24, 10, 6), Style.flat_material(Color("#EA5E4C")), Vector3(cos(a) * rr, height + rng.randf_range(0.55, 1.75), sin(a) * rr))
		Style.blob_shadow(root, Vector3.ZERO, 3.4, 0.045)
		add_collider(root, Vector3(0.55, height, 0.55), Vector3(0, height * 0.5, 0), Vector3.ZERO, "Trunk")
	return root

static func build_bush(parent: Node3D, pos: Vector3, radius: float = 0.7, tint: Color = LEAF_DARK) -> Node3D:
	var root := Node3D.new()
	root.name = "Bush"
	root.position = pos
	parent.add_child(root)
	var m := material("grass.png", tint, Vector2(1.4, 1.4))
	for i in range(3):
		var a := TAU * float(i) / 3.0
		var p := Vector3(cos(a) * radius * 0.45, radius * (0.62 if i == 0 else 0.48), sin(a) * radius * 0.35)
		Style.add_mesh(root, Style.superellipsoid(Vector3(radius * 0.78, radius * 0.62, radius * 0.72), 0.68, 20, 12), m, p, Vector3(0, rad_to_deg(a), 0))
	Style.blob_shadow(root, Vector3.ZERO, radius * 2.0, 0.04)
	return root

static func build_rock(parent: Node3D, pos: Vector3, size: float = 0.7) -> Node3D:
	var root := Node3D.new()
	root.name = "Rock"
	root.position = pos
	parent.add_child(root)
	var m := material("plaster.png", Color("#9C968A"), Vector2(1.4, 1.4))
	Style.add_mesh(root, Style.superellipsoid(Vector3(size, size * 0.62, size * 0.88), 0.7, 20, 12), m, Vector3(0, size * 0.35, 0), Vector3(0, 18, 8))
	Style.add_mesh(root, Style.superellipsoid(Vector3(size * 0.55, size * 0.4, size * 0.55), 0.7, 14, 8), m, Vector3(size * 0.55, size * 0.22, size * 0.2), Vector3(0, -20, 0))
	Style.blob_shadow(root, Vector3.ZERO, size * 2.4, 0.04)
	return root

static func build_flowers(parent: Node3D, pos: Vector3, tex: String = "flower_red.png", count: int = 5, spread: float = 0.7, seed_value: int = 3) -> Node3D:
	var root := Node3D.new()
	root.name = "Flowers"
	root.position = pos
	parent.add_child(root)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var tex_res := Style.texture(tex)
	for i in range(count):
		var s := Sprite3D.new()
		s.name = "Flower"
		s.texture = tex_res
		s.pixel_size = rng.randf_range(0.30, 0.42) / float(tex_res.get_height())
		s.position = Vector3(rng.randf_range(-spread, spread), s.pixel_size * float(tex_res.get_height()) * 0.5, rng.randf_range(-spread, spread))
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		s.shaded = true
		s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Sprite3D has no world vertex shader, so give it the curved foliage
		# material: the petal quad bends with the lawn instead of floating flat.
		s.material_override = Style.foliage_material(tex, Color.WHITE, Vector2.ONE, 0.5)
		root.add_child(s)
	return root

# ------------------------------------------------------------------ plaza ----

static func build_lamp(parent: Node3D, pos: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "StreetLamp"
	root.position = pos
	parent.add_child(root)
	var metal := Style.flat_material(Color("#3E4B43"), Vector2(1, 1))
	var glow := Style.flat_material(Color("#FFE2A0"), Vector2(1, 1))
	Style.add_mesh(root, Style.cylinder(0.23, 0.30, 0.28, 16), metal, Vector3(0, 0.14, 0))
	Style.add_mesh(root, Style.cylinder(0.075, 0.09, 2.55, 12), metal, Vector3(0, 1.4, 0))
	Style.add_mesh(root, Style.cylinder(0.14, 0.20, 0.20, 16), metal, Vector3(0, 2.70, 0))
	Style.add_mesh(root, box(Vector3(0.30, 0.34, 0.30)), glow, Vector3(0, 2.92, 0))
	for x in [-0.16, 0.16]:
		for z in [-0.16, 0.16]:
			Style.add_mesh(root, box(Vector3(0.035, 0.42, 0.035)), metal, Vector3(x, 2.92, z))
	Style.add_mesh(root, Style.cylinder(0.02, 0.28, 0.22, 16), metal, Vector3(0, 3.16, 0))
	Style.add_mesh(root, Style.sphere(0.05, 0.10, 10, 6), metal, Vector3(0, 3.30, 0))
	var light := OmniLight3D.new()
	light.position = Vector3(0, 2.9, 0)
	light.light_color = Color("#FFE6B8")
	light.light_energy = 0.8
	light.omni_range = 4.5
	light.shadow_enabled = false
	root.add_child(light)
	Style.blob_shadow(root, Vector3.ZERO, 0.9, 0.04)
	add_collider(root, Vector3(0.35, 3.2, 0.35), Vector3(0, 1.6, 0), Vector3.ZERO, "LampPost")
	return root

static func build_bench(parent: Node3D, pos: Vector3, yaw_deg: float = 0) -> Node3D:
	var root := Node3D.new()
	root.name = "Bench"
	root.position = pos
	root.rotation_degrees.y = yaw_deg
	parent.add_child(root)
	var wood := material("door_wood.png", Color("#C08A5E"), Vector2(2, 1))
	var metal := Style.flat_material(Color("#43514A"), Vector2(1, 1))
	for i in range(3):
		Style.add_mesh(root, box(Vector3(2.0, 0.08, 0.16)), wood, Vector3(0, 0.50, -0.20 + i * 0.19))
	for i in range(3):
		Style.add_mesh(root, box(Vector3(2.0, 0.15, 0.07)), wood, Vector3(0, 0.73 + i * 0.17, 0.30), Vector3(-8, 0, 0))
	for x in [-0.82, 0.82]:
		Style.add_mesh(root, box(Vector3(0.10, 0.52, 0.52)), metal, Vector3(x, 0.25, 0))
		Style.add_mesh(root, box(Vector3(0.08, 0.55, 0.08)), metal, Vector3(x, 0.78, 0.30), Vector3(-8, 0, 0))
	Style.blob_shadow(root, Vector3.ZERO, 2.2, 0.04)
	add_collider(root, Vector3(2.1, 0.85, 0.7), Vector3(0, 0.42, 0), Vector3.ZERO, "BenchBody")
	return root

static func build_atm(parent: Node3D, pos: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "ATM"
	root.position = pos
	parent.add_child(root)
	var body := material("plaster.png", Color("#4F86B8"), Vector2(2, 2))
	var trim := Style.flat_material(Color("#F4EFE3"), Vector2(1, 1))
	var screen := Style.flat_material(Color("#18262B"), Vector2(1, 1))
	var green := Style.flat_material(Color("#8FD0A8"), Vector2(1, 1))
	Style.add_mesh(root, box(Vector3(1.0, 0.12, 0.72)), trim, Vector3(0, 0.06, 0))
	Style.add_mesh(root, Style.superellipsoid(Vector3(0.78, 1.45, 0.52), 0.22, 24, 14), body, Vector3(0, 0.84, 0))
	Style.add_mesh(root, Style.superellipsoid(Vector3(0.86, 0.18, 0.58), 0.2, 22, 10), trim, Vector3(0, 1.90, 0))
	Style.add_mesh(root, box(Vector3(0.62, 0.42, 0.06)), screen, Vector3(0, 1.44, 0.53))
	Style.add_mesh(root, box(Vector3(0.54, 0.30, 0.02)), green, Vector3(0, 1.44, 0.57))
	Style.add_mesh(root, box(Vector3(0.48, 0.24, 0.04)), Style.flat_material(Color("#C9D8D0")), Vector3(0, 1.05, 0.54))
	for i in range(2):
		for j in range(3):
			Style.add_mesh(root, box(Vector3(0.065, 0.05, 0.03)), screen, Vector3(-0.10 + j * 0.10, 0.88 + i * 0.09, 0.545))
	Style.add_mesh(root, box(Vector3(0.34, 0.05, 0.04)), Style.flat_material(Color("#203A3A")), Vector3(0, 0.72, 0.545))
	Style.add_mesh(root, box(Vector3(0.72, 0.10, 0.06)), trim, Vector3(0, 1.72, 0.50))
	Style.add_mesh(root, box(Vector3(0.64, 0.22, 0.05)), trim, Vector3(0, 1.75, 0.60))
	var label := Label3D.new()
	label.text = "ATM"
	label.font_size = 64
	label.pixel_size = 0.005
	label.modulate = Color("#244A66")
	label.outline_size = 0
	label.position = Vector3(0, 1.75, 0.632)
	label.no_depth_test = false
	root.add_child(label)
	Style.add_mesh(root, Style.sphere(0.045, 0.09, 10, 6), green, Vector3(0.62, 1.56, 0.45))
	Style.blob_shadow(root, Vector3.ZERO, 1.7, 0.04)
	add_collider(root, Vector3(1.0, 1.9, 0.75), Vector3(0, 0.95, 0), Vector3.ZERO, "ATM_Body")
	return root

static func build_stall(parent: Node3D, pos: Vector3, yaw_deg: float = 0) -> Node3D:
	var root := Node3D.new()
	root.name = "MarketStall"
	root.position = pos
	root.rotation_degrees.y = yaw_deg
	parent.add_child(root)
	var wood := material("door_wood.png", Color("#C79A6F"), Vector2(2, 1))
	var white := Style.flat_material(TRIM, Vector2(1, 1))
	var awning := material("awning_stripes.png", Color.WHITE, Vector2(1.4, 1.0))
	Style.add_mesh(root, box(Vector3(2.7, 0.85, 1.05)), wood, Vector3(0, 0.48, 0))
	Style.add_mesh(root, box(Vector3(2.85, 0.10, 1.2)), white, Vector3(0, 0.94, 0))
	for x in [-1.28, 1.28]:
		for z in [-0.46, 0.46]:
			Style.add_mesh(root, Style.cylinder(0.055, 0.07, 2.3, 10), white, Vector3(x, 1.15, z))
	Style.add_mesh(root, box(Vector3(3.1, 0.10, 1.7)), awning, Vector3(0, 2.36, 0), Vector3(-9, 0, 0))
	Style.add_mesh(root, box(Vector3(3.1, 0.28, 0.06)), awning, Vector3(0, 2.16, 0.83))
	# scalloped valance under the front edge
	for i in range(9):
		Style.add_mesh(root, Style.sphere(0.172, 0.34, 12, 6), awning, Vector3(-1.38 + i * 0.345, 2.02, 0.86))
	# wooden produce crates and a leafy bin
	for c in [[Vector3(-1.05, 0, 1.05), Color("#C08A5E")], [Vector3(-0.25, 0, 1.12), Color("#B5855A")], [Vector3(0.62, 0, 1.08), Color("#C79767")]]:
		Style.add_mesh(root, box(Vector3(0.52, 0.40, 0.46)), material("door_wood.png", c[1], Vector2(1, 1)), c[0] + Vector3(0, 0.20, 0))
		for k in range(3):
			Style.add_mesh(root, Style.sphere(0.075, 0.15, 10, 6), Style.flat_material([Color("#E8584C"), Color("#F0C045"), Color("#8FC153")][(k + int(c[0].x * 3.0)) % 3]), c[0] + Vector3(-0.14 + k * 0.14, 0.44, 0.0))
	for i in range(3):
		Style.add_mesh(root, Style.sphere(0.14, 0.24, 12, 8), Style.flat_material(Color("#6FAE5C"), Vector2(1, 1)), Vector3(1.42, 0.20 + i * 0.16, 1.10), Vector3(0, i * 40.0, 0))
	Style.add_mesh(root, box(Vector3(2.4, 0.55, 0.08)), Style.flat_material(Color("#F7EEDC")), Vector3(0, 1.55, 0.82))
	Style.flat_label(root, "FRUIT", Vector3(0, 1.58, 0.89), 44, Color("#8A4E3A"))
	for i in range(3):
		Style.add_mesh(root, box(Vector3(0.42, 0.30, 0.32)), material("door_wood.png", Color("#B5855A"), Vector2(1, 1)), Vector3(-0.6 + i * 0.55, 1.08, 0.15))
		for j in range(3):
			Style.add_mesh(root, Style.sphere(0.085, 0.17, 10, 6), Style.flat_material([Color("#E8584C"), Color("#F0A33A"), Color("#88B851")][(i + j) % 3]), Vector3(-0.68 + i * 0.55 + (j % 2) * 0.12, 1.27, 0.10 + int(j / 2.0) * 0.1))
	Style.blob_shadow(root, Vector3.ZERO, 3.2, 0.045)
	add_collider(root, Vector3(2.9, 1.1, 1.2), Vector3(0, 0.55, 0), Vector3.ZERO, "StallCounter")
	return root

static func build_sign(parent: Node3D, pos: Vector3, yaw_deg: float = 0) -> Node3D:
	var root := Node3D.new()
	root.name = "TownSign"
	root.position = pos
	root.rotation_degrees.y = yaw_deg
	parent.add_child(root)
	var wood := material("bark.png", Color("#B98A5D"), Vector2(1, 2))
	var board := material("door_wood.png", Color("#D6A97A"), Vector2(1.2, 1.2))
	for x in [-0.72, 0.72]:
		Style.add_mesh(root, Style.cylinder(0.075, 0.10, 1.9, 10), wood, Vector3(x, 0.95, 0))
	Style.add_mesh(root, Style.superellipsoid(Vector3(1.25, 0.62, 0.10), 0.25, 20, 12), board, Vector3(0, 1.72, 0))
	Style.add_mesh(root, Style.cylinder(0.06, 0.10, 0.35, 8), wood, Vector3(0, 2.35, 0))
	Style.flat_label(root, "WILLOW BAY", Vector3(0, 1.74, 0.12), 40, Color("#5C3A28"))
	Style.blob_shadow(root, Vector3.ZERO, 1.9, 0.04)
	add_collider(root, Vector3(2.5, 1.9, 0.25), Vector3(0, 0.95, 0), Vector3.ZERO, "SignBody")
	return root

static func build_palm(parent: Node3D, pos: Vector3, height: float = 4.6, lean: float = 0.7) -> Node3D:
	var root := Node3D.new()
	root.name = "Palm"
	root.position = pos
	parent.add_child(root)
	var bark := material("bark.png", Color("#CBA678"), Vector2(1, 2))
	var leaf := Style.flat_lit(Color("#4E9B4E"))
	var leaf_light := Style.flat_lit(Color("#63AE58"))
	var nut := Style.flat_lit(Color("#7A5A34"))
	var top := Vector3(lean, height, 0)
	var tilt := rad_to_deg(atan(lean / height))
	Style.add_mesh(root, Style.cylinder(0.085, 0.145, height + 0.30, 14), bark,
		Vector3(lean * 0.5, height * 0.5 + 0.10, 0), Vector3(0, 0, -tilt))
	# raised leaf scars give the trunk its ringed palm silhouette
	for i in range(1, 6):
		var t := float(i) / 6.0
		var rr := lerpf(0.145, 0.085, t)
		Style.add_mesh(root, Style.cylinder(rr + 0.014, rr + 0.020, 0.045, 14),
			Style.flat_lit(Color("#A9825A")), Vector3(lean * t, height * t + 0.10, 0), Vector3(0, 0, -tilt))
	Style.add_mesh(root, Style.sphere(0.23, 0.30, 14, 8), bark, top + Vector3(0, 0.16, 0))
	var frond_mat := Style.foliage_material("palm_frond.png", Color.WHITE, Vector2.ONE, 0.22)
	for i in range(9):
		var frond := Node3D.new()
		frond.name = "Frond"
		frond.position = top + Vector3(0, 0.20, 0)
		frond.rotation.y = TAU * float(i) / 9.0 + 0.2
		frond.rotation.x = deg_to_rad(randf_range(12.0, 34.0))
		frond.rotation.z = deg_to_rad(randf_range(-9.0, 9.0))
		root.add_child(frond)
		var quad := QuadMesh.new()
		quad.size = Vector2(0.84, 3.15)
		var leaf_mesh := MeshInstance3D.new()
		leaf_mesh.mesh = quad
		leaf_mesh.material_override = frond_mat
		leaf_mesh.position = Vector3(0, 0, 1.47)
		leaf_mesh.rotation_degrees = Vector3(90, 0, 0)
		frond.add_child(leaf_mesh)
	for i in range(3):
		var a2 := TAU * float(i) / 3.0
		Style.add_mesh(root, Style.sphere(0.115, 0.20, 10, 6), nut, top + Vector3(cos(a2) * 0.21, -0.02, sin(a2) * 0.21))
	Style.blob_shadow(root, Vector3.ZERO, 1.9, 0.04)
	add_collider(parent, Vector3(0.6, 4.2, 0.6), pos + Vector3(lean * 0.5, 2.1, 0), Vector3.ZERO, "PalmTrunk")
	return root

