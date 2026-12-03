extends CharacterBody3D

## A small island neighbour. Waddles around a home spot, turns to face you
## when you come near, and chats in a soft rounded speech bubble.

@export var villager_name := "Pip"
@export var face_texture := "face_neutral.png"
@export var coat := Color("#F6C25A")
@export var shirt := Color("#7FB6D8")
@export var snout := true
@export var home := Vector3.ZERO
@export var wander_radius := 3.2
@export var greeting := ["Hello there!", "Welcome to Willow Bay.", "Nice weather for a stroll, hm?"]
@export var locked_facing := false

var _model: Node3D
var _head: Node3D
var _arm_l: Node3D
var _arm_r: Node3D
var _leg_l: Node3D
var _leg_r: Node3D
var _face: Sprite3D
var _shadow: MeshInstance3D
var _time := 0.0
var _phase := 0.0
var _blink := 3.0
var _next_think := 2.0
var _target := Vector3.ZERO
var _walking := false
var _talk_timer := 0.0
var _ground_y := 0.0
var _shadow_tick := 0.0

func _ready() -> void:
	add_to_group("villager")
	add_to_group("interactable")
	if home == Vector3.ZERO:
		home = global_position
	_target = global_position
	_build()
	call_deferred("_create_shadow")

func get_prompt_text() -> String:
	return "Talk to " + villager_name

func interact(_who: Node) -> void:
	var ui := get_tree().get_first_node_in_group("ui")
	var line: String = greeting[randi() % greeting.size()]
	if ui and ui.has_method("say"):
		ui.say(villager_name, line)
	_talk_timer = 3.0
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player:
		var to := player.global_position - global_position
		rotation.y = atan2(-to.x, -to.z)
	if _face:
		_face.texture = Style.texture("face_happy.png")
		await get_tree().create_timer(1.6).timeout
		if _face:
			_face.texture = Style.texture(face_texture)

func _build() -> void:
	var body_shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.32
	capsule.height = 1.35
	body_shape.shape = capsule
	body_shape.position = Vector3(0, 0.72, 0)
	add_child(body_shape)

	var fur := Style.flat_material(coat, Vector2(2, 2))
	var fur_light := Style.flat_material(coat.lightened(0.18), Vector2(2, 2))
	var cream := Style.flat_material(Color("#F8EFE2"), Vector2(1, 1))
	var shoe := Style.flat_material(Color("#5A3B2A"), Vector2(1, 1))
	var dark := Style.flat_material(Color("#3A2A24"), Vector2(1, 1))

	_model = Node3D.new()
	_model.name = "Model"
	add_child(_model)

	# plump body with a little knitted vest
	Style.add_mesh(_model, Style.superellipsoid(Vector3(0.34, 0.30, 0.28), 0.55, 28, 16), fur, Vector3(0, 0.52, 0))
	Style.add_mesh(_model, Style.superellipsoid(Vector3(0.35, 0.20, 0.285), 0.55, 28, 16), Style.flat_material(shirt, Vector2(1, 1)), Vector3(0, 0.60, 0))
	Style.add_mesh(_model, Style.superellipsoid(Vector3(0.24, 0.17, 0.22), 0.55, 24, 14), cream, Vector3(0, 0.46, -0.08))
	for x in [-0.10, 0.10]:
		Style.add_mesh(_model, Style.sphere(0.035, 0.07, 10, 6), Style.flat_material(Color("#E8B83A"), Vector2(1, 1)), Vector3(x, 0.57, -0.285))
	Style.add_mesh(_model, Style.sphere(0.075, 0.15, 12, 8), fur_light, Vector3(0, 0.50, 0.30))
	# little feet
	_leg_l = Node3D.new(); _leg_l.position = Vector3(-0.13, 0.24, 0); _model.add_child(_leg_l)
	_leg_r = Node3D.new(); _leg_r.position = Vector3(0.13, 0.24, 0); _model.add_child(_leg_r)
	for leg in [_leg_l, _leg_r]:
		var ln: Node3D = leg
		Style.add_mesh(ln, Style.sphere(0.10, 0.15, 14, 8), shoe, Vector3(0, -0.12, -0.02))
	# stubby arms
	_arm_l = Node3D.new(); _arm_l.position = Vector3(-0.33, 0.62, 0); _model.add_child(_arm_l)
	_arm_r = Node3D.new(); _arm_r.position = Vector3(0.33, 0.62, 0); _model.add_child(_arm_r)
	for arm in [_arm_l, _arm_r]:
		var an: Node3D = arm
		Style.add_mesh(an, Style.capsule(0.085, 0.30, 14, 6), fur, Vector3(0, -0.14, 0))
		Style.add_mesh(an, Style.sphere(0.095, 0.19, 14, 8), fur_light, Vector3(0, -0.31, 0))
	# big round head
	_head = Node3D.new(); _head.position = Vector3(0, 1.05, 0); _model.add_child(_head)
	Style.add_mesh(_head, Style.sphere(0.40, 0.80, 36, 20), fur, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.96))
	for x in [-0.26, 0.26]:
		Style.add_mesh(_head, Style.sphere(0.135, 0.20, 16, 10), fur, Vector3(x, 0.34, -0.02), Vector3(0, 0, 0), Vector3(1.0, 1.0, 0.7))
		Style.add_mesh(_head, Style.sphere(0.085, 0.13, 12, 8), cream, Vector3(x, 0.33, -0.09), Vector3(0, 0, 0), Vector3(1.0, 1.0, 0.6))
	if snout:
		Style.add_mesh(_head, Style.superellipsoid(Vector3(0.15, 0.11, 0.10), 0.5, 18, 10), fur_light, Vector3(0, -0.10, -0.37))
		for x in [-0.05, 0.05]:
			Style.add_mesh(_head, Style.sphere(0.018, 0.03, 8, 6), dark, Vector3(x, -0.10, -0.465))
	_face = Style.face_sprite(_head, face_texture, Vector3(0, -0.02, -0.392), 1.02)
	_face.rotation_degrees.y = 180.0
	# rosy blush and a tuft
	Style.add_mesh(_head, Style.sphere(0.05, 0.10, 10, 6), Style.flat_material(Color("#F7A59A"), Vector2(1, 1)), Vector3(-0.30, -0.13, -0.30), Vector3.ZERO, Vector3(1.0, 0.6, 0.45))
	Style.add_mesh(_head, Style.sphere(0.05, 0.10, 10, 6), Style.flat_material(Color("#F7A59A"), Vector2(1, 1)), Vector3(0.30, -0.13, -0.30), Vector3.ZERO, Vector3(1.0, 0.6, 0.45))
	Style.add_mesh(_head, Style.sphere(0.09, 0.18, 10, 6), fur_light, Vector3(0, 0.40, 0.02))

