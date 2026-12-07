class_name NPCActor
extends Node3D

## Talk-to wrapper around one Branch A character. The chapter director swaps
## the lines per beat, so the same villager stays useful all chapter long.
var npc_id := ""
var display_name := ""
var face_tex := "face_teen_neutral.png"
var lines: Array = []
var target: Node3D
var busy := false

func setup(id: String, name_text: String, visual: Node3D, face: String = "face_teen_neutral.png") -> void:
	npc_id = id
	display_name = name_text
	target = visual
	face_tex = face
	if visual and visual.has_method("set_expression"):
		visual.set_expression(face)
	add_to_group("interactable")

func get_prompt_text() -> String:
	if lines.is_empty():
		return ""
	return "Talk to " + display_name

## An actor with nothing to say must not offer a talk prompt that does nothing.
func set_lines(entries: Array) -> void:
	lines = entries
	if lines.is_empty():
		remove_from_group("interactable")
	else:
		add_to_group("interactable")

func interact(_player: Node) -> void:
	if busy or lines.is_empty():
		return
	busy = true
	if target and target.has_method("set_expression"):
		target.set_expression(face_tex)
	for entry in lines:
		var pair: Array = entry
		await DialogueManager.say(String(pair[0]), String(pair[1]), String(pair[2]) if pair.size() > 2 else "")
	busy = false
