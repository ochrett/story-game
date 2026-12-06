extends Node
class_name NPCIdleLook

## A tiny, deterministic local idle: ambient villagers get a slightly different
## starting look instead of all staring in one direction, then glances around
## every few seconds. It turns the whole NPC, not a separate head bone, so it
## works with every character scene without rig assumptions.

@export var amplitude_degrees := 34.0
@export var notice_radius := 5.0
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
	# Nearby villagers turn their heads/body toward Indah but keep their feet
	# planted. The turn is applied to the existing visual, not a new actor, so
	# dialogue prompts and collision stay where the designer placed them.
	var nearest := SceneFlow.player
	if nearest != null and is_instance_valid(nearest):
		var to_player := nearest.global_position - body.global_position
		if Vector2(to_player.x, to_player.z).length() <= notice_radius:
			var parent_3d := body.get_parent() as Node3D
			var parent_yaw := parent_3d.global_rotation.y if parent_3d != null else 0.0
			var wanted := atan2(-to_player.x, -to_player.z) - parent_yaw
			var current := body.rotation.y
			var step := clampf(wrapf(wanted - current, -PI, PI), -turn_speed * delta, turn_speed * delta)
			body.rotation.y = current + step
			return
	_wait -= delta
	if _wait <= 0.0:
		_target_degrees = _rng.randf_range(-amplitude_degrees, amplitude_degrees)
		_wait = _rng.randf_range(min_wait, max_wait)
	_offset_degrees = move_toward(_offset_degrees, _target_degrees, turn_speed * delta)
	body.rotation.y = _base_yaw + deg_to_rad(_offset_degrees)
