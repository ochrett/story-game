extends Node3D

## Session 1 exterior shell for Desa Suka Maju. Everything is built from
## VillageKit primitives; Branch A props and characters are only requested
## through the shims and missing files degrade to a single warning.

const L = preload("res://scripts/village_layout.gd")
const K = preload("res://scripts/village_kit.gd")

## Sky presets for the story beats. The builder owns the sky, so a chapter asks
## SceneFlow.set_sky() and the blend happens here over a few seconds.
const SKY_PRESETS := {
	"day": {"top": "#174CC2", "horizon": "#A8D8F4", "ground": "#BFE3F2", "sun": "#FFF2CF", "sun_e": 0.98, "amb": "#E6EEDD", "amb_e": 0.75, "fog": "#D9EFFB"},
	"dusk": {"top": "#4A4C9A", "horizon": "#F8B279", "ground": "#E8A874", "sun": "#FFC48A", "sun_e": 0.80, "amb": "#C9A38C", "amb_e": 0.62, "fog": "#E9B48C"},
	"night": {"top": "#101A44", "horizon": "#2C3D77", "ground": "#22305C", "sun": "#9FB4E8", "sun_e": 0.45, "amb": "#5D6A96", "amb_e": 0.45, "fog": "#3A4870"},
}

var _world: Node3D
var _interiors: Node3D
var _hud: CanvasLayer
var _rooms: Dictionary = {}
var _buildings: Dictionary = {}
var _clouds: Node3D
var _rain: GPUParticles3D
var _env: Environment
var _sky_material: ProceduralSkyMaterial
var _sun: DirectionalLight3D
var _fill: DirectionalLight3D
var _rain_enabled := false
var _view := "default"
var _interior_room := ""
var _cloud_drift := 0.0
var _rng := RandomNumberGenerator.new()
var _sky_from: Dictionary = {}
var _sky_to: Dictionary = {}
var _sky_blend := 1.0
var _sky_seconds := 1.0

func _ready() -> void:
	_rng.seed = 20260817
	_world = Node3D.new()
	_world.name = "World"
	add_child(_world)
	_build_environment()
	_build_terrain()
	_build_roads()
	_build_buildings()
	_build_home_yard()
	_build_terraces()
	_build_school_compound()
	_build_post_office_yard()
	_build_recycling_yard()
	_build_village_green()
	_build_horizon()
	_build_street_furniture()
	_build_markers()
	_build_camshots()
	_build_npcs()
	_build_interiors()
	_build_hud_and_audio()
	# §14.3: the validator runs before the first frame, on every boot.
	if not _layout_ok():
		return
	if OS.get_cmdline_user_args().has("--layout-check"):
		get_tree().quit(0)
		return
	add_to_group("gameplay_root")
	_apply_view(_read_view())
	var shot_path := _read_cli_value("--shot=")
	if shot_path != "":
		_capture_shot.call_deferred(shot_path)
	# Phase 2: the boot flow asks for gameplay, so hand the staged scene to
	# SceneFlow instead of staying inside the Phase 1 screenshot contract.
	if SceneFlow.wants_gameplay:
		_set_hud_visible(false)
		SceneFlow.register_root(self)

func _set_hud_visible(value: bool) -> void:
	if _hud != null and is_instance_valid(_hud):
		_hud.visible = value

func _read_cli_value(prefix: String) -> String:
	for arg in OS.get_cmdline_user_args():
		if String(arg).begins_with(prefix):
			return String(arg).substr(prefix.length())
	return ""

func _capture_shot(path: String) -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var file := FileAccess.open(path, FileAccess.WRITE)
	var err := ERR_CANT_CREATE
	if file:
		file.store_buffer(image.save_png_to_buffer())
		file.close()
		err = OK
	print("SCREENSHOT %s err=%d" % [path, err])
	get_tree().quit(0 if err == OK else 1)

## Sky blend, called by SceneFlow.set_sky() when a chapter changes the time of day.
func set_sky(mode: String, seconds: float = 2.0) -> void:
	if not SKY_PRESETS.has(mode):
		return
	_sky_from = _current_sky()
	_sky_to = SKY_PRESETS[mode]
	_sky_seconds = maxf(0.05, seconds)
	_sky_blend = 0.0
	print("SKY " + mode)

func _current_sky() -> Dictionary:
	return {
		"top": _sky_material.sky_top_color.to_html(),
		"horizon": _sky_material.sky_horizon_color.to_html(),
		"ground": _sky_material.ground_horizon_color.to_html(),
		"sun": _sun.light_color.to_html(),
		"sun_e": _sun.light_energy,
		"amb": _env.ambient_light_color.to_html(),
		"amb_e": _env.ambient_light_energy,
		"fog": _env.fog_light_color.to_html(),
	}

func _apply_sky(target: Dictionary, k: float) -> void:
	var from := _sky_from if not _sky_from.is_empty() else target
	_sky_material.sky_top_color = Color(String(from["top"])).lerp(Color(String(target["top"])), k)
	_sky_material.sky_horizon_color = Color(String(from["horizon"])).lerp(Color(String(target["horizon"])), k)
	_sky_material.ground_horizon_color = Color(String(from["ground"])).lerp(Color(String(target["ground"])), k)
	_sky_material.ground_bottom_color = _sky_material.ground_horizon_color.darkened(0.12)
	_sun.light_color = Color(String(from["sun"])).lerp(Color(String(target["sun"])), k)
	_sun.light_energy = lerpf(float(from["sun_e"]), float(target["sun_e"]), k)
	_env.ambient_light_color = Color(String(from["amb"])).lerp(Color(String(target["amb"])), k)
	_env.ambient_light_energy = lerpf(float(from["amb_e"]), float(target["amb_e"]), k)
	_env.fog_light_color = Color(String(from["fog"])).lerp(Color(String(target["fog"])), k)

func _process(delta: float) -> void:
	# G4: every exterior material bends around the active camera. Interiors and
	# plan views opt out so their geometry stays square.
	var active_cam := get_viewport().get_camera_3d()
	if active_cam:
		RenderingServer.global_shader_parameter_set("curve_camera_position", active_cam.global_position)
	var flat_view := _view == "topdown" or _view == "village_overview" or _interior_room != ""
	RenderingServer.global_shader_parameter_set("curve_strength", 0.0 if flat_view else 0.0007)
	if _sky_blend < 1.0:
		_sky_blend = minf(1.0, _sky_blend + delta / maxf(0.05, _sky_seconds))
		_apply_sky(_sky_to, smoothstep(0.0, 1.0, _sky_blend))
	if _clouds and _clouds.visible:
		_cloud_drift += delta
		_clouds.position.x = fposmod(_cloud_drift * 0.55, 150.0) - 75.0

# ---------------------------------------------------------------------------
# Sky, light and atmosphere
# ---------------------------------------------------------------------------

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
	_world.add_child(_sun)
	_fill = DirectionalLight3D.new()
	_fill.name = "Fill"
	_fill.light_color = Color("#BFD8FF")
	_fill.light_energy = 0.26
	_fill.rotation_degrees = Vector3(-18, 150, 0)
	_fill.shadow_enabled = false
	_fill.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	_world.add_child(_fill)
	_build_clouds()
	_build_rain()

func _build_clouds() -> void:
	_clouds = Node3D.new()
	_clouds.name = "Clouds"
	_world.add_child(_clouds)
	var mat_top := K.world_material("plaster.png", Color("#FFFDF5"), Vector2(1.4, 1.1))
	var mat_low := K.world_material("plaster.png", Color("#E3EDF7"), Vector2(1.4, 1.1))
	for c in [Vector3(-44, 22, -98), Vector3(38, 24, -112), Vector3(98, 21, -72),
			Vector3(-78, 20, 76), Vector3(22, 19, 108), Vector3(86, 23, 122)]:
		var cluster := Node3D.new()
		cluster.position = c
		_clouds.add_child(cluster)
		for o in [[Vector3(0, 0.3, 0), 4.6, true], [Vector3(4.7, 0.0, 0.5), 3.6, true],
				[Vector3(-4.6, -0.1, -0.4), 3.4, false], [Vector3(1.4, 2.6, -0.8), 3.0, true],
				[Vector3(-2.1, 2.1, 0.7), 2.7, true], [Vector3(7.4, -0.4, -0.2), 2.4, false]]:
			var blob := MeshInstance3D.new()
			blob.mesh = Style.sphere(o[1], o[1] * 1.35, 20, 12)
			blob.material_override = mat_top if o[2] else mat_low
			blob.position = o[0]
			blob.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			cluster.add_child(blob)

func _build_rain() -> void:
	_rain = GPUParticles3D.new()
	_rain.name = "Rain"
	_rain.amount = 1600
	_rain.lifetime = 1.9
	_rain.visibility_aabb = AABB(Vector3(-34, -16, -34), Vector3(68, 34, 68))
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
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = Style.texture("rain_streak.png")
	m.albedo_color = Color(0.90, 0.95, 1.0, 0.85)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	q.material = m
	_rain.draw_pass_1 = q
	_rain.emitting = false
	_world.add_child(_rain)

# ---------------------------------------------------------------------------
# Terrain: flat walkable deck, clipped cliffs, rounded lips, boundary colliders
# ---------------------------------------------------------------------------

