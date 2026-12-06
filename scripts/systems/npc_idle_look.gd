extends Node
class_name NPCIdleLook

## A small, deterministic local idle for ambient villagers: they look around at
## a random angle, glance somewhere else every few seconds, and turn slowly
## toward Indah when she walks close. When she leaves they hold that last
## direction for a moment before drifting back to their own business - no
## snapping back to the spot's original facing.

@export var amplitude_degrees := 34.0
@export var notice_radius := 5.0
@export var turn_speed := 1.8
@export var min_wait := 2.4
@export var max_wait := 5.8
@export var linger_seconds := 2.6

var _base_yaw := 0.0
var _offset_degrees := 0.0
var _target_degrees := 0.0
var _wait := 0.0
var _linger_left := 0.0
var _mode := 0 # 0 wander, 1 notice the player, 2 linger on the last look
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
	var body := get_parent() as Node3D
	if body == null:
		return
	if CutsceneDirector.is_active():
		# Hold the pose while a cutscene frames the group.
		_mode = 2
		_linger_left = linger_seconds
		return
	var player := SceneFlow.player
	var near := false
	var to_player := Vector3.ZERO
	if player != null and is_instance_valid(player):
		to_player = player.global_position - body.global_position
		near = Vector2(to_player.x, to_player.z).length() <= notice_radius
	if near:
		_mode = 1
		_linger_left = linger_seconds
		var parent_3d := body.get_parent() as Node3D
		var parent_yaw := parent_3d.global_rotation.y if parent_3d != null else 0.0
		var wanted := atan2(-to_player.x, -to_player.z) - parent_yaw
		_turn_toward(body, wanted, delta)
		return
	if _mode == 1:
		# She just left: keep looking where she went instead of snapping back.
		_mode = 2
		_linger_left = linger_seconds
	if _mode == 2:
		_linger_left -= delta
		if _linger_left > 0.0:
			return
		_mode = 0
		# Resume wandering from wherever the linger left the body, then ease
		# into a new glance on the next wait. Starting from the stale offset
		# would snap the head back the instant the linger expired.
		_offset_degrees = rad_to_deg(wrapf(body.rotation.y - _base_yaw, -PI, PI))
		_target_degrees = clampf(_offset_degrees, -amplitude_degrees, amplitude_degrees)
		_wait = _rng.randf_range(min_wait, max_wait)
	_wait -= delta
	if _wait <= 0.0:
		_target_degrees = _rng.randf_range(-amplitude_degrees, amplitude_degrees)
		_wait = _rng.randf_range(min_wait, max_wait)
	_offset_degrees = move_toward(_offset_degrees, _target_degrees, rad_to_deg(turn_speed) * delta)
	body.rotation.y = _base_yaw + deg_to_rad(_offset_degrees)

func _turn_toward(body: Node3D, wanted: float, delta: float) -> void:
	var current := body.rotation.y
	var step := clampf(wrapf(wanted - current, -PI, PI), -turn_speed * delta, turn_speed * delta)
	body.rotation.y = current + step
