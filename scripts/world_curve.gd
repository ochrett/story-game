extends Node

## Owns the diorama curve state and keeps billboard text on the bent surface.
##
## The world materials read `curve_strength` / `curve_camera_position` as
## global shader uniforms. World, VillageBuilder and interior rooms push their
## values through this autoload so scripts can read the same numbers without
## RenderingServer.global_shader_parameter_get() (editor-only, errors at run
## time).
##
## Label3D cannot run the curve vertex shader: its font atlas is part of the
## node's internal material, so a material_override would drop the text. Labels
## are tiny next to the curvature radius, so shifting the whole node down by the
## curve offset at its centre matches the bent sign boards behind them.

const DEFAULT_STRENGTH := 0.0007

var strength: float = 0.0
var camera_position: Vector3 = Vector3.ZERO

var _labels: Array[Label3D] = []
var _applied: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Run after World/VillageBuilder have written this frame's curve values.
	process_priority = 100
	get_tree().node_added.connect(_on_node_added)
	_scan(get_tree().root)

func set_strength(value: float) -> void:
	strength = value
	RenderingServer.global_shader_parameter_set("curve_strength", value)

func set_camera_position(value: Vector3) -> void:
	camera_position = value
	RenderingServer.global_shader_parameter_set("curve_camera_position", value)

func _on_node_added(node: Node) -> void:
	if node is Label3D:
		_track(node as Label3D)

func _scan(node: Node) -> void:
	if node is Label3D:
		_track(node as Label3D)
	for child in node.get_children():
		_scan(child)

func _track(label: Label3D) -> void:
	if _labels.has(label):
		return
	_labels.append(label)
	label.tree_exiting.connect(_untrack.bind(label), CONNECT_ONE_SHOT)

func _untrack(label: Label3D) -> void:
	_labels.erase(label)
	_applied.erase(label.get_instance_id())

func _process(_delta: float) -> void:
	if _labels.is_empty():
		return
	if strength <= 0.0:
		_restore()
		return
	var index := _labels.size() - 1
	while index >= 0:
		var label := _labels[index]
		if not is_instance_valid(label):
			_labels.remove_at(index)
			index -= 1
			continue
		var parent := label.get_parent() as Node3D
		if parent == null:
			index -= 1
			continue
		var world_position := label.global_position
		var d := Vector2(world_position.x - camera_position.x, world_position.z - camera_position.z)
		var drop := d.length_squared() * strength
		var wanted := parent.global_transform.basis.inverse() * Vector3(0.0, -drop, 0.0)
		var id := label.get_instance_id()
		var applied: Vector3 = _applied.get(id, Vector3.ZERO)
		label.position += wanted - applied
		_applied[id] = wanted
		index -= 1

func _restore() -> void:
	if _applied.is_empty():
		return
	for label in _labels:
		if not is_instance_valid(label):
			continue
		var id := label.get_instance_id()
		if _applied.has(id):
			label.position -= _applied[id]
			_applied.erase(id)