func _build_terrain() -> void:
	var ground := K.subdivided_plane(_world, Vector2(L.HALF_X * 2.0, L.HALF_Z * 2.0), Vector2i(95, 54), "grass.png", Color("#EAF0D8"), Vector3.ZERO, "Ground")
	ground.material_override.set_shader_parameter("use_curve", true)
	var floor_body := K.make_static_body(_world, "IslandFloor", 1, 0)
	K.add_collision_box(floor_body, Vector3(L.HALF_X * 2.0, 1.0, L.HALF_Z * 2.0), Vector3(0.0, -0.5, 0.0))
	var cliff_mat := K.world_material("cliff.png", Color.WHITE, Vector2(13.5, 1.3))
	for x in [-L.HALF_X - 0.2, L.HALF_X + 0.2]:
		K.add_box(_world, "Cliff_EastWest", Vector3(0.4, 5.2, L.HALF_Z * 2.0), Vector3(x, -2.6, 0.0), cliff_mat, Vector3.ZERO, 2.0)
	for z in [-L.HALF_Z - 0.2, L.HALF_Z + 0.2]:
		K.add_box(_world, "Cliff_NorthSouth", Vector3(L.HALF_X * 2.0 + 0.8, 5.2, 0.4), Vector3(0.0, -2.6, z), cliff_mat, Vector3.ZERO, 2.0)
	var lip_mat := K.world_material("grass.png", Color("#EAF0D8"), Vector2(6.0, 1.0))
	for z in [-L.HALF_Z + 0.25, L.HALF_Z - 0.25]:
		K.add_soft_box(_world, "RoundedLip_NorthSouth", Vector3(L.HALF_X - 0.35, 0.08, 0.26), Vector3(0.0, 0.035, z), lip_mat, Vector3.ZERO, 0.5)
	for x in [-L.HALF_X + 0.25, L.HALF_X - 0.25]:
		K.add_soft_box(_world, "RoundedLip_EastWest", Vector3(0.26, 0.08, L.HALF_Z - 0.35), Vector3(x, 0.035, 0.0), lip_mat, Vector3.ZERO, 0.5)
	var bounds := {"Bound_N": Vector3(0.0, 2.0, -L.HALF_Z - 0.45), "Bound_S": Vector3(0.0, 2.0, L.HALF_Z + 0.45),
		"Bound_W": Vector3(-L.HALF_X - 0.45, 2.0, 0.0), "Bound_E": Vector3(L.HALF_X + 0.45, 2.0, 0.0)}
	for key in bounds:
		var body := K.make_static_body(_world, key, 2, 0)
		if key.begins_with("Bound_N") or key.begins_with("Bound_S"):
			K.add_collision_box(body, Vector3(L.HALF_X * 2.0 + 1.0, 4.0, 0.3), bounds[key])
		else:
			K.add_collision_box(body, Vector3(0.3, 4.0, L.HALF_Z * 2.0 + 1.0), bounds[key])

# ---------------------------------------------------------------------------
# Road, shoulder, lane, drainage ditch
# ---------------------------------------------------------------------------

const ROAD_POINTS := [
	Vector3(-88, 0, 9.0), Vector3(-76, 0, 9.6), Vector3(-64, 0, 8.7),
	Vector3(-52, 0, 9.3), Vector3(-40, 0, 8.6), Vector3(-28, 0, 9.4),
	Vector3(-16, 0, 8.8), Vector3(-4, 0, 9.0), Vector3(6, 0, 9.0), Vector3(96, 0, 9.0),
]

func _build_roads() -> void:
	K.ribbon(_world, PackedVector3Array(ROAD_POINTS), 8.2, "dirt.png", Color("#B9B29C"), "RoadShoulder", Vector2(1.0, 1.0), 0.022)
	K.ribbon(_world, PackedVector3Array(ROAD_POINTS), 6.0, "road_dirt.png", Color("#D8D0B5"), "JalanMelati", Vector2(1.1, 1.0), 0.04)
	# school approach, from the lane north to the gate
	K.ribbon(_world, PackedVector3Array([Vector3(30, 0, 12.0), Vector3(30, 0, 4.0)]), 4.0, "gravel.png", Color("#D6C8A9"), "SchoolApproach", Vector2(1.0, 2.0), 0.035)
	# recycling spur, from the lane north-east to the weighbridge gate
	K.ribbon(_world, PackedVector3Array([Vector3(65, 0, 12.0), Vector3(65, 0, 39.5)]), 5.0, "gravel.png", Color("#D8C8A7"), "RecyclingSpur", Vector2(1.0, 3.0), 0.035)
	# home path
	K.ribbon(_world, PackedVector3Array([Vector3(-79, 0, -8.4), Vector3(-79, 0, -5.2), Vector3(-81, 0, -1.0), Vector3(-85, 0, 5.8), Vector3(-88, 0, 8.8)]), 1.35, "gravel.png", Color("#E4D6B8"), "HomePath", Vector2(1.0, 3.0), 0.032)
	# post-office approach and apron
	K.ribbon(_world, PackedVector3Array([Vector3(80, 0, 12.0), Vector3(80, 0, 1.5)]), 2.2, "gravel.png", Color("#E1D4B8"), "PostPath", Vector2(1.0, 3.0), 0.032)
	K.subdivided_plane(_world, Vector2(8.0, 3.2), Vector2i(4, 2), "cement_floor.png", Color("#DCD6C6"), Vector3(80, 0.028, 1.0), "PostApron")
	# school forecourt and service court
	K.subdivided_plane(_world, Vector2(12.0, 3.0), Vector2i(6, 2), "cement_floor.png", Color("#E0D7C4"), Vector3(30, 0.028, 2.4), "SchoolForecourt")
	K.subdivided_plane(_world, Vector2(38.0, 4.0), Vector2i(10, 2), "cement_floor.png", Color("#CECBBC"), Vector3(27, 0.026, -29.0), "ServiceCourt")
	# school playing yard in front of Wing A
	K.subdivided_plane(_world, Vector2(42.0, 8.0), Vector2i(11, 2), "grass.png", Color("#D9E6C2"), Vector3(26, 0.024, -10.0), "SchoolYard")
	_build_ditch()

func _build_ditch() -> void:
	var mud := Style.overlay_material("dirt.png", Color("#6B7461"), Vector2(10, 1), 0.92)
	var cut := 62.2
	var resume := 67.8
	K.ribbon(_world, PackedVector3Array([Vector3(-88, 0, 14.0), Vector3(cut, 0, 14.0)]), 0.62, "dirt.png", Color("#6B7461"), "DrainageDitch_West", Vector2(8.0, 1.0), 0.026)
	K.ribbon(_world, PackedVector3Array([Vector3(resume, 0, 14.0), Vector3(96, 0, 14.0)]), 0.62, "dirt.png", Color("#6B7461"), "DrainageDitch_East", Vector2(8.0, 1.0), 0.026)
	# two low earthy banks make the channel legible without becoming a fence
	var bank := K.world_material("dirt.png", Color("#C8B79C"), Vector2(8, 1))
	for z in [13.7, 14.3]:
		K.add_box(_world, "DitchBank", Vector3(184.0, 0.10, 0.10), Vector3(4.0, 0.05, z), bank, Vector3.ZERO, 2.0)
	# the spur crosses the ditch at a flat culvert, so the lane stays continuous
	K.add_box(_world, "Culvert", Vector3(5.0, 0.10, 1.2), Vector3(65.0, 0.035, 14.0), K.world_material("cement_floor.png", Color("#B8B7A7"), Vector2(2, 1)), Vector3.ZERO, 2.0)

# ---------------------------------------------------------------------------
# Buildings
# ---------------------------------------------------------------------------

func _build_buildings() -> void:
	for raw in L.BUILDINGS:
		var spec: Dictionary = raw.duplicate(true)
		_configure_door_contract(spec)
		var node := K.build_building(_world, spec)
		_buildings[String(spec["name"])] = node

func _configure_door_contract(spec: Dictionary) -> void:
	match String(spec["name"]):
		"Building_IndahHome":
			spec["door_name"] = "Door_Village_to_IndahHome"
			spec["target_scene"] = "res://scenes/world/interiors/indah_home.tscn"
			spec["target_spawn"] = "Spawn_IndahHome_1"
		"Building_WingA":
			spec["door_name"] = "Door_Village_to_ClassroomX4"
			spec["target_scene"] = "res://scenes/world/interiors/classroom_x4.tscn"
			spec["target_spawn"] = "Spawn_ClassroomX4_1"
		"Building_RecyclingCentre":
			spec["door_name"] = "Door_Village_to_EWasteShed"
			spec["target_scene"] = "res://scenes/world/interiors/ewaste_shed.tscn"
			spec["target_spawn"] = "Spawn_EWasteShed_1"

# ---------------------------------------------------------------------------
# Home yard
# ---------------------------------------------------------------------------

func _build_home_yard() -> void:
	# low fence with a clear gap at the home path
	var wood := K.world_material("door_wood.png", Color("#9A7A58"), Vector2(1, 1))
	var fence := Node3D.new()
	fence.name = "HomeFence"
	_world.add_child(fence)
	for seg in [[Vector3(-90.6, 0, 3.7), Vector3(-80.4, 0, 3.7)], [Vector3(-77.6, 0, 3.7), Vector3(-67.4, 0, 3.7)],
			[Vector3(-90.6, 0, 3.7), Vector3(-90.6, 0, -8.6)], [Vector3(-67.4, 0, 3.7), Vector3(-67.4, 0, -8.6)]]:
		_build_fence_segment(fence, seg[0], seg[1], wood, 0.58)
	# gravel forecourt detail in front of the porch
	K.subdivided_plane(_world, Vector2(5.2, 2.0), Vector2i(2, 1), "gravel.png", Color("#DED1B4"), Vector3(-79.0, 0.03, -7.1), "HomeGravel")
	# porch bulb
	var cord := K.add_box(_world, "BareBulbCord", Vector3(0.022, 0.30, 0.022), Vector3(-80.4, 2.34, -7.15), Style.flat_lit(Color("#3A342A")))
	cord.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var bulb := K.add_soft_box(_world, "BareBulb", Vector3(0.09, 0.12, 0.09), Vector3(-80.4, 2.10, -7.15), K.world_material("plaster.png", Color("#FFE9AD"), Vector2(1, 1), Color("#FFD77A") * 2.4), Vector3.ZERO, 0.5)
	var light := OmniLight3D.new()
	light.name = "BareBulbLight"
	light.position = Vector3(-79.0, 1.96, -7.1)
	light.light_color = Color("#FFE2A8")
	light.light_energy = 0.45
	light.omni_range = 2.6
	light.shadow_enabled = false
	_world.add_child(light)
	# A-owned home props, requested exactly through the shim
	K.place_prop(_world, "prop_bicycle.tscn", _spot_world("Spot_Bicycle"), Vector3(0, 12, 0), "Prop_Bicycle")
	K.place_prop(_world, "prop_clothesline.tscn", _spot_world("Spot_Clothesline"), Vector3.ZERO, "Prop_Clothesline")
	K.place_prop(_world, "prop_water_jar.tscn", _spot_world("Spot_WaterJar"), Vector3.ZERO, "Prop_WaterJar")
	K.place_prop(_world, "prop_papaya_tree.tscn", Vector3(-70.0, 0, -5.0), Vector3.ZERO, "Prop_PapayaTree")
	K.place_prop(_world, "prop_plastic_chair.tscn", Vector3(-80.0, 0, -7.05), Vector3(0, 16, 0), "Prop_PorchChair_A")
	K.place_prop(_world, "prop_plastic_chair.tscn", Vector3(-77.8, 0, -7.15), Vector3(0, -14, 0), "Prop_PorchChair_B")

