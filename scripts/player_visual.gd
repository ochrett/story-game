extends Node3D

## Builds the chibi villager and animates it from the parent body's velocity.

var _model: Node3D
var _head: Node3D
var _arm_l: Node3D
var _arm_r: Node3D
var _leg_l: Node3D
var _leg_r: Node3D
var _shadow: MeshInstance3D
var _face: Sprite3D
var _time := 0.0
var _walk_phase := 0.0
var _blink_timer := 3.0
var _shadow_timer := 0.0
var _ground_y := 0.0
var _height := 1.7

func _ready() -> void:
	_build()
	_build_tools()

func _build() -> void:
	var skin := Style.flat_material(Color("#F9D9B8"), Vector2(1, 1))
	var shirt := Style.world_material("shirt_white.png", Color.WHITE, Vector2(1.0, 1.0))
	var overalls := Style.world_material("overalls.png", Color.WHITE, Vector2(1.5, 1.5))
	var hair := Style.flat_material(Color("#6B4326"), Vector2(2, 2))
	var shoe := Style.flat_material(Color("#5A3B2A"), Vector2(2, 2))
	var white := Style.flat_material(Color("#F5F1E6"), Vector2(1, 1))

	_model = Node3D.new()
	_model.name = "Model"
	add_child(_model)

	# white shirt torso, blue overalls waist and front bib
	Style.add_mesh(_model, Style.superellipsoid(Vector3(0.30, 0.23, 0.21), 0.5, 28, 16), shirt, Vector3(0, 0.79, 0))
	Style.add_mesh(_model, Style.superellipsoid(Vector3(0.295, 0.13, 0.215), 0.45, 28, 16), overalls, Vector3(0, 0.56, 0))
	Style.add_mesh(_model, Style.superellipsoid(Vector3(0.185, 0.16, 0.035), 0.42, 22, 12), overalls, Vector3(0, 0.78, -0.205))
	Style.add_mesh(_model, Style.superellipsoid(Vector3(0.028, 0.13, 0.02), 0.4, 10, 8), overalls, Vector3(-0.115, 0.93, -0.205))
	Style.add_mesh(_model, Style.superellipsoid(Vector3(0.028, 0.13, 0.02), 0.4, 10, 8), overalls, Vector3(0.115, 0.93, -0.205))
	for x in [-0.115, 0.115]:
		Style.add_mesh(_model, Style.sphere(0.025, 0.05, 10, 6), Style.flat_material(Color("#E8B83A")), Vector3(x, 0.84, -0.242))

	# legs
	_leg_l = Node3D.new(); _leg_l.position = Vector3(-0.115, 0.46, 0); _model.add_child(_leg_l)
	_leg_r = Node3D.new(); _leg_r.position = Vector3(0.115, 0.46, 0); _model.add_child(_leg_r)
	for leg in [_leg_l, _leg_r]:
		var leg_node: Node3D = leg
		Style.add_mesh(leg_node, Style.capsule(0.082, 0.34, 16, 8), skin, Vector3(0, -0.17, 0))
		Style.add_mesh(leg_node, Style.superellipsoid(Vector3(0.115, 0.075, 0.17), 0.45, 18, 10), shoe, Vector3(0, -0.36, -0.045))

	# arms
	_arm_l = Node3D.new(); _arm_l.position = Vector3(-0.34, 0.89, 0); _model.add_child(_arm_l)
	_arm_r = Node3D.new(); _arm_r.position = Vector3(0.34, 0.89, 0); _model.add_child(_arm_r)
	for arm in [_arm_l, _arm_r]:
		var arm_node: Node3D = arm
		Style.add_mesh(arm_node, Style.sphere(0.10, 0.20, 16, 8), shirt, Vector3(0, -0.02, 0))
		Style.add_mesh(arm_node, Style.capsule(0.072, 0.27, 14, 6), skin, Vector3(0, -0.18, 0))
		Style.add_mesh(arm_node, Style.sphere(0.082, 0.164, 14, 8), skin, Vector3(0, -0.33, 0))

	# head
	_head = Node3D.new(); _head.position = Vector3(0, 1.27, 0); _model.add_child(_head)
	Style.add_mesh(_head, Style.sphere(0.39, 0.78, 36, 20), skin, Vector3.ZERO, Vector3.ZERO, Vector3(1.02, 1.0, 0.96))
	Style.add_mesh(_head, Style.sphere(0.40, 0.68, 32, 16), hair, Vector3(0, 0.06, 0.045), Vector3.ZERO, Vector3(1.02, 0.9, 1.0))
	for x in [-0.355, 0.355]:
		Style.add_mesh(_head, Style.superellipsoid(Vector3(0.085, 0.19, 0.16), 0.5, 16, 10), hair, Vector3(x, -0.03, -0.01), Vector3.ZERO, Vector3(0.9, 1.0, 1.0))
	Style.add_mesh(_head, Style.superellipsoid(Vector3(0.30, 0.17, 0.16), 0.5, 20, 10), hair, Vector3(0, -0.12, 0.16))
	for i in range(5):
		var a := -1.1 + i * 0.55
		var tuft := Style.add_mesh(_head, Style.cylinder(0.0, 0.10, 0.26, 10), hair, Vector3(sin(a) * 0.24, 0.34, cos(a) * 0.11 + 0.04), Vector3(10, 0, rad_to_deg(-a * 0.6)))
		tuft.scale = Vector3(1.0, 0.8, 1.0)
	for x in [-0.405, 0.405]:
		Style.add_mesh(_head, Style.sphere(0.07, 0.14, 14, 8), skin, Vector3(x, -0.015, 0.0), Vector3.ZERO, Vector3(0.5, 1.0, 0.65))

	_face = Style.face_sprite(_head, "face_neutral.png", Vector3(0, -0.015, -0.398), 1.08)
	_face.rotation_degrees.y = 180.0

	# chunky square sunglasses
	var lens_mat := Style.flat_material(Color("#14110F"), Vector2(1, 1))
	var lens_glass := Style.flat_material(Color("#241B18"), Vector2(1, 1))
	for x in [-0.125, 0.125]:
		Style.add_mesh(_head, Style.superellipsoid(Vector3(0.155, 0.095, 0.032), 0.32, 20, 12), lens_mat, Vector3(x, 0.02, -0.408))
		Style.add_mesh(_head, Style.superellipsoid(Vector3(0.132, 0.073, 0.018), 0.28, 18, 10), lens_glass, Vector3(x, 0.022, -0.428))
		Style.add_mesh(_head, Style.superellipsoid(Vector3(0.045, 0.014, 0.012), 0.4, 10, 6), white, Vector3(x - 0.055, 0.068, -0.437), Vector3(0, 0, 18))
	Style.add_mesh(_head, Style.superellipsoid(Vector3(0.055, 0.022, 0.025), 0.4, 10, 6), lens_mat, Vector3(0, 0.024, -0.418))
	for x in [-0.28, 0.28]:
		Style.add_mesh(_head, Style.superellipsoid(Vector3(0.035, 0.025, 0.10), 0.4, 8, 6), lens_mat, Vector3(x, 0.035, -0.35))

	# starry wizard hat with a brown band and gold buckle
	var hat := Style.world_material("hat_stars.png", Color.WHITE, Vector2(2.2, 1.6))
	var band := Style.flat_material(Color("#2E8E82"), Vector2(2, 2))
	var gold := Style.flat_material(Color("#E8B43A"), Vector2(1, 1))
	Style.add_mesh(_head, Style.cylinder(0.045, 0.40, 0.60, 36), hat, Vector3(0.02, 0.60, 0.02), Vector3(0, 0, -5))
	Style.add_mesh(_head, Style.cylinder(0.40, 0.425, 0.09, 36), band, Vector3(0.01, 0.365, 0.02), Vector3(0, 0, 3))
	Style.add_mesh(_head, Style.cylinder(0.425, 0.555, 0.055, 36), hat, Vector3(0, 0.312, 0.02), Vector3(0, 0, 3))
	Style.add_mesh(_head, Style.cylinder(0.045, 0.075, 0.16, 16), hat, Vector3(0.055, 0.925, 0.02), Vector3(0, 0, -22))
	Style.add_mesh(_head, Style.sphere(0.038, 0.076, 12, 8), Style.flat_material(Color("#F6F1DA")), Vector3(0.115, 0.995, 0.02))
	Style.add_mesh(_head, Style.superellipsoid(Vector3(0.052, 0.062, 0.022), 0.2, 10, 6), gold, Vector3(0.01, 0.365, -0.415))

	# Deferred so we never add children to a parent that is still setting up.
	call_deferred("_create_shadow")

