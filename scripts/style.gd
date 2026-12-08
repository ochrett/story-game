class_name Style
extends RefCounted

## Shared look-and-feel helpers for the Willow Bay restyle.
## Every material routes through the same curve/half-Lambert shaders so the
## whole town reads as one soft painted diorama.

const TEX_PATH := "res://textures/"

static var _cache: Dictionary = {}

static func texture(tex_name: String) -> Texture2D:
	var key := "tex|" + tex_name
	if _cache.has(key):
		return _cache[key]
	var t := load(TEX_PATH + tex_name) as Texture2D
	_cache[key] = t
	return t

## Untextured lit colour. Routes through the same curve and half-Lambert wrap
## as the textured world materials, so flat props bend with the town.
static func flat_lit(tint: Color) -> ShaderMaterial:
	var key := "flatlit|" + tint.to_html()
	if _cache.has(key):
		return _cache[key]
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/flat.gdshader")
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("use_curve", true)
	_cache[key] = m
	return m

## Untextured metallic colour (the buried axe, small hardware).
static func metal(tint: Color, metallic: float, roughness: float) -> ShaderMaterial:
	var key := "metal|%s|%s|%s" % [tint.to_html(), str(metallic), str(roughness)]
	if _cache.has(key):
		return _cache[key]
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/flat.gdshader")
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("metallic_value", metallic)
	m.set_shader_parameter("roughness_value", roughness)
	m.set_shader_parameter("use_curve", true)
	_cache[key] = m
	return m

## Flat glowing marker (quest ring, interactable rings). Unshaded so it reads at
## a glance, but still follows the world curve instead of hovering.
static func flat_glow(color: Color, opacity: float = 1.0) -> ShaderMaterial:
	var key := "glow|%s|%s" % [color.to_html(), str(opacity)]
	if _cache.has(key):
		return _cache[key]
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/glow.gdshader")
	m.set_shader_parameter("tint", color)
	m.set_shader_parameter("opacity", opacity)
	m.set_shader_parameter("use_curve", true)
	_cache[key] = m
	return m

static func world_material(tex_name: String, tint: Color = Color.WHITE, uv_scale: Vector2 = Vector2.ONE, emission: Color = Color.BLACK) -> ShaderMaterial:
	var key := "world|%s|%s|%s|%s" % [tex_name, tint.to_html(), str(uv_scale), emission.to_html()]
	if _cache.has(key):
		return _cache[key]
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/world.gdshader")
	m.set_shader_parameter("albedo_tex", texture(tex_name))
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("uv_scale", uv_scale)
	m.set_shader_parameter("emission_color", emission)
	m.set_shader_parameter("use_curve", true)
	_cache[key] = m
	return m

static func flat_material(tint: Color, uv_scale: Vector2 = Vector2(2, 2)) -> ShaderMaterial:
	return world_material("plaster.png", tint, uv_scale)

static func foliage_material(tex_name: String, tint: Color = Color.WHITE, uv_scale: Vector2 = Vector2.ONE, alpha_cut: float = 0.45) -> ShaderMaterial:
	var key := "foliage|%s|%s|%s|%s" % [tex_name, tint.to_html(), str(uv_scale), alpha_cut]
	if _cache.has(key):
		return _cache[key]
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/foliage.gdshader")
	m.set_shader_parameter("albedo_tex", texture(tex_name))
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("uv_scale", uv_scale)
	m.set_shader_parameter("use_curve", true)
	m.set_shader_parameter("alpha_cut", alpha_cut)
	_cache[key] = m
	return m

static func overlay_material(tex_name: String, tint: Color = Color.WHITE, uv_scale: Vector2 = Vector2.ONE, opacity: float = 1.0) -> ShaderMaterial:
	var key := "overlay|%s|%s|%s|%s" % [tex_name, tint.to_html(), str(uv_scale), opacity]
	if _cache.has(key):
		return _cache[key]
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/overlay.gdshader")
	m.set_shader_parameter("albedo_tex", texture(tex_name))
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("uv_scale", uv_scale)
	m.set_shader_parameter("opacity", opacity)
	m.set_shader_parameter("use_curve", true)
	m.render_priority = 2
	_cache[key] = m
	return m

static func shadow_material() -> ShaderMaterial:
	if _cache.has("shadow"):
		return _cache["shadow"]
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/shadow.gdshader")
	m.set_shader_parameter("albedo_tex", texture("blob_shadow.png"))
	m.set_shader_parameter("tint", Color(1, 1, 1, 0.52))
	m.set_shader_parameter("use_curve", 1.0)
	m.render_priority = 10
	_cache["shadow"] = m
	return m

static func unshaded_material(tex_name: String, tint: Color = Color.WHITE, use_curve: bool = false) -> ShaderMaterial:
	var key := "unshaded|%s|%s|%s" % [tex_name, tint.to_html(), str(use_curve)]
	if _cache.has(key):
		return _cache[key]
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/unshaded.gdshader")
	m.set_shader_parameter("albedo_tex", texture(tex_name))
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("use_curve", use_curve)
	_cache[key] = m
	return m

