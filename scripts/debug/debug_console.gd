extends PanelContainer

## Bottom-right command console for the debug overlay. It only renders and
## turns text into commands; `debug_overlay.gd` owns the modes themselves.

signal command_entered(raw: String)
signal closed()

const KIND_INFO := 0
const KIND_OK := 1
const KIND_ERROR := 2
const KIND_ECHO := 3
const MAX_HISTORY := 40
const MAX_LOG_LINES := 400
const NO_ARGUMENT_COMMANDS := ["help", "clear", "recover", "unstuck", "restart", "next", "fullscreen"]
const PANEL_HEIGHT := 300.0
const MARGIN := 14.0

const C_TEXT := "#dbe8df"
const C_DIM := "#8a9a93"
const C_ACCENT := "#67d4a0"
const C_OK := "#8fe08a"
const C_ERROR := "#ff7b72"
const C_ECHO := "#e7c86b"

var _output: RichTextLabel
var _entry: LineEdit
var _font: Font
var _commands: Array = []
var _history: PackedStringArray = PackedStringArray()
var _history_index := -1
var _open := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_font = SystemFont.new()
	_font.font_names = PackedStringArray([
		"Cascadia Mono", "Consolas", "JetBrains Mono", "Courier New", "monospace",
	])
	_build()
	get_viewport().size_changed.connect(_layout)
	_layout()

func setup(commands: Array) -> void:
	_commands = commands

func is_open() -> bool:
	return _open

func open_console() -> void:
	_open = true
	visible = true
	_layout()
	_history_index = -1
	_entry.text = "/"
	_entry.caret_column = 1
	_entry.grab_focus()

func close_console() -> void:
	if not _open:
		return
	_open = false
	visible = false
	_entry.release_focus()
	closed.emit()

func write_line(text: String, kind: int = KIND_INFO) -> void:
	if _output == null:
		return
	var color := C_TEXT
	if kind == KIND_OK:
		color = C_OK
	elif kind == KIND_ERROR:
		color = C_ERROR
	elif kind == KIND_ECHO:
		color = C_ECHO
	_output.append_text("[color=%s]%s[/color]\n" % [color, _escape(text)])
	# Keep the log bounded so a long session cannot grow forever.
	if _output.get_parsed_text().count("\n") > MAX_LOG_LINES:
		var kept := _output.get_parsed_text().split("\n")
		var tail := kept.slice(kept.size() - MAX_LOG_LINES)
		_output.text = "[color=%s]%s[/color]" % [C_DIM, _escape("\n".join(tail))]

func clear_log() -> void:
	if _output:
		_output.clear()

func _build() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_stylebox_override("panel", _panel_style())
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	add_child(column)

	var header := Label.new()
	header.text = "COMMAND CONSOLE   /help for commands   Esc closes"
	header.add_theme_font_override("font", _font)
	header.add_theme_font_size_override("font_size", 12)
	header.add_theme_color_override("font_color", Color(C_ACCENT))
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(header)

	_output = RichTextLabel.new()
	_output.bbcode_enabled = true
	_output.fit_content = false
	_output.scroll_following = true
	_output.selection_enabled = false
	_output.custom_minimum_size = Vector2(0.0, 150.0)
	_output.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_output.add_theme_font_override("normal_font", _font)
	_output.add_theme_font_size_override("normal_font_size", 13)
	_output.add_theme_constant_override("line_separation", 1)
	_output.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_output)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	column.add_child(row)

	var prompt := Label.new()
	prompt.text = ">"
	prompt.add_theme_font_override("font", _font)
	prompt.add_theme_font_size_override("font_size", 15)
	prompt.add_theme_color_override("font_color", Color(C_ACCENT))
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(prompt)

	_entry = LineEdit.new()
	_entry.placeholder_text = "/freecam true"
	_entry.text = "/"
	_entry.add_theme_font_override("font", _font)
	_entry.add_theme_font_size_override("font_size", 15)
	_entry.add_theme_color_override("font_color", Color(C_TEXT))
	_entry.add_theme_color_override("font_placeholder_color", Color(C_DIM))
	_entry.add_theme_color_override("caret_color", Color(C_ACCENT))
	_entry.add_theme_color_override("selection_color", Color(0.4, 0.83, 0.63, 0.35))
	_entry.add_theme_stylebox_override("normal", _entry_style(Color(0.0, 0.0, 0.0, 0.35), Color(0.35, 0.78, 0.48, 0.35)))
	_entry.add_theme_stylebox_override("focus", _entry_style(Color(0.0, 0.0, 0.0, 0.45), Color(0.35, 0.78, 0.48, 0.75)))
	_entry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_entry.text_submitted.connect(_on_submit)
	_entry.gui_input.connect(_on_entry_gui_input)
	row.add_child(_entry)

	var hint := Label.new()
	hint.text = "debug enabled · F1+F2+F3 closes"
	hint.add_theme_font_override("font", _font)
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color(C_DIM))
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(hint)

	write_line("RUANG 10 debug console", KIND_OK)
	write_line("Type /help for the command list.", KIND_INFO)

