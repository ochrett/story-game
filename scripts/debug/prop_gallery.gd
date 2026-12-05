extends Node3D

## Asset-pass verification scene. Lays every prop and character side by side,
## captions each one, and checks that every contract child named in the brief
## exists. Nothing here is referenced by `main.tscn`.
##
##   godot --headless --path . scenes/debug/prop_gallery.tscn -- --validate
##   godot --path . scenes/debug/prop_gallery.tscn -- --only=prop_laptop_old

const PROP_DIR := "res://scenes/props/"
const CHAR_DIR := "res://scenes/characters/"
const PROTOTYPE_PROPS := ["cloud.tscn", "flower.tscn", "flower_pink.tscn", "flower_red.tscn",
		"tree.tscn", "tree_round.tscn"]

const PROP_CONTRACT := {
	"prop_laptop_old": ["Lid", "Base", "Screen", "Keyboard", "Sticker"],
	"prop_laptop_good": ["Lid", "Screen"],
	"prop_tablet": ["Screen"],
	"prop_phone": ["Screen"],
	"prop_school_bag": ["Flap", "Pocket"],
	"prop_router": ["LED_1", "LED_2", "LED_3", "LED_4", "AntennaA", "AntennaB"],
	"prop_battery_swollen": ["Cell"],
	"prop_laptop_refurb": ["Lid", "Screen"],
	"prop_hdd_exploded": ["CaseTop", "CaseBottom", "Platter_1", "Platter_2", "Spindle",
			"ActuatorArm", "ReadHead", "Magnet", "PCB", "Chip_1", "Chip_2", "SATA",
			"Screw_1", "Screw_2", "Screw_3", "Screw_4", "Screw_5", "Screw_6"],
	"prop_hdd_assembled": [],
	"prop_fluid_apparatus": ["PlungerA", "PlungerB", "Gauge", "Float", "Water", "Tube"],
	"prop_microscope": ["Stage", "Lens", "Eyepiece", "Mirror"],
	"prop_ewaste_pile": ["PileRoot", "Piece_1", "Piece_2", "Piece_3", "Piece_4", "Piece_5",
			"Piece_6", "Piece_7", "Piece_8", "Piece_9", "Piece_10", "Piece_11", "Piece_12"],
	"prop_fungus_rhizopus": ["Colony"],
	"prop_fungus_aspergillus": ["Colony", "Dish"],
	"prop_slides": ["Slide_1", "Slide_2", "Slide_3"],
	"prop_workbench": ["Top", "Vice", "ToolWall"],
	"prop_conveyor": ["Belt", "Roller_1", "Roller_2", "Roller_3", "Roller_4", "Roller_5",
			"Roller_6", "Roller_7", "Roller_8", "Motor", "RailL", "RailR", "EStop"],
	"prop_sorting_bins": ["BinHazard", "BinSafe"],
	"prop_sorting_tub": ["Tub"],
	"prop_rebuilt_case": ["CaseTop", "CaseBottom", "Ports"],
	"prop_periodic_table": ["Poster", "Cell_1", "Cell_2", "Cell_3", "Cell_4", "Cell_5",
			"Cell_6", "Cell_7", "Cell_8", "Cell_9", "Cell_10", "Cell_11", "Cell_12"],
	"prop_wall_map": ["Poster"],
	"prop_tv": ["Screen", "DialL", "DialR", "Antenna"],
	"prop_newspaper": ["Page", "Headline"],
	"prop_booklet": ["Cover", "Pages"],
	"prop_notebook": ["Cover", "Pages", "Pencil"],
	"prop_notebook_open": ["PageL", "PageR"],
	"prop_box_unmarked": ["Lid", "Tape"],
	"prop_bicycle": ["WheelF", "WheelR", "Frame", "Basket", "Bell"],
	"prop_school_desk": ["DeskTop", "Chair", "NameSlot"],
	"prop_teacher_desk": ["Top", "Drawers"],
	"prop_blackboard": ["Board", "Tray"],
	"prop_wall_clock": ["HandHour", "HandMinute"],
	"prop_ceiling_fan": ["FanPivot"],
	"prop_shoe_rack": ["Shelf_1", "Shelf_2", "Shelf_3"],
	"prop_bookshelf": ["Shelf_1", "Shelf_2", "Shelf_3", "Shelf_4"],
	"prop_notice_board": ["Glass", "Paper_1", "Paper_2", "Paper_3", "Paper_4"],
	"prop_water_tank": ["Tank", "Stand", "Tap"],
	"prop_water_jar": ["Jar", "Ladle"],
	"prop_clothesline": ["Line", "Cloth_1", "Cloth_2", "Cloth_3", "Cloth_4"],
	"prop_scarecrow": ["Cross", "Hat", "Coat"],
	"prop_compost_bin": ["Bin", "Lid"],
	"prop_utility_pole": ["Pole", "Crossarm", "Wire"],
	"prop_footbridge": ["Plank_1", "Plank_2", "Plank_3", "RailL", "RailR"],
	"prop_school_gate": ["PillarL", "PillarR", "GateL", "GateR", "Sign"],
	"prop_flag_pole": ["Pole", "Flag"],
	"prop_goal_post": ["PostL", "PostR", "Bar"],
	"prop_basketball_hoop": ["Backboard", "Rim"],
	"prop_bike_rack": ["Loop_1", "Loop_2", "Loop_3", "Loop_4", "Loop_5", "Loop_6"],
	"prop_post_box": ["Box", "Slot", "Flag"],
	"prop_warung_counter": ["Counter", "Shutter"],
	"prop_crate": ["Lid"],
	"prop_old_chair": ["Seat", "Back"],
	"prop_hanging_bulb": ["Bulb", "Light"],
	"prop_dust_motes": ["Motes"],
	"prop_rice_tuft": [],
	"prop_tarp": [],
	"prop_papaya_tree": ["Trunk", "Leaf", "Fruit"],
	"prop_plastic_chair": ["Seat", "Back", "LegFront", "LegBack", "Arm"],
	"prop_bicycle_rack": ["Rail", "HopperFront", "HopperLoop", "Foot"],
	"prop_bench": ["SeatSlat", "BackSlat", "Leg", "BackPost"],
	"prop_potted_plant": ["Pot", "PotRim", "Soil", "Leaf"],
	"prop_sign": ["Post", "Board", "SignPlate", "BoardTrim"],
}