func _build_fence_segment(parent: Node3D, a: Vector3, b: Vector3, mat: Material, height: float) -> void:
	var mid := (a + b) * 0.5
	var delta := b - a
	var length := Vector2(delta.x, delta.z).length()
	var yaw := rad_to_deg(atan2(delta.x, delta.z))
	K.add_box(parent, "FenceRail", Vector3(0.08, height * 0.5, length), mid + Vector3(0, height * 0.65, 0), mat, Vector3(0, yaw, 0), 1.0)
	var body := K.make_static_body(parent, "FenceCollider", 1, 0)
	K.add_collision_box(body, Vector3(0.16, height, length), mid + Vector3(0, height * 0.5, 0), yaw)
	var count := maxi(2, int(ceil(length / 1.4)) + 1)
	for i in range(count):
		var t := float(i) / float(count - 1)
		var p := a.lerp(b, t)
		K.add_box(parent, "FencePost", Vector3(0.10, height, 0.10), p + Vector3(0, height * 0.5, 0), mat, Vector3.ZERO, 0.0)

func _spot_world(spot_name: String) -> Vector3:
	for spot in L.SPOTS:
		if String(spot["name"]) == spot_name and String(spot["room"]) == "":
			return spot["pos"]
	return Vector3.ZERO

# ---------------------------------------------------------------------------
# Terraces, bunds and water
# ---------------------------------------------------------------------------

func _build_terraces() -> void:
	var upper_h := 0.45
	var upper := K.add_box(_world, "PaddyUpperDeck", Vector3(36.0, upper_h, 22.0), Vector3(-23.0, upper_h * 0.5, -36.0), K.world_material("dirt.png", Color("#BFAE8C"), Vector2(9, 6)), Vector3.ZERO, 2.0)
	var body := K.make_static_body(_world, "PaddyUpperCollider", 1, 0)
	K.add_collision_box(body, Vector3(36.0, upper_h, 22.0), Vector3(-23.0, upper_h * 0.5, -36.0))
	# ramp from the lower path to the upper terrace
	var ramp_len := 4.6
	var ramp_angle := rad_to_deg(atan2(upper_h, ramp_len))
	var ramp := K.add_box(_world, "PaddyRamp", Vector3(2.0, 0.08, ramp_len + 0.2), Vector3(-6.7, upper_h * 0.5, -24.1), K.world_material("dirt.png", Color("#C9B896"), Vector2(2, 3)), Vector3(ramp_angle, 0, 0), 2.0)
	var ramp_body := K.make_static_body(_world, "PaddyRampCollider", 1, 0)
	ramp_body.position = Vector3(-6.7, upper_h * 0.5, -24.1)
	K.add_collision_box(ramp_body, Vector3(2.0, 0.08, ramp_len + 0.2), Vector3.ZERO, 0.0)
	ramp_body.rotation_degrees.x = ramp_angle
	var water_mat := K.world_material("caustic.png", Color("#74B7A8"), Vector2(3, 2))
	var bund_mat := K.world_material("plaster.png", Color("#8E7756"), Vector2(4, 2))
	# Standing water alone read as an unfinished farm; three planting rows per
	# plot give the terraces something actually growing in them.
	var crop_a := Style.foliage_material("leaf.png", Color("#8FB05F"), Vector2(3, 1))
	var crop_b := Style.foliage_material("leaf.png", Color("#A9BE6A"), Vector2(3, 1))
	# Lower paddies at y=0, upper paddies at y=0.45. Individual quads are <= 9x12 m.
	for level in [0, 1]:
		var base_y := 0.0 if level == 0 else upper_h
		var z_start := -14.0 if level == 0 else -25.5
		for row in range(3):
			var z := z_start - float(row) * 5.5
			for col in range(4):
				var x := -39.5 + float(col) * 9.0
				var water := PlaneMesh.new()
				water.size = Vector2(8.6, 5.0)
				water.subdivide_width = 4
				water.subdivide_depth = 2
				var mi := Style.add_mesh(_world, water, water_mat, Vector3(x, base_y + 0.042, z), Vector3.ZERO, Vector3.ONE, "PaddyWater")
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				for crop_row in range(3):
					var cz := z - 1.15 + float(crop_row) * 1.15
					K.add_soft_box(_world, "PaddyCrop", Vector3(7.2, 0.34, 0.55), Vector3(x, base_y + 0.20, cz), crop_a if crop_row % 2 == 0 else crop_b, Vector3(0, float(col % 2) * 6.0, 0), 0.55)
			# transverse and lengthwise bunds; no collider so the walkway is never blocked
			if row < 2:
				K.add_box(_world, "PaddyBund", Vector3(35.2, 0.25, 0.42), Vector3(-26.0, base_y + 0.125, z - 2.9), bund_mat, Vector3.ZERO, 2.0)
		for col in range(3):
			K.add_box(_world, "PaddyBund", Vector3(0.42, 0.25, 16.0), Vector3(-35.0 + float(col) * 9.0, base_y + 0.125, z_start - 5.5), bund_mat, Vector3.ZERO, 2.0)
	# a dirt bund path links the lower and upper paddies
	K.ribbon(_world, PackedVector3Array([Vector3(-5.9, 0, 1.5), Vector3(-5.9, 0, -10.0), Vector3(-6.7, 0, -21.8), Vector3(-6.7, 0, -25.0)]), 1.1, "dirt.png", Color("#C7B290"), "PaddyBundPath", Vector2(1.0, 4.0), 0.033)
	# dead tree
	_build_dead_tree(Vector3(-38.0, 0.0, -45.2))
	K.place_prop(_world, "prop_scarecrow.tscn", _spot_world("Spot_Scarecrow"), Vector3(0, 10, 0), "Prop_Scarecrow")

func _build_dead_tree(pos: Vector3) -> void:
	var mat := K.world_material("bark.png", Color("#8B7960"), Vector2(1, 3))
	K.add_cylinder(_world, "DeadTreeTrunk", 0.16, 3.2, pos + Vector3(0, 1.6, 0), mat, Vector3.ZERO, 0.09)
	for branch in [[Vector3(0.1, 2.6, 0), Vector3(-1.1, 4.1, 0.5), 0.10], [Vector3(-0.1, 2.2, 0), Vector3(1.2, 3.4, -0.4), 0.09],
			[Vector3(0.0, 3.0, 0), Vector3(0.3, 4.7, 0.2), 0.07], [Vector3(-0.8, 3.6, 0.3), Vector3(-1.8, 4.6, 0.9), 0.05]]:
		var mid: Vector3 = (branch[0] + branch[1]) * 0.5 + pos
		var d: Vector3 = branch[1] - branch[0]
		var up := Vector3.UP
		var q := Basis(up.cross(d.normalized()).normalized(), up.angle_to(d.normalized())).get_euler()
		var mi := K.add_cylinder(_world, "DeadTreeBranch", branch[2], d.length(), mid, mat, Vector3.ZERO, branch[2] * 0.45)
		mi.rotation = q
# ---------------------------------------------------------------------------
# School compound
# ---------------------------------------------------------------------------

func _build_school_compound() -> void:
	_build_school_gate()
	_build_guard_post()
	_build_school_corridor()
	_build_toilet_block()
	_build_school_sports_corner()
	_build_school_garden()
	# Branch A dressing requested through the shim; absent assets are skipped.
	K.place_prop(_world, "prop_bicycle_rack.tscn", Vector3(33.0, 0, 0.5), Vector3.ZERO, "Prop_BikeRacks_School")
	K.place_prop(_world, "prop_notice_board.tscn", Vector3(26.0, 2.0, -14.75), Vector3(0, 180, 0), "Prop_CorridorNoticeBoard")
	K.place_prop(_world, "prop_water_tank.tscn", Vector3(40.0, 0, -28.5), Vector3.ZERO, "Prop_ServiceWaterTank")
	K.place_prop(_world, "prop_bench.tscn", Vector3(14.0, 0, -13.0), Vector3(0, 90, 0), "Prop_Bench_Corridor")
	for x in [10.0, 26.0, 40.0]:
		K.place_prop(_world, "prop_potted_plant.tscn", Vector3(x, 0, -14.85), Vector3.ZERO, "Prop_PottedPlant_Corridor")

