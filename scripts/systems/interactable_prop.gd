class_name InteractableProp
extends Node3D

## Invisible use-point in front of a prop. The room props are baked meshes, so
## interaction lives here and the director decides what happens next.
var prompt := "Look closer"
var on_use := Callable()
var enabled := true

static func spawn(parent: Node3D, at: Vector3, text: String, on_use: Callable) -> InteractableProp:
	var node := InteractableProp.new()
	node.name = "Use_" + text.replace(" ", "_")
	node.position = at
	node.prompt = text
	node.on_use = on_use
	parent.add_child(node)
	return node

func _ready() -> void:
	add_to_group("interactable")

func get_prompt_text() -> String:
	return prompt if enabled else ""

func interact(_player: Node) -> void:
	if not enabled or not on_use.is_valid():
		return
	on_use.call(self)
