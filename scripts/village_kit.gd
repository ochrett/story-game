class_name VillageKit
extends RefCounted

## Shared building vocabulary for the Desa Suka Maju world shell. Every
## exterior surface resolves its texture through tex() so the shell runs
## before Branch A delivers the new atlas, and every prop/character scene
## resolves through place_prop()/place_character() so absent assets degrade
## to one warning instead of an error.

const L = preload("res://scripts/village_layout.gd")
const NPC_IDLE_LOOK := preload("res://scripts/systems/npc_idle_look.gd")
const PROP_PATH := "res://scenes/props/"
const CHAR_PATH := "res://scenes/characters/"
const TEX_PATH := "res://textures/"

static var _warned: Dictionary = {}
static var _prop_cache: Dictionary = {}
static var _char_cache: Dictionary = {}
static var _audio_cache: Dictionary = {}

# ---------------------------------------------------------------------------
# Texture and material resolution
# ---------------------------------------------------------------------------

static func tex(tex_name: String) -> String:
	var name := tex_name
	if not name.ends_with(".png"):
		name += ".png"
	if ResourceLoader.exists(TEX_PATH + name):
		return TEX_PATH + name
	var fallback: String = L.TEX_FALLBACK.get(name, "plaster.png")
	if ResourceLoader.exists(TEX_PATH + fallback):
		return TEX_PATH + fallback
	return TEX_PATH + "plaster.png"

static func mat(tex_name: String, tint: Color = Color.WHITE, uv_scale: Vector2 = Vector2.ONE, emission: Color = Color.BLACK) -> Material:
	var path := tex(tex_name)
	if not ResourceLoader.exists(path):
		return Style.flat_lit(tint)
	return Style.world_material(path.get_file(), tint, uv_scale, emission)

static func interior_mat(tex_name: String, tint: Color = Color.WHITE, uv_scale: Vector2 = Vector2.ONE) -> Material:
	var base := mat(tex_name, tint, uv_scale)
	if base is ShaderMaterial:
		var flat := (base as ShaderMaterial).duplicate() as ShaderMaterial
		flat.set_shader_parameter("use_curve", false)
		return flat
	return base

static func world_material(tex_name: String, tint: Color = Color.WHITE, uv_scale: Vector2 = Vector2.ONE, emission: Color = Color.BLACK) -> Material:
	return mat(tex_name, tint, uv_scale, emission)

static func foliage_material(tex_name: String, tint: Color = Color.WHITE, uv_scale: Vector2 = Vector2.ONE, alpha_cut: float = 0.45) -> Material:
	var path := tex(tex_name)
	if not ResourceLoader.exists(path):
		return Style.flat_lit(tint)
	return Style.foliage_material(path.get_file(), tint, uv_scale, alpha_cut)

static func flat(tint: Color) -> Material:
	return Style.flat_lit(tint)

# ---------------------------------------------------------------------------
# Geometry helpers
# ---------------------------------------------------------------------------

static func box_mesh(size: Vector3, cell: float = 2.0) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	if cell > 0.0:
		m.subdivide_width = maxi(0, ceili(size.x / cell) - 1)
		m.subdivide_height = maxi(0, ceili(size.y / cell) - 1)
		m.subdivide_depth = maxi(0, ceili(size.z / cell) - 1)
	return m

static func subdivide_box(size: Vector3, cell: float = 2.0) -> BoxMesh:
	return box_mesh(size, cell)

## A broad ribbon of ground following control points. Segments are resampled
## at 2 m so the world-curve vertex shader keeps the strip above the terrain.
static func ribbon(parent: Node, points: PackedVector3Array, width: float, tex_name: String, tint: Color = Color.WHITE, node_name: String = "Ribbon", uv_scale: Vector2 = Vector2(1.4, 3.2), y: float = 0.031) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var travelled := 0.0
	var vertex_cursor := 0
	for i in range(points.size() - 1):
		var a := Vector3(points[i].x, y, points[i].z)
		var b := Vector3(points[i + 1].x, y, points[i + 1].z)
		var seg := b - a
		var length := seg.length()
		if length < 0.001:
			continue
		var forward := seg.normalized()
		var right := forward.cross(Vector3.UP).normalized()
		var half := width * 0.5
		var steps := maxi(1, ceili(length / 2.0))
		var previous_left := -1
		var previous_right := -1
		for s in range(steps + 1):
			var t := float(s) / float(steps)
			var p := a.lerp(b, t)
			var left := p - right * half
			var ridge := p + right * half
			var v := (travelled + length * t) * uv_scale.y
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(0.0, v))
			st.add_vertex(left)
			var left_index := vertex_cursor
			vertex_cursor += 1
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(uv_scale.x, v))
			st.add_vertex(ridge)
			var right_index := vertex_cursor
			vertex_cursor += 1
			if previous_left >= 0:
				# Godot treats clockwise triangles as front faces; this order is
				# clockwise from above for both eastward and northward segments.
				for idx in [previous_left, left_index, previous_right, previous_right, left_index, right_index]:
					st.add_index(idx)
			previous_left = left_index
			previous_right = right_index
		travelled += length
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = st.commit()
	var ribbon_material := mat(tex_name, tint, Vector2.ONE)
	if ribbon_material is BaseMaterial3D:
		var double_sided := (ribbon_material as BaseMaterial3D).duplicate() as BaseMaterial3D
		double_sided.cull_mode = BaseMaterial3D.CULL_DISABLED
		ribbon_material = double_sided
	mi.material_override = ribbon_material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