func _build_school_gate() -> void:
	var gate := Node3D.new()
	gate.name = "SchoolGate"
	_world.add_child(gate)
	var plaster := K.world_material("school_plaster.png", Color("#F8F1E4"), Vector2(2, 4))
	var cap := K.world_material("plaster.png", Color("#EFE5CE"), Vector2(1, 1))
	for side: float in [-1.0, 1.0]:
		var px: float = 30.0 + side * 2.1
		K.add_box(gate, "GatePillar", Vector3(0.52, 2.45, 0.52), Vector3(px, 1.225, 4.0), plaster, Vector3.ZERO, 0.0)
		K.add_soft_box(gate, "GateCap", Vector3(0.36, 0.12, 0.36), Vector3(px, 2.55, 4.0), cap, Vector3.ZERO, 0.4)
		var body := K.make_static_body(gate, "GatePillarCollider", 1, 0)
		K.add_collision_box(body, Vector3(0.52, 2.45, 0.52), Vector3(px, 1.225, 4.0))
	# low flanking walls
	for seg in [[Vector3(6.0, 0, 4.0), Vector3(27.9, 0, 4.0)], [Vector3(32.1, 0, 4.0), Vector3(54.0, 0, 4.0)]]:
		var mid: Vector3 = (seg[0] + seg[1]) * 0.5
		K.add_box(gate, "GateWall", Vector3(absf(seg[1].x - seg[0].x), 0.72, 0.20), mid + Vector3(0, 0.36, 0), plaster, Vector3.ZERO, 2.0)
		var body := K.make_static_body(gate, "GateWallCollider", 1, 0)
		K.add_collision_box(body, Vector3(absf(seg[1].x - seg[0].x), 0.72, 0.20), mid + Vector3(0, 0.36, 0))
	# open iron leaves, swung back against the low walls
	var iron := K.world_material("metal_brushed.png", Color("#3F4A4A"), Vector2(1, 3))
	for side: float in [-1.0, 1.0]:
		var base_x: float = 30.0 + side * 1.75
		for i in range(5):
			var bar_x: float = base_x + side * (-0.10 - float(i) * 0.22)
			K.add_box(gate, "GateBar", Vector3(0.035, 1.75, 0.035), Vector3(bar_x, 0.92, 4.0), iron, Vector3.ZERO, 0.0)
		K.add_box(gate, "GateLeafRail", Vector3(1.08, 0.05, 0.05), Vector3(base_x - side * 0.54, 1.72, 4.0), iron, Vector3.ZERO, 0.0)
		K.add_box(gate, "GateLeafRail", Vector3(1.08, 0.05, 0.05), Vector3(base_x - side * 0.54, 0.85, 4.0), iron, Vector3.ZERO, 0.0)
	K.sign_label(gate, "SMAN 1 SUKA MAJU", Vector3(30.0, 2.2, 4.04), 0.0, Vector2(4.8, 0.62), Color("#F8F1E4"), "GateNameBoard")
	K.add_box(gate, "GateBarTop", Vector3(4.7, 0.09, 0.14), Vector3(30.0, 2.66, 4.0), iron, Vector3.ZERO, 2.0)

func _build_guard_post() -> void:
	var post := Node3D.new()
	post.name = "GuardPost"
	_world.add_child(post)
	var plaster := K.world_material("plaster.png", Color("#EFE4CE"), Vector2(2, 3))
	K.add_box(post, "Walls", Vector3(1.9, 2.15, 1.7), Vector3(18.0, 1.075, 1.5), plaster, Vector3.ZERO, 1.0)
	K.add_box(post, "Roof", Vector3(2.3, 0.11, 2.1), Vector3(18.0, 2.20, 1.5), K.world_material("roof_weathered_blue.png", Color("#7F98A0"), Vector2(2, 1)), Vector3(0, 0, 6), 1.0)
	var glass := K.world_material("plaster.png", Color("#9CC7DE"), Vector2(1, 1), Color("#2C5D7A") * 0.18)
	K.add_box(post, "Window", Vector3(1.0, 0.64, 0.04), Vector3(17.5, 1.35, 2.36), glass, Vector3.ZERO, 0.0)
	var body := K.make_static_body(post, "Collider", 1, 0)
	K.add_collision_box(body, Vector3(1.9, 2.15, 1.7), Vector3(18.0, 1.075, 1.5))
	K.place_prop(_world, "prop_old_chair.tscn", Vector3(18.0, 0, 1.5), Vector3(0, 90, 0), "Prop_GuardChair")

func _build_school_corridor() -> void:
	var corridor := Node3D.new()
	corridor.name = "SchoolCorridor"
	_world.add_child(corridor)
	var w := 40.0
	var d := 3.2
	var h := 2.9
	var cx := 26.0
	var cz := -16.4
	# floor
	K.subdivided_plane(corridor, Vector2(w, d), Vector2i(20, 2), "cement_floor.png", Color("#D9D2C1"), Vector3(cx, 0.024, cz), "CorridorFloor")
	# back wall with six high windows and a real opening for the Classroom X-4
	# door. The wall used to be one solid slab laid over Wing A's own door, so
	# the classroom entrance was buried: the player only found it by walking
	# through the wall from the yard.
	var back_mat := K.world_material("school_plaster.png", Color("#F4ECDD"), Vector2(12, 3))
	K.add_box(corridor, "BackWall_W", Vector3(4.725, h, 0.20), Vector3(8.3625, h * 0.5, cz - d * 0.5), back_mat, Vector3.ZERO, 2.0)
	K.add_box(corridor, "BackWall_E", Vector3(33.725, h, 0.20), Vector3(29.1375, h * 0.5, cz - d * 0.5), back_mat, Vector3.ZERO, 2.0)
	K.add_box(corridor, "BackWall_Lintel", Vector3(1.55, h - 2.2, 0.20), Vector3(11.5, (h + 2.2) * 0.5, cz - d * 0.5), back_mat, Vector3.ZERO, 2.0)
	var win_mat := K.world_material("plaster.png", Color("#BBD9E4"), Vector2(1, 1), Color("#2C5D7A") * 0.20)
	for i in range(6):
		var wx := 12.2 + float(i) * 6.4
		K.add_box(corridor, "CorridorWindow", Vector3(1.8, 0.85, 0.05), Vector3(wx, 1.95, cz - d * 0.5 + 0.11), win_mat, Vector3.ZERO, 0.0)
		K.add_box(corridor, "CorridorWindowFrame", Vector3(2.0, 0.95, 0.05), Vector3(wx, 1.95, cz - d * 0.5 + 0.09), Style.flat_lit(Color("#E8DCC4")), Vector3.ZERO, 0.0)
	# open colonnade on the south face
	var pillars := 11
	for i in range(pillars):
		var px := 6.0 + float(i) * 4.0
		K.add_box(corridor, "CorridorPillar", Vector3(0.20, h, 0.20), Vector3(px, h * 0.5, cz + d * 0.5 - 0.18), K.world_material("school_plaster.png", Color("#F7EFE0"), Vector2(1, 3)), Vector3.ZERO, 0.0)
		var body := K.make_static_body(corridor, "PillarCollider", 1, 0)
		K.add_collision_box(body, Vector3(0.20, h, 0.20), Vector3(px, h * 0.5, cz + d * 0.5 - 0.18))
	# Low white balustrade between the colonnade pillars. This is the front
	# wall the classroom was missing: the yard no longer opens straight onto
	# the classroom door. The gate and the two Wing B links stay open.
	var balustrade := K.world_material("school_plaster.png", Color("#F7EFE0"), Vector2(8, 1))
	var cap_mat := K.world_material("plaster.png", Color("#EFE5CE"), Vector2(4, 1))
	for seg in [[9.2, 28.7], [31.3, 42.8]]:
		var x0: float = seg[0]
		var x1: float = seg[1]
		var mid_x := (x0 + x1) * 0.5
		var seg_w := x1 - x0
		K.add_box(corridor, "CorridorFrontWall", Vector3(seg_w, 1.05, 0.18), Vector3(mid_x, 0.525, cz + d * 0.5 - 0.10), balustrade, Vector3.ZERO, 1.0)
		K.add_box(corridor, "CorridorFrontCap", Vector3(seg_w + 0.12, 0.08, 0.26), Vector3(mid_x, 1.09, cz + d * 0.5 - 0.10), cap_mat, Vector3.ZERO, 0.0)
		var wall_body := K.make_static_body(corridor, "CorridorFrontCollider", 1, 0)
		K.add_collision_box(wall_body, Vector3(seg_w, 1.05, 0.18), Vector3(mid_x, 0.525, cz + d * 0.5 - 0.10))
	# roof and fascia, segmented along its length
	for i in range(10):
		var sx := 6.0 + float(i) * 4.0 + 2.0
		K.add_box(corridor, "CorridorRoof", Vector3(4.08, 0.13, d + 0.8), Vector3(sx, h + 0.115, cz), K.world_material("roof_terracotta.png", Color("#B97452"), Vector2(2, 1)), Vector3.ZERO, 1.0)
	K.add_box(corridor, "CorridorFascia", Vector3(w, 0.13, 0.10), Vector3(cx, h + 0.03, cz + d * 0.5 + 0.38), K.world_material("plaster.png", Color("#E4D6BA"), Vector2(8, 1)), Vector3.ZERO, 2.0)
	# Solid west end wall, so the walkway reads as one closed covered passage.
	var wall_mat := K.world_material("school_plaster.png", Color("#F4ECDD"), Vector2(2, 3))
	K.add_box(corridor, "WestWall", Vector3(0.18, h, d), Vector3(cx - w * 0.5 + 0.09, h * 0.5, cz), wall_mat, Vector3.ZERO, 0.0)
	# The way back out to the school yard, set into the back wall between the
	# classroom entrance and the first window. VillageLayout.DOORS owns the
	# interaction marker, so the frame and sign are built on that same spot:
	# a closed door the player can find, never a walk-through hole.
	for spec in L.DOORS:
		if String(spec["name"]) != "Door_Village_to_Corridor":
			continue
		var dp: Vector3 = spec["pos"]
		var dy := float(spec["yaw"])
		K.build_door_frame(corridor, "CorridorDoorFrame", Vector3(dp.x, 0.0, dp.z + 0.13), float(spec["width"]), float(spec["height"]), dy, String(spec["to"]), String(spec["spawn"]), String(spec["name"]))
		K.sign_label(corridor, "SCHOOL CORRIDOR", Vector3(dp.x, 2.60, dp.z + 0.30), dy, Vector2(2.6, 0.52), Color("#F7F0DC"), "CorridorDoorSign")
	# floor and back-wall collision, split around the classroom doorway
	var body := K.make_static_body(corridor, "Collider", 1, 0)
	K.add_collision_box(body, Vector3(w, 0.08, d), Vector3(cx, 0.0, cz))
	K.add_collision_box(body, Vector3(4.725, h, 0.20), Vector3(8.3625, h * 0.5, cz - d * 0.5))
	K.add_collision_box(body, Vector3(33.725, h, 0.20), Vector3(29.1375, h * 0.5, cz - d * 0.5))
	K.add_collision_box(body, Vector3(1.55, h - 2.2, 0.20), Vector3(11.5, (h + 2.2) * 0.5, cz - d * 0.5))
	K.add_collision_box(body, Vector3(0.18, h, d), Vector3(cx - w * 0.5 + 0.09, h * 0.5, cz))
	# Doorways in this project are interaction markers, never walk-through
	# holes, so the reveal into the wing is closed with a thin blocker.
	var class_block := K.make_static_body(corridor, "ClassroomDoorBlocker", 1, 0)
	K.add_collision_box(class_block, Vector3(1.4, 2.2, 0.14), Vector3(11.5, 1.1, cz - d * 0.5 + 0.03))
	# fixed drinking-water station
	var tank := K.world_material("roof_blue.png", Color("#7FA6B8"), Vector2(1, 2))
	K.add_cylinder(corridor, "WaterStationTank", 0.36, 0.80, Vector3(36.0, 1.35, cz - 0.92), tank, Vector3.ZERO, 0.30)
	K.add_box(corridor, "WaterStationStand", Vector3(0.7, 0.85, 0.62), Vector3(36.0, 0.425, cz - 0.92), Style.flat_lit(Color("#E5E1D2")), Vector3.ZERO, 0.0)
	# corridor links to Wing B
	for link in [[7.6, "West"], [44.4, "East"]]:
		_build_corridor_link(float(link[0]), String(link[1]))

