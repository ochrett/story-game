extends Node
class_name NPCIdleLook

## A tiny, deterministic local idle: ambient villagers get a slightly different
## starting look instead of all staring in one direction, then glances around
## every few seconds. It turns the whole NPC, not a separate head bone, so it
## works with every character scene without rig assumptions.

@export var amplitude_degrees := 16.0
@export var turn_speed := 10.0
@export var min_wait := 2.4
@export var max_wait := 5.8

var _base_yaw := 0.0
var _offset_degrees := 0.0
var _target_degrees := 0.0
var _wait := 0.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	var body := get_parent() as Node3D
	if body == null:
		set_process(false)
		return
	_base_yaw = body.rotation.y
	_rng.seed = int(Time.get_ticks_usec()) ^ int(get_instance_id())
	_offset_degrees = _rng.randf_range(-amplitude_degrees, amplitude_degrees)
	_target_degrees = _offset_degrees
	body.rotation.y = _base_yaw + deg_to_rad(_offset_degrees)
	_wait = _rng.randf_range(min_wait, max_wait)

func _process(delta: float) -> void:
	if CutsceneDirector.is_active():
		return
	var body := get_parent() as Node3D
	if body == null:
		return
	_wait -= delta
	if _wait <= 0.0:
		_target_degrees = _rng.randf_range(-amplitude_degrees, amplitude_degrees)
		_wait = _rng.randf_range(min_wait, max_wait)
	_offset_degrees = move_toward(_offset_degrees, _target_degrees, turn_speed * delta)
	body.rotation.y = _base_yaw + deg_to_rad(_offset_degrees)
