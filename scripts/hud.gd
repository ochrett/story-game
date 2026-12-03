extends CanvasLayer

## Rounded, warm HUD: a speech bubble for dialogue and a press-key tag
## that floats above whatever you can talk to.

var _bubble: PanelContainer
var _bubble_label: Label
var _name_label: Label
var _prompt: PanelContainer
var _prompt_label: Label
var _bubble_timer := 0.0
var _prompt_alpha := 0.0
var _cursor: TextureRect
var dialogue_open := false
var _flush_timer := -1.0
var _tool_label: Label
var _tool_chip: PanelContainer

func _ready() -> void:
	add_to_group("ui")
	layer = 3
	_build()
	_bubble.modulate.a = 0.0
	_prompt.modulate.a = 0.0

func _round(bg: Color, border: Color, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	sb.shadow_color = Color(0.12, 0.16, 0.24, 0.18)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0, 4)
	return sb

func _build() -> void:
	var root := Control.new()
	root.name = "Hud"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_bubble = PanelContainer.new()
	_bubble.name = "SpeechBubble"
	_bubble.add_theme_stylebox_override("panel", _round(Color("#FFFDF3"), Color("#E7D9BE"), 26))
	_bubble.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_bubble.position = Vector2(-230, 40)
	_bubble.custom_minimum_size = Vector2(460, 0)
	_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_bubble)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	_bubble.add_child(col)

	_name_label = Label.new()
	_name_label.add_theme_font_size_override("font_size", 20)
	_name_label.add_theme_color_override("font_color", Color("#4FA277"))
	col.add_child(_name_label)

	_bubble_label = Label.new()
	_bubble_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bubble_label.custom_minimum_size = Vector2(410, 0)
	_bubble_label.add_theme_font_size_override("font_size", 26)
	_bubble_label.add_theme_color_override("font_color", Color("#5B4636"))
	col.add_child(_bubble_label)

	_prompt = PanelContainer.new()
	_prompt.name = "Prompt"
	_prompt.add_theme_stylebox_override("panel", _round(Color(1, 0.99, 0.95, 0.92), Color("#D9C9A8"), 18))
	_prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_prompt.position = Vector2(-90, -132)
	_prompt.custom_minimum_size = Vector2(180, 0)
	_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_prompt)

	_prompt_label = Label.new()
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.add_theme_font_size_override("font_size", 24)
	_prompt_label.add_theme_color_override("font_color", Color("#5B4636"))
	_prompt.add_child(_prompt_label)

	_cursor = TextureRect.new()
	_cursor.name = "Cursor"
	_cursor.texture = Style.texture("cursor_glove.png")
	_cursor.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cursor.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	_cursor.size = Vector2(64, 64)
	_cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cursor.visible = false
	root.add_child(_cursor)

	var chip := PanelContainer.new()
	_tool_chip = chip
	chip.name = "ToolChip"
	chip.add_theme_stylebox_override("panel", _round(Color(1, 0.99, 0.95, 0.88), Color("#D9C9A8"), 16))
	chip.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	chip.position = Vector2(-232, 22)
	chip.custom_minimum_size = Vector2(210, 0)
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(chip)
	_tool_label = Label.new()
	_tool_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tool_label.add_theme_font_size_override("font_size", 20)
	_tool_label.add_theme_color_override("font_color", Color("#5B4636"))
	chip.add_child(_tool_label)
	chip.visible = false

func show_tool(tool_name: String) -> void:
	if _tool_label:
		_tool_label.text = tool_name + "   [Q]"
	if _tool_chip:
		_tool_chip.visible = tool_name != ""

func set_prompt(text: String) -> void:
	if text == "":
		_prompt_alpha = 0.0
		return
	_prompt_label.text = text
	_prompt_alpha = 1.0

func say(speaker: String, line: String) -> void:
	_bubble.modulate.a = 1.0
	_name_label.text = speaker
	_name_label.visible = speaker != ""
	_prompt_alpha = 0.0
	_bubble_label.text = line
	_bubble_timer = 600.0
	dialogue_open = true

func auto_close(seconds: float) -> void:
	dialogue_open = false
	_flush_timer = seconds

func advance() -> void:
	dialogue_open = false
	_bubble_timer = 0.0

func _input(event: InputEvent) -> void:
	if dialogue_open and (event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")):
		advance()
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	_bubble_timer -= delta
	if _flush_timer > 0.0:
		_flush_timer -= delta
		if _flush_timer <= 0.0:
			_bubble_timer = 0.0
	if dialogue_open:
		_prompt_alpha = 0.0
	var want := 1.0 if _bubble_timer > 0.0 else 0.0
	_bubble.modulate.a = move_toward(_bubble.modulate.a, want, delta * 4.0)
	_prompt.modulate.a = move_toward(_prompt.modulate.a, _prompt_alpha, delta * 6.0)
	_cursor.visible = Input.mouse_mode == Input.MOUSE_MODE_VISIBLE
	if _cursor.visible:
		_cursor.position = _cursor.get_global_mouse_position() - Vector2(6, 4)
