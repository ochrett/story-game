extends Node3D

## Indah Pradipta: the prototype villager rig, re-dressed as a student of
## SMAN 1 Suka Maju. Every pivot, radius and timing below is copied verbatim
## from `player_visual.gd`; only the clothes, the hair and the props changed.
## No tools: `player.gd` guards every tool call with `has_method()`.

var _model: Node3D
var _body: Node3D
var _head: Node3D
var _arm_l: Node3D
var _arm_r: Node3D
var _leg_l: Node3D
var _leg_r: Node3D
var _shadow: MeshInstance3D
var _face: Sprite3D
var _face_tex := "face_indah_neutral.png"
var _time := 0.0
var _walk_phase := 0.0
var _blink_timer := 3.0
var _shadow_timer := 0.0
var _ground_y := 0.0
var _height := 1.66
var riding := false
var _ride_phase := 0.0

const SKIN := Color("#F3D3B0")
const HAIR := Color("#2B2320")
const HAIR_LIGHT := Color("#3A302B")
const UNIFORM := Color("#FBF7EE")
const NAVY := Color("#2E3F63")
const COLLAR := Color("#2C3E6B")
const POCKET := Color("#F2EDE1")
const SOCK := Color("#F4F1E8")
const SHOE := Color("#2A2A2E")
const SOLE := Color("#E9E5DA")
const BAG := Color("#33507F")
const STRAP := Color("#2C4468")
const PATCH := Color("#C0503E")

func _ready() -> void:
	_build()

