extends CharacterBody3D

## Cozy, camera-relative movement with a soft acceleration curve.

@export var walk_speed := 4.1
@export var run_speed := 6.2
@export var acceleration := 22.0
@export var turn_speed := 11.0
@export var gravity := 24.0
@export var jump_velocity := 7.0

@onready var visual: Node3D = $Visual
@onready var rig: Node3D = $CameraPivot

var controls_enabled := true
var _prompt_target: Node = null
var _prompt_timer := 0.0

func _ready() -> void:
	add_to_group("player")

func set_controls(enabled: bool) -> void:
	controls_enabled = enabled
	if not enabled:
		velocity.x = 0.0
		velocity.z = 0.0

func _physics_process(delta: float) -> void:
	var ui := get_tree().get_first_node_in_group("ui")
	if ui and ui.get("dialogue_open"):
		velocity.x = 0.0
		velocity.z = 0.0
		if not is_on_floor():
			velocity.y -= gravity * delta
		move_and_slide()
		return
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif controls_enabled and Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity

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
	if not controls_enabled:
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
