class_name Ch3WorldHooks
extends Node3D

## Small 3D dressing for the recycling belt: the UV scroll at 0.8 m/s and the
## rollers spinning at the same surface speed, driven by the real belt model.

const BELT_SPEED := 0.8
const ROLLER_RADIUS := 0.09

var _belt_meshes: Array = []
var _rollers: Array = []
var _scroll := 0.0

func attach_conveyor(belt: Node3D) -> void:
	_belt_meshes.clear()
	_rollers.clear()
	if belt == null:
		return
	_collect(belt)
	print("CH3 BELT HOOKS meshes=%d rollers=%d speed=%.1f" % [_belt_meshes.size(), _rollers.size(), BELT_SPEED])

func _collect(node: Node) -> void:
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		var lower := mesh.name.to_lower()
		if lower.contains("belt") or lower.contains("surface"):
			_belt_meshes.append(mesh)
		if lower.contains("roller"):
			_rollers.append(mesh)
	for child in node.get_children():
		_collect(child)

func _process(delta: float) -> void:
	_scroll = fmod(_scroll + BELT_SPEED * delta, 4.0)
	for mesh in _belt_meshes:
		if not is_instance_valid(mesh):
			continue
		var instance := mesh as MeshInstance3D
		if instance.mesh == null:
			continue
		var material := instance.get_active_material(0) as StandardMaterial3D
		if material == null:
			continue
		var offset := material.uv1_offset
		offset.x = _scroll
		material.uv1_offset = offset
	var spin := BELT_SPEED * delta / ROLLER_RADIUS
	for roller in _rollers:
		if is_instance_valid(roller):
			(roller as Node3D).rotate_object_local(Vector3.RIGHT, spin)
