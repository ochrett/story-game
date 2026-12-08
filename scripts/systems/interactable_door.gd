extends Node3D

## A doorway marker the player can use. The layout owns the coordinates; this
## node only answers the interaction probe and asks SceneFlow to move.

var door: Dictionary = {}

func _ready() -> void:
	add_to_group("interactable")

func get_prompt_text() -> String:
	return SceneFlow.prompt_for_door(door)

func interact(_player: Node) -> void:
	SceneFlow.use_door(door)