static func subdivided_plane(parent: Node, size: Vector2, divisions: Vector2i, tex_name: String, tint: Color, pos: Vector3, node_name: String = "Ground") -> MeshInstance3D:
	var pm := PlaneMesh.new()
	pm.size = size
	pm.subdivide_width = maxi(0, divisions.x)
	pm.subdivide_depth = maxi(0, divisions.y)
	var mi := Style.add_mesh(parent, pm, mat(tex_name, tint, Vector2(maxf(1.0, size.x / 4.0), maxf(1.0, size.y / 4.0))), pos, Vector3.ZERO, Vector3.ONE, node_name)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

static func add_box(parent: Node, node_name: String, size: Vector3, pos: Vector3, material: Material, rot_deg: Vector3 = Vector3.ZERO, cell: float = 2.0) -> MeshInstance3D:
	return Style.add_mesh(parent, box_mesh(size, cell), material, pos, rot_deg, Vector3.ONE, node_name)

static func add_cylinder(parent: Node, node_name: String, radius: float, height: float, pos: Vector3, material: Material, rot_deg: Vector3 = Vector3.ZERO, top_radius: float = -1.0) -> MeshInstance3D:
	var m := Style.cylinder(radius if top_radius < 0.0 else top_radius, radius, height, 20)
	return Style.add_mesh(parent, m, material, pos, rot_deg, Vector3.ONE, node_name)

static func add_soft_box(parent: Node, node_name: String, radii: Vector3, pos: Vector3, material: Material, rot_deg: Vector3 = Vector3.ZERO, roundness: float = 0.36) -> MeshInstance3D:
	return Style.add_mesh(parent, Style.superellipsoid(radii, roundness), material, pos, rot_deg, Vector3.ONE, node_name)

static func add_collision_box(body: StaticBody3D, size: Vector3, pos: Vector3, rot_y_deg: float = 0.0) -> CollisionShape3D:
	var shape := BoxShape3D.new()
	shape.size = size
	var cs := CollisionShape3D.new()
	cs.name = "Shape_%d" % body.get_child_count()
	cs.shape = shape
	cs.position = pos
	cs.rotation_degrees.y = rot_y_deg
	body.add_child(cs)
	return cs

static func make_static_body(parent: Node, node_name: String, layer: int = 1, mask: int = 0) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.collision_layer = layer
	body.collision_mask = mask
	parent.add_child(body)
	return body

# ---------------------------------------------------------------------------
# Signs and camera anchors
# ---------------------------------------------------------------------------

static func sign_label(parent: Node, text: String, pos: Vector3, yaw: float = 0.0, plate_size: Vector2 = Vector2(2.6, 0.62), tint: Color = Color("#F7F0DC"), node_name: String = "Sign") -> Node3D:
	var root := Node3D.new()
	root.name = node_name
	root.position = pos
	root.rotation_degrees.y = yaw
	parent.add_child(root)
	var plate_tint := tint.darkened(0.62)
	var plate := Style.add_mesh(root, box_mesh(Vector3(plate_size.x, plate_size.y, 0.045), 0.0), Style.flat_lit(plate_tint), Vector3(0.0, 0.0, -0.02), Vector3.ZERO, Vector3.ONE, "Plate")
	plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var frame := Style.add_mesh(root, box_mesh(Vector3(plate_size.x + 0.14, plate_size.y + 0.14, 0.03), 0.0), Style.flat_lit(Color("#3B2C1E")), Vector3(0.0, 0.0, -0.05), Vector3.ZERO, Vector3.ONE, "Frame")
	frame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var label := Label3D.new()
	label.name = "Label"
	label.text = text
	label.font_size = 64 if plate_size.x >= 2.0 else 48
	# Shrink long captions so they never run off the plate. "ASK FOR HELP" and
	# "SORTING DIAGRAM" used to spill past their frames.
	var glyph_px := float(label.font_size) * 0.56 * 0.004
	var needed := float(text.length()) * glyph_px
	var fit := minf(1.0, (plate_size.x * 0.90) / maxf(needed, 0.001))
	label.pixel_size = 0.004 * fit
	label.position = Vector3(0.0, 0.0, 0.005)
	label.modulate = Color("#F8EDD6")
	label.outline_size = 6
	label.outline_modulate = Color("#2A2117")
	label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	label.no_depth_test = false
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	root.add_child(label)
	return root

