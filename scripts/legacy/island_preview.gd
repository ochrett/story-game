extends Node3D

## Legacy art reference: the pre-merge "Willow Bay" island, kept so the earlier
## prop vocabulary (cottage, palms, round trees, beach, water) can still be opened
## side by side with the RUANG 10 village. Nothing in the shipping game loads this
## scene; `scenes/main.tscn` is the only entry point.
##
##   godot --path . scenes/legacy/island_preview.tscn -- --view=default


func _ready() -> void:
	_build_environment()
	_build_island()
	_build_settlement()
	_build_clouds()
	_build_camera()
	print("Willow Bay legacy preview ready")


func _build_environment() -> void:
	var env := Environment.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("#174CC2")
	sky_mat.sky_horizon_color = Color("#A8D8F4")
	sky_mat.ground_horizon_color = Color("#A8D8F4")
	sky_mat.ground_bottom_color = Color("#8FBFE0")
	sky_mat.sky_curve = 0.1
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#E6EEDD")
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.9
	env.fog_enabled = true
	env.fog_light_color = Color("#CFE6F5")
	env.fog_density = 0.0016
	var we := WorldEnvironment.new()
	we.name = "LegacyEnvironment"
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-48.0, -38.0, 0.0)
	sun.light_color = Color("#FFF3DC")
	sun.light_energy = 0.98
	sun.shadow_enabled = false
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.name = "Fill"
	fill.rotation_degrees = Vector3(-24.0, 148.0, 0.0)
	fill.light_color = Color("#CFE2F2")
	fill.light_energy = 0.26
	fill.shadow_enabled = false
	add_child(fill)


func _build_island() -> void:
	var turf := Props.material("grass.png", Color("#6C9D4A"), Vector2(18, 18))
	var sand := Props.material("sand.png", Color("#E8CF98"), Vector2(14, 14))
	var rock := Props.material("cliff.png", Color("#C9B6A6"), Vector2(10, 4))
	# turf cap, sand shelf and submerged base give the silhouette its three steps
	Style.add_mesh(self, Style.cylinder(27.0, 27.4, 1.6, 40), turf, Vector3(0, 0.4, 0), Vector3.ZERO, Vector3.ONE, "TurfCap")
	Style.add_mesh(self, Style.cylinder(30.4, 31.2, 0.9, 40), sand, Vector3(0, -0.9, 0), Vector3.ZERO, Vector3.ONE, "SandShelf")
	Style.add_mesh(self, Style.cylinder(31.2, 27.0, 2.4, 40), rock, Vector3(0, -2.5, 0), Vector3.ZERO, Vector3.ONE, "CliffBase")
	# flat sea that ignores the world curve, as the legacy shader documents
	var sea := MeshInstance3D.new()
	sea.name = "Sea"
	var plane := PlaneMesh.new()
	plane.size = Vector2(420, 420)
	plane.subdivide_width = 24
	plane.subdivide_depth = 24
	sea.mesh = plane
	sea.material_override = Style.water_material()
	sea.position = Vector3(0, -1.35, 0)
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sea)
	Style.blob_shadow(self, Vector3.ZERO, 26.0, 0.076)


func _build_settlement() -> void:
	Props.build_house(self, Vector3(-7.5, 1.2, -2.0))
	Props.build_fence_run(self, Vector3(-13.0, 1.2, 4.6), Vector3(-2.0, 1.2, 4.6))
	Props.build_bench(self, Vector3(4.6, 1.2, 5.2), 200.0)
	Props.build_lamp(self, Vector3(1.2, 1.2, 4.4))
	Props.build_mailbox(self, Vector3(-2.6, 1.2, 4.2))
	Props.build_palm(self, Vector3(9.5, 1.2, -1.0), 4.6, 0.7)
	Props.build_palm(self, Vector3(12.4, 1.2, 3.4), 4.1, -0.6)
	Props.build_palm(self, Vector3(-15.0, 1.2, 5.0), 4.4, 0.4)
	for i in range(4):
		var a := TAU * float(i) / 4.0 + 0.4
		Props.build_tree(self, Vector3(cos(a) * 15.0, 1.2, sin(a) * 12.0), "round", i + 1)
	for i in range(6):
		var a := TAU * float(i) / 6.0 + 0.2
		Props.build_bush(self, Vector3(cos(a) * 19.0, 1.2, sin(a) * 15.0), 0.7)
	for i in range(3):
		Props.build_rock(self, Vector3(-18.0 + float(i) * 2.4, 1.0, 9.5 + float(i) * 1.1), 0.7)
	Props.build_flowers(self, Vector3(-5.0, 1.2, 6.4), "flower_red.png", 6, 0.8, 5)


func _build_clouds() -> void:
	var mat := Style.flat_lit(Color("#FBF7EE"))
	var spots := [Vector3(-16.0, 13.0, -18.0), Vector3(6.0, 15.0, -22.0), Vector3(20.0, 12.5, -8.0), Vector3(-22.0, 14.0, 6.0)]
	for i in range(spots.size()):
		var root := Node3D.new()
		root.name = "Cloud"
		root.position = spots[i]
		add_child(root)
		for j in range(4):
			var offset := Vector3(float(j % 2) * 2.4 - 1.2, float(j / 2) * 0.7, float(j % 3) * 1.1 - 1.1)
			var puff := Style.add_mesh(root, Style.sphere(1.7 - float(j) * 0.18, 2.3 - float(j) * 0.2, 16, 9), mat, offset, Vector3.ZERO, Vector3.ONE, "Puff")
			puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _build_camera() -> void:
	var cam := Camera3D.new()
	cam.name = "LegacyCamera"
	cam.fov = 40.0
	cam.position = Vector3(24.0, 13.0, 30.0)
	cam.look_at_from_position(cam.position, Vector3(0.0, 1.5, 0.0))
	cam.current = true
	add_child(cam)