func _on_submit(text: String) -> void:
	var raw := text.strip_edges()
	if raw == "" or raw == "/":
		return
	if not raw.begins_with("/"):
		raw = "/" + raw
	_history.append(raw)
	if _history.size() > MAX_HISTORY:
		_history.remove_at(0)
	_history_index = -1
	write_line(raw, KIND_ECHO)
	command_entered.emit(raw)
	_entry.text = "/"
	_entry.caret_column = 1

func _on_entry_gui_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	var key := int(key_event.keycode)
	if key == 0:
		key = int(key_event.physical_keycode)
	match key:
		KEY_ESCAPE:
			close_console()
			_entry.accept_event()
		KEY_UP:
			_navigate_history(-1)
			_entry.accept_event()
		KEY_DOWN:
			_navigate_history(1)
			_entry.accept_event()
		KEY_TAB:
			_autocomplete()
			_entry.accept_event()

func _navigate_history(step: int) -> void:
	if _history.is_empty():
		return
	if _history_index == -1:
		_history_index = _history.size() - 1 if step < 0 else -1
	else:
		_history_index += step
	if _history_index < 0:
		_history_index = 0
	if _history_index >= _history.size():
		_history_index = -1
		_entry.text = "/"
	else:
		_entry.text = _history[_history_index]
	_entry.caret_column = _entry.text.length()

func _autocomplete() -> void:
	var typed := _entry.text
	if typed.begins_with("/"):
		typed = typed.substr(1)
	var parts := typed.split(" ", false)
	if parts.is_empty():
		_show_commands("")
		return
	if parts.size() == 1:
		var prefix := parts[0].to_lower()
		var matches := PackedStringArray()
		for raw_command in _commands:
			var command := str(raw_command)
			if command.begins_with(prefix):
				matches.append(command)
		if matches.size() == 1:
			var only := matches[0]
			_entry.text = "/" + only + ("" if only in NO_ARGUMENT_COMMANDS else " ")
			_entry.caret_column = _entry.text.length()
		else:
			_show_commands(prefix)
		return
	var command := parts[0].to_lower()
	if command in ["freecam", "fly", "noclip", "camera_unlock"]:
		if parts.size() == 2:
			var prefix := parts[1].to_lower()
			if "true".begins_with(prefix):
				_entry.text = "/" + command + " true"
			elif "false".begins_with(prefix):
				_entry.text = "/" + command + " false"
			_entry.caret_column = _entry.text.length()
	elif command == "perf" and parts.size() == 2:
		var prefix := parts[1].to_lower()
		if "low".begins_with(prefix):
			_entry.text = "/perf low"
		elif "high".begins_with(prefix):
			_entry.text = "/perf high"
		_entry.caret_column = _entry.text.length()

func _show_commands(prefix: String) -> void:
	var line := "commands: "
	for raw_command in _commands:
		var command := str(raw_command)
		if prefix == "" or command.begins_with(prefix):
			line += "/" + command + "  "
	write_line(line, KIND_INFO)

func _layout() -> void:
	var view := get_viewport().get_visible_rect().size
	var w := clampf(view.x * 0.5, 520.0, 760.0)
	size = Vector2(w, PANEL_HEIGHT)
	position = Vector2(view.x - w - MARGIN, view.y - PANEL_HEIGHT - MARGIN)

func _panel_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.035, 0.045, 0.055, 0.9)
	sb.border_color = Color(0.35, 0.78, 0.48, 0.65)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(5)
	sb.content_margin_left = 12.0
	sb.content_margin_right = 12.0
	sb.content_margin_top = 9.0
	sb.content_margin_bottom = 9.0
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
	sb.shadow_size = 6
	return sb

func _entry_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 8.0
	sb.content_margin_right = 8.0
	sb.content_margin_top = 3.0
	sb.content_margin_bottom = 3.0
	return sb

func _escape(text: String) -> String:
	return text.replace("[", "[lb]")