static func add_camshot(parent: Node, cam_name: String, cam_pos: Vector3, look_at: Vector3, fov: float = 40.0) -> Marker3D:
	var marker := Marker3D.new()
	marker.name = cam_name
	marker.position = cam_pos
	marker.set_meta("cam_pos", cam_pos)
	marker.set_meta("look_at", look_at)
	marker.set_meta("fov", fov)
	parent.add_child(marker)
	return marker

# ---------------------------------------------------------------------------
# Branch A shims
# ---------------------------------------------------------------------------

static func _warn_once(key: String, message: String) -> void:
	if _warned.has(key):
		return
	_warned[key] = true
	print_rich("[color=#E0B25A]VillageKit: %s[/color]" % message)

static func prop_scene(prop_name: String) -> PackedScene:
	var path := prop_name
	if not path.begins_with("res://"):
		path = PROP_PATH + prop_name
	if not path.ends_with(".tscn"):
		path += ".tscn"
	if not ResourceLoader.exists(path):
		_warn_once(path, "prop scene missing, skipping: " + path)
		return null
	if not _prop_cache.has(path):
		_prop_cache[path] = load(path) as PackedScene
	return _prop_cache[path]

static func character_scene(char_name: String) -> PackedScene:
	var path := char_name
	if not path.begins_with("res://"):
		path = CHAR_PATH + char_name
	if not path.ends_with(".tscn"):
		path += ".tscn"
	if not ResourceLoader.exists(path):
		_warn_once(path, "character scene missing, skipping: " + path)
		return null
	if not _char_cache.has(path):
		_char_cache[path] = load(path) as PackedScene
	return _char_cache[path]

static func place_prop(parent: Node, prop_name: String, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO, node_name: String = "") -> Node3D:
	var scene := prop_scene(prop_name)
	if scene == null:
		return null
	var n := scene.instantiate() as Node3D
	if n == null:
		return null
	if node_name != "":
		n.name = node_name
	n.position = pos
	n.rotation_degrees = rot_deg
	n.set_meta("prop_id", prop_name)
	parent.add_child(n)
	return n

static func place_character(parent: Node, char_name: String, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO, node_name: String = "", idle: bool = false) -> Node3D:
	var scene := character_scene(char_name)
	if scene == null:
		return null
	var n := scene.instantiate() as Node3D
	if n == null:
		return null
	if node_name != "":
		n.name = node_name
	n.position = pos
	n.rotation_degrees = rot_deg
	n.set_meta("character_id", char_name)
	parent.add_child(n)
	# The baked character scenes carry a flat Sprite3D face; give it the same
	# diorama curve as the body so it stays on the head away from the camera.
	for node in n.find_children("*", "Sprite3D", true, false):
		Style.apply_face_material(node as Sprite3D)
	if idle:
		n.add_child(NPC_IDLE_LOOK.new())
	return n

static func audio(stream_name: String) -> AudioStream:
	var path := stream_name
	if not path.begins_with("res://"):
		path = "res://audio/" + stream_name
	if not path.get_extension().is_empty():
		pass
	if not ResourceLoader.exists(path):
		var alt := path + ".wav"
		if ResourceLoader.exists(alt):
			path = alt
		else:
			_warn_once(path, "audio stream missing, skipping: " + path)
			return null
	if not _audio_cache.has(path):
		_audio_cache[path] = load(path) as AudioStream
	return _audio_cache[path]

# ---------------------------------------------------------------------------
# Building vocabulary
# ---------------------------------------------------------------------------

