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
	_build_hud()
	_apply_view()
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
	_cloud_drift += delta
	if _clouds:
		_clouds.position.x = sin(_cloud_drift * 0.006) * 8.0 + _cloud_drift * 0.18
		if _clouds.position.x > 90.0:
			_clouds.position.x = -90.0

# --------------------------------------------------------------------------
# Environment, sky and light
# --------------------------------------------------------------------------

func _build_environment() -> void:
	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	_sky_material = ProceduralSkyMaterial.new()
	_sky_material.sky_top_color = Color("#174CC2")
	_sky_material.sky_horizon_color = Color("#9ACDF5")
	_sky_material.sky_curve = 0.12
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
	_env.ambient_light_energy = 0.68
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_env.tonemap_exposure = 0.9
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
	_env.fog_light_color = Color("#CFE8FA")
	_env.fog_light_energy = 0.9
	_env.fog_density = 1.0
	_env.fog_aerial_perspective = 0.25
	_env.fog_sky_affect = 0.35
	_env.fog_depth_begin = 58.0
	_env.fog_depth_end = 210.0
	_env.fog_depth_curve = 1.2

	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	we.environment = _env
	add_child(we)

	_sun = DirectionalLight3D.new()
	_sun.name = "Sun"
	_sun.light_color = Color("#FFF2CF")
	_sun.light_energy = 0.95
	_sun.rotation_degrees = Vector3(-52, -32, 0)
	_sun.shadow_enabled = false
	_sun.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_AND_SKY
	add_child(_sun)

	var fill := DirectionalLight3D.new()
	fill.name = "Fill"
	fill.light_color = Color("#BFD8FF")
	fill.light_energy = 0.15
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
	# north and south walls
	for z in [-HALF_Z, HALF_Z]:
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

	# rounded dirt lip along the three landward cliff edges
	var lip_mat := Style.world_material("dirt.png", Color.WHITE, Vector2(16, 1))
	for z in [-HALF_Z + 0.18, HALF_Z - 0.18]:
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
	_add_static_box(Vector3(HALF_X * 2.0, 4.0, 0.5), Vector3(0, 1.2, HALF_Z + 0.25))

	# a few distant soft islands for the horizon
	var far_grass := Style.world_material("grass.png", Color("#7FB979"), Vector2(8, 8))
	var far_cliff := Style.world_material("cliff.png", Color("#C9A7A0"), Vector2(8, 2))
	for spec in [
		[Vector3(-78, -4.0, -92), Vector3(24, 7, 17)],
		[Vector3(85, -4.2, -75), Vector3(30, 9, 20)],
		[Vector3(12, -4.5, -140), Vector3(46, 12, 26)],
	]:
		var island := Node3D.new()
		island.position = spec[0]
		var hill := MeshInstance3D.new()
		hill.mesh = Style.superellipsoid(spec[1], 0.42, 28, 16)
		hill.material_override = far_grass
		hill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		island.add_child(hill)
		var base := MeshInstance3D.new()
		base.mesh = Style.superellipsoid(Vector3(spec[1].x * 0.98, spec[1].y * 0.7, spec[1].z * 0.98), 0.35, 24, 12)
		base.material_override = far_cliff
		base.position = Vector3(0, -spec[1].y * 0.6, 0)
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
	seabed.position = Vector3(0, -4.6, 0)
	seabed.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(seabed)

	_water_material = Style.water_material()
	var water := MeshInstance3D.new()
	water.name = "Ocean"
	var plane := PlaneMesh.new()
	plane.size = Vector2(520, 520)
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
		[Vector3(16, 0, 14.0), Vector2(14, 4.5)],
		[Vector3(2, 0, 13.8), Vector2(10, 3.0)],
	]:
		var q := Style.ground_quad(self, "sand.png", spec[0], spec[1], Vector2(spec[1].x / 4.0, spec[1].y / 4.0), 0.95, 0.05)
		q.rotation_degrees.y = randf_range(-4, 4)