static func water_material() -> ShaderMaterial:
	if _cache.has("water"):
		return _cache["water"]
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/water.gdshader")
	m.set_shader_parameter("caustic_tex", texture("caustic.png"))
	m.set_shader_parameter("shallow_color", Color("#3FA6E0"))
	m.set_shader_parameter("deep_color", Color("#1757A8"))
	m.set_shader_parameter("foam_color", Color("#EAF8FF"))
	m.set_shader_parameter("alpha", 0.86)
	m.set_shader_parameter("rain_amount", 0.0)
	_cache["water"] = m
	return m

static func sphere(radius: float, height: float = -1.0, seg: int = 24, rings: int = 12) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = radius
	m.height = radius * 2.0 if height <= 0.0 else height
	m.radial_segments = seg
	m.rings = rings
	return m

static func capsule(radius: float, height: float, seg: int = 20, rings: int = 8) -> CapsuleMesh:
	var m := CapsuleMesh.new()
	m.radius = radius
	m.height = height
	m.radial_segments = seg
	m.rings = rings
	return m

static func cylinder(top: float, bottom: float, height: float, seg: int = 20) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = top
	m.bottom_radius = bottom
	m.height = height
	m.radial_segments = seg
	m.rings = 2
	return m

static func quad(size: Vector2) -> QuadMesh:
	var m := QuadMesh.new()
	m.size = size
	return m

static func _spow(x: float, e: float) -> float:
	return sign(x) * pow(abs(x), e)

## Rounded-box "superellipsoid" used for almost every prop. It keeps the soft
## toy-like silhouette of the reference without a single hard facet.
static func superellipsoid(radii: Vector3, roundness: float = 0.42, seg: int = 32, rings: int = 18) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(rings + 1):
		var v := -PI * 0.5 + PI * float(i) / float(rings)
		var cv := _spow(cos(v), roundness)
		var sv := _spow(sin(v), roundness)
		for j in range(seg + 1):
			var u := TAU * float(j) / float(seg)
			var cu := _spow(cos(u), roundness)
			var su := _spow(sin(u), roundness)
			var p := Vector3(radii.x * cv * cu, radii.y * sv, radii.z * cv * su)
			st.set_uv(Vector2(float(j) / float(seg), float(i) / float(rings)))
			st.add_vertex(p)
	for i in range(rings):
		for j in range(seg):
			var a := i * (seg + 1) + j
			var b := a + 1
			var c := a + seg + 1
			var d := c + 1
			st.add_index(a)
			st.add_index(b)
			st.add_index(c)
			st.add_index(b)
			st.add_index(d)
			st.add_index(c)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()

static func add_mesh(parent: Node, mesh: Mesh, mat: Material, pos: Vector3 = Vector3.ZERO, rot_deg: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE, node_name: String = "Mesh") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scl
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

static func blob_shadow(parent: Node, pos: Vector3, size: float, y: float = 0.035) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "BlobShadow"
	mi.mesh = quad(Vector2(size, size) * 0.72)
	mi.material_override = shadow_material()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.rotation_degrees = Vector3(-90, 0, 0)
	mi.position = Vector3(pos.x, maxf(y, 0.085), pos.z)
	parent.add_child(mi)
	return mi

static func ground_quad(parent: Node, tex_name: String, pos: Vector3, size: Vector2, uv_scale: Vector2 = Vector2.ONE, opacity: float = 1.0, y: float = 0.025) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = quad(size)
	mi.material_override = overlay_material(tex_name, Color.WHITE, uv_scale, opacity)
	mi.rotation_degrees = Vector3(-90, 0, 0)
	mi.position = Vector3(pos.x, y, pos.z)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

## The face quad follows the same diorama curve as the body meshes. A plain
## Sprite3D does not, so the head bends away from the camera while the face
## stays behind and ends up floating above the skull at distance.
static func face_material(tex: Texture2D) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/face_sprite.gdshader") as Shader
	m.set_shader_parameter("albedo_tex", tex)
	return m

static func apply_face_material(sprite: Sprite3D) -> void:
	if sprite == null:
		return
	sprite.material_override = face_material(sprite.texture)

static func set_face_texture(sprite: Sprite3D, tex_name: String) -> void:
	if sprite == null:
		return
	sprite.texture = texture(tex_name)
	var m := sprite.material_override as ShaderMaterial
	if m != null:
		m.set_shader_parameter("albedo_tex", sprite.texture)

static func face_sprite(parent: Node, tex_name: String, pos: Vector3, size: float, node_name: String = "Face") -> Sprite3D:
	var s := Sprite3D.new()
	s.name = node_name
	s.texture = texture(tex_name)
	s.pixel_size = size / 512.0
	s.position = pos
	s.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	s.shaded = false
	s.double_sided = false
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.no_depth_test = false
	parent.add_child(s)
	apply_face_material(s)
	return s

static func flat_label(parent: Node, text: String, pos: Vector3, size: int = 48, color: Color = Color.WHITE) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font_size = size
	l.pixel_size = 0.005
	l.position = pos
	l.modulate = color
	l.outline_size = 12
	l.outline_modulate = Color(0.12, 0.25, 0.2, 0.9)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = false
	parent.add_child(l)
	return l
