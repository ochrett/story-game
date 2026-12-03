extends Node3D

## Willow Bay - a soft painted island diorama built procedurally.
## All geometry/assets are original and generated inside this project.

const HALF_X := 27.0
const HALF_Z := 22.0
const WATER_Y := -3.0

@onready var player: CharacterBody3D = $Player

var _env: Environment
var _sky_material: ProceduralSkyMaterial
var _sun: DirectionalLight3D
var _clouds: Node3D
var _water_material: ShaderMaterial
var _cloud_drift := 0.0
var _view := "default"
var _flat_world := false

func _ready() -> void:
	_view = _read_view()
	_build_environment()
	_build_island()
	_build_water()
	_build_beach()
	_build_terrace()
	if "--no-paths" not in OS.get_cmdline_user_args():
		_build_paths()
	_build_plaza()
	if "--no-props" not in OS.get_cmdline_user_args():
		_build_town()
	_build_villagers()
	_build_clouds()
	_build_rain()
	_build_hud()
	_apply_view()
	var flag := _read_weather_flag()
	if flag != "day":
		_set_mode(flag)
		if flag == "rain":
			if _rain:
				_rain.emitting = true
			if _rain_overlay:
				_rain_overlay.visible = true
			_rain_amount = 1.0
			_water_material.set_shader_parameter("rain_amount", 1.0)
			var vis := player.get_node_or_null("Visual")
			if vis and vis.has_method("select_slot"):
				vis.call("select_slot", 4)
		_sky_blend = 1.0
		_apply_sky(_sky_to, 1.0)
	print("Willow Bay ready | view=", _view)

func _read_view() -> String:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--view="):
			return arg.split("=", true, 1)[1]
	return "default"

func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam:
		RenderingServer.global_shader_parameter_set("curve_camera_position", cam.global_position)
	if _flat_world:
		RenderingServer.global_shader_parameter_set("curve_strength", 0.0)
	_update_fishing(delta)
	if _sky_blend < 1.0:
		_sky_blend = minf(1.0, _sky_blend + delta * 0.8)
		_apply_sky(_sky_to, smoothstep(0.0, 1.0, _sky_blend))
	if _rain:
		_rain.position = _rain.position.lerp(player.global_position, 1.0 - exp(-4.0 * delta))
		_rain.position.y = player.global_position.y + 11.0
	_cloud_drift += delta
	if _clouds:
		var span := 150.0
		_clouds.position.x = fposmod(_cloud_drift * 0.55, span) - span * 0.5


# --------------------------------------------------------------------------
# Environment, sky and light
# --------------------------------------------------------------------------

func _build_environment() -> void:
	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	_sky_material = ProceduralSkyMaterial.new()
	_sky_material.sky_top_color = Color("#174CC2")
	_sky_material.sky_horizon_color = Color("#A8D8F4")
	_sky_material.sky_curve = 0.10
	_sky_material.sky_energy_multiplier = 1.0
	_sky_material.ground_bottom_color = Color("#5B9AC2")
	_sky_material.ground_horizon_color = Color("#BFE3F2")
	_sky_material.ground_curve = 0.05
	_sky_material.sun_angle_max = 8.0
	_sky_material.sun_curve = 0.08
	sky.sky_material = _sky_material
	_env.sky = sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color("#E6EEDD")
	_env.ambient_light_energy = 0.75
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_env.tonemap_exposure = 0.9
	_env.tonemap_white = 6.0
	_env.adjustment_enabled = true
	_env.adjustment_brightness = 1.0
	_env.adjustment_contrast = 1.05
	_env.adjustment_saturation = 1.0
	_env.glow_enabled = true
	_env.glow_intensity = 0.3
	_env.glow_strength = 1.0
	_env.glow_bloom = 0.08
	_env.glow_hdr_threshold = 1.0
	_env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	_env.ssao_enabled = false
	_env.ssil_enabled = false
	_env.ssr_enabled = false
	_env.sdfgi_enabled = false
	_env.volumetric_fog_enabled = false
	_env.fog_enabled = true
	_env.fog_mode = Environment.FOG_MODE_DEPTH
	_env.fog_light_color = Color("#D9EFFB")
	_env.fog_light_energy = 0.95
	_env.fog_density = 0.30
	_env.fog_depth_begin = 48.0
	_env.fog_depth_end = 230.0
	_env.fog_aerial_perspective = 0.12
	_env.fog_sky_affect = 0.28
	_env.fog_depth_curve = 1.2

	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	we.environment = _env
	add_child(we)

	_sun = DirectionalLight3D.new()
	_sun.name = "Sun"
	_sun.light_color = Color("#FFF2CF")
	_sun.light_energy = 0.98
	_sun.rotation_degrees = Vector3(-52, -32, 0)
	_sun.shadow_enabled = false
	_sun.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_AND_SKY
	add_child(_sun)

	var fill := DirectionalLight3D.new()
	fill.name = "Fill"
	fill.light_color = Color("#BFD8FF")
	fill.light_energy = 0.26
	fill.rotation_degrees = Vector3(-18, 150, 0)
	fill.shadow_enabled = false
	fill.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	add_child(fill)

# --------------------------------------------------------------------------
# Island, cliffs and ocean
# --------------------------------------------------------------------------