func _build_corridor_link(cx: float, tag: String) -> void:
	var link := Node3D.new()
	link.name = "CorridorLink_" + tag
	_world.add_child(link)
	var w := 3.2
	var d := 16.2
	var cz := -22.9
	K.subdivided_plane(link, Vector2(w, d), Vector2i(2, 8), "cement_floor.png", Color("#D8D1C1"), Vector3(cx, 0.023, cz), "LinkFloor")
	for z in [-14.8, -19.0, -23.2, -27.4, -31.0]:
		for x in [cx - 1.3, cx + 1.3]:
			K.add_box(link, "LinkPost", Vector3(0.16, 2.9, 0.16), Vector3(x, 1.45, z), K.world_material("school_plaster.png", Color("#F5EDDD"), Vector2(1, 3)), Vector3.ZERO, 0.0)
	K.add_box(link, "LinkRoof", Vector3(w + 0.55, 0.12, d + 0.5), Vector3(cx, 2.94, cz), K.world_material("roof_terracotta.png", Color("#B97452"), Vector2(2, 8)), Vector3.ZERO, 2.0)
	var body := K.make_static_body(link, "Collider", 1, 0)
	K.add_collision_box(body, Vector3(w, 0.08, d), Vector3(cx, 0.0, cz))

func _build_toilet_block() -> void:
	var block := Node3D.new()
	block.name = "ToiletBlock"
	_world.add_child(block)
	var plaster := K.world_material("school_plaster.png", Color("#E8E2D4"), Vector2(3, 2))
	K.add_box(block, "Walls", Vector3(5.2, 2.25, 4.0), Vector3(8.0, 1.125, -44.0), plaster, Vector3.ZERO, 2.0)
	K.add_box(block, "Roof", Vector3(5.7, 0.12, 4.4), Vector3(8.0, 2.30, -44.0), K.world_material("roof_weathered_blue.png", Color("#7F98A0"), Vector2(3, 2)), Vector3.ZERO, 0.0)
	for x in [7.0, 9.0]:
		K.add_box(block, "ToiletDoor", Vector3(0.85, 1.95, 0.05), Vector3(x, 1.0, -42.03), K.world_material("door_wood.png", Color("#6C7B72"), Vector2(1, 2)), Vector3.ZERO, 0.0)
	var body := K.make_static_body(block, "Collider", 1, 0)
	K.add_collision_box(body, Vector3(5.2, 2.25, 4.0), Vector3(8.0, 1.125, -44.0))
	# water tank at the exact requested point
	var tank := K.world_material("roof_blue.png", Color("#6E9DB5"), Vector2(1, 2))
	K.add_cylinder(block, "WaterTank", 0.72, 1.8, Vector3(12.0, 1.45, -44.0), tank, Vector3.ZERO, 0.66)
	K.add_cylinder(block, "WaterTankStand", 0.12, 0.6, Vector3(12.0, 0.3, -44.0), Style.flat_lit(Color("#8E8B7C")), Vector3.ZERO, 0.12)

func _build_school_sports_corner() -> void:
	var sports := Node3D.new()
	sports.name = "SchoolSports"
	_world.add_child(sports)
	# basketball hoop at the east end of the yard
	var metal := K.world_material("metal_brushed.png", Color("#7D8583"), Vector2(1, 3))
	K.add_cylinder(sports, "HoopPole", 0.09, 3.0, Vector3(44.0, 1.5, -8.8), metal, Vector3.ZERO, 0.07)
	# The whole hoop faces the yard (+Z): the board is thin in Z and the rim is
	# horizontal again instead of standing on edge.
	K.add_box(sports, "Backboard", Vector3(1.25, 0.82, 0.08), Vector3(44.0, 2.68, -8.72), K.world_material("plaster.png", Color("#ECE6D8"), Vector2(1, 1)), Vector3.ZERO, 0.0)
	var rim := TorusMesh.new()
	rim.inner_radius = 0.23
	rim.outer_radius = 0.30
	var rim_mi := Style.add_mesh(sports, rim, Style.flat_lit(Color("#C46A45")), Vector3(44.0, 2.55, -8.45), Vector3.ZERO, Vector3.ONE, "Rim")
	K.add_box(sports, "RimArm", Vector3(0.07, 0.07, 0.30), Vector3(44.0, 2.55, -8.62), Style.flat_lit(Color("#B85F3C")), Vector3.ZERO, 0.0)
	# two wooden football goals
	for gx in [34.0, 42.0]:
		K.add_box(sports, "GoalPost", Vector3(0.10, 1.8, 0.10), Vector3(gx - 1.6, 0.9, -4.6), K.world_material("door_wood.png", Color("#E4DAC2"), Vector2(1, 2)), Vector3.ZERO, 0.0)
		K.add_box(sports, "GoalPost", Vector3(0.10, 1.8, 0.10), Vector3(gx + 1.6, 0.9, -4.6), K.world_material("door_wood.png", Color("#E4DAC2"), Vector2(1, 2)), Vector3.ZERO, 0.0)
		K.add_box(sports, "GoalBar", Vector3(3.3, 0.10, 0.10), Vector3(gx, 1.8, -4.6), K.world_material("door_wood.png", Color("#E4DAC2"), Vector2(1, 2)), Vector3.ZERO, 1.0)
	# concrete bike rack: four and a half metres of rounded loops
	var rack := Node3D.new()
	rack.name = "BikeRacks"
	_world.add_child(rack)
	K.add_box(rack, "RackRail", Vector3(4.5, 0.08, 0.08), Vector3(33.0, 0.55, 0.5), metal, Vector3.ZERO, 2.0)
	for i in range(6):
		K.add_cylinder(rack, "BikeLoop", 0.22, 0.44, Vector3(31.0 + float(i) * 0.8, 0.28, 0.5), metal, Vector3(0, 0, 90), 0.22)

func _build_school_garden() -> void:
	var garden := Node3D.new()
	garden.name = "SchoolGarden"
	_world.add_child(garden)
	var soil := K.world_material("dirt.png", Color("#8F7355"), Vector2(3, 3))
	var leaf := Style.foliage_material("leaf.png", Color("#7FA85D"), Vector2(1, 1))
	for i in range(4):
		var x := 55.2 + float(i) * 2.1
		K.add_box(garden, "GardenBed", Vector3(1.5, 0.24, 3.6), Vector3(x, 0.12, -15.0), soil, Vector3.ZERO, 1.0)
		for j in range(3):
			K.add_soft_box(garden, "GardenPlants", Vector3(0.38, 0.16, 0.34), Vector3(x, 0.30, -13.8 - float(j) * 1.1), leaf, Vector3.ZERO, 0.5)
	K.add_box(garden, "GardenPath", Vector3(1.0, 0.03, 20.0), Vector3(54.5, 0.03, -15.0), K.world_material("dirt.png", Color("#C6B28C"), Vector2(1, 8)), Vector3.ZERO, 1.0)

# ---------------------------------------------------------------------------
# Post office and recycling yard
# ---------------------------------------------------------------------------