func _build_terrace() -> void:
	var top_y := 2.2
	var centre := Vector3(-11.5, top_y, -17.3)
	var size := Vector2(15.0, 8.6)
	var top := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = size
	plane.subdivide_width = 15
	plane.subdivide_depth = 9
	top.mesh = plane
	top.material_override = Style.world_material("grass.png", Color.WHITE, Vector2(3.75, 2.15))
	top.position = centre
	top.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(top)

	_add_static_box(Vector3(size.x, 0.4, size.y), centre + Vector3(0, -0.2, 0))
	var cliff_mat := Style.world_material("cliff.png", Color.WHITE, Vector2(3.75, 0.55))
	# front face
	var front := MeshInstance3D.new()
	var fm := PlaneMesh.new(); fm.size = Vector2(size.x, top_y)
	front.mesh = fm
	front.material_override = cliff_mat
	front.position = Vector3(centre.x, top_y * 0.5, centre.z + size.y * 0.5)
	add_child(front)
	# east side face
	var east := MeshInstance3D.new()
	var em := PlaneMesh.new(); em.size = Vector2(size.y, top_y)
	east.mesh = em
	east.material_override = cliff_mat
	east.rotation_degrees.y = -90
	east.position = Vector3(centre.x + size.x * 0.5, top_y * 0.5, centre.z)
	add_child(east)
	# west side face
	var west := MeshInstance3D.new()
	var wm := PlaneMesh.new(); wm.size = Vector2(size.y, top_y)
	west.mesh = wm
	west.material_override = cliff_mat
	west.rotation_degrees.y = 90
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
	ramp.position = Vector3(-9.0, 1.0, -9.9)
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
	Style.add_mesh(self, Style.superellipsoid(Vector3(2.2, 0.12, 0.6), 0.4, 24, 8), Style.world_material("plaster.png", Color("#C7B8A2")), Vector3(-9.0, 0.06, -6.6))

