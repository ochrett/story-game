extends CanvasLayer

## Dialogue, narration, choice pills and world speech bubbles.
## Chapter scripts await these calls, so a beat reads like a script.

signal line_finished()

var dialogue_open := false
## Test harness hook: complete every line instantly and pick a default choice.
var auto_advance := false
var auto_choice := 0

var _root: Control
var _box: PanelContainer
var _name_plate: PanelContainer
var _name_label: Label
var _portrait: TextureRect
var _text: Label
var _hint: Label
var _narration: PanelContainer
var _narration_label: Label
var _choice_stack: VBoxContainer
var _bubbles: Array = []
var _cooldown := 0.0
var _advance := false
var _chosen := -1
var _full_text := ""
var _shown := 0.0

func _ready() -> void:
	name = "DialogueManager"
	layer = 20
	_build()

func is_blocking() -> bool:
	return dialogue_open or _cooldown > 0.0

func _process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown = maxf(0.0, _cooldown - delta)
	_update_bubbles(delta)

func _speaker_color(speaker: String) -> Color:
	var key := speaker.to_lower()
	if key.contains("indah"):
		return CreamUI.TEXT
	if key.contains("ratna") or key.contains("sari") or key.contains("hendra") or key.contains("joko") or key.contains("sigit") or key.contains("umar") or key.contains("darto"):
		return CreamUI.NAVY
	if key.contains("narrator"):
		return CreamUI.TEXT_SOFT
	return CreamUI.ACCENT

func _build() -> void:
	_root = Control.new()
	_root.name = "DialogueRoot"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	# Narration ribbon, top centre.
	_narration = PanelContainer.new()
	_narration.name = "Narration"
	_narration.add_theme_stylebox_override("panel", CreamUI.style(Color(0.98, 0.96, 0.89, 0.94), CreamUI.BORDER, 20, 22));
	_narration.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_narration.custom_minimum_size = Vector2(900, 0)
	_narration.position = Vector2(-450, 26)
	_narration.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_narration)
	_narration_label = CreamUI.label("", 26, CreamUI.TEXT_SOFT, true)
	_narration_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_narration_label.custom_minimum_size = Vector2(860, 0)
	_narration.add_child(_narration_label)
	_narration.visible = false

	# Main dialogue card, bottom centre.
	_box = PanelContainer.new()
	_box.name = "DialogueBox"
	_box.add_theme_stylebox_override("panel", CreamUI.style(CreamUI.BG_LIGHT, CreamUI.BORDER, 26, 26));
	_box.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_box.custom_minimum_size = Vector2(880, 0)
	_box.position = Vector2(-440, -244)
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_box)

	var column := CreamUI.vbox(8)
	_box.add_child(column)
	var header := CreamUI.hbox(12)
	header.alignment = BoxContainer.ALIGNMENT_BEGIN
	column.add_child(header)

	_portrait = CreamUI.icon("face_indah_neutral.png", 64)
	header.add_child(_portrait)
	_name_plate = PanelContainer.new()
	_name_plate.add_theme_stylebox_override("panel", CreamUI.style(Color("#F2E7CE"), CreamUI.BORDER_DARK, 14, 12));
	header.add_child(_name_plate)
	_name_label = CreamUI.label("", 22, CreamUI.ACCENT)
	_name_plate.add_child(_name_label)

	_text = CreamUI.label("", 27, CreamUI.TEXT, true)
	_text.custom_minimum_size = Vector2(820, 0)
	column.add_child(_text)
	_hint = CreamUI.label("[E] continue", 18, CreamUI.TEXT_SOFT)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	column.add_child(_hint)
	_box.visible = false

	# Choice pills.
	var choice_holder := CenterContainer.new()
	choice_holder.name = "ChoiceHolder"
	choice_holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	choice_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(choice_holder)
	_choice_stack = CreamUI.vbox(10)
	_choice_stack.name = "Choices"
	choice_holder.add_child(_choice_stack)
	_choice_stack.visible = false

func _face_tex(path: String) -> void:
	if path == "":
		_portrait.visible = false
		return
	_portrait.visible = true
	_portrait.texture = Style.texture(path)

## One spoken line. Yields until the player advances.
func say(speaker: String, line: String, face_tex: String = "") -> void:
	dialogue_open = true
	_narration.visible = false
	_box.visible = true
	_name_label.text = speaker
	_name_label.add_theme_color_override("font_color", _speaker_color(speaker))
	_face_tex(face_tex)
	_hint.visible = true
	await _type(line)
	await _wait_advance()
	box_close()
	line_finished.emit()