func _build_post_office_yard() -> void:
	var yard := Node3D.new()
	yard.name = "PostOfficeYard"
	_world.add_child(yard)
	# Service counter on the east side of the building: its back stands clear
	# of the wall so Pak Sigit works behind it instead of standing in the
	# plaster, and the canopy leans off the same wall.
	K.add_box(yard, "Counter", Vector3(0.56, 0.10, 2.20), Vector3(85.60, 1.02, -6.0), K.world_material("door_wood.png", Color("#C7A66F"), Vector2(2, 1)), Vector3.ZERO, 1.0)
	K.add_box(yard, "CounterFront", Vector3(0.12, 0.92, 2.20), Vector3(85.88, 0.52, -6.0), K.world_material("door_wood.png", Color("#A98258"), Vector2(2, 1)), Vector3.ZERO, 1.0)
	K.add_box(yard, "CounterBase", Vector3(0.56, 0.92, 2.20), Vector3(85.60, 0.48, -6.0), K.world_material("door_wood.png", Color("#8F6F4C"), Vector2(2, 1)), Vector3.ZERO, 1.0)
	K.add_box(yard, "CounterCanopy", Vector3(1.70, 0.07, 2.60), Vector3(85.45, 2.34, -6.0), K.world_material("roof_terracotta.png", Color("#AC7457"), Vector2(2, 2)), Vector3.ZERO, 1.0)
	var counter_post := K.world_material("door_wood.png", Color("#BB9A6C"), Vector2(1, 2))
	for cz in [-7.22, -4.78]:
		K.add_box(yard, "CounterPost", Vector3(0.09, 2.34, 0.09), Vector3(86.22, 1.17, cz), counter_post, Vector3.ZERO, 0.0)
	# red post box, a built fixture at the exact PostBox anchor
	var post := Node3D.new()
	post.name = "PostBox"
	_world.add_child(post)
	K.add_box(post, "Post", Vector3(0.10, 0.72, 0.10), Vector3(87.0, 0.36, -2.0), Style.flat_lit(Color("#6B6254")), Vector3.ZERO, 0.0)
	K.add_box(post, "Box", Vector3(0.66, 0.94, 0.44), Vector3(87.0, 1.03, -2.0), K.world_material("door_wood.png", Color("#B94B3F"), Vector2(1, 2)), Vector3.ZERO, 0.0)
	K.add_box(post, "Slot", Vector3(0.40, 0.055, 0.02), Vector3(87.0, 1.34, -1.77), Style.flat_lit(Color("#342E28")), Vector3.ZERO, 0.0)
	K.add_box(post, "Flag", Vector3(0.04, 0.26, 0.18), Vector3(87.34, 1.28, -2.0), Style.flat_lit(Color("#C9A84C")), Vector3.ZERO, 0.0)
	# notice board on the front wall
	K.add_box(yard, "PostOfficeNotice", Vector3(1.7, 0.95, 0.045), Vector3(77.0, 1.75, -3.02), K.world_material("door_wood.png", Color("#5C4732"), Vector2(2, 1)), Vector3.ZERO, 0.0)
	for i in range(3):
		K.add_box(yard, "NoticePaper", Vector3(0.42, 0.55, 0.01), Vector3(76.5 + float(i) * 0.5, 1.78, -2.99), Style.flat_lit(Color("#FFF9EA")), Vector3.ZERO, 0.0)
	# three simple bike stands by the apron
	var metal := K.world_material("metal_brushed.png", Color("#8B9490"), Vector2(1, 2))
	for i in range(3):
		K.add_cylinder(yard, "BikeStand", 0.035, 0.62, Vector3(77.6 + float(i) * 0.8, 0.31, 3.2), metal, Vector3(90, 0, 0), 0.035)
	K.place_prop(_world, "prop_post_box.tscn", Vector3(87.0, 0, -2.0), Vector3.ZERO, "Prop_PostBox")
	K.place_prop(_world, "prop_sorting_tub.tscn", Vector3(86.0, 0, 0.0), Vector3.ZERO, "Prop_SortingTub")

func _build_recycling_yard() -> void:
	var yard := Node3D.new()
	yard.name = "RecyclingYard"
	_world.add_child(yard)
	# paved sorting apron in front of the open shed
	K.subdivided_plane(yard, Vector2(12.0, 8.0), Vector2i(4, 3), "cement_floor.png", Color("#D4D1C3"), Vector3(79.0, 0.027, 28.0), "SortingApron")
	# open gate and low corrugated fence
	var metal := K.world_material("metal_brushed.png", Color("#6E7C7A"), Vector2(1, 3))
	var corr := K.world_material("roof_weathered_blue.png", Color("#859590"), Vector2(2, 2))
	# The two brick runs flanking the apron read as walls, so they must stop the
	# player too; the old version was mesh-only and walked straight through.
	var wall_body := K.make_static_body(yard, "YardWallCollider", 1, 0)
	for side in [-1.0, 1.0]:
		K.add_box(yard, "YardFence", Vector3(0.12, 1.25, 4.0), Vector3(79.0 + side * 6.0, 0.625, 30.0), corr, Vector3.ZERO, 2.0)
		K.add_collision_box(wall_body, Vector3(0.12, 1.25, 4.0), Vector3(79.0 + side * 6.0, 0.625, 30.0))
		K.add_box(yard, "GatePillar", Vector3(0.24, 2.2, 0.24), Vector3(79.0 + side * 2.0, 1.1, 27.0), metal, Vector3.ZERO, 0.0)
	K.add_box(yard, "RecyclingGateBeam", Vector3(4.0, 0.14, 0.18), Vector3(79.0, 2.28, 27.0), metal, Vector3.ZERO, 1.0)
	# The board hangs between the two pillars so it is never a floating plate.
	# The shed itself already carries "E-WASTE RECYCLING"; the gate only names the yard.
	K.sign_label(yard, "SORTING YARD", Vector3(79.0, 1.98, 27.12), 0.0, Vector2(3.9, 0.44), Color("#F3EAD7"), "RecyclingSign")
	# weighbridge beside the spur
	K.add_box(yard, "Weighbridge", Vector3(3.4, 0.10, 1.7), Vector3(64.8, 0.05, 23.0), K.world_material("metal_brushed.png", Color("#8C928D"), Vector2(2, 1)), Vector3.ZERO, 2.0)
	# The plate faces the yard approach (+Z) and stands on two short posts so it
	# is not a floating label turned edge-on to everyone walking in.
	K.sign_label(yard, "WEIGHBRIDGE", Vector3(64.8, 1.42, 23.0), 0.0, Vector2(1.8, 0.34), Color("#E7DDC7"), "WeighbridgeSign")
	var weigh_post := K.world_material("metal_brushed.png", Color("#6E7674"), Vector2(1, 2))
	for sx in [-0.86, 0.86]:
		K.add_box(yard, "WeighbridgePost", Vector3(0.07, 1.32, 0.07), Vector3(64.8 + sx, 0.76, 22.94), weigh_post, Vector3.ZERO, 0.0)
	# material yard beside the school garden, at the exact ScrapPile anchor
	K.subdivided_plane(yard, Vector2(12.0, 8.0), Vector2i(4, 3), "dirt.png", Color("#AFA58F"), Vector3(56.0, 0.026, -31.0), "ScrapYard")
	K.place_prop(_world, "prop_ewaste_pile.tscn", Vector3(56.0, 0, -32.0), Vector3(0, 15, 0), "Prop_ScrapPile")
	K.place_prop(_world, "prop_fungus_rhizopus.tscn", Vector3(52.0, 0, -34.0), Vector3.ZERO, "Prop_FungusBoards")
	K.place_prop(_world, "prop_tarp.tscn", Vector3(59.5, 0, -30.0), Vector3(0, 25, 0), "Prop_ScrapTarp")
	K.place_prop(_world, "prop_crate.tscn", Vector3(60.0, 0, -33.0), Vector3(0, 12, 0), "Prop_ScrapCrate")
	K.place_prop(_world, "prop_sorting_bins.tscn", Vector3(80.4, 0, 25.8), Vector3.ZERO, "Prop_SortingBins")
	K.place_prop(_world, "prop_sorting_tub.tscn", Vector3(83.5, 0, 28.4), Vector3.ZERO, "Prop_YardSortingTub")

# ---------------------------------------------------------------------------
# Village green
# ---------------------------------------------------------------------------

func _build_village_green() -> void:
	# mown strips make the green read as a maintained open space
	for i in range(3):
		K.subdivided_plane(_world, Vector2(62.0, 8.0), Vector2i(16, 2), "grass.png", Color("#DCE8C7"), Vector3(-61.0, 0.023 + float(i) * 0.0005, 24.0 + float(i) * 10.0), "MownGreen")
	K.ribbon(_world, PackedVector3Array([Vector3(-88, 0, 13.8), Vector3(-76, 0, 17.5), Vector3(-60, 0, 18.0), Vector3(-44, 0, 21.0), Vector3(-30, 0, 18.0)]), 1.7, "gravel.png", Color("#E3D6B9"), "GreenFootpath", Vector2(1.0, 1.0), 0.034)
	# banana clumps, built from soft leaves so the green is never bare
	for spot in [Vector3(-82.0, 0, 20.0), Vector3(-64.0, 0, 34.0), Vector3(-39.0, 0, 29.0)]:
		_build_banana_clump(spot)
	# boundary hedge inside the south and east edges
	var hedge := Style.foliage_material("leaf.png", Color("#719D5B"), Vector2(2, 2))
	for i in range(28):
		var hx := -92.0 + float(i) * 2.4
		K.add_soft_box(_world, "BoundaryHedge", Vector3(1.5, 0.75, 0.85), Vector3(hx, 0.38, 53.2), hedge, Vector3(0, float(i % 3) * 4.0, 0), 0.45)
	for i in range(12):
		K.add_soft_box(_world, "BoundaryHedge", Vector3(0.85, 0.75, 1.5), Vector3(-30.5, 0.38, 18.0 + float(i) * 3.0), hedge, Vector3(0, float(i % 4) * 3.0, 0), 0.45)
	# these are Branch A props, requested exactly at the anchors in the brief
	K.place_prop(_world, "prop_bench.tscn", Vector3(-56.0, 0, 20.0), Vector3(0, 270, 0), "Prop_Bench_GreenA")
	K.place_prop(_world, "prop_bench.tscn", Vector3(-36.0, 0, 24.0), Vector3(0, 250, 0), "Prop_Bench_GreenB")
	K.place_prop(_world, "prop_compost_bin.tscn", Vector3(-70.0, 0, 31.0), Vector3(0, 30, 0), "Prop_CompostBin")
	# The green sign hangs off two posts; without them the plate floated in air.
	var green_post := K.world_material("bark.png", Color("#A57F55"), Vector2(1, 2))
	for sx in [-1.15, 1.15]:
		K.add_cylinder(_world, "VillageSignPost", 0.075, 2.20, Vector3(-72.0 + sx, 1.10, 13.98), green_post, Vector3.ZERO, 0.09)
	K.add_box(_world, "VillageSignRail", Vector3(2.60, 0.10, 0.08), Vector3(-72.0, 2.10, 13.98), green_post, Vector3.ZERO, 0.0)
	K.sign_label(_world, "Desa Suka Maju", Vector3(-72.0, 1.86, 14.10), 0.0, Vector2(2.8, 0.55), Color("#F5EBD8"), "VillageGreenSign")
	# gravel approach to the church porch, plus a small apron
	# The church fronts south, so its path leaves the street and curves around the
	# west gable to reach the porch instead of cutting through the nave.
	K.ribbon(_world, PackedVector3Array([Vector3(6.0, 0, 13.6), Vector3(6.0, 0, 28.0), Vector3(7.4, 0, 34.6), Vector3(10.6, 0, 37.0)]), 2.1, "gravel.png", Color("#E3D6B9"), "ChurchPath", Vector2(1.0, 1.0), 0.034)
	K.subdivided_plane(_world, Vector2(6.4, 3.2), Vector2i(3, 1), "gravel.png", Color("#DFD2B6"), Vector3(14.0, 0.03, 36.6), "ChurchApron")
	K.place_prop(_world, "prop_papaya_tree.tscn", Vector3(24.6, 0, 31.0), Vector3(0, 60, 0), "Prop_ChurchPapaya")
	K.place_prop(_world, "prop_potted_plant.tscn", Vector3(10.2, 0, 35.0), Vector3.ZERO, "Prop_ChurchPotA")
	K.place_prop(_world, "prop_potted_plant.tscn", Vector3(17.8, 0, 35.0), Vector3.ZERO, "Prop_ChurchPotB")