func _build_paths() -> void:
	var spots := [
		[Vector3(-8.0, 0, 0.2), Vector2(6.0, 4.8)],
		[Vector3(-6.5, 0, 1.7), Vector2(5.6, 4.2)],
		[Vector3(-4.2, 0, 3.1), Vector2(5.2, 4.0)],
		[Vector3(-1.4, 0, 4.2), Vector2(5.4, 4.0)],
		[Vector3(1.8, 0, 5.0), Vector2(5.0, 3.8)],
		[Vector3(4.0, 0, 4.5), Vector2(4.4, 3.6)],
		[Vector3(0.0, 0, 9.8), Vector2(4.6, 3.8)],
		[Vector3(0.0, 0, 12.0), Vector2(4.0, 3.0)],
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
	mi.material_override = Style.world_material("plaza.png", Color.WHITE, Vector2(6.5, 4.5))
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
		[Vector3(-30, 16.5, -108), 1.55],
		[Vector3(36, 18.0, -116), 1.7],
		[Vector3(86, 14.5, -76), 1.25],
		[Vector3(-90, 15.0, -60), 1.35],
		[Vector3(24, 20.0, 88), 1.55],
		[Vector3(-64, 18.0, 92), 1.3],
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

func _apply_view() -> void:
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
			player.global_position = Vector3(0, 0.07, 4.0)
			rig.reset()
			rig.debug_frame(Vector3(0, 38, 38), Vector3(0, 0, 1.0), 36.0)
		"talk":
			player.global_position = Vector3(1.35, 0.07, 9.35)
			player.rotation.y = -PI * 0.5
			rig.reset()
			rig.debug_frame(Vector3(6.4, 2.1, 13.2), Vector3(2.3, 1.3, 8.9), 36.0)
		"shore":
			player.global_position = Vector3(3.0, 0.07, 16.5)
			player.rotation.y = PI
			rig.reset()
			rig.debug_frame(Vector3(-3.6, 2.6, 12.2), Vector3(4.0, 1.3, 19.2), 38.0)
		"rain":
			player.global_position = Vector3(3.0, 0.07, 16.5)
			player.rotation.y = PI
			rig.reset()
			rig.debug_frame(Vector3(-3.6, 2.6, 12.2), Vector3(4.0, 1.3, 19.2), 38.0)
		"plaza":
			player.global_position = Vector3(4.0, 0.07, 6.2)
			player.rotation.y = PI * 0.72
			rig.reset()
			rig.debug_frame(Vector3(0.5, 2.8, 11.8), Vector3(7.5, 1.7, 2.0), 38.0)
		"fence":
			player.global_position = Vector3(10.0, 0.07, 7.5)
			player.rotation.y = PI * 0.6
			rig.reset()
			rig.debug_frame(Vector3(4.5, 2.8, 13.0), Vector3(11.0, 1.5, 7.0), 38.0)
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
		Props.build_tree(self, spec[0], spec[1], spec[2])

	for spec in [
		[Vector3(-12.3, 0.0, 0.4), 0.70],
		[Vector3(2.4, 0.0, -4.8), 0.62],
		[Vector3(-14.8, 0.0, 14.4), 0.78],
		[Vector3(15.0, 0.0, -4.0), 0.66],
		[Vector3(2.2, 0.0, 16.4), 0.55],
	]:
		Props.build_bush(self, spec[0], spec[1])

	for spec in [
		[Vector3(-5.2, 0.0, 8.6), 0.48],
		[Vector3(3.0, 0.0, 10.6), 0.38],
		[Vector3(-15.4, 0.0, 1.2), 0.42],
		[Vector3(11.6, 0.0, 8.6), 0.34],
	]:
		Props.build_rock(self, spec[0], spec[1])

	Props.build_lamp(self, Vector3(2.8, 0.0, 1.0))
	Props.build_lamp(self, Vector3(11.9, 0.0, 5.7))
	Props.build_atm(self, Vector3(11.5, 0.0, 1.3))
	Props.build_bench(self, Vector3(7.6, 0.0, -2.1), 180.0)
	Props.build_stall(self, Vector3(14.6, 0.0, 3.6), -24.0)
	var sign := Props.build_sign(self, Vector3(5.8, 0.0, 7.4), -24.0)
	sign.scale = Vector3.ONE * 0.48

	Props.build_flowers(self, Vector3(-12.5, 0.0, 2.8), "flower_red.png", 6, 0.9, 3)
	Props.build_flowers(self, Vector3(-4.0, 0.0, 2.8), "flower_yellow.png", 5, 0.8, 7)
	Props.build_flowers(self, Vector3(-6.6, 0.0, 6.4), "flower_pink.png", 7, 1.1, 13)
	Props.build_flowers(self, Vector3(-11.4, 0.0, 9.0), "flower_white.png", 6, 0.9, 17)
	Props.build_flowers(self, Vector3(1.8, 0.0, 7.4), "flower_red.png", 5, 0.7, 19)
	Props.build_flowers(self, Vector3(6.1, 0.0, 6.9), "flower_yellow.png", 6, 0.8, 23)
	Props.build_flowers(self, Vector3(13.8, 0.0, 0.0), "flower_pink.png", 5, 0.7, 29)
	Props.build_flowers(self, Vector3(9.0, 0.0, 8.0), "flower_white.png", 7, 0.9, 31)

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
	pig.snout = true
	pig.home = Vector3(-7.0, 0.0, 12.0)
	pig.greeting = [
		"Sniff sniff... the clovers smell lovely today.",
		"Have you tried fishing off the south shore?",
		"Rain or shine, a walk by the water is the best.",
	]
	add_child(pig)
	pig.position = pig.home

func _build_hud() -> void:
	var hud: CanvasLayer = load("res://scripts/hud.gd").new()
	add_child(hud)
