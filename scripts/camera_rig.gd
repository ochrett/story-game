extends Node3D

## Fixed, gently damped third-person camera in the Animal Crossing tradition.
## The pivot is top-level so turning the character never whips the camera.

@export var distance := 6.1
@export var pitch_deg := -12.0
@export var fov := 40.0
@export var follow_height := 1.35
@export var follow_speed := 7.0
@export var look_ahead := 0.22
@export var overview := false
@export var overview_distance := 25.0
@export var overview_pitch := -53.0
@export var debug_freeze := false

## Bicycle chases swing behind the rider. Off, the camera returns to the fixed
## village framing used while walking.
@export var auto_yaw := false
@export var auto_yaw_speed := 2.0

var camera: Camera3D
var _smooth_target := Vector3.ZERO
var _overview_blend := 0.0
var _initialized := false
var _yaw := 0.0

func _ready() -> void:
	top_level = true
	camera = get_node_or_null("Camera3D")
	if camera:
		camera.fov = fov
		camera.current = true
	reset()

func reset() -> void:
	var p := get_parent() as Node3D
	if p == null:
		return
	_smooth_target = p.global_position + Vector3.UP * follow_height
	global_position = _smooth_target
	_initialized = true
	_overview_blend = 1.0 if overview else 0.0
	_yaw = p.rotation.y if auto_yaw else 0.0
	_apply_camera(0.0, true)

## Called before a scripted shot. Overview must not survive the shot, otherwise
## the rig returns from the cutscene at a 25 m overhead angle.
func cutscene_begin() -> void:
	debug_freeze = true
	overview = false
	_overview_blend = 0.0

## Hand the camera back exactly as the third-person rig defines it. The old
## path only reset the pivot, so the look_at roll/pitch left on the Camera3D
## by frame()/glide() persisted after every cutscene.
func cutscene_end() -> void:
	debug_freeze = false
	overview = false
	_overview_blend = 0.0
	if camera:
		camera.position = Vector3(0.0, 0.0, distance)
		camera.rotation = Vector3.ZERO
		camera.fov = fov
		camera.current = true
	reset()

func _unhandled_input(event: InputEvent) -> void:
	if debug_freeze:
		return
	if event.is_action_pressed("overview"):
		overview = not overview

func _process(delta: float) -> void:
	if debug_freeze or camera == null:
		return
	var p := get_parent() as CharacterBody3D
	if p == null:
		return
	if not _initialized:
		reset()
		return
	var target := p.global_position + Vector3.UP * follow_height
	target += Vector3(p.velocity.x, 0.0, p.velocity.z) * look_ahead
	var t := 1.0 - exp(-follow_speed * delta)
	_smooth_target = _smooth_target.lerp(target, t)
	global_position = _smooth_target
	var yaw_goal := p.rotation.y if auto_yaw else 0.0
	_yaw = lerp_angle(_yaw, yaw_goal, 1.0 - exp(-auto_yaw_speed * delta))
	var goal := 1.0 if overview else 0.0
	_overview_blend = lerp(_overview_blend, goal, 1.0 - exp(-3.5 * delta))
	_apply_camera(delta, false)

func _apply_camera(_delta: float, snap: bool) -> void:
	if camera == null:
		return
	var blend := smoothstep(0.0, 1.0, _overview_blend)
	var pitch: float = lerp(pitch_deg, overview_pitch, blend)
	rotation = Vector3(deg_to_rad(pitch), _yaw, 0.0)
	var wanted: float = lerp(distance, overview_distance, blend)
	var actual: float = wanted
	var p := get_parent() as CollisionObject3D
	if p and not snap:
		var from := global_position
		var to := global_transform * Vector3(0.0, 0.0, wanted)
		var query := PhysicsRayQueryParameters3D.create(from, to)
		query.exclude = [p.get_rid()]
		query.collision_mask = 0x00000001
		var hit := p.get_world_3d().direct_space_state.intersect_ray(query)
		if not hit.is_empty():
			actual = maxf(1.1, from.distance_to(hit.position) - 0.35)
	camera.position = Vector3(0.0, 0.0, actual)
	camera.rotation = Vector3.ZERO
	camera.fov = lerp(fov, 35.0, blend)

func debug_frame(cam_pos: Vector3, look_target: Vector3, cam_fov: float = 40.0) -> void:
	debug_freeze = true
	if camera == null:
		camera = get_node_or_null("Camera3D")
	if camera == null:
		return
	camera.global_position = cam_pos
	camera.look_at(look_target, Vector3.UP)
	camera.fov = cam_fov
	camera.current = true