## A narrator line in the ribbon, no speaker card.
func narrate(line: String, hold: float = 0.0) -> void:
	dialogue_open = true
	box_close()
	_narration.visible = true
	_narration_label.text = ""
	_full_text = line
	_shown = 0.0
	var speed := 90.0 if auto_advance else SaveManager.text_speed()
	while _shown < float(line.length()):
		_shown += speed * get_process_delta_time()
		_narration_label.visible_characters = int(_shown)
		if int(_shown) % 6 == 0:
			pass
		await get_tree().process_frame
	_narration_label.visible_characters = -1
	var wait := hold if hold > 0.0 else clampf(float(line.length()) * 0.035, 2.0, 6.0)
	if auto_advance:
		wait = 0.01
	var timer := 0.0
	_advance = false
	while timer < wait and not _advance:
		timer += get_process_delta_time()
		await get_tree().process_frame
	_narration.visible = false
	box_close()
	line_finished.emit()

## Ask a question with 2-4 cream pills. Returns the chosen index.
func ask(speaker: String, line: String, choices: Array, face_tex: String = "") -> int:
	if auto_advance:
		await say(speaker, line, face_tex)
		return clampi(auto_choice, 0, choices.size() - 1)
	dialogue_open = true
	_narration.visible = false
	_box.visible = true
	_name_label.text = speaker
	_name_label.add_theme_color_override("font_color", _speaker_color(speaker))
	_face_tex(face_tex)
	await _type(line)
	_hint.visible = false
	for child in _choice_stack.get_children():
		child.queue_free()
	_choice_stack.visible = true
	_chosen = -1
	for i in range(choices.size()):
		var entry: Variant = choices[i]
		var text := String(entry if entry is String else entry.get("text", ""))
		var button := CreamUI.button(text, 22, 560)
		button.pressed.connect(func() -> void: _chosen = i)
		_choice_stack.add_child(button)
	while _chosen < 0:
		await get_tree().process_frame
	var picked := _chosen
	_choice_stack.visible = false
	for child in _choice_stack.get_children():
		child.queue_free()
	box_close()
	return picked

func _type(line: String) -> void:
	_full_text = line
	_text.text = line
	_text.visible_characters = 0
	if auto_advance:
		_text.visible_characters = -1
		await get_tree().process_frame
		return
	_shown = 0.0
	_advance = false
	var speed := SaveManager.text_speed()
	var blip_step := 0
	while _shown < float(line.length()):
		if _advance:
			_shown = float(line.length())
			_text.visible_characters = -1
			break
		_shown += speed * get_process_delta_time()
		_text.visible_characters = int(_shown)
		blip_step += 1
		if blip_step % 4 == 0:
			AudioManager.play_sfx("sfx_blip", -18.0, 1.0 + randf() * 0.08)
		await get_tree().process_frame
	_text.visible_characters = -1

func _wait_advance() -> void:
	if auto_advance:
		await get_tree().create_timer(0.02).timeout
		return
	_advance = false
	while not _advance:
		await get_tree().process_frame

func box_close() -> void:
	box_hide()
	dialogue_open = false
	_cooldown = 0.22

func box_hide() -> void:
	_box.visible = false
	_narration.visible = false
	_choice_stack.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if not dialogue_open:
		return
	var pressed := event.is_action_pressed("interact") or event.is_action_pressed("jump") or event.is_action_pressed("ui_accept")
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		pressed = true
	if pressed:
		_advance = true
		get_viewport().set_input_as_handled()

## A small cream pill floating over an actor, used for background chatter so
## the player can keep walking while students talk.
func bubble(target: Node3D, line: String, duration: float = 3.2) -> void:
	if target == null or not is_instance_valid(target):
		return
	var holder := PanelContainer.new()
	holder.add_theme_stylebox_override("panel", CreamUI.style(Color(1.0, 0.99, 0.95, 0.95), CreamUI.BORDER, 16, 14))
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := CreamUI.label(line, 19, CreamUI.TEXT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	holder.add_child(label)
	_root.add_child(holder)
	_bubbles.append({"node": target, "control": holder, "timer": duration, "offset": 2.05})
	_update_bubbles(0.0)

## Phase 3 spelling of bubble(): the Chapter 2 script calls this name.
func spawn_world_bubble(target: Node3D, line: String, duration: float = 3.2) -> void:
	bubble(target, line, duration)

func _update_bubbles(delta: float) -> void:
	if _bubbles.is_empty():
		return
	var camera := get_viewport().get_camera_3d()
	var kept: Array = []
	for entry in _bubbles:
		var data: Dictionary = entry
		var target := data["node"] as Node3D
		var control := data["control"] as Control
		data["timer"] = float(data["timer"]) - delta
		if target == null or not is_instance_valid(target) or float(data["timer"]) <= 0.0 or camera == null:
			control.queue_free()
			continue
		var world := target.global_position + Vector3(0.0, float(data["offset"]), 0.0)
		var behind := camera.is_position_behind(world)
		control.visible = not behind
		if not behind:
			var screen := camera.unproject_position(world)
			control.position = screen - Vector2(control.size.x * 0.5, control.size.y)
		kept.append(data)
	_bubbles = kept

func clear_bubbles() -> void:
	for entry in _bubbles:
		var control: Control = (entry as Dictionary)["control"]
		if is_instance_valid(control):
			control.queue_free()
	_bubbles.clear()