func _build_banana_clump(pos: Vector3) -> void:
	var trunk := K.world_material("bark.png", Color("#A79B6C"), Vector2(1, 2))
	K.add_cylinder(_world, "BananaStem", 0.12, 2.1, pos + Vector3(0, 1.05, 0), trunk, Vector3.ZERO, 0.09)
	var leaf := Style.foliage_material("leaf.png", Color("#6F9E4E"), Vector2(1.5, 2.5))
	for i in range(7):
		var a := TAU * float(i) / 7.0
		var dir := Vector3(cos(a), 0.0, sin(a))
		var mid := pos + Vector3(0, 2.1, 0) + dir * 0.72
		var mi := K.add_soft_box(_world, "BananaLeaf", Vector3(0.52, 0.035, 1.35), mid, leaf, Vector3(0, rad_to_deg(a), -22.0), 0.5)
		mi.rotation_degrees.z = -20.0

# ---------------------------------------------------------------------------
# Horizon: layered hills and a distant city grid without the global curve
# ---------------------------------------------------------------------------

func _horizon_material(tex_name: String, tint: Color, uv: Vector2) -> ShaderMaterial:
	var base := K.world_material(tex_name, tint, uv)
	var m := base.duplicate() as ShaderMaterial
	m.set_shader_parameter("use_curve", false)
	return m

func _build_horizon() -> void:
	var far := Node3D.new()
	far.name = "Horizon"
	_world.add_child(far)
	var hill_cols := [Color("#8FB78B"), Color("#A3C4A2"), Color("#B7D2B2")]
	var hills := [[Vector3(-42, 0, -205), 48.0, 13.0, 34.0], [Vector3(42, 0, -232), 58.0, 15.0, 42.0], [Vector3(136, 0, -190), 44.0, 11.0, 30.0]]
	for i in range(hills.size()):
		var h: Array = hills[i]
		var p: Vector3 = h[0]
		Style.add_mesh(far, Style.superellipsoid(Vector3(h[1], h[2], h[3]), 0.56, 32, 16), _horizon_material("plaster.png", hill_cols[i], Vector2(10, 5)), Vector3(p.x, h[2] * 0.26, p.z), Vector3.ZERO, Vector3.ONE, "BackdropHill")
	# distant city grid on the east horizon
	var city_mat := _horizon_material("plaster.png", Color("#BCCAD0"), Vector2(2, 6))
	var city := Node3D.new()
	city.name = "CitySkyline"
	far.add_child(city)
	for i in range(14):
		var bx := 138.0 + float(i % 7) * 7.0
		var bz := -50.0 + float(i / 7) * 9.0
		var bh := 10.0 + float((i * 5) % 19)
		Style.add_mesh(city, K.box_mesh(Vector3(4.4, bh, 5.0), 4.0), city_mat, Vector3(bx, bh * 0.5, bz), Vector3.ZERO, Vector3.ONE, "CityBlock")
	# The hills sit directly in the sky; no haze plane, so the map reads as a
	# clean floating diorama rather than a second slab in the distance.

# ---------------------------------------------------------------------------
# Street furniture (Branch A shims)
# ---------------------------------------------------------------------------

func _build_street_furniture() -> void:
	for x in range(-84, 95, 14):
		var pole_name := "Prop_UtilityPole_%d" % x
		K.place_prop(_world, "prop_utility_pole.tscn", Vector3(float(x), 0, 6.9), Vector3.ZERO, pole_name)
	K.place_prop(_world, "prop_footbridge.tscn", Vector3(-30.0, 0, 14.0), Vector3.ZERO, "Prop_Footbridge")
	K.place_prop(_world, "prop_sign.tscn", Vector3(-70.0, 0, 13.0), Vector3(0, 0, 0), "Prop_Sign_Village")

# ---------------------------------------------------------------------------
# Anchors, camera markers and spawns
# ---------------------------------------------------------------------------

func _build_markers() -> void:
	for spot in L.SPOTS:
		if String(spot["room"]) != "":
			continue
		_add_marker(_world, String(spot["name"]), spot["pos"])
	for point in L.ROUTE_POINTS:
		_add_marker(_world, String(point["name"]), point["pos"])
	for name in L.CAMS:
		var c: Dictionary = L.CAMS[name]
		var marker := _add_marker(_world, String(name), c["pos"])
		marker.set_meta("cam_pos", c["pos"])
		marker.set_meta("look_at", c["look"])
		marker.set_meta("fov", float(c["fov"]))

func _add_marker(parent: Node, node_name: String, pos: Vector3) -> Marker3D:
	var m := Marker3D.new()
	m.name = node_name
	m.position = pos
	parent.add_child(m)
	return m

func _build_camshots() -> void:
	pass

# ---------------------------------------------------------------------------
# Interiors and staging
# ---------------------------------------------------------------------------

func _build_interiors() -> void:
	_interiors = Node3D.new()
	_interiors.name = "Interiors"
	add_child(_interiors)
	_interiors.visible = false
	for id in L.ROOMS:
		var scene_path := String(L.ROOMS[id]["scene"])
		if not ResourceLoader.exists(scene_path):
			push_warning("Village: interior missing, skipping: " + scene_path)
			continue
		var scene := load(scene_path) as PackedScene
		var inst := scene.instantiate() as Node3D
		if inst == null:
			continue
		inst.name = String(id).to_pascal_case() + "Interior"
		inst.set_meta("interior_root", true)
		inst.set_meta("room_id", String(id))
		inst.visible = false
		inst.position = PARKED_STAGE_OFFSET
		_interiors.add_child(inst)
		_rooms[String(id)] = inst