## Build one house/wing/shed. The root is a Node3D with the named children
## Body, Roof, Door, Windows, Porch and Collider. External walls use
## world_material; the front is local +Z.
static func build_building(parent: Node, spec: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = String(spec.get("name", "Building"))
	root.position = spec.get("pos", Vector3.ZERO)
	root.rotation_degrees.y = float(spec.get("yaw", 0.0))
	root.set_meta("kind", "building")
	parent.add_child(root)

	var size: Vector2 = spec.get("size", Vector2(9.0, 7.0))
	var h := float(spec.get("height", 2.8))
	var rise := float(spec.get("roof_height", 1.0))
	var wall_tex := String(spec.get("wall_tex", "plaster.png"))
	var wall_tint: Color = spec.get("wall_tint", Color.WHITE)
	var roof_tex := String(spec.get("roof_tex", "roof_terracotta.png"))
	var roof_tint: Color = spec.get("roof_tint", Color.WHITE)
	var open_front := bool(spec.get("open_front", false))
	var wall_mat := mat(wall_tex, wall_tint, Vector2(maxf(1.0, size.x / 4.0), maxf(1.0, h / 4.0)))
	var trim_mat := mat("door_wood.png", Color("#EFE5CE"), Vector2(2.0, 1.0))
	var dark_trim := mat("door_wood.png", Color("#6E5438"), Vector2(2.0, 1.0))

	var body := Node3D.new()
	body.name = "Body"
	root.add_child(body)
	var collider := make_static_body(root, "Collider", 1, 0)
	if open_front:
		_add_box(body, "BackWall", Vector3(size.x, h, 0.18), Vector3(0.0, h * 0.5, -size.y * 0.5), wall_mat)
		_add_box(body, "SideW", Vector3(0.18, h, size.y), Vector3(-size.x * 0.5, h * 0.5, 0.0), wall_mat)
		_add_box(body, "SideE", Vector3(0.18, h, size.y), Vector3(size.x * 0.5, h * 0.5, 0.0), wall_mat)
		_add_box(body, "Ceiling", Vector3(size.x, 0.08, size.y), Vector3(0.0, h, 0.0), flat(Color("#D8D0C0")), Vector3.ZERO, 2.0)
		_add_box(body, "Floor", Vector3(size.x, 0.08, size.y), Vector3(0.0, 0.04, 0.0), mat("cement_floor.png", Color("#CFD0C5"), Vector2(size.x / 3.0, size.y / 3.0)), Vector3.ZERO, 2.0)
		add_collision_box(collider, Vector3(size.x, h, 0.18), Vector3(0.0, h * 0.5, -size.y * 0.5))
		add_collision_box(collider, Vector3(0.18, h, size.y), Vector3(-size.x * 0.5, h * 0.5, 0.0))
		add_collision_box(collider, Vector3(0.18, h, size.y), Vector3(size.x * 0.5, h * 0.5, 0.0))
		add_collision_box(collider, Vector3(size.x, 0.08, size.y), Vector3(0.0, 0.04, 0.0))
		for px in [-size.x * 0.5 + 0.16, size.x * 0.5 - 0.16]:
			_add_box(body, "FrontPillar", Vector3(0.28, h, 0.28), Vector3(px, h * 0.5, size.y * 0.5 - 0.14), trim_mat)
			add_collision_box(collider, Vector3(0.28, h, 0.28), Vector3(px, h * 0.5, size.y * 0.5 - 0.14))
	else:
		_add_box(body, "Walls", Vector3(size.x, h, size.y), Vector3(0.0, h * 0.5, 0.0), wall_mat, Vector3.ZERO, 2.0)
		# Vertical corner boards soften every 90-degree silhouette.
		for sx in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				_add_box(body, "Corner", Vector3(0.09, h + 0.04, 0.09), Vector3(sx * (size.x * 0.5 + 0.02), h * 0.5, sz * (size.y * 0.5 + 0.02)), trim_mat, Vector3.ZERO, 0.0)
		# Skirting and eave band.
		_add_box(body, "Skirt", Vector3(size.x + 0.08, 0.16, size.y + 0.08), Vector3(0.0, 0.1, 0.0), dark_trim, Vector3.ZERO, 2.0)
		_add_box(body, "EaveBand", Vector3(size.x + 0.12, 0.11, size.y + 0.12), Vector3(0.0, h - 0.08, 0.0), trim_mat, Vector3.ZERO, 2.0)
		add_collision_box(collider, Vector3(size.x, h, size.y), Vector3(0.0, h * 0.5, 0.0))

	var windows := Node3D.new()
	windows.name = "Windows"
	root.add_child(windows)
	var win_list: Array = spec.get("windows", [])
	for i in range(win_list.size()):
		var wdata: Vector2 = win_list[i]
		_build_window(windows, i, wdata, size, trim_mat, bool(spec.get("shutters", true)))

	var porch := Node3D.new()
	porch.name = "Porch"
	root.add_child(porch)
	var porch_flag = spec.get("porch", false)
	var door_size: Vector2 = spec.get("door", Vector2(1.4, 2.2))
	var door_x := float(spec.get("door_x", 0.0))
	if bool(porch_flag):
		var pd := float(spec.get("porch_depth", 1.1))
		_build_porch(porch, size, door_x, door_size.x, pd, trim_mat, wall_mat)

	var door_target := String(spec.get("target_scene", ""))
	var door_spawn := String(spec.get("target_spawn", ""))
	var door_name := String(spec.get("door_name", ""))
	build_door_frame(root, "Door", Vector3(door_x, 0.0, size.y * 0.5 + 0.012), door_size.x, door_size.y, 0.0, door_target, door_spawn, door_name)
	if open_front:
		# An open-front shed has no front wall behind its door leaf, so the
		# closed panel used to be walk-through. Doors in this game are
		# interaction markers: block the opening and leave the marker.
		var door_block := make_static_body(root, "DoorBlocker", 1, 0)
		add_collision_box(door_block, Vector3(door_size.x, door_size.y, 0.14), Vector3(door_x, door_size.y * 0.5, size.y * 0.5 + 0.04))
	var extras: Array = spec.get("extra_doors", [])
	for j in range(extras.size()):
		var e: Dictionary = extras[j]
		build_door_frame(root, "DoorExtra%d" % (j + 1), Vector3(float(e.get("x", 0.0)), 0.0, size.y * 0.5 + 0.012), door_size.x, door_size.y, 0.0, String(e.get("target_scene", "")), String(e.get("target_spawn", "")), String(e.get("name", "")))

	var roof := Node3D.new()
	roof.name = "Roof"
	root.add_child(roof)
	var roof_mat := mat(roof_tex, roof_tint, Vector2(maxf(1.0, size.x / 3.0), maxf(1.0, size.y / 3.0)))
	_build_roof(roof, size, h, rise, String(spec.get("roof", "gable")), roof_mat, trim_mat)

	var sign_text := String(spec.get("sign", ""))
	if sign_text != "":
		var sw := clampf(float(sign_text.length()) * 0.22, 2.0, 5.2)
		var sign_y := minf(h - 0.28, 2.45)
		var sign_z := size.y * 0.5 + 0.045
		if bool(porch_flag):
			# A porch awning hides a flush wall board; hang the board from its fascia.
			sign_y = 2.0
			sign_z = size.y * 0.5 + float(spec.get("porch_depth", 1.1)) + 0.34
		var sign_forward := float(spec.get("sign_forward", 0.0))
		if sign_forward > 0.0:
			# Deep eaves (the warung canopy) can hide a flush board from a low
			# camera. Cantilever it forward on two short brackets instead of
			# raising it into the roof or dropping it over the door.
			sign_z += sign_forward
			for sx in [-1.0, 1.0]:
				_add_box(root, "SignBracket", Vector3(0.055, 0.055, sign_forward),
					Vector3(door_x + sx * sw * 0.34, sign_y - 0.14, size.y * 0.5 + sign_forward * 0.5),
					Style.flat_lit(Color("#3B2C1E")))
		sign_label(root, sign_text, Vector3(door_x, sign_y, sign_z), 0.0, Vector2(sw, 0.42), Color("#F7F0DC"), "NameBoard")

	if bool(spec.get("steeple", false)):
		var st := Node3D.new()
		st.name = "Steeple"
		st.position = spec.get("steeple_pos", Vector3(0.0, 0.0, 2.0))
		root.add_child(st)
		var sy := h + rise * 0.55
		_add_box(st, "Drum", Vector3(1.2, 1.3, 1.2), Vector3(0.0, sy + 0.65, 0.0), wall_mat, Vector3.ZERO, 0.0)
		_add_box(st, "DrumBand", Vector3(1.34, 0.09, 1.34), Vector3(0.0, sy + 1.34, 0.0), trim_mat, Vector3.ZERO, 0.0)
		for i in range(4):
			var a := float(i) * 90.0
			var dir := Vector3(sin(deg_to_rad(a)), 0.0, cos(deg_to_rad(a)))
			_add_box(st, "Louvre", Vector3(0.62, 0.68, 0.05), Vector3(0.0, sy + 0.74, 0.0) + dir * 0.605, dark_trim, Vector3(0.0, a, 0.0), 0.0)
		Style.add_mesh(st, Style.cylinder(0.10, 0.26, 0.30, 16), mat("metal_brushed.png", Color("#C9AC74"), Vector2(1, 1)), Vector3(0.0, sy + 0.98, 0.0), Vector3.ZERO, Vector3.ONE, "Bell")
		Style.add_mesh(st, Style.sphere(0.055, -1.0, 12, 8), dark_trim, Vector3(0.0, sy + 0.80, 0.0), Vector3.ZERO, Vector3.ONE, "BellClapper")
		Style.add_mesh(st, Style.sphere(0.86, 0.42, 18, 10), roof_mat, Vector3(0.0, sy + 1.44, 0.0), Vector3.ZERO, Vector3(1.0, 1.0, 1.0), "Cap")
		_add_box(st, "CrossPost", Vector3(0.09, 0.66, 0.09), Vector3(0.0, sy + 2.14, 0.0), dark_trim, Vector3.ZERO, 0.0)
		_add_box(st, "CrossArm", Vector3(0.36, 0.09, 0.09), Vector3(0.0, sy + 2.26, 0.0), dark_trim, Vector3.ZERO, 0.0)
	# Shadows follow the footprint: a plain disc on a 40 m wing reads as a black
	# hole in a plan view, so scale the blob into the building's rectangle.
	var long_axis := maxf(size.x, size.y)
	var shadow := Style.blob_shadow(root, Vector3.ZERO, long_axis * 1.08, 0.076)
	if size.x >= size.y:
		shadow.scale = Vector3(1.0, size.y / long_axis, 1.0)
	else:
		shadow.scale = Vector3(size.x / long_axis, 1.0, 1.0)
	return root

static func _add_box(parent: Node, node_name: String, size: Vector3, pos: Vector3, material: Material, rot_deg: Vector3 = Vector3.ZERO, cell: float = 2.0) -> MeshInstance3D:
	return add_box(parent, node_name, size, pos, material, rot_deg, cell)

static func _build_window(parent: Node, index: int, wdata: Vector2, bsize: Vector2, trim_mat: Material, shutters: bool) -> Node3D:
	var w := Node3D.new()
	w.name = "Window_%d" % (index + 1)
	w.position = Vector3(wdata.x, wdata.y, bsize.y * 0.5 + 0.015)
	parent.add_child(w)
	var glass := mat("sky.png", Color("#9CC7DE"), Vector2(1, 1), Color("#2C5D7A") * 0.18)
	_add_box(w, "Pane", Vector3(1.18, 1.02, 0.035), Vector3.ZERO, glass, Vector3.ZERO, 0.0)
	_add_box(w, "FrameTop", Vector3(1.36, 0.07, 0.07), Vector3(0.0, 0.56, 0.01), trim_mat, Vector3.ZERO, 0.0)
	_add_box(w, "FrameBottom", Vector3(1.36, 0.07, 0.07), Vector3(0.0, -0.56, 0.01), trim_mat, Vector3.ZERO, 0.0)
	_add_box(w, "FrameL", Vector3(0.07, 1.19, 0.07), Vector3(-0.635, 0.0, 0.01), trim_mat, Vector3.ZERO, 0.0)
	_add_box(w, "FrameR", Vector3(0.07, 1.19, 0.07), Vector3(0.635, 0.0, 0.01), trim_mat, Vector3.ZERO, 0.0)
	_add_box(w, "Mullion", Vector3(0.035, 1.02, 0.05), Vector3(0.0, 0.0, 0.025), trim_mat, Vector3.ZERO, 0.0)
	_add_box(w, "Sill", Vector3(1.46, 0.08, 0.22), Vector3(0.0, -0.62, 0.07), trim_mat, Vector3.ZERO, 0.0)
	if shutters:
		var shutter_mat := mat("wood_desk.png", Color("#6FA2C4"), Vector2(1.0, 1.0))
		for side in [-1.0, 1.0]:
			_add_box(w, "Shutter", Vector3(0.42, 1.10, 0.05), Vector3(side * 0.93, 0.0, 0.035), shutter_mat, Vector3(0.0, side * -14.0, 0.0), 0.0)
	return w

static func _build_porch(parent: Node, bsize: Vector2, door_x: float, door_w: float, depth: float, trim_mat: Material, wall_mat: Material) -> void:
	var z := bsize.y * 0.5 + depth * 0.5
	_add_box(parent, "Slab", Vector3(door_w + 2.0, 0.08, depth), Vector3(door_x, 0.04, z), mat("cement_floor.png", Color("#D8D1C2"), Vector2(2.0, 1.0)), Vector3.ZERO, 0.0)
	_add_box(parent, "Step", Vector3(door_w + 1.2, 0.04, 0.34), Vector3(door_x, 0.02, bsize.y * 0.5 + depth + 0.12), mat("cement_floor.png", Color("#CFC8BA"), Vector2(1, 1)), Vector3.ZERO, 0.0)
	var post_h := 2.25
	for side: float in [-1.0, 1.0]:
		var px: float = door_x + side * (door_w * 0.5 + 0.82)
		_add_box(parent, "Post", Vector3(0.12, post_h, 0.12), Vector3(px, post_h * 0.5 + 0.08, z + depth * 0.32), trim_mat, Vector3.ZERO, 0.0)
	_add_box(parent, "Awning", Vector3(door_w + 2.25, 0.10, depth + 0.6), Vector3(door_x, 2.36, z), mat("roof_terracotta.png", Color("#B97452"), Vector2(2.0, 1.0)), Vector3(-7.0, 0.0, 0.0), 1.0)
	_add_box(parent, "AwningEdge", Vector3(door_w + 2.3, 0.09, 0.09), Vector3(door_x, 2.31, bsize.y * 0.5 + depth + 0.30), trim_mat, Vector3.ZERO, 0.0)

static func _build_roof(parent: Node, bsize: Vector2, h: float, rise: float, roof_type: String, roof_mat: Material, trim_mat: Material) -> void:
	var overhang := 0.48
	var w := bsize.x + overhang * 2.0
	var d := bsize.y + overhang * 2.0
	if roof_type == "flat":
		_add_box(parent, "RoofSlab", Vector3(w, 0.20, d), Vector3(0.0, h + 0.10, 0.0), roof_mat, Vector3.ZERO, 2.0)
		add_fascia(parent, bsize, h, trim_mat)
		return
	if roof_type == "lean":
		var angle := 7.0
		var slab_len := sqrt(d * d + (rise + 0.1) * (rise + 0.1))
		_add_box(parent, "RoofLean", Vector3(w, 0.16, slab_len), Vector3(0.0, h + rise * 0.5 + 0.06, 0.0), roof_mat, Vector3(angle, 0.0, 0.0), 2.0)
		add_fascia(parent, bsize, h, trim_mat)
		return
	if roof_type == "hip":
		var mi := MeshInstance3D.new()
		mi.name = "RoofHip"
		mi.mesh = _hip_mesh(bsize, rise, overhang)
		mi.material_override = roof_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = Vector3(0.0, h, 0.0)
		parent.add_child(mi)
		add_fascia(parent, bsize, h, trim_mat)
		return
	if roof_type == "corrugated":
		var count := maxi(1, ceili(bsize.x / 4.0))
		for i in range(count):
			var sw := bsize.x / float(count) + 0.06
			var sx := -bsize.x * 0.5 + (float(i) + 0.5) * (bsize.x / float(count))
			_add_box(parent, "RoofSheet", Vector3(sw, 0.09, d), Vector3(sx, h + rise + 0.03, 0.0), roof_mat, Vector3.ZERO, 1.0)
		for k in range(6):
			var rz := -d * 0.5 + (float(k) + 0.5) * (d / 6.0)
			_add_box(parent, "Ridge", Vector3(w - 0.1, 0.05, 0.06), Vector3(0.0, h + rise + 0.10, rz), trim_mat, Vector3.ZERO, 1.0)
		add_fascia(parent, bsize, h, trim_mat)
		return
	# gable: two subdivided slabs, each split into <=4 m segments by the mesh grid.
	var run := bsize.y * 0.5 + overhang
	var slope := sqrt(run * run + rise * rise)
	var ang := rad_to_deg(atan2(rise, run))
	for side: float in [-1.0, 1.0]:
		var zc: float = side * run * 0.5
		var yc: float = h + rise * 0.5 + 0.04
		_add_box(parent, "RoofSlope", Vector3(w, 0.15, slope), Vector3(0.0, yc, zc), roof_mat, Vector3(side * ang, 0.0, 0.0), 2.0)
	_add_cylinder(parent, "Ridge", 0.075, w - 0.06, Vector3(0.0, h + rise + 0.04, 0.0), trim_mat, Vector3(0.0, 0.0, 90.0), 0.075)
	_add_gable_end(parent, -bsize.x * 0.5 - 0.02, bsize.y, h, rise, roof_mat)
	_add_gable_end(parent, bsize.x * 0.5 + 0.02, bsize.y, h, rise, roof_mat)
	add_fascia(parent, bsize, h, trim_mat)

static func _add_cylinder(parent: Node, node_name: String, radius: float, height: float, pos: Vector3, material: Material, rot_deg: Vector3 = Vector3.ZERO, top_radius: float = -1.0) -> MeshInstance3D:
	return add_cylinder(parent, node_name, radius, height, pos, material, rot_deg, top_radius)

static func add_fascia(parent: Node, bsize: Vector2, h: float, trim_mat: Material) -> void:
	var w := bsize.x + 1.0
	var d := bsize.y + 1.0
	_add_box(parent, "FasciaS", Vector3(w, 0.12, 0.10), Vector3(0.0, h - 0.01, d * 0.5), trim_mat, Vector3.ZERO, 2.0)
	_add_box(parent, "FasciaN", Vector3(w, 0.12, 0.10), Vector3(0.0, h - 0.01, -d * 0.5), trim_mat, Vector3.ZERO, 2.0)
	_add_box(parent, "FasciaE", Vector3(0.10, 0.12, d), Vector3(w * 0.5, h - 0.01, 0.0), trim_mat, Vector3.ZERO, 2.0)
	_add_box(parent, "FasciaW", Vector3(0.10, 0.12, d), Vector3(-w * 0.5, h - 0.01, 0.0), trim_mat, Vector3.ZERO, 2.0)

static func _hip_mesh(bsize: Vector2, rise: float, overhang: float) -> ArrayMesh:
	var ex := bsize.x * 0.5 + overhang
	var ez := bsize.y * 0.5 + overhang
	var rx := maxf(0.55, ex - ez * 0.82)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var base := 0
	# Front and back main slopes.
	_add_quad(st, Vector3(-ex, 0.0, ez), Vector3(ex, 0.0, ez), Vector3(rx, rise, 0.0), Vector3(-rx, rise, 0.0), base)
	base += 4
	_add_quad(st, Vector3(-ex, 0.0, -ez), Vector3(ex, 0.0, -ez), Vector3(rx, rise, 0.0), Vector3(-rx, rise, 0.0), base)
	base += 4
	# Hipped ends.
	_add_tri(st, Vector3(-ex, 0.0, -ez), Vector3(-ex, 0.0, ez), Vector3(-rx, rise, 0.0), base)
	base += 3
	_add_tri(st, Vector3(ex, 0.0, ez), Vector3(ex, 0.0, -ez), Vector3(rx, rise, 0.0), base)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()

static func _add_quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, base: int) -> void:
	var uvs := [Vector2(a.x, a.z) * 0.22, Vector2(b.x, b.z) * 0.22, Vector2(c.x, c.z) * 0.22, Vector2(d.x, d.z) * 0.22]
	var verts := [a, b, c, d]
	for i in range(4):
		st.set_uv(uvs[i])
		st.add_vertex(verts[i])
	for i in [0, 1, 2, 0, 2, 3]:
		st.add_index(base + i)

