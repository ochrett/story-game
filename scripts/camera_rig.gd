extends Node3D

@export var mouse_sensitivity := 0.0035
@export var distance := 4.0
@export var start_pitch_deg := -18.0
@export var min_pitch_deg := -75.0
@export var max_pitch_deg := 15.0

@onready var camera: Camera3D = $Camera3D

var _orbiting := false


func _ready() -> void:
	rotation.x = deg_to_rad(start_pitch_deg)
	camera.position = Vector3(0.0, 0.0, distance)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		_orbiting = event.pressed
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED if _orbiting else Input.MOUSE_MODE_VISIBLE)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _orbiting:
		rotation.y -= event.relative.x * mouse_sensitivity
		rotation.x = clampf(
			rotation.x - event.relative.y * mouse_sensitivity,
			deg_to_rad(min_pitch_deg),
			deg_to_rad(max_pitch_deg)
		)