func _create_shadow() -> void:
	var world := get_tree().current_scene
	if world == null:
		world = get_parent().get_parent()
	_shadow = Style.blob_shadow(world, Vector3.ZERO, 1.15)
	_shadow.top_level = true
	if "--no-shadow" in OS.get_cmdline_user_args():
		_shadow.visible = false
	_shadow.scale = Vector3(1, 1, 1)

func _process(delta: float) -> void:
	_time += delta
	var p := get_parent() as CharacterBody3D
	if p == null:
		return
	var speed := Vector2(p.velocity.x, p.velocity.z).length()
	var grounded := p.is_on_floor()
	var moving := grounded and speed > 0.25
	_walk_phase += delta * (2.5 + speed * 1.9)
	var bob := 0.0
	if moving:
		var swing := sin(_walk_phase)
		_leg_l.rotation.x = swing * 0.65
		_leg_r.rotation.x = -swing * 0.65
		_arm_l.rotation.x = -swing * 0.55
		_arm_r.rotation.x = swing * 0.55
		_arm_l.rotation.z = 0.10
		_arm_r.rotation.z = -0.10
		bob = abs(sin(_walk_phase)) * 0.045
	else:
		_leg_l.rotation.x = lerp(_leg_l.rotation.x, 0.0, 1.0 - exp(-10.0 * delta))
		_leg_r.rotation.x = lerp(_leg_r.rotation.x, 0.0, 1.0 - exp(-10.0 * delta))
		_arm_l.rotation.x = lerp(_arm_l.rotation.x, sin(_time * 1.4) * 0.05, 1.0 - exp(-8.0 * delta))
		_arm_r.rotation.x = lerp(_arm_r.rotation.x, -sin(_time * 1.4) * 0.05, 1.0 - exp(-8.0 * delta))
		_arm_l.rotation.z = lerp(_arm_l.rotation.z, 0.12, 1.0 - exp(-8.0 * delta))
		_arm_r.rotation.z = lerp(_arm_r.rotation.z, -0.12, 1.0 - exp(-8.0 * delta))
		bob = sin(_time * 2.1) * 0.012
	if not grounded:
		_leg_l.rotation.x = -0.3
		_leg_r.rotation.x = 0.35
		_arm_l.rotation.x = -1.5
		_arm_r.rotation.x = -1.5
	_model.position.y = bob
	_head.rotation.z = sin(_time * 1.1) * 0.02
	_head.rotation.x = -0.03 + sin(_time * 1.7) * 0.015

	# blink
	_blink_timer -= delta
	if _blink_timer <= 0.0:
		_blink_timer = randf_range(2.5, 5.5)
		if _face:
			_face.texture = Style.texture("face_blink.png")
		await get_tree().create_timer(0.14).timeout
		if _face:
			_face.texture = Style.texture("face_neutral.png")

	_animate_tools(delta)
	_update_shadow(p, delta)