func _build() -> void:
	var skin := Style.flat_material(SKIN, Vector2(1, 1))
	var shirt := Style.world_material("uniform_white.png", UNIFORM, Vector2(1.0, 1.0))
	var skirt := Style.world_material("fabric_navy.png", NAVY, Vector2(1.6, 1.6))
	var bag_mat := Style.world_material("fabric_navy.png", BAG, Vector2(1.2, 1.2))
	var bag_fade := Style.world_material("fabric_navy.png", BAG.lightened(0.14), Vector2(1.2, 1.2))
	var hair := Style.flat_material(HAIR, Vector2(2, 2))
	var hair_hi := Style.flat_material(HAIR_LIGHT, Vector2(2, 2))
	var shoe := Style.flat_material(SHOE, Vector2(2, 2))
	var sole := Style.flat_material(SOLE, Vector2(1, 1))
	var sock := Style.flat_material(SOCK, Vector2(1, 1))

	_model = Node3D.new()
	_model.name = "Model"
	add_child(_model)

	_body = Node3D.new()
	_body.name = "Body"
	_model.add_child(_body)

	# white uniform shirt, navy collar, breast pocket and the INDAH name tag
	Style.add_mesh(_body, Style.superellipsoid(Vector3(0.30, 0.24, 0.215), 0.5, 28, 16), shirt, Vector3(0, 0.80, 0))
	for side in [-1.0, 1.0]:
		Style.add_mesh(_body, Style.superellipsoid(Vector3(0.105, 0.045, 0.028), 0.4, 18, 10),
				Style.flat_material(COLLAR, Vector2(1, 1)), Vector3(side * 0.075, 1.015, -0.19),
				Vector3(0, 0, side * 22))
	Style.add_mesh(_body, Props.box(Vector3(0.10, 0.06, 0.018)), Style.flat_material(POCKET, Vector2(1, 1)),
			Vector3(-0.125, 0.925, -0.176))
	Style.add_mesh(_body, Props.box(Vector3(0.095, 0.028, 0.012)), Style.flat_material(Color("#FFFFFF"), Vector2(1, 1)),
			Vector3(0.115, 0.955, -0.176))
	PropKit.sign_text(_body, "INDAH", Vector3(0.115, 0.955, -0.1845), 0.014, 180.0,
			Color("#2C3E6B"), "NameTag")

	# navy school skirt
	Style.add_mesh(_body, Style.cylinder(0.285, 0.395, 0.36, 32), skirt, Vector3(0, 0.47, 0))

	# backpack, straps, front patch and the soft fade on its lower corner
	Style.add_mesh(_body, Style.superellipsoid(Vector3(0.19, 0.25, 0.115), 0.45, 24, 14), bag_mat, Vector3(0, 0.84, 0.235))
	Style.add_mesh(_body, Style.superellipsoid(Vector3(0.150, 0.16, 0.045), 0.45, 20, 12), bag_fade,
			Vector3(0, 0.70, 0.300))
	for x in [-0.14, 0.14]:
		Style.add_mesh(_body, Style.superellipsoid(Vector3(0.042, 0.22, 0.028), 0.4, 14, 10),
				Style.flat_material(STRAP, Vector2(1, 1)), Vector3(x, 0.90, -0.16))
	Style.add_mesh(_body, Props.box(Vector3(0.340, 0.016, 0.012)), Style.flat_material(Color("#54739E"), Vector2(1, 1)),
			Vector3(0, 0.775, 0.352))
	Style.add_mesh(_body, Props.box(Vector3(0.360, 0.022, 0.014)), Style.flat_material(Color("#40608E"), Vector2(1, 1)),
			Vector3(0, 0.612, 0.340))
	Style.add_mesh(_body, Props.box(Vector3(0.055, 0.045, 0.008)), Style.flat_material(PATCH, Vector2(1, 1)),
			Vector3(0, 0.72, 0.336))
	# one repaired seam on the right strap
	Style.add_mesh(_body, Props.box(Vector3(0.046, 0.012, 0.012)), Style.flat_material(Color("#5A6E92"), Vector2(1, 1)),
			Vector3(0.14, 0.79, -0.168))

	# legs: bare leg, sock, shoe with a sole strip and one scuffed edge
	_leg_l = Node3D.new(); _leg_l.name = "LegL"; _leg_l.position = Vector3(-0.115, 0.46, 0); _model.add_child(_leg_l)
	_leg_r = Node3D.new(); _leg_r.name = "LegR"; _leg_r.position = Vector3(0.115, 0.46, 0); _model.add_child(_leg_r)
	for leg in [_leg_l, _leg_r]:
		var leg_node: Node3D = leg
		Style.add_mesh(leg_node, Style.capsule(0.082, 0.34, 16, 8), skin, Vector3(0, -0.17, 0))
		Style.add_mesh(leg_node, Style.capsule(0.084, 0.14, 14, 6), sock, Vector3(0, -0.26, 0))
		Style.add_mesh(leg_node, Style.superellipsoid(Vector3(0.118, 0.072, 0.175), 0.45, 18, 10), shoe, Vector3(0, -0.365, -0.045))
		Style.add_mesh(leg_node, Props.box(Vector3(0.205, 0.016, 0.30)), sole, Vector3(0, -0.418, -0.045))
	Style.add_mesh(_leg_r, Props.box(Vector3(0.012, 0.030, 0.10)), Style.flat_material(Color("#1E1E22"), Vector2(1, 1)),
			Vector3(0.112, -0.372, -0.075))

	# arms: short uniform sleeve, forearm, mitten hand
	_arm_l = Node3D.new(); _arm_l.name = "ArmL"; _arm_l.position = Vector3(-0.34, 0.89, 0); _model.add_child(_arm_l)
	_arm_r = Node3D.new(); _arm_r.name = "ArmR"; _arm_r.position = Vector3(0.34, 0.89, 0); _model.add_child(_arm_r)
	for arm in [_arm_l, _arm_r]:
		var arm_node: Node3D = arm
		Style.add_mesh(arm_node, Style.sphere(0.10, 0.20, 16, 8), shirt, Vector3(0, -0.02, 0))
		Style.add_mesh(arm_node, Style.capsule(0.072, 0.27, 14, 6), skin, Vector3(0, -0.18, 0))
		Style.add_mesh(arm_node, Style.sphere(0.082, 0.164, 14, 8), skin, Vector3(0, -0.33, 0))

	# head: the locked r 0.39 sphere at y 1.27, now with a dark bob and ponytail
	_head = Node3D.new(); _head.name = "Head"; _head.position = Vector3(0, 1.27, 0); _model.add_child(_head)
	Style.add_mesh(_head, Style.sphere(0.39, 0.78, 36, 20), skin, Vector3.ZERO, Vector3.ZERO, Vector3(1.02, 1.0, 0.96))
	Style.add_mesh(_head, Style.sphere(0.405, 0.78, 32, 18), hair, Vector3(0, 0.055, 0.02), Vector3.ZERO, Vector3(1.02, 0.92, 1.0))
	for x in [-0.355, 0.355]:
		Style.add_mesh(_head, Style.superellipsoid(Vector3(0.085, 0.19, 0.16), 0.5, 16, 10), hair, Vector3(x, -0.03, -0.01), Vector3.ZERO, Vector3(0.9, 1.0, 1.0))
	Style.add_mesh(_head, Style.superellipsoid(Vector3(0.30, 0.17, 0.16), 0.5, 20, 10), hair, Vector3(0, -0.12, 0.16))
	# fringe: five tapered tufts lying down over the brow, tips just clear of the face card
	for i in range(5):
		var a := -1.1 + i * 0.55
		var tuft := Style.add_mesh(_head, Style.cylinder(0.0, 0.085, 0.22, 10), hair, Vector3(sin(a) * 0.19, 0.24, -0.345), Vector3(-163, 0, rad_to_deg(-a * 0.6) * 0.5))
		tuft.scale = Vector3(1.0, 1.0, 0.85)
	# high ponytail: swept up and back so it clears the backpack when seen from behind
	Style.add_mesh(_head, Style.capsule(0.075, 0.40, 16, 8), hair, Vector3(0.055, 0.10, 0.315), Vector3(140, 0, 6))
	Style.add_mesh(_head, Style.superellipsoid(Vector3(0.055, 0.10, 0.045), 0.45, 14, 8), hair_hi, Vector3(0.040, 0.20, 0.285))
	for x in [-0.405, 0.405]:
		Style.add_mesh(_head, Style.sphere(0.07, 0.14, 14, 8), skin, Vector3(x, -0.015, 0.0), Vector3.ZERO, Vector3(0.5, 1.0, 0.65))

	# a pencil tucked behind her right ear
	Style.add_mesh(_head, Style.cylinder(0.008, 0.008, 0.16, 8), Style.flat_material(Color("#E8BE45"), Vector2(1, 1)),
			Vector3(0.40, 0.06, -0.02), Vector3(0, 0, 18))
	Style.add_mesh(_head, Style.cylinder(0.009, 0.009, 0.022, 8), Style.flat_material(Color("#D98C8C"), Vector2(1, 1)),
			Vector3(0.415, 0.135, -0.02), Vector3(0, 0, 18))

	_face = Style.face_sprite(_head, "face_indah_neutral.png", Vector3(0, -0.015, -0.398), 1.08, "Face")
	_face.rotation_degrees.y = 180.0

	# Deferred so we never add children to a parent that is still setting up.
	call_deferred("_create_shadow")