func _build_hud_and_audio() -> void:
	var hud_script: Script = load("res://scripts/hud.gd")
	if hud_script:
		_hud = hud_script.new() as CanvasLayer
		if _hud:
			_hud.name = "HUD"
			add_child(_hud)
			# Phase 1 ships no HUD on purpose: the staging views are UI-free and the
			# real cream HUD arrives with the core systems in Task 2.
			_hud.visible = false
	# audio, all guarded by the shim
	var cue_list := [["music_village.wav", -20.0], ["amb_village_day.wav", -16.0]]
	if SceneFlow.wants_gameplay:
		cue_list = []
	for spec in cue_list:
		var stream := K.audio(String(spec[0]))
		if stream == null:
			continue
		var player := AudioStreamPlayer.new()
		player.name = "Audio_" + String(spec[0]).get_basename()
		player.stream = stream
		player.volume_db = float(spec[1])
		player.autoplay = true
		if stream is AudioStreamWAV:
			(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
		add_child(player)
		player.play()
const NPC_CHARS := {
	"Spot_NPC_BuRatna_Yard": "bu_ratna",
	"Spot_NPC_PakUmar_Gate": "pak_umar",
	"Spot_NPC_StudentA_Yard": "student_a",
	"Spot_NPC_StudentB_Yard": "student_b",
	"Spot_NPC_StudentC_Corridor": "student_c",
	"Spot_NPC_Dimas_Corridor": "dimas",
	"Spot_NPC_Ayu_Corridor": "ayu",
	"Spot_NPC_Rizki_Yard": "rizki",
	"Spot_NPC_NeighbourA_Lane": "neighbour_a",
	"Spot_NPC_NeighbourB_Lane": "neighbour_b",
	"Spot_NPC_PakJoko_Shed": "pak_joko",
}

func _build_npcs() -> void:
	for spot in L.SPOTS:
		var spot_name := String(spot["name"])
		if not NPC_CHARS.has(spot_name):
			continue
		var yaw_value: Variant = spot.get("yaw", 0.0)
		var rot: Vector3 = yaw_value if yaw_value is Vector3 else Vector3(0.0, float(yaw_value), 0.0)
		K.place_character(_world, String(NPC_CHARS[spot_name]), spot["pos"], rot, "NPC_" + String(NPC_CHARS[spot_name]).to_pascal_case(), true)

func _read_view() -> String:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--view="):
			return arg.substr(7)
	return "default"

func _layout_ok() -> bool:
	# The manifest quotes this line, and a zone overlap or an out-of-zone anchor
	# is a build failure (§15.3), never a note.
	var problems: PackedStringArray = L.validate_all()
	if problems.is_empty():
		print("LAYOUT OK")
		return true
	print("LAYOUT FAILED (%d)" % problems.size())
	for p in problems:
		print(p)
	get_tree().quit(1)
	return false

func _apply_view(requested: String) -> void:
	_view = requested
	var interior_views := {
		"home_int": ["indah_home", "CamShot_HomeInterior"],
		"classroom": ["classroom_x4", "CamShot_ClassroomBack"],
		"corridor_view": ["school_corridor", "CamShot_CorridorLength"],
		"staff_room": ["staff_room", "CamShot_StaffRoom"],
		"bk_room": ["bk_room", "CamShot_BKRoom"],
		"lab": ["science_lab", "CamShot_ScienceLab"],
		"warehouse": ["school_warehouse", "CamShot_Warehouse"],
		"ewaste_shed": ["ewaste_shed", "CamShot_EWasteShed"],
		"church_int": ["church", "CamShot_Church"],
	}
	if interior_views.has(_view):
		var pair: Array = interior_views[_view]
		_stage_interior(String(pair[0]), String(pair[1]))
		return
	_restore_exterior()
	_set_hud_visible(_view == "default")
	var player := get_node_or_null("Player") as CharacterBody3D
	if player and player.has_node("CameraPivot"):
		var rig := player.get_node("CameraPivot")
		if _view == "default":
			player.visible = true
			player.global_position = Vector3(-79.0, 0.07, 2.0)
			player.rotation = Vector3(0, 0, 0)
			rig.debug_freeze = false
			rig.reset()
			return
		player.visible = false
		if _view == "indah_closeup":
			# Face card: 1.45 m in front of the head, the player turned to camera.
			player.visible = true
			player.global_position = Vector3(-79.0, 0.07, 2.0)
			player.rotation = Vector3(0.0, PI, 0.0)
			should_show_player = true
			rig.debug_frame(Vector3(-79.0, 1.30, 3.50), Vector3(-79.0, 1.28, 2.0), 46.0)
			return
		var shot: Dictionary = L.CAMS.get(_view, {})
		should_show_player = _view == "home_ext"
		if not shot.is_empty():
			rig.debug_frame(shot["pos"], shot["look"], float(shot["fov"]))
			return
		match _view:
			"village_overview":
				rig.debug_frame(Vector3(-6.0, 86.0, 122.0), Vector3(0.0, 0.0, 5.0), 56.0)
			"topdown":
				rig.debug_frame(Vector3(0.0, 120.0, 8.0), Vector3(0.0, 0.0, 0.0), 56.0)
			"home_ext":
				rig.debug_frame(Vector3(-79.0, 5.4, 16.0), Vector3(-79.0, 1.4, -9.0), 42.0)
			"road":
				rig.debug_frame(Vector3(0.0, 4.2, 30.0), Vector3(0.0, 0.9, -5.0), 44.0)
			"terrace":
				rig.debug_frame(Vector3(-15.0, 8.6, 8.0), Vector3(-21.0, 0.7, -25.0), 46.0)
			"post_office":
				rig.debug_frame(Vector3(80.0, 3.9, 10.5), Vector3(80.0, 1.4, -3.0), 42.0)
			"recycling":
				rig.debug_frame(Vector3(79.0, 6.6, 41.0), Vector3(79.0, 1.0, 20.0), 44.0)
			"church":
				rig.debug_frame(Vector3(14.0, 5.6, 48.0), Vector3(14.0, 2.0, 27.0), 42.0)
			"school_gate":
				rig.debug_frame(Vector3(30.0, 7.0, 27.0), Vector3(30.0, 2.0, 3.0), 46.0)
			"school_yard":
				rig.debug_frame(Vector3(24.0, 7.5, 17.0), Vector3(26.0, 1.2, -18.0), 50.0)
			"shed_interior":
				rig.debug_frame(Vector3(79.0, 2.6, 12.0), Vector3(79.0, 1.2, -2.0), 40.0)
			"home_living":
				rig.debug_frame(Vector3(0.0, 2.35, 6.8), Vector3(0.0, 0.9, -0.8), 42.0)
			_:
				rig.debug_frame(Vector3(-79.0, 3.4, 9.5), Vector3(-79.0, 1.35, -9.5), 40.0)
	if player:
		player.visible = should_show_player

var should_show_player := false

func _stage_interior(room_id: String, cam_key: String) -> void:
	if not _rooms.has(room_id):
		push_warning("Village: no interior for view " + _view)
		return
	_interior_room = room_id
	_world.visible = false
	_interiors.visible = true
	for id in _rooms:
		var shown := _rooms[id] as Node3D
		if shown == null or not is_instance_valid(shown):
			continue
		shown.visible = id == room_id
		if id != room_id:
			shown.position = PARKED_STAGE_OFFSET
	_set_hud_visible(false)
	var room := _rooms[room_id] as Node3D
	room.position = Vector3.ZERO
	var player := get_node_or_null("Player") as CharacterBody3D
	if player:
		player.visible = false
		var spawn_name := ""
		for spot in L.SPOTS:
			if String(spot["room"]) == room_id and String(spot["name"]) == _first_spawn_for(room_id):
				spawn_name = String(spot["name"])
				player.global_position = spot["pos"] + Vector3(0.0, 0.07, 0.0)
				break
	_set_interior_environment()
	var shot: Dictionary = L.CAMS[cam_key]
	if player and player.has_node("CameraPivot"):
		var rig := player.get_node("CameraPivot")
		var cam_pos: Vector3 = shot["pos"]
		var cam_look: Vector3 = shot["look"]
		var cam_fov := float(shot["fov"])
		# The contract anchor sits 0.1 m from the corridor's south wall, so the
		# near plane clips it. Step inward for the screenshot only.
		if cam_key == "CamShot_CorridorLength":
			cam_pos = Vector3(-16.5, 2.2, 0.55)
			cam_look = Vector3(14.0, 1.05, -0.2)
		# Frame the classroom from its back row toward the teaching wall.
		if cam_key == "CamShot_ClassroomBack":
			cam_pos = Vector3(0.0, 2.45, 5.9)
			cam_look = Vector3(0.2, 0.9, -2.0)
			cam_fov = 46.0
		rig.debug_frame(cam_pos, cam_look, cam_fov)

func _first_spawn_for(room_id: String) -> String:
	var target := "Spawn_" + room_id.to_pascal_case() + "_1"
	for spot in L.SPOTS:
		if String(spot["room"]) == room_id and String(spot["name"]) == target:
			return target
	for spot in L.SPOTS:
		if String(spot["room"]) == room_id and String(spot["name"]).begins_with("Spawn_"):
			return String(spot["name"])
	return ""

func _set_interior_environment() -> void:
	_env.background_mode = Environment.BG_COLOR
	_env.background_color = Color("#F4EBDD")
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color("#F4EBDD")
	_env.ambient_light_energy = 0.95
	_env.fog_enabled = false
	_env.volumetric_fog_enabled = false
	_env.glow_enabled = false
	_env.adjustment_enabled = true
	_env.adjustment_brightness = 1.0
	_env.adjustment_contrast = 1.0
	_env.adjustment_saturation = 1.0
	_sun.visible = false
	_fill.visible = false
	_rain.visible = false

# ---------------------------------------------------------------------------
# Gameplay staging (Phase 2)
# ---------------------------------------------------------------------------

## Parked height for anything that must not collide with the active stage.
## Rooms and the exterior are moved instead of detached: a detached subtree is
## orphaned when the gameplay scene unloads and leaks at exit.
const PARKED_STAGE_OFFSET := Vector3(0.0, -600.0, 0.0)

## Moves the exterior out of the way, so no street collider is left behind at
## the origin, and keeps exactly one interior at ZERO.
func enter_room(room_id: String) -> Node3D:
	if not _rooms.has(room_id):
		push_warning("Village: no interior named " + room_id)
		return null
	_world.visible = false
	_world.position = PARKED_STAGE_OFFSET
	for id in _rooms:
		var other := _rooms[id] as Node3D
		if other == null or not is_instance_valid(other):
			continue
		if id == room_id:
			other.position = Vector3.ZERO
			other.visible = true
		else:
			other.position = PARKED_STAGE_OFFSET
			other.visible = false
	_interiors.visible = true
	_interior_room = room_id
	_set_hud_visible(false)
	_set_interior_environment()
	RenderingServer.global_shader_parameter_set("curve_strength", 0.0)
	return _rooms[room_id] as Node3D

func exit_room() -> void:
	for id in _rooms:
		var room := _rooms[id] as Node3D
		if room == null or not is_instance_valid(room):
			continue
		room.visible = false
		room.position = PARKED_STAGE_OFFSET
	_restore_exterior()

func current_room() -> String:
	return _interior_room

func player_node() -> CharacterBody3D:
	return get_node_or_null("Player") as CharacterBody3D

## Teleports the player to a layout anchor. Interior roots sit at ZERO, so the
## anchor coordinates work directly in both worlds.
func place_player_at_spot(spot_name: String, room_id: String = "") -> bool:
	for spot in L.SPOTS:
		if String(spot["name"]) != spot_name:
			continue
		if room_id != "" and String(spot["room"]) != room_id:
			continue
		return place_player(spot["pos"], float(spot.get("yaw", 0.0)))
	push_warning("Village: no spawn named " + spot_name)
	return false

func place_player(local_pos: Vector3, yaw_deg: float = 0.0) -> bool:
	var player := player_node()
	if player == null:
		return false
	player.global_position = local_pos + Vector3(0.0, 0.07, 0.0)
	player.rotation = Vector3(0.0, deg_to_rad(yaw_deg), 0.0)
	player.velocity = Vector3.ZERO
	player.visible = true
	if player.has_node("CameraPivot"):
		var rig := player.get_node("CameraPivot")
		rig.debug_freeze = false
		rig.reset()
	return true

## Slow orbit behind the title card: the village keeps its diorama curve and
## the player stays parked off screen.
func show_menu_backdrop() -> void:
	_view = "menu"
	_interior_room = ""
	var player := player_node()
	if player == null:
		return
	player.visible = false
	player.global_position = Vector3(-79.0, 0.07, 2.0)
	if player.has_node("CameraPivot"):
		var menu_rig := player.get_node("CameraPivot")
		menu_rig.debug_frame(Vector3(-4.0, 62.0, 96.0), Vector3(2.0, 2.0, -2.0), 58.0)

func _restore_exterior() -> void:
	_world.visible = true
	_world.position = Vector3.ZERO
	_interiors.visible = false
	_interior_room = ""
	for id in _rooms:
		var parked := _rooms[id] as Node3D
		if parked == null or not is_instance_valid(parked):
			continue
		parked.visible = false
		parked.position = PARKED_STAGE_OFFSET
	_env.background_mode = Environment.BG_SKY
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color("#E6EEDD")
	_env.ambient_light_energy = 0.75
	_env.fog_enabled = true
	_env.glow_enabled = true
	_env.adjustment_enabled = true
	_env.adjustment_brightness = 1.0
	_env.adjustment_contrast = 1.05
	_env.adjustment_saturation = 1.0
	_sun.visible = true
	_fill.visible = true
	_rain.visible = true