func _update_shadow(p: CharacterBody3D, delta: float) -> void:
	if _shadow == null:
		return
	_shadow_timer -= delta
	if _shadow_timer <= 0.0:
		_shadow_timer = 0.1
		var from := p.global_position + Vector3(0, 0.7, 0)
		var to := p.global_position + Vector3(0, -8, 0)
		var q := PhysicsRayQueryParameters3D.create(from, to)
		q.exclude = [p.get_rid()]
		var hit := p.get_world_3d().direct_space_state.intersect_ray(q)
		_ground_y = hit.position.y if not hit.is_empty() else p.global_position.y
	var air := maxf(0.0, p.global_position.y - _ground_y)
	_shadow.global_position = Vector3(p.global_position.x, _ground_y + 0.11, p.global_position.z)
	_shadow.scale = Vector3.ONE * clampf(1.0 - air * 0.16, 0.42, 1.0)

func set_expression(kind: String) -> void:
	if _face == null:
		return
	var tex := "face_neutral.png"
	if kind == "happy":
		tex = "face_happy.png"
	elif kind == "surprised":
		tex = "face_surprised.png"
	elif kind == "blink":
		tex = "face_blink.png"
	_face.texture = Style.texture(tex)
# --------------------------------------------------------------------------
# Held tools: props strapped to the right hand, switched with Q or 1-5.
# The umbrella is mounted over the shoulder so it clears the tall hat.
# --------------------------------------------------------------------------

const TOOL_NAMES := ["Axe", "Fishing Rod", "Net", "Golden Axe", "Umbrella"]

var _hand_anchor: Node3D
var _tools: Array[Node3D] = []
var _umbrella: Node3D
var _tool_index := 0
var _swing := 0.0

