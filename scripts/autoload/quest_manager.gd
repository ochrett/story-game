extends Node

## One active objective at a time: the tracker in the HUD reads it, and a
## small ground ring marks the waypoint so the village stays readable.

signal objective_changed()

var title := ""
var step := ""
var waypoint := Vector3.ZERO
var waypoint_label := ""
var has_waypoint := false

var _beacon: Node3D
var _beacon_mesh: MeshInstance3D
var _time := 0.0
var _root: Node3D

func set_objective(new_title: String, new_step: String = "", at: Vector3 = Vector3.ZERO, label: String = "") -> void:
	title = new_title
	step = new_step
	waypoint = at
	waypoint_label = label
	has_waypoint = label != ""
	_sync_beacon()
	objective_changed.emit()

## Moves the marker without touching the objective text. Directors park the
## beacon on the exact stand-here spot while the top-left quest keeps telling
## the player what they are doing; blanking the title here used to hide the
## whole quest card the moment the player walked into an interact zone.
func set_waypoint(new_waypoint: Vector3, label: String = "") -> void:
	if title == "" and step == "":
		return
	waypoint = new_waypoint
	if label != "":
		waypoint_label = label
	has_waypoint = true
	_sync_beacon()
	objective_changed.emit()

func clear_objective() -> void:
	title = ""
	step = ""
	waypoint_label = ""
	has_waypoint = false
	_sync_beacon()
	objective_changed.emit()

func attach_to(root: Node3D) -> void:
	_root = root
	_sync_beacon()

func _sync_beacon() -> void:
	if _root == null or not is_instance_valid(_root):
		return
	if _beacon == null or not is_instance_valid(_beacon):
		_beacon = Node3D.new()
		_beacon.name = "QuestBeacon"
		_beacon_mesh = MeshInstance3D.new()
		_beacon_mesh.name = "Marker"
		var ring := TorusMesh.new()
		ring.inner_radius = 0.34
		ring.outer_radius = 0.50
		ring.rings = 28
		ring.ring_segments = 8
		_beacon_mesh.mesh = ring
		var mat := (Style.flat_lit(Color("#CFEFD8")) as ShaderMaterial).duplicate() as ShaderMaterial
		mat.set_shader_parameter("emission_color", Color("#8FD8AE"))
		mat.set_shader_parameter("emission_energy", 0.45)
		_beacon_mesh.material_override = mat
		_beacon_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_beacon.add_child(_beacon_mesh)
		_root.add_child(_beacon)
	_beacon.global_position = waypoint + Vector3(0.0, 0.06, 0.0)
	_beacon.visible = _beacon_allowed()

## The old floating sphere read as a stray event trigger and sat in front of
## doors and the study desk. A flat ground ring is readable without covering
## the player, and it is suppressed indoors, in cutscenes and up close.
func _beacon_allowed() -> bool:
	if not has_waypoint or _root == null or not is_instance_valid(_root):
		return false
	if SceneFlow.current_room != "":
		return false
	if CutsceneDirector.is_active():
		return false
	var body := get_tree().get_first_node_in_group("player") as Node3D
	if body != null:
		var flat := Vector2(body.global_position.x - waypoint.x, body.global_position.z - waypoint.z)
		if flat.length() < 5.0:
			return false
	return true

func _process(delta: float) -> void:
	if _beacon == null or not is_instance_valid(_beacon):
		return
	_beacon.visible = _beacon_allowed()
	if not _beacon.visible:
		return
	_time += delta
	_beacon.global_position = waypoint + Vector3(0.0, 0.06, 0.0)
	_beacon.rotation.y += delta * 0.8
	if _beacon_mesh:
		_beacon_mesh.scale = Vector3.ONE * (1.0 + sin(_time * 2.6) * 0.08)

func distance_from(origin: Vector3) -> float:
	if not has_waypoint:
		return 0.0
	var flat := Vector3(waypoint.x, 0.0, waypoint.z)
	var here := Vector3(origin.x, 0.0, origin.z)
	return flat.distance_to(here)
