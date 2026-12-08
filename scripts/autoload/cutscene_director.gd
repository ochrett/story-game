extends Node

## Every scripted beat borrows the camera here: hold a framed shot, glide
## between two framings, walk an actor along a path, then hand control back to
## the third-person rig.

var player: CharacterBody3D
var rig: Node3D
var _active := false
## Every begin/end/frame starts a new shot generation. A glide that is still
## coroutine-running when its shot is over must not touch the camera again.
var _shot_generation := 0

func setup(new_player: CharacterBody3D) -> void:
	player = new_player
	rig = player.get_node_or_null("CameraPivot") as Node3D if player else null

func player_node() -> CharacterBody3D:
	if player != null and is_instance_valid(player):
		return player
	var found := get_tree().get_first_node_in_group("player")
	player = found as CharacterBody3D
	rig = player.get_node_or_null("CameraPivot") as Node3D if player else null
	return player

func begin() -> void:
	_shot_generation += 1
	_active = true
	var p := player_node()
	if p:
		p.call("set_controls", false)
		p.velocity = Vector3.ZERO
	if rig and rig.has_method("cutscene_begin"):
		rig.call("cutscene_begin")
	DialogueManager.clear_bubbles()

func end() -> void:
	_shot_generation += 1
	_active = false
	var p := player_node()
	if p:
		p.call("set_controls", true)
	if rig and rig.has_method("cutscene_end"):
		rig.call("cutscene_end")
	elif rig and rig.has_method("reset"):
		rig.set("debug_freeze", false)
		rig.call("reset")

func is_active() -> bool:
	return _active

## Instant frame, used for title-style shots.
func frame(cam_pos: Vector3, look_at_point: Vector3, cam_fov: float = 40.0) -> void:
	_shot_generation += 1
	if rig and rig.has_method("debug_frame"):
		rig.call("debug_frame", cam_pos, look_at_point, cam_fov)

## Glides the camera from the active frame to another one.
func glide(cam_pos: Vector3, look_at_point: Vector3, duration: float = 2.4, cam_fov: float = 40.0) -> void:
	var p := player_node()
	if p == null or rig == null:
		await get_tree().create_timer(duration).timeout
		return
	var camera := rig.get_node_or_null("Camera3D") as Camera3D
	if camera == null:
		await get_tree().create_timer(duration).timeout
		return
	var token := _shot_generation
	rig.set("debug_freeze", true)
	var from_pos := camera.global_position
	if from_pos.distance_to(cam_pos) < 0.05:
		from_pos += Vector3(0.0, 0.35, 1.1)
	var from_target := from_pos + (-camera.global_basis.z) * 6.0
	var from_fov := camera.fov
	var steps := maxi(2, int(duration * 40.0))
	for i in range(1, steps + 1):
		if token != _shot_generation:
			return
		var t := float(i) / float(steps)
		var eased := smoothstep(0.0, 1.0, t)
		camera.global_position = from_pos.lerp(cam_pos, eased)
		camera.look_at(from_target.lerp(look_at_point, eased), Vector3.UP)
		camera.fov = lerpf(from_fov, cam_fov, eased)
		await get_tree().process_frame
	if token != _shot_generation:
		return
	camera.global_position = cam_pos
	camera.look_at(look_at_point, Vector3.UP)
	camera.fov = cam_fov

func hold(seconds: float) -> void:
	if DialogueManager.auto_advance:
		seconds = minf(seconds, 0.02)
	await get_tree().create_timer(seconds).timeout

func face(actor: Node3D, towards: Vector3) -> void:
	if actor == null:
		return
	var flat := towards - actor.global_position
	if flat.length_squared() < 0.0004:
		return
	actor.rotation.y = atan2(-flat.x, -flat.z)

## Walks an actor along world-space waypoints without physics, for cutscenes.
func walk(actor: CharacterBody3D, waypoints: Array, speed: float = 3.0) -> void:
	if actor == null:
		return
	for point in waypoints:
		var target: Vector3 = point
		var from := actor.global_position
		var distance := from.distance_to(target)
		if distance < 0.05:
			continue
		face(actor, target)
		var duration := distance / maxf(speed, 0.2)
		if DialogueManager.auto_advance:
			actor.global_position = target
			continue
		var steps := maxi(2, int(duration * 30.0))
		for i in range(1, steps + 1):
			actor.global_position = from.lerp(target, float(i) / float(steps))
			await get_tree().process_frame
		actor.velocity = Vector3.ZERO

func say(speaker: String, line: String, face_tex: String = "") -> void:
	await DialogueManager.say(speaker, line, face_tex)

func narrate(line: String) -> void:
	await DialogueManager.narrate(line)

func ask(speaker: String, line: String, choices: Array, face_tex: String = "") -> int:
	return await DialogueManager.ask(speaker, line, choices, face_tex)