func _create_shadow() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	_shadow = Style.blob_shadow(scene, Vector3.ZERO, 1.05)
	_shadow.top_level = true
	_shadow.scale = Vector3.ONE

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= 22.0 * delta
	if locked_facing:
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return
	_next_think -= delta
	if _next_think <= 0.0:
		_next_think = randf_range(3.5, 7.5)
		var a := randf() * TAU
		var r := randf_range(0.4, wander_radius)
		_target = home + Vector3(cos(a) * r, 0, sin(a) * r)
		_walking = true
	var to := _target - global_position
	to.y = 0.0
	var dist := to.length()
	var wanted := Vector3.ZERO
	if _talk_timer <= 0.0:
		var player := get_tree().get_first_node_in_group("player") as Node3D
		if player and global_position.distance_to(player.global_position) < 2.4:
			var look := player.global_position - global_position
			rotation.y = lerp_angle(rotation.y, atan2(-look.x, -look.z), 1.0 - exp(-6.0 * delta))
		else:
			if dist < 0.35:
				_walking = false
			if _walking and dist > 0.05:
				var dir := to / dist
				wanted = dir * 1.15
				rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), 1.0 - exp(-4.5 * delta))
	else:
		_talk_timer -= delta
	velocity.x = move_toward(velocity.x, wanted.x, 12.0 * delta)
	velocity.z = move_toward(velocity.z, wanted.z, 12.0 * delta)
	move_and_slide()

func _process(delta: float) -> void:
	_time += delta
	var speed := Vector2(velocity.x, velocity.z).length()
	_phase += delta * (3.0 + speed * 3.2)
	var swing := sin(_phase) * 0.55 if speed > 0.15 else 0.0
	_leg_l.rotation.x = swing
	_leg_r.rotation.x = -swing
	_arm_l.rotation.x = -swing * 0.8
	_arm_r.rotation.x = swing * 0.8
	_arm_l.rotation.z = 0.18
	_arm_r.rotation.z = -0.18
	_model.position.y = abs(sin(_phase)) * 0.03 if speed > 0.15 else sin(_time * 2.0) * 0.012
	_head.rotation.z = sin(_time * 1.5) * 0.035
	_head.rotation.x = -0.02 + sin(_time * 1.1) * 0.02
	_blink -= delta
	if _blink <= 0.0:
		_blink = randf_range(2.5, 5.0)
		if _face and _talk_timer <= 0.0:
			_face.texture = Style.texture("face_blink.png")
			await get_tree().create_timer(0.13).timeout
			if _face and _talk_timer <= 0.0:
				_face.texture = Style.texture(face_texture)
	_shadow_tick -= delta
	if _shadow and _shadow_tick <= 0.0:
		_shadow_tick = 0.15
		var from := global_position + Vector3(0, 0.6, 0)
		var q := PhysicsRayQueryParameters3D.create(from, global_position + Vector3(0, -6, 0))
		q.exclude = [get_rid()]
		var hit := get_world_3d().direct_space_state.intersect_ray(q)
		_ground_y = hit.position.y if not hit.is_empty() else global_position.y
		_shadow.global_position = Vector3(global_position.x, _ground_y + 0.11, global_position.z)
