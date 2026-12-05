extends Node

## One active objective at a time: the tracker in the HUD reads it, and a
## soft beacon floats over the waypoint so the village stays readable.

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
	if not has_waypoint or _root == null or not is_instance_valid(_root):
		if _beacon and is_instance_valid(_beacon):
			_beacon.visible = false
		return
	if _beacon == null or not is_instance_valid(_beacon):
		_beacon = Node3D.new()
		_beacon.name = "QuestBeacon"
		_beacon_mesh = MeshInstance3D.new()
		_beacon_mesh.name = "Marker"
		_beacon_mesh.mesh = Style.sphere(0.24, 0.42, 14, 8)
		var mat: StandardMaterial3D = Style.flat_lit(Color("#CFEFD8"))
		mat.emission_enabled = true
		mat.emission = Color("#8FD8AE")
		mat.emission_energy_multiplier = 0.55
		_beacon_mesh.material_override = mat
		_beacon.add_child(_beacon_mesh)
		Style.blob_shadow(_beacon, Vector3(0.0, 0.04, 0.0), 7.0, 0.09)
		_root.add_child(_beacon)
	_beacon.visible = true
	_beacon.global_position = waypoint + Vector3(0.0, 1.35, 0.0)

func _process(delta: float) -> void:
	if _beacon == null or not is_instance_valid(_beacon) or not _beacon.visible:
		return
	_time += delta
	_beacon.position.y = waypoint.y + 1.35 + sin(_time * 1.9) * 0.16
	_beacon.rotation.y += delta * 0.9
	if _beacon_mesh:
		_beacon_mesh.scale = Vector3.ONE * (1.0 + sin(_time * 2.6) * 0.06)

func distance_from(origin: Vector3) -> float:
	if not has_waypoint:
		return 0.0
	var flat := Vector3(waypoint.x, 0.0, waypoint.z)
	var here := Vector3(origin.x, 0.0, origin.z)
	return flat.distance_to(here)