func _build_island() -> void:
	var top := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(HALF_X * 2.0, HALF_Z * 2.0)
	plane.subdivide_width = 27
	plane.subdivide_depth = 22
	top.mesh = plane
	top.name = "IslandTop"
	top.material_override = Style.world_material("grass.png", Color.WHITE, Vector2(12.0, 9.5))
	top.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(top)

	var floor_body := StaticBody3D.new()
	floor_body.name = "IslandFloor"
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(HALF_X * 2.0, 1.0, HALF_Z * 2.0)
	cs.shape = box
	floor_body.add_child(cs)
	floor_body.position = Vector3(0, -0.5, 0)
	add_child(floor_body)

	var cliff_mat := Style.world_material("cliff.png", Color.WHITE, Vector2(13.5, 1.3))
	# north wall only; the south side is a walkable sand beach
	for z in [-HALF_Z]:
		var wall := MeshInstance3D.new()
		var wm := PlaneMesh.new()
		wm.size = Vector2(HALF_X * 2.0, 5.2)
		wall.mesh = wm
		wall.material_override = cliff_mat
		wall.position = Vector3(0, -2.6, z)
		if z > 0.0:
			wall.rotation_degrees.y = 180.0
		wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(wall)
	# east and west walls
	for x in [-HALF_X, HALF_X]:
		var wall := MeshInstance3D.new()
		var wm := PlaneMesh.new()
		wm.size = Vector2(HALF_Z * 2.0, 5.2)
		wall.mesh = wm
		wall.material_override = cliff_mat
		wall.position = Vector3(x, -2.6, 0)
		wall.rotation_degrees.y = 90.0 if x < 0.0 else -90.0
		wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(wall)

	# sandy slope down to the water on the south shore, hiding the cliff wall
	var slope := MeshInstance3D.new()
	slope.name = "BeachSlope"
	var slope_mesh := PlaneMesh.new()
	slope_mesh.size = Vector2(HALF_X * 2.0, 12.0)
	slope_mesh.subdivide_width = 28
	slope_mesh.subdivide_depth = 8
	slope.mesh = slope_mesh
	slope.material_override = Style.world_material("sand.png", Color.WHITE, Vector2(13.5, 1.9))
	slope.rotation_degrees.x = 17.0
	slope.position = Vector3(0, -1.754, 27.74)
	slope.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(slope)
	# a soft sand seam hides the step where the lawn meets the slope
	var seam := MeshInstance3D.new()
	var sm := PlaneMesh.new()
	sm.size = Vector2(HALF_X * 2.0, 1.5)
	seam.mesh = sm
	seam.material_override = Style.world_material("sand.png", Color.WHITE, Vector2(14.5, 0.25))
	seam.position = Vector3(0, 0.028, HALF_Z - 0.35)
	seam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(seam)
	# the beach is walkable: a tilted slab sits flush under the sand
	_add_static_box(Vector3(HALF_X * 2.0, 0.8, 12.0), Vector3(0, -2.136, 27.74), Vector3(17.0, 0, 0))

	# rounded dirt lip along the three landward cliff edges
	var lip_mat := Style.world_material("grass.png", Color("#7FA85C"), Vector2(10, 0.5))
	for z in [-HALF_Z + 0.18]:
		var lip := MeshInstance3D.new()
		lip.mesh = Style.superellipsoid(Vector3(HALF_X - 0.6, 0.16, 0.30), 0.35, 40, 8)
		lip.material_override = lip_mat
		lip.position = Vector3(0, 0.03, z)
		lip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(lip)
	for x in [-HALF_X + 0.18, HALF_X - 0.18]:
		var lip := MeshInstance3D.new()
		lip.mesh = Style.superellipsoid(Vector3(0.30, 0.16, HALF_Z - 0.6), 0.35, 8, 40)
		lip.material_override = lip_mat
		lip.position = Vector3(x, 0.03, 0)
		lip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(lip)

	# invisible rails at the waterline keep the player safely on the island
	_add_static_box(Vector3(0.5, 4.0, HALF_Z * 2.0), Vector3(-HALF_X - 0.25, 1.2, 0))
	_add_static_box(Vector3(0.5, 4.0, HALF_Z * 2.0), Vector3(HALF_X + 0.25, 1.2, 0))
	_add_static_box(Vector3(HALF_X * 2.0, 4.0, 0.5), Vector3(0, 1.2, -HALF_Z - 0.25))
	_add_static_box(Vector3(HALF_X * 2.0, 4.0, 0.5), Vector3(0, -2.0, HALF_Z + 9.6))

	# a few distant soft islands for the horizon
	var far_grass := Style.world_material("grass.png", Color("#93BE8E"), Vector2(8, 8))
	var far_cliff := Style.world_material("cliff.png", Color("#C2D6C9"), Vector2(6, 2))
	for spec in [
		[Vector3(-78, -4.0, -92), Vector3(24, 7, 17)],
		[Vector3(85, -4.2, -75), Vector3(30, 9, 20)],
		[Vector3(12, -4.5, -140), Vector3(46, 12, 26)],
	]:
		var island := Node3D.new()
		island.name = "FarIsland"
		island.visible = _view != "overview"
		island.position = spec[0]
		var hill := MeshInstance3D.new()
		hill.mesh = Style.superellipsoid(spec[1], 0.42, 28, 16)
		hill.material_override = far_grass
		hill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		island.add_child(hill)
		var base := MeshInstance3D.new()
		base.mesh = Style.superellipsoid(Vector3(spec[1].x * 0.98, spec[1].y * 0.7, spec[1].z * 0.98), 0.35, 24, 12)
		base.material_override = far_cliff
		base.position = Vector3(0, -spec[1].y * 0.30, 0)
		base.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		island.add_child(base)
		add_child(island)

func _build_water() -> void:
	# seabed gives the water shader a depth gradient near the shore
	var seabed := MeshInstance3D.new()
	var bed := PlaneMesh.new()
	bed.size = Vector2(180, 180)
	bed.subdivide_width = 12
	bed.subdivide_depth = 12
	seabed.mesh = bed
	seabed.material_override = Style.world_material("sand.png", Color("#D8C79B"), Vector2(45, 45))
	seabed.position = Vector3(0, -10.0, 0)
	seabed.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(seabed)

	_water_material = Style.water_material()
	_water_material.set_shader_parameter("horizon_color", Color("#A8D8F4"))
	var water := MeshInstance3D.new()
	water.name = "Ocean"
	var plane := PlaneMesh.new()
	plane.size = Vector2(30000, 30000)
	plane.subdivide_width = 110
	plane.subdivide_depth = 110
	water.mesh = plane
	water.material_override = _water_material
	water.position = Vector3(0, WATER_Y, 0)
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)