func _create_shadow() -> void:
	var world := get_tree().current_scene
	if world == null:
		world = get_parent().get_parent()
	_shadow = Style.blob_shadow(world, Vector3.ZERO, 1.15)
	_shadow.name = "BlobShadow"
	_shadow.top_level = true
	if "--no-shadow" in OS.get_cmdline_user_args():
		_shadow.visible = false
	_shadow.scale = Vector3(1, 1, 1)

func set_riding(value: bool) -> void:
	riding = value
	if not riding:
		_model.position.y = 0.0
		_model.rotation.x = 0.0

func _process(delta: float) -> void:
	_time += delta
	var p := get_parent() as CharacterBody3D
	if p == null:
		return
	if riding:
		_ride_pose(p, delta)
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
			Style.set_face_texture(_face, "face_blink.png")
		await get_tree().create_timer(0.14).timeout
		if _face:
			Style.set_face_texture(_face, _face_tex)

	_update_shadow(p, delta)

## Seated on the saddle with hands out on the bars. The legs share one pedal
## phase so the knees alternate as the wheels turn, and the whole body rides a
## few centimetres above the feet so it sits on the saddle instead of in it.
func _ride_pose(p: CharacterBody3D, delta: float) -> void:
	var speed := absf(float(p.get("ride_speed")))
	_ride_phase += delta * (4.2 + speed * 1.45)
	var pedal := sin(_ride_phase)
	_leg_l.rotation.x = 0.92 + pedal * 0.30
	_leg_r.rotation.x = 0.92 - pedal * 0.30
	_leg_l.rotation.z = 0.04
	_leg_r.rotation.z = -0.04
	_arm_l.rotation.x = 1.18
	_arm_r.rotation.x = 1.18
	_arm_l.rotation.z = 0.08
	_arm_r.rotation.z = -0.08
	_model.position.y = 0.18 + absf(pedal) * 0.006
	_model.rotation.x = lerp(_model.rotation.x, -0.055, 1.0 - exp(-6.0 * delta))
	_head.rotation.x = -0.05
	_head.rotation.z = 0.0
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
	var tex := "face_indah_neutral.png"
	match kind:
		"happy":
			tex = "face_indah_happy.png"
		"worried":
			tex = "face_indah_worried.png"
		"sad":
			tex = "face_indah_sad.png"
		"determined":
			tex = "face_indah_determined.png"
		"surprised":
			tex = "face_happy.png"
		"blink":
			tex = "face_blink.png"
	_face_tex = tex
	Style.set_face_texture(_face, tex)