static func _add_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, base: int) -> void:
	var verts := [a, b, c]
	for i in range(3):
		st.set_uv(Vector2(verts[i].x, verts[i].z) * 0.22)
		st.add_vertex(verts[i])
	for i in [0, 1, 2]:
		st.add_index(base + i)

static func _add_gable_end(parent: Node, x: float, d: float, h: float, rise: float, material: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a := Vector3(x, h, -d * 0.5)
	var b := Vector3(x, h, d * 0.5)
	var c := Vector3(x, h + rise, 0.0)
	var verts := [a, b, c]
	for i in range(3):
		st.set_uv(Vector2(verts[i].z, verts[i].y) * 0.2)
		st.add_vertex(verts[i])
	for i in [0, 1, 2]:
		st.add_index(i)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = "GableEnd"
	mi.mesh = st.commit()
	mi.material_override = material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)

## Build a door in a wall. The frame root is named as requested; the
## contract Marker3D is a child with the exact Door_<from>_to_<to> name.
static func build_door_frame(parent: Node, node_name: String, pos: Vector3, width: float, height: float, yaw: float, target_scene: String = "", target_spawn: String = "", contract_name: String = "") -> Node3D:
	var root := Node3D.new()
	root.name = node_name
	root.position = pos
	root.rotation_degrees.y = yaw
	parent.add_child(root)
	var frame_mat := mat("door_wood.png", Color("#E7DAC0"), Vector2(1.0, 2.0))
	var panel_mat := mat("door_wood.png", Color("#6D4F37"), Vector2(1.0, 2.0))
	_add_box(root, "PostL", Vector3(0.10, height + 0.10, 0.20), Vector3(-width * 0.5 - 0.05, (height + 0.10) * 0.5, 0.0), frame_mat, Vector3.ZERO, 0.0)
	_add_box(root, "PostR", Vector3(0.10, height + 0.10, 0.20), Vector3(width * 0.5 + 0.05, (height + 0.10) * 0.5, 0.0), frame_mat, Vector3.ZERO, 0.0)
	_add_box(root, "Lintel", Vector3(width + 0.24, 0.12, 0.22), Vector3(0.0, height + 0.06, 0.0), frame_mat, Vector3.ZERO, 0.0)
	# The panel sits proud of the wall plane (the frame root is 0.012 m in front
	# of the facade) otherwise the building shell swallows it.
	_add_box(root, "Panel", Vector3(width - 0.035, height - 0.025, 0.05), Vector3(0.0, height * 0.5 - 0.0125, 0.042), panel_mat, Vector3.ZERO, 0.0)
	_add_box(root, "Step", Vector3(width, 0.06, 0.46), Vector3(0.0, 0.03, 0.11), mat("cement_floor.png", Color("#D0C8B8"), Vector2(1, 1)), Vector3.ZERO, 0.0)
	_add_cylinder(root, "Handle", 0.035, 0.035, Vector3(width * 0.5 - 0.22, height * 0.52, 0.03), mat("metal_brushed.png", Color("#C7B37A")), Vector3.ZERO, 0.035)
	var body := make_static_body(root, "FrameCollider", 1, 0)
	add_collision_box(body, Vector3(0.10, height + 0.10, 0.20), Vector3(-width * 0.5 - 0.05, (height + 0.10) * 0.5, 0.0))
	add_collision_box(body, Vector3(0.10, height + 0.10, 0.20), Vector3(width * 0.5 + 0.05, (height + 0.10) * 0.5, 0.0))
	var inside := Marker3D.new()
	inside.name = "Inside"
	inside.position = Vector3(0.0, 0.0, 0.10)
	root.add_child(inside)
	var outside := Marker3D.new()
	outside.name = "Outside"
	outside.position = Vector3(0.0, 0.0, -0.10)
	root.add_child(outside)
	if contract_name != "":
		var marker := Marker3D.new()
		marker.name = contract_name
		marker.position = Vector3(0.0, 0.0, 0.06)
		marker.set_meta("target_scene", target_scene)
		marker.set_meta("target_spawn", target_spawn)
		marker.add_to_group("door")
		root.add_child(marker)
	return root