func _build_beach() -> void:
	Style.ground_quad(self, "sand.png", Vector3(0, 0, 17.6), Vector2(50, 8.4), Vector2(12.5, 2.1), 1.0, 0.045)
	# a soft irregular tongue of sand reaching into the grass
	for spec in [
		[Vector3(-18, 0, 14.2), Vector2(12, 4.0)],
		[Vector3(7.5, 0, 14.2), Vector2(8.5, 3.2)],
		[Vector3(2, 0, 13.8), Vector2(10, 3.0)],
	]:
		var q := Style.ground_quad(self, "sand.png", spec[0], spec[1], Vector2(spec[1].x / 4.0, spec[1].y / 4.0), 0.95, 0.05)
		q.rotation_degrees.y = randf_range(-4, 4)
	# a single leaning palm frames the water side of the beach
	var shore_palm := Props.build_palm(self, Vector3(-3.8, _beach_y(29.2) - 0.16, 29.2), 3.8, -0.9)
	shore_palm.scale = Vector3.ONE * 0.76
	# scattered shells and a starfish
	for shell in [
		[Vector2(-1.4, 23.4), Color("#F4C8C2"), 0.9], [Vector2(0.9, 24.3), Color("#F7E7CF"), 1.3],
		[Vector2(3.1, 23.8), Color("#E9C3D8"), 0.7], [Vector2(4.0, 28.6), Color("#F6D9B8"), 1.1],
		[Vector2(8.9, 25.2), Color("#F3D3C8"), 1.5], [Vector2(10.4, 28.0), Color("#EFE2CE"), 0.6],
	]:
		var sz: float = shell[0].y
		var sm := Style.add_mesh(self, Style.superellipsoid(Vector3(0.095, 0.038, 0.12), 0.45, 14, 8),
			Style.flat_lit(shell[1]), Vector3(shell[0].x, _beach_y(sz) + 0.05, sz), Vector3(0, shell[2] * 90.0, 0))
		sm.name = "Shell"
	var star_y := _beach_y(27.0) + 0.06
	for i in range(5):
		var a := TAU * float(i) / 5.0
		Style.add_mesh(self, Style.superellipsoid(Vector3(0.045, 0.035, 0.20), 0.5, 10, 6),
			Style.flat_lit(Color("#E88A6A")), Vector3(6.9, star_y, 27.0) + Vector3(cos(a) * 0.14, 0, sin(a) * 0.14),
			Vector3(0, rad_to_deg(a), 0))
	# beach umbrella and towel
	var uy := _beach_y(26.4)
	var pole := Style.add_mesh(self, Style.cylinder(0.055, 0.075, 2.05, 10),
		Props.material("bark.png", Color("#C9A173"), Vector2(1, 1)), Vector3(7.6, uy + 1.02, 26.4))
	pole.name = "ParasolPole"
	var canopy := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.05
	cone.bottom_radius = 1.22
	cone.height = 0.46
	cone.radial_segments = 24
	canopy.mesh = cone
	canopy.material_override = Style.world_material("umbrella_green.png", Color.WHITE, Vector2(1, 1))
	canopy.position = Vector3(7.6, uy + 2.06, 26.4)
	add_child(canopy)
	Style.add_mesh(self, Style.cylinder(1.23, 1.23, 0.06, 24),
		Style.flat_lit(Color("#F6EBD0")), Vector3(7.6, uy + 1.82, 26.4))
	Style.add_mesh(self, Style.sphere(0.075, 0.12, 10, 6), Style.flat_lit(Color("#F0C045")), Vector3(7.6, uy + 2.33, 26.4))
	var ty := _beach_y(27.4)
	Style.add_mesh(self, Props.box(Vector3(1.55, 0.05, 2.5)), Style.flat_lit(Color("#F5DCA6")), Vector3(5.0, ty + 0.02, 27.4), Vector3(0, -14, 0))
	for i in range(3):
		Style.add_mesh(self, Props.box(Vector3(1.55, 0.055, 0.16)), Style.flat_lit(Color("#63A9A0")), Vector3(5.0, ty + 0.03, 26.6 + i * 0.72), Vector3(0, -14, 0))
	# footprints wander down to the water
	for i in range(12):
		var fz := 26.7 + i * 0.24
		var fx := 1.9 - i * 0.10 + (0.16 if i % 2 == 0 else -0.16)
		Style.add_mesh(self, Style.superellipsoid(Vector3(0.065, 0.012, 0.105), 0.5, 10, 6),
			Style.flat_lit(Color("#DCC794")), Vector3(fx, _beach_y(fz) + 0.02, fz), Vector3(17, 0, 0))


func _build_terrace() -> void:
	var top_y := 2.2
	var centre := Vector3(-11.5, top_y, -17.3)
	var size := Vector2(19.5, 13.0)
	var top := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = size
	plane.subdivide_width = 15
	plane.subdivide_depth = 9
	top.mesh = plane
	top.material_override = Style.world_material("grass.png", Color.WHITE, Vector2(4.9, 3.25))
	top.position = centre
	top.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(top)

	_add_static_box(Vector3(size.x, 0.4, size.y), centre + Vector3(0, -0.2, 0))
	var cliff_mat := Style.world_material("cliff.png", Color.WHITE, Vector2(4.9, 0.55))
	# front face
	var front := MeshInstance3D.new()
	var fm := PlaneMesh.new(); fm.size = Vector2(size.x, top_y)
	front.mesh = fm
	front.material_override = cliff_mat
	front.rotation_degrees.x = 90.0
	front.position = Vector3(centre.x, top_y * 0.5, centre.z + size.y * 0.5)
	add_child(front)
	# east side face
	var east := MeshInstance3D.new()
	var em := PlaneMesh.new(); em.size = Vector2(size.y, top_y)
	east.mesh = em
	east.material_override = cliff_mat
	east.rotation_degrees = Vector3(90, 90, 0)
	east.position = Vector3(centre.x + size.x * 0.5, top_y * 0.5, centre.z)
	add_child(east)
	# west side face
	var west := MeshInstance3D.new()
	var wm := PlaneMesh.new(); wm.size = Vector2(size.y, top_y)
	west.mesh = wm
	west.material_override = cliff_mat
	west.rotation_degrees = Vector3(90, -90, 0)
	west.position = Vector3(centre.x - size.x * 0.5, top_y * 0.5, centre.z)
	add_child(west)
	# supporting colliders for the open faces
	_add_static_box(Vector3(size.x, top_y, 0.4), Vector3(centre.x, top_y * 0.5, centre.z + size.y * 0.5))
	_add_static_box(Vector3(0.4, top_y, size.y), Vector3(centre.x + size.x * 0.5, top_y * 0.5, centre.z))
	_add_static_box(Vector3(0.4, top_y, size.y), Vector3(centre.x - size.x * 0.5, top_y * 0.5, centre.z))

	# grassy ramp up the front face
	var ramp_mesh := BoxMesh.new()
	ramp_mesh.size = Vector3(3.0, 0.28, 6.4)
	var ramp := MeshInstance3D.new()
	ramp.mesh = ramp_mesh
	ramp.material_override = Style.world_material("dirt.png", Color.WHITE, Vector2(3, 6))
	ramp.position = Vector3(-20.2, 1.0, -9.9)
	ramp.rotation_degrees.x = 19.5
	ramp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ramp)
	var ramp_body := StaticBody3D.new()
	var rcs := CollisionShape3D.new()
	var rbox := BoxShape3D.new()
	rbox.size = Vector3(3.0, 0.28, 6.4)
	rcs.shape = rbox
	ramp_body.add_child(rcs)
	ramp_body.position = ramp.position
	ramp_body.rotation_degrees.x = 19.5
	add_child(ramp_body)

	# rounded stone at the ramp foot
	Style.add_mesh(self, Style.superellipsoid(Vector3(2.2, 0.12, 0.6), 0.4, 24, 8), Style.world_material("plaster.png", Color("#C7B8A2")), Vector3(-20.2, 0.06, -6.6))

