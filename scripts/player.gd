extends CharacterBody3D

## Cozy, camera-relative movement with a soft acceleration curve.

@export var walk_speed := 4.1
@export var run_speed := 6.2
@export var acceleration := 22.0
@export var turn_speed := 11.0
@export var gravity := 24.0
@export var jump_velocity := 7.0

@export_group("Bicycle")
@export var ride_max_speed := 7.4
@export var ride_acceleration := 2.9
@export var ride_brake := 5.6
@export var ride_reverse_speed := 1.7
@export var ride_roll_friction := 0.55
@export var ride_turn_speed := 70.0
@export var ride_max_lean := 14.0

@onready var visual: Node3D = $Visual
@onready var rig: Node3D = $CameraPivot

var controls_enabled := true
var riding := false
var ride_speed := 0.0
var ride_target := Vector3.ZERO
var ride_stop_radius := 4.0
var ride_arrived := false
var ride_lean := 0.0
var _ride_phase := 0.0
var _prompt_target: Node = null
var _prompt_timer := 0.0

func _ready() -> void:
	add_to_group("player")

func set_controls(enabled: bool) -> void:
	controls_enabled = enabled
	if not enabled:
		velocity.x = 0.0
		velocity.z = 0.0
		ride_speed = 0.0

## Enter the physical bicycle mode. The director mounts the bike visual and
## calls this with the destination; movement becomes throttle/steer instead of
## camera-relative walking.
func start_ride(target: Vector3, stop_radius: float = 4.0) -> void:
	riding = true
	ride_speed = 0.0
	ride_target = target
	ride_stop_radius = maxf(stop_radius, 0.5)
	ride_arrived = false
	ride_lean = 0.0
	velocity = Vector3.ZERO

func stop_ride() -> void:
	riding = false
	ride_speed = 0.0
	ride_arrived = false
	ride_lean = 0.0
	visual.rotation.z = 0.0

func _physics_process(delta: float) -> void:
	var ui := get_tree().get_first_node_in_group("ui")
	if ui and ui.get("dialogue_open"):
		velocity.x = 0.0
		velocity.z = 0.0
		ride_speed = 0.0
		if not is_on_floor():
			velocity.y -= gravity * delta
		move_and_slide()
		return
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif controls_enabled and not riding and Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity

	if riding:
		_ride_physics(delta)
		return

	var input := Vector2.ZERO
	if controls_enabled:
		input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")

	var cam := rig.get_node_or_null("Camera3D") as Camera3D
	var forward := Vector3.FORWARD
	var right := Vector3.RIGHT
	if cam:
		forward = -cam.global_basis.z
		forward.y = 0.0
		forward = forward.normalized()
		right = cam.global_basis.x
		right.y = 0.0
		right = right.normalized()
	var direction := (right * input.x + forward * (-input.y))
	if direction.length_squared() > 1.0:
		direction = direction.normalized()

	var speed := run_speed if Input.is_action_pressed("sprint") else walk_speed
	var wanted := direction * speed
	velocity.x = move_toward(velocity.x, wanted.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, wanted.z, acceleration * delta)
	move_and_slide()

	if direction.length_squared() > 0.01:
		var yaw := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, yaw, 1.0 - exp(-turn_speed * delta))

	if Input.is_action_just_pressed("interact") and controls_enabled:
		_try_interact()
	if Input.is_action_just_pressed("tool_use") and controls_enabled:
		if visual.has_method("use_tool"):
			visual.use_tool()
	if Input.is_action_just_pressed("tool_next") and controls_enabled:
		if visual.has_method("select_slot") and visual.has_method("current_tool"):
			visual.select_slot((int(visual.call("current_tool")) + 1) % 5)
	for i in range(1, 6):
		if Input.is_action_just_pressed("tool_%d" % i) and controls_enabled:
			if visual.has_method("select_slot"):
				visual.select_slot(i - 1)

	_prompt_timer -= delta
	if _prompt_timer <= 0.0:
		_prompt_timer = 0.12
		_update_prompt()

## Bicycle physics: pedal with W, brake with S, steer with A/D. Speed builds
## and bleeds off instead of snapping, and the rider leans into the turn by an
## amount proportional to speed and steering.
func _ride_physics(delta: float) -> void:
	var throttle := Input.get_action_strength("move_forward") if controls_enabled else 0.0
	var brake := Input.get_action_strength("move_back") if controls_enabled else 0.0
	var steer := Input.get_axis("move_left", "move_right") if controls_enabled else 0.0

	if throttle > 0.01:
		ride_speed = move_toward(ride_speed, ride_max_speed, ride_acceleration * throttle * delta)
	elif brake > 0.01:
		if ride_speed > 0.05:
			ride_speed = move_toward(ride_speed, 0.0, ride_brake * brake * delta)
		else:
			ride_speed = move_toward(ride_speed, -ride_reverse_speed, ride_acceleration * 0.45 * brake * delta)
	else:
		ride_speed = move_toward(ride_speed, 0.0, ride_roll_friction * delta)

	var speed_ratio := clampf(absf(ride_speed) / ride_max_speed, 0.0, 1.0)
	if absf(ride_speed) > 0.05 and absf(steer) > 0.01:
		rotation.y -= deg_to_rad(ride_turn_speed) * steer * speed_ratio * delta * signf(ride_speed)

	var forward := -global_transform.basis.z
	velocity.x = forward.x * ride_speed
	velocity.z = forward.z * ride_speed
	move_and_slide()

	# A bicycle countersteers into the corner: lean toward the inside of the
	# turn, more strongly at speed, then settle upright on the straight.
	var lean_target := -steer * deg_to_rad(ride_max_lean) * speed_ratio
	ride_lean = lerp_angle(ride_lean, lean_target, 1.0 - exp(-5.0 * delta))
	visual.rotation.z = ride_lean

	_set_ui_prompt("")
	if ride_arrived:
		return
	var flat := Vector2(global_position.x - ride_target.x, global_position.z - ride_target.z)
	if flat.length() <= ride_stop_radius:
		ride_arrived = true
		riding = false
		ride_speed = 0.0
		velocity = Vector3.ZERO
		visual.rotation.z = 0.0

func _try_interact() -> void:
	var target := _find_interactable()
	if target and target.has_method("interact"):
		target.interact(self)

func _find_interactable() -> Node:
	var best: Node = null
	var best_dist := 2.6
	for n in get_tree().get_nodes_in_group("interactable"):
		if not (n is Node3D):
			continue
		if n.has_method("get_prompt_text") and str(n.call("get_prompt_text")) == "":
			continue
		var d := global_position.distance_to((n as Node3D).global_position)
		if d < best_dist:
			best_dist = d
			best = n
	return best

func _update_prompt() -> void:
	if not controls_enabled or riding:
		_set_ui_prompt("")
		return
	_prompt_target = _find_interactable()
	var text := ""
	if _prompt_target:
		if _prompt_target.has_method("get_prompt_text"):
			text = str(_prompt_target.call("get_prompt_text"))
		elif _prompt_target.has_method("interact"):
			text = str(_prompt_target.get("prompt_text"))
		if text == "":
			text = "Talk"
		text = "E  " + text
	_set_ui_prompt(text)

func _set_ui_prompt(text: String) -> void:
	var ui := get_tree().get_first_node_in_group("ui")
	if ui and ui.has_method("set_prompt"):
		ui.set_prompt(text)