const CHAR_CHILDREN := ["Head", "ArmL", "ArmR", "LegL", "LegR", "Body", "Face", "BlobShadow"]

var failures := 0

func _ready() -> void:
	_build_environment()
	var only := ""
	var validate := false
	for a in OS.get_cmdline_user_args():
		if a == "--validate":
			validate = true
		elif a.begins_with("--only="):
			only = a.substr(7)
	var entries := _collect(only)
	var framed := _layout(entries, not only.is_empty())
	_make_camera(framed, not only.is_empty())
	_check(entries, only)
	if validate:
		print("GALLERY %s  (%d entries, %d failures)" % ["OK" if failures == 0 else "FAIL", entries.size(), failures])
		get_tree().quit(0 if failures == 0 else 1)

func _build_environment() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("#174CC2")
	sky_mat.sky_horizon_color = Color("#A8D8F4")
	sky_mat.sky_curve = 0.10
	sky_mat.ground_bottom_color = Color("#C9DCC0")
	sky_mat.ground_horizon_color = Color("#A8D8F4")
	var sky := Sky.new()
	sky.sky_material = sky_mat
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#E6EEDD")
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.9
	env.tonemap_white = 6.0
	env.glow_enabled = true
	env.glow_intensity = 0.3
	env.glow_bloom = 1.0
	env.glow_hdr_threshold = 0.08
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.05
	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.light_color = Color("#FFF3DC")
	sun.light_energy = 0.98
	sun.rotation_degrees = Vector3(-48, 38, 0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 30.0
	add_child(sun)
	var floor_mi := MeshInstance3D.new()
	floor_mi.name = "GalleryFloor"
	var pm := PlaneMesh.new()
	pm.size = Vector2(80, 80)
	floor_mi.mesh = pm
	floor_mi.material_override = Style.world_material("cement_floor.png", Color("#D9D2C2"), Vector2(24, 24))
	floor_mi.position = Vector3(0, -0.005, 0)
	floor_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(floor_mi)

func _collect(only: String) -> Array:
	var list: Array = []
	var scene := _arg_value("--scene")
	if scene != "":
		list.append({"id": scene.get_file().get_basename(), "path": scene, "kind": "scene"})
		return list
	for dir_path in [PROP_DIR, CHAR_DIR]:
		var d := DirAccess.open(dir_path)
		if d == null:
			continue
		var names: Array = []
		for f in d.get_files():
			if f.ends_with(".tscn") and not f.ends_with(".tscn.remap"):
				names.append(f)
		names.sort()
		for f in names:
			if dir_path == PROP_DIR and f in PROTOTYPE_PROPS:
				continue
			var id: String = str(f).get_basename()
			if only != "" and id != only:
				continue
			list.append({"id": id, "path": dir_path + f, "kind": "char" if dir_path == CHAR_DIR else "prop"})
	return list

func _arg_value(key: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(key + "="):
			return a.substr(key.length() + 1)
	return ""

func _layout(entries: Array, single: bool) -> AABB:
	var total := AABB()
	var first := true
	var x := 0.0
	var z := 0.0
	var row_h := 0.0
	var cols_arg := _arg_value("--cols")
	var columns := 5 if single else (int(cols_arg) if cols_arg != "" else 6)
	var spacing := 3.0
	var i := 0
	for e in entries:
		var ps := load(e["path"]) as PackedScene
		if ps == null:
			print("MISSING  ", e["path"])
			failures += 1
			continue
		var inst := ps.instantiate() as Node3D
		if inst == null:
			print("NOT A NODE3D  ", e["path"])
			failures += 1
			continue
		inst.name = e["id"]
		# props front local +Z and face the camera as authored; characters front -Z and turn round
		if e["kind"] == "char" or e["kind"] == "scene":
			inst.rotation_degrees.y = 180.0
		add_child(inst)
		if e["kind"] == "scene":
			inst.process_mode = Node.PROCESS_MODE_DISABLED
		var box := _aabb(inst)
		if single:
			inst.position = Vector3.ZERO
		else:
			x = float(i % columns) * spacing
			z = float(i / columns) * spacing
			inst.position = Vector3(x, -box.position.y, z)
			row_h = maxf(row_h, box.size.z)
		var cap := Label3D.new()
		cap.name = "Caption"
		cap.text = e["id"]
		cap.font_size = 48
		cap.pixel_size = 0.0022
		cap.outline_size = 0
		cap.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		cap.modulate = Color("#2B3A33")
		if e["kind"] == "char":
			cap.position = Vector3(inst.position.x, box.size.y + 0.10, inst.position.z)
		else:
			cap.position = Vector3(inst.position.x, 0.02, inst.position.z + box.size.z * 0.5 + 0.40)
		add_child(cap)
		var world := AABB(box.position + inst.position, box.size)
		if first:
			total = world
			first = false
		else:
			total = total.merge(world)
		i += 1
	return total

func _aabb(n: Node3D) -> AABB:
	var box := AABB()
	var first := true
	var stack: Array = [n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is VisualInstance3D and cur.name != &"BlobShadow" and (cur as VisualInstance3D).is_visible_in_tree():
			var b: AABB = (cur as VisualInstance3D).get_aabb()
			if cur != n:
				b.position += (cur as Node3D).global_position - n.global_position
			if first:
				box = b
				first = false
			else:
				box = box.merge(b)
		for c in cur.get_children():
			stack.append(c)
	return box

func _make_camera(box: AABB, single: bool) -> void:
	var cam := Camera3D.new()
	cam.name = "GalleryCamera"
	cam.fov = 35.0
	cam.far = 300.0
	var vp := get_viewport().get_visible_rect().size
	var aspect := 1.777 if vp.y <= 0.0 else vp.x / vp.y
	var centre := box.position + box.size * 0.5
	var tan_half := tan(deg_to_rad(cam.fov) * 0.5)
	var dist := 1.0
	if single:
		dist = maxf(maxf(box.size.x, box.size.y) * 0.5 / tan_half * 1.15, 0.30)
	else:
		var dist_w := box.size.x * 0.5 / (tan_half * aspect)
		var dist_h := box.size.y * 0.5 / tan_half
		var dist_z := box.size.z * 0.5 + 2.0
		dist = maxf(maxf(dist_w, dist_h) * 1.38, dist_z)
	var eye := centre + Vector3(dist * 0.56, dist * 0.30, dist * 0.78)
	cam.position = eye
	add_child(cam)
	cam.look_at_from_position(eye, centre, Vector3.UP)
	cam.current = true

func _check(entries: Array, only: String) -> void:
	for e in entries:
		var path: String = e["path"]
		if not ResourceLoader.exists(path):
			print("MISSING  ", path)
			failures += 1
			continue
		var ps := load(path) as PackedScene
		var inst: Node = ps.instantiate()
		# Procedural props assemble their children in _ready(), so the check runs
		# against a live instance instead of a detached one.
		add_child(inst)
		var required: Array = []
		if e["kind"] == "char":
			required = CHAR_CHILDREN
		elif PROP_CONTRACT.has(e["id"]):
			required = PROP_CONTRACT[e["id"]]
		elif e["kind"] == "scene" or not only.is_empty():
			pass
		else:
			print("NO CONTRACT  ", e["id"])
			failures += 1
		var missing: Array = []
		for nm in required:
			if inst.find_child(nm, true, false) == null:
				missing.append(nm)
		if missing.is_empty():
			print("ok   %-26s %s" % [e["id"], "character" if e["kind"] == "char" else "%d contract nodes" % required.size()])
		else:
			print("FAIL %-26s missing %s" % [e["id"], str(missing)])
			failures += 1
		inst.free()