func _build_paths() -> void:
	# One continuous trail that wanders from the cottage door to the shore,
	# instead of a chain of loose blobs.
	var spots := [
		[Vector3(-7.9, 0, 0.6), Vector2(5.4, 4.2)],
		[Vector3(-7.4, 0, 0.9), Vector2(4.4, 3.6)],
		[Vector3(-7.0, 0, 1.2), Vector2(3.8, 3.2)],
		[Vector3(-6.4, 0, 1.7), Vector2(3.8, 3.2)],
		[Vector3(-5.7, 0, 2.4), Vector2(3.8, 3.2)],
		[Vector3(-5.0, 0, 3.1), Vector2(3.8, 3.2)],
		[Vector3(-4.2, 0, 3.8), Vector2(3.8, 3.2)],
		[Vector3(-3.4, 0, 4.4), Vector2(3.8, 3.2)],
		[Vector3(-2.6, 0, 4.9), Vector2(3.8, 3.2)],
		[Vector3(-1.8, 0, 5.3), Vector2(3.8, 3.2)],
		[Vector3(-1.0, 0, 5.7), Vector2(3.8, 3.2)],
		[Vector3(-0.2, 0, 6.4), Vector2(3.8, 3.2)],
		[Vector3(0.4, 0, 7.3), Vector2(3.8, 3.2)],
		[Vector3(0.7, 0, 8.3), Vector2(3.8, 3.2)],
		[Vector3(0.8, 0, 9.3), Vector2(3.8, 3.2)],
		[Vector3(0.8, 0, 10.3), Vector2(3.8, 3.2)],
		[Vector3(0.9, 0, 11.3), Vector2(3.8, 3.2)],
		[Vector3(1.2, 0, 12.3), Vector2(3.8, 3.2)],
		[Vector3(1.6, 0, 13.3), Vector2(3.8, 3.2)],
		[Vector3(2.0, 0, 14.3), Vector2(3.8, 3.2)],
	]
	for spot in spots:
		Style.ground_quad(self, "dirt_patch.png", spot[0], spot[1], Vector2(1.0, 1.0), 1.0, 0.065)
	# a sandy trail toward the shore
	# the spawn pad uses the same painted path texture, but without a second
	# transparent layer stacked under the player's shadow
	# Style.ground_quad(self, "dirt_patch.png", Vector3(0, 0, 14.0), Vector2(3.8, 3.0), Vector2(1, 1), 0.85, 0.07)

func _build_plaza() -> void:
	var centre := Vector3(7.0, 0.05, 2.0)
	var plane := PlaneMesh.new()
	plane.size = Vector2(13.0, 9.0)
	plane.subdivide_width = 4
	plane.subdivide_depth = 4
	var mi := MeshInstance3D.new()
	mi.mesh = plane
	mi.material_override = Style.world_material("plaza.png", Color("#EFE7D6"), Vector2(6.5, 4.5))
	mi.position = centre
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

	var stone := Style.world_material("plaster.png", Color("#C7B8A2"), Vector2(4, 1))
	Style.add_mesh(self, Style.superellipsoid(Vector3(6.7, 0.10, 0.22), 0.35, 36, 8), stone, centre + Vector3(0, 0.03, -4.5))
	Style.add_mesh(self, Style.superellipsoid(Vector3(6.7, 0.10, 0.22), 0.35, 36, 8), stone, centre + Vector3(0, 0.03, 4.5))
	Style.add_mesh(self, Style.superellipsoid(Vector3(0.22, 0.10, 4.5), 0.35, 8, 32), stone, centre + Vector3(-6.5, 0.03, 0))
	Style.add_mesh(self, Style.superellipsoid(Vector3(0.22, 0.10, 4.5), 0.35, 8, 32), stone, centre + Vector3(6.5, 0.03, 0))

func _build_clouds() -> void:
	_clouds = Node3D.new()
	_clouds.name = "Clouds"
	add_child(_clouds)
	var mat_top := Style.world_material("plaster.png", Color("#FFFDF5"), Vector2(1.4, 1.1))
	var mat_low := Style.world_material("plaster.png", Color("#E3EDF7"), Vector2(1.4, 1.1))
	var specs := [
		[Vector3(-30, 22.0, -118), 1.05],
		[Vector3(38, 24.0, -124), 1.15],
		[Vector3(86, 21.0, -96), 0.9],
		[Vector3(-90, 20.0, -86), 0.9],
		[Vector3(16, 19.0, 118), 1.15],
		[Vector3(-40, 21.0, 126), 1.0],
		[Vector3(56, 20.0, 132), 0.9],
	]
	for spec in specs:
		var cluster := Node3D.new()
		cluster.position = spec[0]
		cluster.scale = Vector3.ONE * spec[1]
		_clouds.add_child(cluster)
		var offsets := [
			[Vector3(0, 0.3, 0), 4.6, true],
			[Vector3(4.7, 0.0, 0.5), 3.6, true],
			[Vector3(-4.6, -0.1, -0.4), 3.4, false],
			[Vector3(1.4, 2.6, -0.8), 3.0, true],
			[Vector3(-2.1, 2.1, 0.7), 2.7, true],
			[Vector3(7.4, -0.4, -0.2), 2.4, false],
			[Vector3(-7.2, -0.5, 0.1), 2.2, false],
		]
		for o in offsets:
			var blob := MeshInstance3D.new()
			blob.mesh = Style.sphere(o[1], o[1] * 1.35, 24, 14)
			var mat: ShaderMaterial = mat_top if o[2] else mat_low
			blob.material_override = mat
			blob.position = o[0]
			blob.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			cluster.add_child(blob)

func _beach_y(z: float) -> float:
	return -(z - HALF_Z) * tan(deg_to_rad(17.0))