func _build_tools() -> void:
	_hand_anchor = Node3D.new()
	_hand_anchor.name = "HandAnchor"
	_hand_anchor.position = Vector3(0, -0.33, 0.0)
	_hand_anchor.scale = Vector3.ONE * 1.15
	_arm_r.add_child(_hand_anchor)

	var steel := Style.flat_lit(Color("#C9D6E2"))
	var wood := Style.world_material("door_wood.png", Color("#D7A878"), Vector2(1, 1))
	var gold := Style.flat_lit(Color("#E8BE45"))
	var net := Style.flat_lit(Color("#F2F0E6"))

	for kind in ["axe", "rod", "net", "gold"]:
		var root := Node3D.new()
		root.name = "Tool_" + kind
		root.visible = false
		_hand_anchor.add_child(root)
		_tools.append(root)
		match kind:
			"axe", "gold":
				var head_mat: Material = steel if kind == "axe" else gold
				Style.add_mesh(root, Style.cylinder(0.022, 0.026, 0.62, 10), wood, Vector3(0, 0.20, 0))
				Style.add_mesh(root, Style.superellipsoid(Vector3(0.16, 0.11, 0.035), 0.25, 18, 10), head_mat, Vector3(0.03, 0.50, 0), Vector3(0, 0, -8))
				Style.add_mesh(root, Style.superellipsoid(Vector3(0.05, 0.07, 0.045), 0.3, 10, 6), head_mat, Vector3(-0.12, 0.50, 0))
			"rod":
				Style.add_mesh(root, Style.cylinder(0.018, 0.030, 1.05, 10), wood, Vector3(0, 0.42, 0), Vector3(14, 0, 0))
				Style.add_mesh(root, Style.cylinder(0.024, 0.026, 0.10, 10), Style.flat_lit(Color("#4A6A8C")), Vector3(0, 0.02, 0))
			"net":
				Style.add_mesh(root, Style.cylinder(0.022, 0.026, 0.70, 10), wood, Vector3(0, 0.25, 0))
				Style.add_mesh(root, Style.cylinder(0.16, 0.16, 0.30, 18), net, Vector3(0, 0.70, 0), Vector3(0, 0, 90), Vector3(1, 1, 0.35))

	# Umbrella lives on the model, not the hand, so its canopy sits above the hat.
	_umbrella = Node3D.new()
	_umbrella.name = "Umbrella"
	_umbrella.position = Vector3(0.34, 0, -0.02)
	_umbrella.visible = false
	_model.add_child(_umbrella)
	Style.add_mesh(_umbrella, Style.cylinder(0.018, 0.022, 1.72, 8), Style.flat_lit(Color("#8A6A50")), Vector3(0, 1.40, 0))
	Style.add_mesh(_umbrella, Style.sphere(0.64, 0.40, 30, 12), Style.world_material("umbrella_green.png", Color.WHITE, Vector2(1, 1)), Vector3(0, 2.38, 0))
	Style.add_mesh(_umbrella, Style.cylinder(0.60, 0.18, 0.18, 30), Style.flat_lit(Color("#F3E8D2")), Vector3(0, 2.20, 0))
	Style.add_mesh(_umbrella, Style.sphere(0.042, 0.08, 10, 6), Style.flat_lit(Color("#E8BE45")), Vector3(0, 2.58, 0))

	select_slot(-1)

func select_slot(index: int) -> void:
	_tool_index = clampi(index, -1, 4)
	for i in range(_tools.size()):
		_tools[i].visible = i == _tool_index
	if _umbrella:
		_umbrella.visible = _tool_index == 4
	var ui := get_tree().get_first_node_in_group("ui")
	if ui and ui.has_method("show_tool"):
		ui.show_tool("" if _tool_index < 0 else TOOL_NAMES[_tool_index])

func current_tool() -> int:
	return _tool_index

func use_tool() -> void:
	if _tool_index < 0:
		return
	_swing = 1.0
	var player := get_parent() as Node3D
	var world := get_tree().current_scene
	if world and world.has_method("tool_used"):
		world.tool_used(self, TOOL_NAMES[_tool_index], player)

func _animate_tools(delta: float) -> void:
	_swing = move_toward(_swing, 0.0, delta * 3.2)
	if _umbrella and _umbrella.visible:
		_umbrella.rotation.z = sin(_time * 1.7) * 0.025
		_umbrella.position.y = 0.02 + sin(_time * 2.3) * 0.012
	if _tool_index < 0 or _tool_index >= _tools.size():
		return
	var lift := sin(_swing * PI) * 1.5
	var tool := _tools[_tool_index]
	tool.rotation.x = 0.18 + lift
	_arm_r.rotation.x += -sin(_swing * PI) * 1.6