func _add_static_box(size: Vector3, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> StaticBody3D:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	cs.shape = box
	body.add_child(cs)
	body.position = pos
	body.rotation_degrees = rot_deg
	add_child(body)
	return body

# --------------------------------------------------------------------------
# Verification viewpoints
# --------------------------------------------------------------------------

func _axe_prism(points: PackedVector2Array, half_depth: float, mat: Material) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centre := Vector2(0.14, 0.0)
	var n := points.size()
	for side in [-1.0, 1.0]:
		var z: float = half_depth * float(side)
		for i in range(n):
			var p := points[i]
			var q := points[(i + 1) % n]
			if side > 0.0:
				st.add_vertex(Vector3(centre.x, centre.y, z))
				st.add_vertex(Vector3(p.x, p.y, z))
				st.add_vertex(Vector3(q.x, q.y, z))
			else:
				st.add_vertex(Vector3(centre.x, centre.y, z))
				st.add_vertex(Vector3(q.x, q.y, z))
				st.add_vertex(Vector3(p.x, p.y, z))
	for i in range(n):
		var p := points[i]
		var q := points[(i + 1) % n]
		st.add_vertex(Vector3(p.x, p.y, half_depth))
		st.add_vertex(Vector3(q.x, q.y, half_depth))
		st.add_vertex(Vector3(q.x, q.y, -half_depth))
		st.add_vertex(Vector3(p.x, p.y, half_depth))
		st.add_vertex(Vector3(q.x, q.y, -half_depth))
		st.add_vertex(Vector3(p.x, p.y, -half_depth))
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	return mi

func _apply_view() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	var rig := player.get_node("CameraPivot")
	match _view:
		"default":
			pass
		"house":
			player.global_position = Vector3(-6.3, 0.07, 1.5)
			player.rotation.y = PI * 0.82
			rig.reset()
			rig.debug_frame(Vector3(-1.8, 2.8, 6.5), Vector3(-7.4, 2.2, -0.2), 38.0)
		"overview":
			_flat_world = true
			for n in get_children():
				if n.name.begins_with("FarIsland"):
					(n as Node3D).visible = false
			player.global_position = Vector3(0, 0.07, 4.0)
			rig.reset()
			rig.debug_frame(Vector3(0, 56, 66), Vector3(0, -0.5, 4.0), 44.0)
		"talk":
			player.global_position = Vector3(0.6, 0.07, 9.6)
			player.rotation.y = deg_to_rad(-120.0)
			rig.reset()
			rig.debug_frame(Vector3(4.6, 1.55, 14.6), Vector3(1.6, 1.15, 10.2), 38.0)
			for v in get_tree().get_nodes_in_group("villager"):
				var villager := v as Node3D
				if villager and villager.has_method("set"):
					villager.set("locked_facing", true)
					villager.rotation.y = deg_to_rad(-115.0)
			var hud := get_tree().get_first_node_in_group("ui")
			if hud and hud.has_method("say"):
				hud.say("Barnaby", "If you find a golden axe by the cliffs, do bring it back, hm?")
		"shore":
			player.global_position = Vector3(2.3, _beach_y(26.0) + 0.07, 26.0)
			player.rotation.y = PI
			rig.reset()
			rig.debug_frame(Vector3(-3.8, 1.55, 20.8), Vector3(4.2, -0.15, 30.0), 40.0)
		"rain":
			player.global_position = Vector3(2.3, _beach_y(26.0) + 0.07, 26.0)
			player.rotation.y = PI
			rig.reset()
			rig.debug_frame(Vector3(-3.8, 1.55, 20.8), Vector3(4.2, -0.15, 30.0), 40.0)
		"plaza":
			for v in get_tree().get_nodes_in_group("villager"):
				(v as Node3D).visible = false
			player.global_position = Vector3(4.0, 0.07, 6.2)
			player.rotation.y = PI * 0.72
			rig.reset()
			rig.debug_frame(Vector3(0.5, 2.8, 11.8), Vector3(7.5, 1.7, 2.0), 38.0)
		"fence":
			player.global_position = Vector3(10.0, 0.07, 7.5)
			player.rotation.y = PI * 0.6
			rig.reset()
			rig.debug_frame(Vector3(4.5, 2.8, 13.0), Vector3(11.0, 1.5, 7.0), 38.0)
		"cliff":
			player.global_position = Vector3(18.2, 0.07, 15.2)
			player.visible = false
			rig.reset()
			rig.debug_frame(Vector3(18.6, 2.5, 14.8), Vector3(21.8, 1.25, 10.7), 38.0)
		"close":
			player.global_position = Vector3(-6.3, 0.07, 1.5)
			player.rotation.y = PI * 0.9
			rig.reset()
			rig.debug_frame(Vector3(-3.5, 2.2, 5.2), Vector3(-7.0, 1.5, 0.0), 34.0)
# --------------------------------------------------------------------------
# Town props
# --------------------------------------------------------------------------

func _build_town() -> void:
	Props.build_house(self, Vector3(-8.0, 0.0, -3.0))
	Props.build_mailbox(self, Vector3(-9.5, 0.0, 2.1))
	Props.build_fence_run(self, Vector3(-13.6, 0.0, 1.8), Vector3(-8.9, 0.0, 1.8))
	Props.build_fence_run(self, Vector3(-5.5, 0.0, 1.8), Vector3(-1.3, 0.0, 1.8))
	Props.build_fence_run(self, Vector3(-1.3, 0.0, 1.8), Vector3(-1.3, 0.0, 6.4))

	var trees := [
		[Vector3(-17.0, 0.0, -6.5), "cedar", 11],
		[Vector3(-20.0, 0.0, 6.0), "hardwood", 23],
		[Vector3(-13.0, 0.0, 10.5), "fruit", 31],
		[Vector3(-2.0, 0.0, -10.5), "cedar", 43],
		[Vector3(4.0, 0.0, -12.0), "cedar", 51],
		[Vector3(12.0, 0.0, -8.0), "hardwood", 67],
		[Vector3(18.5, 0.0, 7.0), "fruit", 73],
		[Vector3(9.0, 0.0, 15.5), "hardwood", 89],
		[Vector3(-16.0, 0.0, 17.0), "fruit", 97],
	]
	for spec in trees:
		var tree := Props.build_tree(self, spec[0], spec[1], spec[2])
		tree.add_to_group("tree")
		tree.set_meta("fruit", 3 if spec[1] == "fruit" else 0)

	for spec in [
		[Vector3(-12.3, 0.0, 0.4), 0.70],
		[Vector3(2.4, 0.0, -4.8), 0.62],
		[Vector3(-14.8, 0.0, 14.4), 0.78],
		[Vector3(15.0, 0.0, -4.0), 0.66],
		[Vector3(10.5, 0.0, 16.4), 0.55],
	]:
		Props.build_bush(self, spec[0], spec[1])

	for spec in [
		[Vector3(-5.2, 0.0, 8.6), 0.48],
		[Vector3(8.5, 0.0, 10.8), 0.38],
		[Vector3(-15.4, 0.0, 1.2), 0.42],
		[Vector3(11.6, 0.0, 8.6), 0.34],
	]:
		Props.build_rock(self, spec[0], spec[1])

	Props.build_lamp(self, Vector3(2.8, 0.0, 1.0))
	Props.build_lamp(self, Vector3(11.9, 0.0, 5.7))
	Props.build_atm(self, Vector3(11.5, 0.0, 1.3))
	Props.build_bench(self, Vector3(7.6, 0.0, -2.1), 180.0)
	Props.build_stall(self, Vector3(14.6, 0.0, 3.6), -24.0)
	var sign := Props.build_sign(self, Vector3(8.9, 0.0, 10.4), -154.0)
	sign.scale = Vector3.ONE * 0.48

	Props.build_flowers(self, Vector3(-12.5, 0.0, 2.8), "flower_red.png", 6, 0.9, 3)
	Props.build_flowers(self, Vector3(-4.0, 0.0, 2.8), "flower_yellow.png", 5, 0.8, 7)
	Props.build_flowers(self, Vector3(-6.6, 0.0, 6.4), "flower_pink.png", 7, 1.1, 13)
	Props.build_flowers(self, Vector3(-11.4, 0.0, 9.0), "flower_white.png", 6, 0.9, 17)
	Props.build_flowers(self, Vector3(1.8, 0.0, 7.4), "flower_red.png", 5, 0.7, 19)
	Props.build_flowers(self, Vector3(6.1, 0.0, 6.9), "flower_yellow.png", 6, 0.8, 23)
	Props.build_flowers(self, Vector3(13.8, 0.0, 0.0), "flower_pink.png", 5, 0.7, 29)
	Props.build_flowers(self, Vector3(9.0, 0.0, 8.0), "flower_white.png", 7, 0.9, 31)

	# a raised striped outcrop frames the east cliff and its golden axe
	var outcrop_mat := Style.world_material("grass.png", Color.WHITE, Vector2(1.6, 5.0))
	var ledge := MeshInstance3D.new()
	var lp := PlaneMesh.new()
	lp.size = Vector2(3.2, 15.0)
	ledge.mesh = lp
	ledge.material_override = outcrop_mat
	ledge.position = Vector3(25.4, 2.2, 13.0)
	add_child(ledge)
	Style.add_mesh(self, Style.superellipsoid(Vector3(1.9, 0.13, 7.5), 0.4, 28, 8),
		Style.world_material("grass.png", Color("#A8D07E"), Vector2(1.1, 4.4)), Vector3(25.4, 2.16, 13.0))
	var face_mat := Style.world_material("cliff.png", Color.WHITE, Vector2(7.0, 1.0))
	var face := MeshInstance3D.new()
	var fp := PlaneMesh.new()
	fp.size = Vector2(15.0, 2.2)
	face.mesh = fp
	face.material_override = face_mat
	face.rotation_degrees = Vector3(90, -90, 0)
	face.position = Vector3(23.8, 1.1, 13.0)
	add_child(face)
	for z in [5.5, 20.5]:
		var side := MeshInstance3D.new()
		var sp := PlaneMesh.new()
		sp.size = Vector2(3.2, 2.2)
		side.mesh = sp
		side.material_override = face_mat
		side.rotation_degrees = Vector3(90, 0, 0) if z > 13.0 else Vector3(90, 180, 0)
		side.position = Vector3(25.4, 1.1, z)
		add_child(side)
	_add_static_box(Vector3(3.2, 2.2, 15.0), Vector3(25.4, 1.1, 13.0))

	# a boulder and a bush soften the end of the outcrop
	Style.add_mesh(self, Style.sphere(0.95, 1.05, 20, 12),
		Style.world_material("cliff.png", Color("#D5C3B0"), Vector2(1.2, 1.2)), Vector3(23.0, 0.5, 18.6),
		Vector3(0, 24, 0), Vector3(1.15, 0.8, 0.9))

	# the golden axe, still buried in a stump by the east cliff
	var stump := Vector3(21.6, 0.0, 10.6)
	var bark_mat := Style.world_material("bark.png", Color("#C9A173"), Vector2(2, 1))
	Style.add_mesh(self, Style.cylinder(0.42, 0.54, 0.66, 18), bark_mat, stump + Vector3(0, 0.33, 0))
	Style.add_mesh(self, Style.cylinder(0.41, 0.41, 0.07, 18),
		Style.flat_lit(Color("#E8CD9F")), stump + Vector3(0, 0.67, 0))
	for k in range(3):
		var a := TAU * k / 3.0
		Style.add_mesh(self, Style.cylinder(0.10, 0.17, 0.30, 8), bark_mat,
			stump + Vector3(cos(a) * 0.46, 0.11, sin(a) * 0.46), Vector3(0, 0, 0))
	var axe_wood := Style.world_material("bark.png", Color("#D9B07E"), Vector2(1, 2))
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color("#D19A24")
	gold.metallic = 0.45
	gold.roughness = 0.40
	gold.cull_mode = BaseMaterial3D.CULL_DISABLED
	var gold_edge := StandardMaterial3D.new()
	gold_edge.albedo_color = Color("#F5C84F")
	gold_edge.metallic = 0.35
	gold_edge.roughness = 0.22
	gold_edge.cull_mode = BaseMaterial3D.CULL_DISABLED
	Style.add_mesh(self, Style.cylinder(0.040, 0.058, 1.55, 10), axe_wood,
		stump + Vector3(0.20, 1.15, 0.03), Vector3(0, 0, -22))
	Style.add_mesh(self, Style.cylinder(0.070, 0.070, 0.10, 10), gold,
		stump + Vector3(0.46, 1.80, 0.03), Vector3(0, 0, -22))
	Style.add_mesh(self, Style.cylinder(0.062, 0.062, 0.28, 10),
		Style.flat_lit(Color("#6B4326")), stump + Vector3(0.11, 0.72, 0.03), Vector3(0, 0, -22))
	var head := _axe_prism(PackedVector2Array([
		Vector2(-0.06, -0.05), Vector2(0.08, -0.08), Vector2(0.22, -0.24), Vector2(0.32, -0.34),
		Vector2(0.42, -0.28), Vector2(0.50, -0.12), Vector2(0.52, 0.0), Vector2(0.50, 0.10),
		Vector2(0.44, 0.24), Vector2(0.36, 0.26), Vector2(0.24, 0.18), Vector2(0.08, 0.08),
		Vector2(-0.06, 0.05),
	]), 0.058, gold)
	head.position = stump + Vector3(0.49, 1.87, 0.03)
	head.rotation_degrees = Vector3(0, -35, -22)
	add_child(head)
	var edge := _axe_prism(PackedVector2Array([
		Vector2(0.36, 0.20), Vector2(0.44, 0.24), Vector2(0.50, 0.10), Vector2(0.52, 0.0),
		Vector2(0.50, -0.12), Vector2(0.42, -0.28), Vector2(0.32, -0.34), Vector2(0.38, -0.24),
		Vector2(0.44, -0.12), Vector2(0.46, 0.0), Vector2(0.44, 0.10), Vector2(0.39, 0.19),
	]), 0.064, gold_edge)
	edge.position = head.position
	edge.rotation_degrees = Vector3(0, -35, -22)
	add_child(edge)
	Style.blob_shadow(self, stump + Vector3(0.12, 0.02, 0), 1.05)
	var glint := OmniLight3D.new()
	glint.light_color = Color("#FFD98A")
	glint.light_energy = 0.28
	glint.omni_range = 2.4
	glint.position = stump + Vector3(0.35, 1.55, 0.1)
	add_child(glint)
	for spec in [
		[Vector3(19.8, 0.0, 14.0), 0.38],
		[Vector3(24.1, 0.0, 7.2), 0.30],
		[Vector3(22.3, 0.0, 13.2), 0.24],
	]:
		Props.build_rock(self, spec[0], spec[1])
	Props.build_flowers(self, Vector3(19.4, 0.0, 8.6), "flower_yellow.png", 5, 0.8, 41)
	Props.build_flowers(self, Vector3(23.0, 0.0, 5.6), "flower_white.png", 4, 0.7, 43)
	Props.build_flowers(self, Vector3(20.2, 0.0, 12.4), "flower_pink.png", 3, 0.6, 47)

	# stepping stones from the gate to the front door
	for i in range(3):
		Style.ground_quad(self, "plaster.png", Vector3(-7.6 + i * 0.15, 0.0, 0.9 - i * 0.45), Vector2(0.9, 0.62), Vector2(0.9, 0.6), 0.9, 0.075)

# --------------------------------------------------------------------------
# Neighbours
# --------------------------------------------------------------------------

func _build_villagers() -> void:
	var boar_script := load("res://scripts/villager.gd")
	var boar: CharacterBody3D = boar_script.new()
	boar.villager_name = "Barnaby"
	boar.face_texture = "face_boar.png"
	boar.coat = Color("#B98558")
	boar.shirt = Color("#7FB6D8")
	boar.snout = true
	boar.home = Vector3(3.0, 0.0, 9.0)
	boar.greeting = [
		"Oh! A new face. Welcome to Willow Bay.",
		"I keep an eye on the plaza. The ATM has been acting up again.",
		"If you find a golden axe by the cliffs, do bring it back, hm?",
	]
	add_child(boar)
	boar.position = boar.home

	var pig: CharacterBody3D = boar_script.new()
	pig.villager_name = "Poppy"
	pig.face_texture = "face_pig.png"
	pig.coat = Color("#F2A9B8")
	pig.shirt = Color("#F7D98E")
	pig.snout = true
	pig.home = Vector3(4.3, _beach_y(25.0), 25.0)
	pig.greeting = [
		"Sniff sniff... the clovers smell lovely today.",
		"Have you tried fishing off the south shore?",
		"Rain or shine, a walk by the water is the best.",
	]
	add_child(pig)
	pig.position = pig.home

# --------------------------------------------------------------------------
# Fishing
# --------------------------------------------------------------------------

var _bobber: Node3D
var _line: MeshInstance3D
var _fishing := false
var _hooked := false
var _bob_time := 0.0
var _bite_at := 0.0
var _bob_home := Vector3.ZERO

func fishing_allowed(player: Node3D) -> bool:
	return player.global_position.z > 13.6 and absf(player.global_position.x) < HALF_X - 1.0

func _cast_line(player: Node3D) -> void:
	if _fishing:
		return
	if not fishing_allowed(player):
		_flash_bubble("Stand on the beach to cast.", 2.0)
		return
	_fishing = true
	_hooked = false
	_bob_time = 0.0
	_bite_at = randf_range(2.2, 4.2)
	var ahead := -player.global_transform.basis.z
	ahead.y = 0.0
	ahead = ahead.normalized()
	_bob_home = player.global_position + Vector3(ahead.x, 0, ahead.z) * 2.6
	_bob_home.y = WATER_Y + 0.10
	if _bobber == null:
		_bobber = Node3D.new()
		_bobber.name = "Bobber"
		add_child(_bobber)
		Style.add_mesh(_bobber, Style.sphere(0.12, 0.24, 16, 8), Style.flat_lit(Color("#E84B44")), Vector3(0, -0.06, 0))
		Style.add_mesh(_bobber, Style.sphere(0.12, 0.10, 16, 6), Style.flat_lit(Color("#FBF7EE")), Vector3(0, 0.05, 0))
		_line = Style.add_mesh(self, Style.cylinder(0.012, 0.012, 1.0, 6), Style.flat_lit(Color("#F2F4F7")))
	_line.visible = true
	_bobber.visible = true
	_bobber.global_position = _bob_home + Vector3(0, 0, 0)
	var tw := create_tween()
	_bobber.scale = Vector3.ONE * 0.2
	tw.tween_property(_bobber, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	play_sfx("splash")
	_flash_bubble("Cast! Press E when it bites.", 2.4)

func _update_fishing(delta: float) -> void:
	if not _fishing or _bobber == null:
		return
	_bob_time += delta
	var bob := sin(_bob_time * 3.2) * 0.035
	if _hooked:
		bob = (-absf(sin(_bob_time * 14.0)) * 0.22) - 0.02
	_bobber.global_position = _bob_home + Vector3(0, bob, 0)
	if not _hooked and _bob_time > _bite_at:
		_hooked = true
		play_sfx("blip")
		_flash_bubble("!", 2.0)
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var tip := player.global_position + Vector3(0, 1.15, 0)
	var mid := (tip + _bobber.global_position) * 0.5
	_line.global_position = mid
	var d := tip - _bobber.global_position
	_line.scale = Vector3(1, d.length(), 1)
	_line.look_at_from_position(mid, _bobber.global_position, Vector3.UP)
	_line.rotate_object_local(Vector3.RIGHT, PI * 0.5)

func _reel_in(caught: bool) -> void:
	_fishing = false
	_hooked = false
	if _bobber:
		_bobber.visible = false
	if _line:
		_line.visible = false
	if caught:
		play_sfx("pop")
		_flash_bubble("You caught a sea bass! Not bad.", 2.6)
	else:
		_flash_bubble("...it got away.", 1.8)

# --------------------------------------------------------------------------
# Tools
# --------------------------------------------------------------------------

const SFX := {
	"blip": "res://audio/sfx_blip.wav",
	"pop": "res://audio/sfx_pop.wav",
	"axe": "res://audio/sfx_axe.wav",
	"splash": "res://audio/sfx_splash.wav",
}

func play_sfx(key: String) -> void:
	var path: String = SFX.get(key, "")
	if path == "":
		return
	var s := AudioStreamPlayer.new()
	s.stream = load(path)
	s.volume_db = -8.0
	add_child(s)
	s.finished.connect(s.queue_free)
	s.play()

func tool_used(visual: Node, tool_name: String, player: Node3D) -> void:
	match tool_name:
		"Axe", "Golden Axe":
			play_sfx("axe")
			_swing_at_trees(player, tool_name == "Golden Axe")
		"Fishing Rod":
			_cast_line(player)
		_:
			play_sfx("pop")

func _swing_at_trees(player: Node3D, golden: bool) -> void:
	var nearest: Node3D = null
	var best := 2.9
	for tree in get_tree().get_nodes_in_group("tree"):
		var t := tree as Node3D
		var d := Vector2(t.global_position.x - player.global_position.x, t.global_position.z - player.global_position.z).length()
		if d < best:
			best = d
			nearest = t
	if nearest == null:
		_flash_bubble("Nothing to chop here.", 1.6)
		return
	var count: int = int(nearest.get_meta("fruit", 0))
	if count > 0:
		nearest.set_meta("fruit", count - 1)
		var fruit := Style.add_mesh(nearest, Style.sphere(0.14, 0.28, 12, 8), Style.flat_lit(Color("#EA5E4C")), Vector3(0, 0.5, 0))
		var tw := create_tween()
		tw.tween_property(fruit, "position", Vector3(randf_range(-0.8, 0.8), 0.1, randf_range(-0.8, 0.8)), 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(fruit, "scale", Vector3.ONE * 0.01, 0.45)
		tw.tween_callback(fruit.queue_free)
		play_sfx("pop")
		_flash_bubble("You got a piece of fruit!", 2.0)
		return
	var shake := create_tween()
	for i in range(2):
		shake.tween_property(nearest, "rotation:z", 0.05, 0.07)
		shake.tween_property(nearest, "rotation:z", -0.05, 0.09)
	shake.tween_property(nearest, "rotation:z", 0.0, 0.08)
	_flash_bubble("The tree is empty... for now.", 1.8)

func _flash_bubble(text: String, seconds: float) -> void:
	var ui := get_tree().get_first_node_in_group("ui")
	if ui and ui.has_method("say"):
		ui.say("", text)
		if ui.has_method("auto_close"):
			ui.auto_close(seconds)

# --------------------------------------------------------------------------
# Weather and time of day
# --------------------------------------------------------------------------

const SKY_DAY := {"top": "#2E7BE0", "horizon": "#BFE4FA", "sun": "#FFF2CF", "sun_e": 0.98,
	"amb": "#E6EEDD", "amb_e": 0.70, "fog": "#D6ECFB", "grnd": "#7FB88A"}
const SKY_DUSK := {"top": "#4A4C9A", "horizon": "#F8B279", "sun": "#FFC48A", "sun_e": 0.80,
	"amb": "#F0D3C2", "amb_e": 0.62, "fog": "#F2C7A8", "grnd": "#7C7A6A"}
const SKY_NIGHT := {"top": "#101A44", "horizon": "#2C3D77", "sun": "#9FB4E8", "sun_e": 0.45,
	"amb": "#8FA2D8", "amb_e": 0.52, "fog": "#2A3A72", "grnd": "#24304F"}
const SKY_RAIN := {"top": "#5A7A9C", "horizon": "#B9CAD8", "sun": "#DCE6F0", "sun_e": 0.62,
	"amb": "#C3D2DE", "amb_e": 0.74, "fog": "#B9CBDA", "grnd": "#6E8E88"}

var _mode := "day"
var _sky_to: Dictionary = SKY_DAY
var _sky_from: Dictionary = SKY_DAY
var _sky_blend := 1.0
var _rain: GPUParticles3D
var _rain_overlay: CanvasLayer
var _rain_amount := 0.0

func _set_mode(mode: String) -> void:
	_mode = mode
	_sky_from = _current_sky()
	match mode:
		"dusk":
			_sky_to = SKY_DUSK
		"night":
			_sky_to = SKY_NIGHT
		"rain":
			_sky_to = SKY_RAIN
		_:
			_sky_to = SKY_DAY
	_sky_blend = 0.0

func _current_sky() -> Dictionary:
	return {"top": _sky_material.sky_top_color.to_html(), "horizon": _sky_material.sky_horizon_color.to_html(),
		"sun": _sun.light_color.to_html(), "sun_e": _sun.light_energy,
		"amb": _env.ambient_light_color.to_html(), "amb_e": _env.ambient_light_energy,
		"fog": _env.fog_light_color.to_html(), "grnd": _sky_material.ground_horizon_color.to_html()}

func _apply_sky(d: Dictionary, k: float) -> void:
	_sky_material.sky_top_color = Color(_sky_from.top).lerp(Color(d.top), k)
	_sky_material.sky_horizon_color = Color(_sky_from.horizon).lerp(Color(d.horizon), k)
	if _water_material:
		_water_material.set_shader_parameter("horizon_color", _sky_material.sky_horizon_color)
	_sky_material.ground_horizon_color = _sky_material.sky_horizon_color
	_sun.light_color = Color(_sky_from.sun).lerp(Color(d.sun), k)
	_sun.light_energy = lerpf(_sky_from.sun_e, d.sun_e, k)
	_env.ambient_light_color = Color(_sky_from.amb).lerp(Color(d.amb), k)
	_env.ambient_light_energy = lerpf(_sky_from.amb_e, d.amb_e, k)
	_env.fog_light_color = Color(_sky_from.fog).lerp(Color(d.fog), k)
	var saturation := 1.0
	if _mode == "rain":
		saturation = lerpf(1.0, 0.82, k)
	elif _mode == "night":
		saturation = lerpf(1.0, 0.9, k)
	_env.adjustment_saturation = saturation

func _build_rain() -> void:
	_rain = GPUParticles3D.new()
	_rain.name = "Rain"
	_rain.amount = 1600
	_rain.lifetime = 1.9
	_rain.visibility_aabb = AABB(Vector3(-34, -16, -34), Vector3(68, 34, 68))
	_rain.position = Vector3(0, 0, 0)
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(26, 2, 26)
	pm.direction = Vector3(0.18, -1, 0.05)
	pm.spread = 3.0
	pm.initial_velocity_min = 17.0
	pm.initial_velocity_max = 22.0
	pm.gravity = Vector3(0, -9, 0)
	_rain.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.075, 0.85)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = Style.texture("rain_streak.png")
	mat.albedo_color = Color(0.90, 0.95, 1.0, 0.85)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	q.material = mat
	_rain.draw_pass_1 = q
	_rain.emitting = false
	add_child(_rain)

	_rain_overlay = CanvasLayer.new()
	_rain_overlay.name = "RainOverlay"
	_rain_overlay.layer = 2
	_rain_overlay.visible = false
	add_child(_rain_overlay)
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var overlay_mat := ShaderMaterial.new()
	overlay_mat.shader = load("res://shaders/rain_overlay.gdshader")
	overlay_mat.set_shader_parameter("intensity", 1.0)
	rect.material = overlay_mat
	_rain_overlay.add_child(rect)

func _read_weather_flag() -> String:
	for arg in OS.get_cmdline_user_args():
		if arg == "--view=rain":
			return "rain"
		if arg == "--rain":
			return "rain"
		if arg == "--dusk":
			return "dusk"
		if arg == "--night":
			return "night"
	return "day"

func _unhandled_input(event: InputEvent) -> void:
	if _fishing and event.is_action_pressed("interact"):
		var ui := get_tree().get_first_node_in_group("ui")
		if ui and ui.get("dialogue_open"):
			return
		_reel_in(_hooked)
		get_viewport().set_input_as_handled()

func _build_hud() -> void:
	var hud: CanvasLayer = load("res://scripts/hud.gd").new()
	add_child(hud)
	_start_audio()

func _start_audio() -> void:
	var amb := "res://audio/ambience_rain.wav" if _read_weather_flag() == "rain" else "res://audio/ambience_waves.wav"
	for spec in [["res://audio/music_day.wav", -16.0], [amb, -13.0]]:
		var p := AudioStreamPlayer.new()
		p.stream = load(spec[0])
		p.volume_db = spec[1]
		p.autoplay = true
		if p.stream is AudioStreamWAV:
			(p.stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
		add_child(p)
		p.play()
