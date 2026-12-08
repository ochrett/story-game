extends Node

## RUANG 10 debug layer.
##
## Self-contained by design: this autoload never edits the player, camera rig or
## HUD. It finds the player through the "player" group, the rig through
## "CameraPivot", and drives both through their existing public surface.
##
## PORTING TO v7 (or any later branch):
##   1. copy the whole `scripts/debug/` folder,
##   2. add `DebugOverlay="*res://scripts/debug/debug_overlay.gd"` to the
##      [autoload] block of project.godot,
##   3. nothing else. No gameplay script is patched.
##
## Keys:
##   F1+F2+F3        toggle this overlay (press all three; order does not matter)
##   F4              minimize / expand the performance panel
##   /               open the command console while the overlay is visible
##   Esc             close the console
##   Up/Down, Tab    command history and completion

const DebugConsoleScript := preload("res://scripts/debug/debug_console.gd")
const DebugFpsGraphScript := preload("res://scripts/debug/debug_fps_graph.gd")
const DebugOperationsScript := preload("res://scripts/debug/debug_operations.gd")

const COMMANDS := [
	"freecam", "fly", "noclip", "camera_unlock", "speed",
	"recover", "unstuck", "restart", "next", "perf", "fullscreen",
	"help", "clear",
]
const PLAYER_GROUP := "player"
const CAMERA_RIG_NAME := "CameraPivot"
const CAMERA_NAME := "Camera3D"

const PANEL_MARGIN := 14.0
const LOOK_SENSITIVITY := 0.0042
const FOLLOW_HEIGHT := 1.35
const MIN_SPEED := 1.0
const MAX_SPEED := 200.0
const MIN_ZOOM := 1.2
const MAX_ZOOM := 80.0
const COMBO_WINDOW_MS := 1000
const REFRESH_INTERVAL := 0.1
const DRAW_CALL_BUDGET := 350.0
const GOOD_FPS := 55.0
const WARN_FPS := 30.0

const C_KEY := "#7e9088"
const C_OK := "#8fe08a"
const C_WARN := "#e7c86b"
const C_BAD := "#ff7b72"
const C_ACCENT := "#67d4a0"
const C_DIM := "#8a9a93"

var _font: Font

var _layer: CanvasLayer
var _root: Control
var _panel: PanelContainer
var _header: HBoxContainer
var _fps_label: Label
var _body: RichTextLabel
var _graph: Control
var _footer: Label
var _min_button: Button
var _console: PanelContainer
var _operations: Node

var _shown := false
var _built := false
var _minimized := false
var _combo_latched := false
var _press_ms := {}
var _f_held := {KEY_F1: false, KEY_F2: false, KEY_F3: false}
var _rmb := false

var _player_ref: CharacterBody3D
var _physics_held := false
var _physics_was_on := false
var _refresh_timer := 0.0
var _last_scene_id := 0

var _freecam := false
var _fly := false
var _noclip := false
var _unlock := false
var _cam_suspended := false

var _debug_camera: Camera3D
var _freecam_yaw := 0.0
var _freecam_pitch := -0.2
var _freecam_velocity := Vector3.ZERO
var _freecam_speed := 12.0
var _fly_speed := 8.0
var _fly_prompt_timer := 0.0

var _unlock_yaw := 0.0
var _unlock_pitch := -0.2
var _unlock_distance := 6.1
var _unlock_target := Vector3.ZERO
var _unlock_initialized := false
var _unlock_fov := 40.0

var _fps_history: PackedFloat32Array = PackedFloat32Array()
var _session_min := 1.0e9
var _session_max := 0.0

var _gpu_name := ""
var _gpu_api := ""
var _cpu_name := ""
var _os_name := ""
var _engine_name := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_font = SystemFont.new()
	_font.font_names = PackedStringArray([
		"Cascadia Mono", "Consolas", "JetBrains Mono", "Courier New", "monospace",
	])
	_gpu_name = RenderingServer.get_video_adapter_name()
	_gpu_api = RenderingServer.get_video_adapter_api_version()
	_cpu_name = OS.get_processor_name()
	_os_name = OS.get_name()
	_engine_name = String(Engine.get_version_info().get("string", "4.x"))
	_operations = DebugOperationsScript.new() as Node
	_operations.name = "DebugOperations"
	add_child(_operations)
	_operations.call("setup", self)
	set_process(true)
	set_physics_process(true)
	set_process_input(true)

## Input -----------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo:
			if _track_combo(key_event):
				get_viewport().set_input_as_handled()
				return
		else:
			var released := _event_key(key_event)
			if released == KEY_F1 or released == KEY_F2 or released == KEY_F3:
				_f_held[released] = false
				if not _any_f_held():
					_combo_latched = false
	if not _shown:
		return
	if event is InputEventKey:
		var f4_event := event as InputEventKey
		if f4_event.pressed and not f4_event.echo and _event_key(f4_event) == KEY_F4:
			_toggle_minimize()
			get_viewport().set_input_as_handled()
			return
	if _console != null and bool(_console.call("is_open")):
		if event is InputEventKey:
			var console_key := event as InputEventKey
			if console_key.pressed and not console_key.echo and _event_key(console_key) == KEY_ESCAPE:
				_console.call("close_console")
				get_viewport().set_input_as_handled()
		return
	if (_freecam or _unlock) and event.is_action_pressed("overview"):
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey:
		var key_event2 := event as InputEventKey
		var slash := _event_key(key_event2) == KEY_SLASH or int(key_event2.unicode) == 47
		if key_event2.pressed and not key_event2.echo and slash:
			if not _text_field_has_focus():
				_console.call("open_console")
				_rmb = false
				_update_physics_freeze()
				get_viewport().set_input_as_handled()
			return
	if event is InputEventMouseButton:
		_input_mouse_button(event as InputEventMouseButton)
	elif event is InputEventMouseMotion:
		_input_mouse_motion(event as InputEventMouseMotion)

func _event_key(event: InputEventKey) -> int:
	var key := int(event.physical_keycode)
	if key == 0:
		key = int(event.keycode)
	return key

func _track_combo(event: InputEventKey) -> bool:
	var key := _event_key(event)
	if key != KEY_F1 and key != KEY_F2 and key != KEY_F3:
		return false
	_f_held[key] = true
	_press_ms[key] = Time.get_ticks_msec()
	if _combo_latched:
		return false
	var now := Time.get_ticks_msec()
	for fk in [KEY_F1, KEY_F2, KEY_F3]:
		if now - int(_press_ms.get(fk, -1000000)) > COMBO_WINDOW_MS:
			return false
	_combo_latched = true
	_toggle_debug()
	return true

func _any_f_held() -> bool:
	return bool(_f_held.get(KEY_F1, false)) or bool(_f_held.get(KEY_F2, false)) or bool(_f_held.get(KEY_F3, false))

func _text_field_has_focus() -> bool:
	var focused := get_viewport().gui_get_focus_owner()
	if focused == null:
		return false
	if _console != null and _console.is_ancestor_of(focused):
		return false
	return focused is LineEdit or focused is TextEdit

func _input_mouse_button(event: InputEventMouseButton) -> void:
	if event.button_index == MOUSE_BUTTON_RIGHT and (_freecam or _unlock):
		_rmb = event.pressed
		get_viewport().set_input_as_handled()
		return
	if not event.pressed:
		return
	if event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		var up := event.button_index == MOUSE_BUTTON_WHEEL_UP
		if _unlock:
			_zoom_camera(up)
			get_viewport().set_input_as_handled()

func _input_mouse_motion(event: InputEventMouseMotion) -> void:
	if not _rmb or not (_freecam or _unlock):
		return
	var rel := event.relative
	if _freecam:
		_freecam_yaw -= rel.x * LOOK_SENSITIVITY
		_freecam_pitch = clampf(_freecam_pitch - rel.y * LOOK_SENSITIVITY, -1.45, 1.45)
		if _debug_camera:
			_debug_camera.rotation = Vector3(_freecam_pitch, _freecam_yaw, 0.0)
	else:
		_unlock_yaw -= rel.x * LOOK_SENSITIVITY
		_unlock_pitch = clampf(_unlock_pitch - rel.y * LOOK_SENSITIVITY, -1.45, 1.45)
	get_viewport().set_input_as_handled()

## Overlay UI ------------------------------------------------------------

func _toggle_debug() -> void:
	_ensure_ui()
	_shown = not _shown
	if _shown:
		_session_min = 1.0e9
		_session_max = 0.0
		_fps_history.clear()
		_graph.call("clear")
		_panel.visible = true
		_layout_ui()
		_last_scene_id = _current_scene_id()
		_console.call("write_line", "Debug overlay enabled. Type /help for commands.", 1)
		_console.call("write_line", "F1+F2+F3 closes it and returns every debug mode to normal.", 0)
		_console.call("write_line", "F4 folds the panel into a compact FPS bar.", 0)
		_refresh_panel()
	else:
		if _console != null and bool(_console.call("is_open")):
			_console.call("close_console")
		_panel.visible = false
		_disable_modes(true)
		_rmb = false
		_update_physics_freeze()

func _toggle_minimize() -> void:
	if not _shown:
		return
	_minimized = not _minimized
	_refresh_min_button()
	_layout_ui()
	if _minimized and _console != null:
		_console.call("write_line", "Panel minimized · F4 or the + button in its header restores it.", 0)

func _refresh_min_button() -> void:
	if _min_button == null:
		return
	_min_button.text = "+" if _minimized else "−"
	_min_button.tooltip_text = "Restore panel (F4)" if _minimized else "Minimize panel (F4)"

func _ensure_ui() -> void:
	if _built:
		return
	_built = true
	_layer = CanvasLayer.new()
	_layer.name = "DebugLayer"
	_layer.layer = 100
	_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_layer)

	_root = Control.new()
	_root.name = "DebugRoot"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_root)

	_panel = PanelContainer.new()
	_panel.name = "DebugPanel"
	_panel.add_theme_stylebox_override("panel", _panel_style())
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	_panel.add_child(column)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	column.add_child(header)
	_header = header

	var title := Label.new()
	title.text = "RUANG 10  //  DEBUG"
	title.add_theme_font_override("font", _font)
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", Color(C_ACCENT))
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(title)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(spacer)

	_fps_label = Label.new()
	_fps_label.text = "FPS  --"
	_fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_fps_label.add_theme_font_override("font", _font)
	_fps_label.add_theme_font_size_override("font_size", 18)
	_fps_label.add_theme_color_override("font_color", Color(C_OK))
	_fps_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(_fps_label)

	_min_button = Button.new()
	_min_button.name = "MinimizeButton"
	_min_button.text = "−"
	_min_button.tooltip_text = "Minimize panel (F4)"
	_min_button.flat = true
	_min_button.focus_mode = Control.FOCUS_NONE
	_min_button.custom_minimum_size = Vector2(24.0, 24.0)
	_min_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_min_button.add_theme_font_override("font", _font)
	_min_button.add_theme_font_size_override("font_size", 16)
	_min_button.add_theme_color_override("font_color", Color(C_DIM))
	_min_button.add_theme_color_override("font_hover_color", Color(C_ACCENT))
	_min_button.add_theme_color_override("font_pressed_color", Color(C_OK))
	_min_button.pressed.connect(_toggle_minimize)
	header.add_child(_min_button)

	_body = RichTextLabel.new()
	_body.bbcode_enabled = true
	_body.fit_content = false
	_body.scroll_active = false
	_body.selection_enabled = false
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body.custom_minimum_size = Vector2(0.0, 280.0)
	_body.add_theme_font_override("normal_font", _font)
	_body.add_theme_font_size_override("normal_font_size", 13)
	_body.add_theme_constant_override("line_separation", 1)
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_body)

	_graph = DebugFpsGraphScript.new() as Control
	_graph.custom_minimum_size = Vector2(0.0, 44.0)
	_graph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_graph)

	var footer := Label.new()
	footer.text = "F4 minimize   ·   F1+F2+F3 close   ·   / command console   ·   graph = last 16 s"
	footer.add_theme_font_override("font", _font)
	footer.add_theme_font_size_override("font_size", 11)
	footer.add_theme_color_override("font_color", Color(C_DIM))
	footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(footer)
	_footer = footer

	_ignore_mouse(_panel)
	if _min_button != null:
		_min_button.mouse_filter = Control.MOUSE_FILTER_STOP

	_console = DebugConsoleScript.new() as PanelContainer
	_console.name = "DebugConsole"
	_layer.add_child(_console)
	_console.call("setup", COMMANDS)
	_console.connect("command_entered", Callable(self, "_on_command"))
	_console.connect("closed", Callable(self, "_on_console_closed"))

	get_viewport().size_changed.connect(_layout_ui)
	_layout_ui()

func _ignore_mouse(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_ignore_mouse(child)

func _layout_ui() -> void:
	if _panel == null:
		return
	var view := get_viewport().get_visible_rect().size
	if _minimized:
		_set_panel_sections_visible(false)
		var head_width := _header.get_combined_minimum_size().x if _header != null else 0.0
		var compact_w := clampf(head_width + 24.0, 260.0, 380.0)
		var compact_h := _panel.get_combined_minimum_size().y
		_panel.position = Vector2(view.x - compact_w - PANEL_MARGIN, PANEL_MARGIN)
		_panel.size = Vector2(compact_w, compact_h)
	else:
		_set_panel_sections_visible(true)
		var w := clampf(view.x * 0.43, 500.0, 680.0)
		var h := clampf(view.y * 0.53, 380.0, 470.0)
		_panel.position = Vector2(view.x - w - PANEL_MARGIN, PANEL_MARGIN)
		_panel.size = Vector2(w, h)

func _set_panel_sections_visible(expanded: bool) -> void:
	if _body != null:
		_body.visible = expanded
	if _graph != null:
		_graph.visible = expanded
	if _footer != null:
		_footer.visible = expanded

func _panel_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.035, 0.045, 0.055, 0.82)
	sb.border_color = Color(0.35, 0.78, 0.48, 0.55)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(5)
	sb.content_margin_left = 12.0
	sb.content_margin_right = 12.0
	sb.content_margin_top = 9.0
	sb.content_margin_bottom = 9.0
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.3)
	sb.shadow_size = 6
	return sb

## Live info -------------------------------------------------------------

func _refresh_panel() -> void:
	if _body == null:
		return
	var fps := float(Engine.get_frames_per_second())
	_session_min = minf(_session_min, fps)
	_session_max = maxf(_session_max, fps)
	_fps_history.append(fps)
	while _fps_history.size() > 120:
		_fps_history.remove_at(0)
	var avg := fps
	var low := fps
	if not _fps_history.is_empty():
		var sum := 0.0
		for value in _fps_history:
			sum += value
		avg = sum / float(_fps_history.size())
		var sorted := _fps_history.duplicate()
		sorted.sort()
		low = sorted[clampi(int(float(sorted.size()) * 0.01), 0, sorted.size() - 1)]
	var fps_color := C_OK
	if fps < WARN_FPS:
		fps_color = C_BAD
	elif fps < GOOD_FPS:
		fps_color = C_WARN
	_fps_label.text = "FPS  %d" % int(fps)
	_fps_label.add_theme_color_override("font_color", Color(fps_color))

	var frame_ms := 1000.0 / maxf(fps, 0.001)
	var process_ms := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	var physics_ms := Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
	var draw_calls := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var draw_color := C_OK if float(draw_calls) <= DRAW_CALL_BUDGET else C_BAD
	var objects := int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
	var prims := int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	var node_count := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var orphan_count := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	var resource_count := int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))
	var static_mb := Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
	var video_mb := Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0
	var tex_mb := Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0
	var phys_active := int(Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS))
	var phys_pairs := int(Performance.get_monitor(Performance.PHYSICS_3D_COLLISION_PAIRS))
	var phys_islands := int(Performance.get_monitor(Performance.PHYSICS_3D_ISLAND_COUNT))

	var scene_name := "-"
	var scene := get_tree().current_scene
	if scene != null:
		scene_name = str(scene.name)
	var chapter := 0
	var beat := "-"
	var flag_count := 0
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		var chapter_value = game_state.get("chapter")
		if chapter_value is int or chapter_value is float:
			chapter = int(chapter_value)
		var beat_value = game_state.get("beat")
		if beat_value != null:
			beat = str(beat_value)
		var flags_value = game_state.get("flags")
		if flags_value is Dictionary:
			flag_count = (flags_value as Dictionary).size()
	var room := ""
	var scene_flow := get_node_or_null("/root/SceneFlow")
	if scene_flow != null:
		var room_value = scene_flow.get("current_room")
		if room_value is String:
			room = str(room_value)

	var player := _player()
	var player_line := "player -"
	var velocity_line := "velocity -"
	if player != null:
		var pos := player.global_position
		var vel := player.velocity
		player_line = "player  (%.2f, %.2f, %.2f)" % [pos.x, pos.y, pos.z]
		velocity_line = "velocity  (%.2f, %.2f, %.2f)   on_floor %s" % [
			vel.x, vel.y, vel.z, str(player.is_on_floor()),
		]
	var camera := _active_camera()
	var camera_line := "camera -"
	if camera != null:
		var cpos := camera.global_position
		camera_line = "camera  (%.2f, %.2f, %.2f)   fov %.1f   current %s" % [
			cpos.x, cpos.y, cpos.z, camera.fov, str(camera.current),
		]

	var view := get_viewport().get_visible_rect().size
	var window_size := view
	if DisplayServer.get_name() != "headless":
		window_size = Vector2(DisplayServer.window_get_size())
	var renderer := String(ProjectSettings.get_setting("rendering/renderer/rendering_method", "forward_plus"))
	var lines := PackedStringArray()
	lines.append(_pair("fps", "[color=%s]%d[/color]   avg %.1f   1%% low %.1f   min %d   max %d" % [
		fps_color, int(fps), avg, low, int(_session_min), int(_session_max),
	]))
	lines.append(_pair("frame", "%.2f ms" % frame_ms) + "   " + _pair("process", "%.2f ms" % process_ms) + "   " + _pair("physics", "%.2f ms" % physics_ms))
	lines.append(_pair("draw", "[color=%s]%d[/color] calls" % [draw_color, draw_calls]) + "   " + _pair("objects", "%d" % objects) + "   " + _pair("prims", "%d" % prims))
	lines.append(_pair("static", "%.1f MB" % static_mb) + "   " + _pair("video", "%.1f MB" % video_mb) + "   " + _pair("textures", "%.1f MB" % tex_mb))
	lines.append(_pair("nodes", "%d" % node_count) + "   " + _pair("orphans", "%d" % orphan_count) + "   " + _pair("resources", "%d" % resource_count))
	lines.append(_pair("physics3d", "active %d   pairs %d   islands %d" % [phys_active, phys_pairs, phys_islands]))
	lines.append(_pair("window", "%dx%d" % [window_size.x, window_size.y]) + "   " + _pair("viewport", "%dx%d" % [view.x, view.y]) + "   " + _pair("max_fps", "%d" % Engine.max_fps))
	lines.append(_pair("engine", "%s   %s   %s" % [_engine_name, renderer, _gpu_api]))
	lines.append(_pair("gpu", _short(_gpu_name, 58)))
	lines.append(_pair("cpu", _short(_cpu_name, 58)))
	lines.append(_pair("os", _short("%s  %s" % [_os_name, OS.get_version()], 58)))
	lines.append(_pair("scene", "%s   chapter %d   beat %s   flags %d" % [scene_name, chapter, beat, flag_count]))
	lines.append(_pair("room", "%s   paused %s   time_scale %.2f   physics %d Hz" % [
		("<village>" if room == "" else room), str(get_tree().paused), Engine.time_scale,
		Engine.get_physics_ticks_per_second(),
	]))
	var quest := get_node_or_null("/root/QuestManager")
	var quest_line := "quest  -"
	if quest != null:
		var quest_title := str(quest.get("title"))
		var quest_step := str(quest.get("step"))
		var quest_label := str(quest.get("waypoint_label"))
		if quest_title == "" and quest_step == "":
			quest_line = "quest  -"
		else:
			quest_line = "quest  %s / %s   waypoint %s" % [quest_title, quest_step, quest_label]
	lines.append(_pair("quest", _short(quest_line.trim_prefix("quest  "), 72)))
	var mouse := get_viewport().get_mouse_position()
	lines.append(_pair("mouse", "(%.0f, %.0f)   %s" % [mouse.x, mouse.y, _mouse_mode_name()]))
	lines.append(_pair("modes", "freecam:%s  fly:%s  noclip:%s  unlock:%s  speed %.0f/%.0f  zoom %.1f" % [
		_onoff(_freecam), _onoff(_fly), _onoff(_noclip), _onoff(_unlock), _freecam_speed, _fly_speed, _unlock_distance,
	]))
	lines.append(player_line)
	lines.append(velocity_line)
	lines.append(camera_line)
	lines.append(_pair("uptime", _fmt_uptime(Time.get_ticks_msec() / 1000.0)) + "   " + _pair("frames", "%d" % Engine.get_process_frames()) + "   " + _pair("physics", "%d" % Engine.get_physics_frames()))
	_body.text = "\n".join(lines)
	_graph.call("push_sample", fps)

func _pair(key: String, value: String) -> String:
	return "[color=%s]%s[/color] %s" % [C_KEY, key, value]

func _short(text: String, max_chars: int) -> String:
	if text.length() <= max_chars:
		return text
	return text.substr(0, max_chars - 1) + "…"

func _onoff(value: bool) -> String:
	return "on" if value else "off"

func _mouse_mode_name() -> String:
	match Input.mouse_mode:
		Input.MOUSE_MODE_VISIBLE:
			return "visible"
		Input.MOUSE_MODE_HIDDEN:
			return "hidden"
		Input.MOUSE_MODE_CAPTURED:
			return "captured"
		Input.MOUSE_MODE_CONFINED:
			return "confined"
		Input.MOUSE_MODE_CONFINED_HIDDEN:
			return "confined-hidden"
	return "unknown"

func _fmt_uptime(seconds: float) -> String:
	var total := int(seconds)
	var h := total / 3600
	var m := (total % 3600) / 60
	var s := total % 60
	return "%d:%02d:%02d" % [h, m, s]

## Frame loops -----------------------------------------------------------

func _process(delta: float) -> void:
	if not _shown:
		return
	_handle_scene_change()
	_sync_cutscene_camera()
	_update_physics_freeze()
	if _freecam:
		_process_freecam(delta)
	if _unlock:
		_process_unlock(delta)
	_refresh_timer -= delta
	if _refresh_timer <= 0.0:
		_refresh_timer = REFRESH_INTERVAL
		_refresh_panel()

func _physics_process(delta: float) -> void:
	if not _shown or not (_fly or _noclip):
		return
	if get_tree().paused or _cutscene_active():
		return
	if _console_open():
		return
	_process_fly(delta, _noclip)

func _current_scene_id() -> int:
	var scene := get_tree().current_scene
	return scene.get_instance_id() if scene != null else 0

func _handle_scene_change() -> void:
	var id := _current_scene_id()
	if _last_scene_id == 0:
		_last_scene_id = id
		return
	if id == _last_scene_id:
		if _player() == null and (_freecam or _fly or _noclip or _unlock):
			_disable_modes(true)
		return
	_last_scene_id = id
	_player_ref = null
	_physics_held = false
	_physics_was_on = false
	if _freecam or _fly or _noclip or _unlock:
		_disable_modes(true)
		_say("Scene changed: debug movement modes returned to normal.", 0)

func _sync_cutscene_camera() -> void:
	if _debug_camera == null:
		return
	var using_debug := _freecam or _unlock
	if _cutscene_active():
		if using_debug and _debug_camera.current:
			var rig_camera := _rig_camera()
			if rig_camera != null:
				rig_camera.current = true
				_debug_camera.current = false
				_cam_suspended = true
	elif _cam_suspended and using_debug:
		_debug_camera.current = true
		_cam_suspended = false
		_unlock_initialized = false

func _update_physics_freeze() -> void:
	var player := _player()
	if player == null:
		_physics_held = false
		_physics_was_on = false
		return
	var need := _freecam or ((_fly or _noclip) and not _cutscene_active()) or _console_open()
	if need and not _physics_held:
		_physics_was_on = player.is_physics_processing()
		player.set_physics_process(false)
		_physics_held = true
	elif not need and _physics_held:
		if _physics_was_on and is_instance_valid(player):
			player.set_physics_process(true)
		_physics_held = false
		_physics_was_on = false

func _process_freecam(delta: float) -> void:
	if _debug_camera == null:
		return
	var can_move := not get_tree().paused and not _cutscene_active() and not _console_open()
	var direction := Vector3.ZERO
	if can_move:
		var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		var basis := _debug_camera.global_basis
		direction = basis.x * input.x + (-basis.z) * (-input.y)
		if Input.is_physical_key_pressed(KEY_SPACE):
			direction += Vector3.UP
		if Input.is_physical_key_pressed(KEY_SHIFT):
			direction -= Vector3.UP
		if direction.length_squared() > 1.0:
			direction = direction.normalized()
		var wanted := direction * _freecam_speed
		_freecam_velocity = _freecam_velocity.lerp(wanted, 1.0 - exp(-10.0 * delta))
	else:
		_freecam_velocity = _freecam_velocity.lerp(Vector3.ZERO, 1.0 - exp(-12.0 * delta))
	if _cutscene_active():
		return
	_debug_camera.global_position += _freecam_velocity * delta
	_debug_camera.current = true
	_cam_suspended = false

func _process_unlock(delta: float) -> void:
	var player := _player()
	if player == null or _debug_camera == null:
		return
	if _cutscene_active():
		return
	var target := player.global_position + Vector3.UP * FOLLOW_HEIGHT
	if not _unlock_initialized:
		_unlock_target = target
		_unlock_initialized = true
	else:
		_unlock_target = _unlock_target.lerp(target, 1.0 - exp(-9.0 * delta))
	var forward := Vector3(
		-sin(_unlock_yaw) * cos(_unlock_pitch),
		sin(_unlock_pitch),
		-cos(_unlock_yaw) * cos(_unlock_pitch),
	)
	var desired := _unlock_target - forward * _unlock_distance
	var space := player.get_world_3d().direct_space_state
	if space != null:
		var query := PhysicsRayQueryParameters3D.create(_unlock_target, desired)
		if player is CollisionObject3D:
			query.exclude = [(player as CollisionObject3D).get_rid()]
		query.collision_mask = 1
		var hit := space.intersect_ray(query)
		if not hit.is_empty():
			var safe_distance := maxf(0.8, _unlock_target.distance_to(hit.position) - 0.3)
			desired = _unlock_target - forward * safe_distance
	_debug_camera.global_position = desired
	_debug_camera.look_at(_unlock_target, Vector3.UP)
	_debug_camera.fov = _unlock_fov
	_debug_camera.current = true
	_cam_suspended = false

func _process_fly(delta: float, noclip: bool = false) -> void:
	var player := _player()
	if player == null:
		return
	if _dialogue_open():
		player.velocity = Vector3.ZERO
		return
	var camera := _active_camera()
	if camera == null:
		return
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var basis := camera.global_basis
	var direction := basis.x * input.x + (-basis.z) * (-input.y)
	if Input.is_physical_key_pressed(KEY_SPACE):
		direction += Vector3.UP
	if Input.is_physical_key_pressed(KEY_SHIFT):
		direction -= Vector3.UP
	if direction.length_squared() > 1.0:
		direction = direction.normalized()
	var wanted := direction * _fly_speed
	player.velocity = player.velocity.lerp(wanted, 1.0 - exp(-10.0 * delta))
	if noclip:
		player.global_position += player.velocity * delta
	else:
		player.move_and_slide()
	var flat := Vector3(direction.x, 0.0, direction.z)
	if flat.length_squared() > 0.01:
		var yaw := atan2(-flat.x, -flat.z)
		player.rotation.y = lerp_angle(player.rotation.y, yaw, 1.0 - exp(-10.0 * delta))
	_fly_prompt_timer -= delta
	if _fly_prompt_timer <= 0.0:
		_fly_prompt_timer = 0.12
		if player.has_method("_update_prompt"):
			player.call("_update_prompt")
	var controls_ok := true
	var controls_value = player.get("controls_enabled")
	if controls_value != null:
		controls_ok = bool(controls_value)
	if controls_ok and Input.is_action_just_pressed("interact") and player.has_method("_try_interact"):
		player.call("_try_interact")

## Commands --------------------------------------------------------------

func _on_command(raw: String) -> void:
	var text := raw.strip_edges()
	if text.begins_with("/"):
		text = text.substr(1)
	var parts := text.split(" ", false)
	if parts.is_empty():
		return
	var command := parts[0].to_lower()
	var args := parts.slice(1)
	match command:
		"freecam":
			_cmd_freecam(args)
		"fly":
			_cmd_fly(args)
		"noclip":
			_cmd_noclip(args)
		"camera_unlock", "unlock", "camera":
			_cmd_unlock(args)
		"speed":
			_cmd_speed(args)
		"recover", "unstuck", "restart", "next", "perf", "fullscreen":
			_operations.call("execute", command, args)
		"help":
			_cmd_help(args)
		"clear":
			_console.call("clear_log")
		_:
			_say("Unknown command /%s. Type /help." % command, 2)

func _on_console_closed() -> void:
	_rmb = false
	_update_physics_freeze()

func _cmd_freecam(args: PackedStringArray) -> void:
	if args.is_empty():
		_say("freecam is %s · usage: /freecam <true|false>" % _onoff(_freecam), 0)
		return
	if args.size() > 1:
		_say("usage: /freecam <true|false>", 2)
		return
	var parsed := _parse_bool(args[0])
	if parsed < 0:
		_say("Expected true or false. You typed: \"%s\"." % args[0], 2)
		return
	if not _require_player():
		return
	var on := parsed == 1
	if on == _freecam:
		_say("freecam is already %s." % _onoff(_freecam), 0)
		return
	if on:
		if _fly:
			_set_fly(false)
		if _noclip:
			_set_noclip(false)
		if _unlock:
			_set_unlock(false)
		_set_freecam(true)
		_say("freecam on · WASD move · Space/Shift up/down · RMB look · /speed (%.1f m/s)" % _freecam_speed, 1)
	else:
		_set_freecam(false)
		_say("freecam off · camera returned to Indah.", 1)

func _cmd_fly(args: PackedStringArray) -> void:
	if args.is_empty():
		_say("fly is %s · usage: /fly <true|false>" % _onoff(_fly), 0)
		return
	if args.size() > 1:
		_say("usage: /fly <true|false>", 2)
		return
	var parsed := _parse_bool(args[0])
	if parsed < 0:
		_say("Expected true or false. You typed: \"%s\"." % args[0], 2)
		return
	if not _require_player():
		return
	var on := parsed == 1
	if on == _fly:
		_say("fly is already %s." % _onoff(_fly), 0)
		return
	if on:
		if _freecam:
			_set_freecam(false)
		if _noclip:
			_set_noclip(false)
		_set_fly(true)
		_say("fly on · WASD move · Space/Shift up/down · /speed (%.1f m/s) · collision stays on · /camera_unlock true to steer" % _fly_speed, 1)
	else:
		_set_fly(false)
		_say("fly off · normal gravity restored.", 1)

func _cmd_noclip(args: PackedStringArray) -> void:
	if args.is_empty():
		_say("noclip is %s · usage: /noclip <true|false>" % _onoff(_noclip), 0)
		return
	if args.size() > 1:
		_say("usage: /noclip <true|false>", 2)
		return
	var parsed := _parse_bool(args[0])
	if parsed < 0:
		_say("Expected true or false. You typed: \"%s\"." % args[0], 2)
		return
	if not _require_player():
		return
	var on := parsed == 1
	if on == _noclip:
		_say("noclip is already %s." % _onoff(_noclip), 0)
		return
	if on:
		if _freecam:
			_set_freecam(false)
		if _fly:
			_set_fly(false)
		_set_noclip(true)
		_say("noclip on · WASD move · Space/Shift up/down · /speed (%.1f m/s) · walls, floors and props ignored" % _fly_speed, 1)
	else:
		_set_noclip(false)
		_say("noclip off · world collision and gravity restored.", 1)

func _cmd_unlock(args: PackedStringArray) -> void:
	if args.is_empty():
		_say("camera_unlock is %s · usage: /camera_unlock <true|false>" % _onoff(_unlock), 0)
		return
	if args.size() > 1:
		_say("usage: /camera_unlock <true|false>", 2)
		return
	var parsed := _parse_bool(args[0])
	if parsed < 0:
		_say("Expected true or false. You typed: \"%s\"." % args[0], 2)
		return
	if not _require_player():
		return
	var on := parsed == 1
	if on == _unlock:
		_say("camera_unlock is already %s." % _onoff(_unlock), 0)
		return
	if on:
		if _freecam:
			_set_freecam(false)
		_set_unlock(true)
		_say("camera unlocked · RMB orbit · wheel zoom (%.1f m) · /camera_unlock false restores the fixed rig" % _unlock_distance, 1)
	else:
		_set_unlock(false)
		_say("camera locked · the original fixed third-person rig is back.", 1)

func _cmd_speed(args: PackedStringArray) -> void:
	if args.is_empty():
		var walk := 0.0
		var runner := _player()
		if runner != null:
			walk = float(runner.get("walk_speed"))
		_say("player walk %.1f m/s · freecam %.1f m/s · fly/noclip %.1f m/s · usage: /speed <%.1f-%.1f>" % [
			walk, _freecam_speed, _fly_speed, MIN_SPEED, MAX_SPEED,
		], 0)
		return
	if args.size() > 1:
		_say("usage: /speed <number>", 2)
		return
	if not args[0].is_valid_float():
		_say("Expected a number. You typed: \"%s\"." % args[0], 2)
		return
	var value := args[0].to_float()
	if value < MIN_SPEED or value > MAX_SPEED:
		_say("Speed must be between %.1f and %.1f m/s." % [MIN_SPEED, MAX_SPEED], 2)
		return
	_freecam_speed = value
	_fly_speed = value
	var runner := _player()
	if runner != null:
		runner.set("walk_speed", value)
		runner.set("run_speed", value * 1.5)
	_say("speed set to %.1f m/s for player, freecam and fly/noclip." % value, 1)

func _cmd_help(args: PackedStringArray) -> void:
	if args.is_empty():
		_say("/freecam <true|false>   ghost camera; leaves Indah behind", 1)
		_say("/fly <true|false>   Indah flies; collision stays on", 1)
		_say("/noclip <true|false>   fly through walls, floors and props", 1)
		_say("/camera_unlock <true|false>   RMB orbit, wheel zoom", 1)
		_say("/speed <m/s>   player, freecam and fly/noclip speed", 1)
		_say("/recover   reset transient control/camera/UI/debug state", 1)
		_say("/unstuck   return to the last safe grounded position", 1)
		_say("/restart   reload the current chapter and beat", 1)
		_say("/next   jump to the next beat in this chapter", 1)
		_say("/perf <low|high>   emergency quality / restore previous", 1)
		_say("/fullscreen   toggle fullscreen/windowed mode", 1)
		_say("/help [command]   /clear   clear the console", 1)
		return
	match args[0].to_lower():
		"freecam":
			_say("freecam: detaches the camera from Indah. WASD moves, Space/Shift rise and sink, hold RMB to look; /speed changes speed. /freecam false returns the camera.", 0)
		"fly":
			_say("fly: Indah keeps her body and collision but ignores gravity. WASD moves relative to the camera, Space/Shift rise and sink; /speed changes speed. /camera_unlock true lets you steer.", 0)
		"noclip":
			_say("noclip: Indah ignores world collision and gravity, so she can pass through walls, floors and props. WASD moves relative to the camera, Space/Shift rise and sink; /speed changes speed. /noclip false restores collision.", 0)
		"camera_unlock", "unlock", "camera":
			_say("camera_unlock: replaces the fixed third-person shot with an orbit around Indah. Hold RMB to orbit, wheel to zoom. /camera_unlock false restores the original rig.", 0)
		"speed":
			_say("speed: sets the player, freecam and fly/noclip speed in metres per second (%d-%d)." % [int(MIN_SPEED), int(MAX_SPEED)], 0)
		"recover":
			_say("recover: best-effort reset of controls, camera, pause, dialogue, mouse and debug movement. It does not change chapter, beat, flags or inventory.", 0)
		"unstuck":
			_say("unstuck: teleports to the last grounded position sampled during normal play in this scene/room, then resets velocity and camera.", 0)
		"restart":
			_say("restart: reloads the current chapter at the beginning of the current beat through SceneFlow.begin_chapter.", 0)
		"next":
			_say("next: jumps to the next listed beat in this chapter, applying that beat's existing prerequisites. It stops at the chapter's last beat.", 0)
		"perf":
			_say("perf low: emergency 60% 3D resolution with MSAA/FXAA/TAA off. perf high restores the exact settings captured by perf low.", 0)
		"fullscreen":
			_say("fullscreen: toggles fullscreen/windowed display and keeps the normal Settings preference in sync.", 0)
		_:
			_say("No help for /%s." % args[0], 2)

## Mode state ------------------------------------------------------------

func _set_freecam(on: bool) -> void:
	if on:
		_ensure_debug_camera()
		_fly = false
		_noclip = false
		_unlock = false
		_freecam = true
		_freecam_velocity = Vector3.ZERO
		var rig_camera := _rig_camera()
		if rig_camera != null:
			_debug_camera.global_transform = rig_camera.global_transform
			var forward := -rig_camera.global_basis.z
			_freecam_yaw = atan2(-forward.x, -forward.z)
			_freecam_pitch = asin(clampf(forward.y, -1.0, 1.0))
			_debug_camera.rotation = Vector3(_freecam_pitch, _freecam_yaw, 0.0)
			_debug_camera.fov = 70.0
			_debug_camera.current = true
			_cam_suspended = false
	else:
		var was_active := _freecam
		_freecam = false
		_freecam_velocity = Vector3.ZERO
		if was_active:
			_restore_view_camera()
	_update_physics_freeze()

func _set_fly(on: bool) -> void:
	var was_active := _fly
	_fly = on
	if on:
		if _freecam:
			_set_freecam(false)
		_noclip = false
	if not on and was_active:
		var player := _player()
		if player != null:
			player.velocity = Vector3.ZERO
	_fly_prompt_timer = 0.0
	_update_physics_freeze()

func _set_noclip(on: bool) -> void:
	var was_active := _noclip
	_noclip = on
	if on:
		if _freecam:
			_set_freecam(false)
		_fly = false
	if not on and was_active:
		var player := _player()
		if player != null:
			player.velocity = Vector3.ZERO
	_fly_prompt_timer = 0.0
	_update_physics_freeze()

func _set_unlock(on: bool) -> void:
	if on:
		_ensure_debug_camera()
		_unlock = true
		var rig_camera := _rig_camera()
		var player := _player()
		if rig_camera != null and player != null:
			var player_target := player.global_position + Vector3.UP * FOLLOW_HEIGHT
			var forward := -rig_camera.global_basis.z
			_unlock_yaw = atan2(-forward.x, -forward.z)
			_unlock_pitch = asin(clampf(forward.y, -1.0, 1.0))
			_unlock_distance = clampf(rig_camera.global_position.distance_to(player_target), MIN_ZOOM, MAX_ZOOM)
			# Start on the exact current view ray, then settle onto the player.
			_unlock_target = rig_camera.global_position + forward * _unlock_distance
			_unlock_initialized = true
			_unlock_fov = rig_camera.fov
			_debug_camera.global_transform = rig_camera.global_transform
			_debug_camera.fov = rig_camera.fov
			_debug_camera.current = true
			_cam_suspended = false
		else:
			_unlock_initialized = false
	else:
		var was_active := _unlock
		_unlock = false
		if was_active:
			_restore_view_camera()
	_update_physics_freeze()

func _disable_modes(silent: bool) -> void:
	var was_flight := _fly or _noclip
	_freecam = false
	_fly = false
	_noclip = false
	_unlock = false
	_rmb = false
	_cam_suspended = false
	if _debug_camera != null:
		_debug_camera.current = false
	var player := _player()
	if was_flight and player != null:
		player.velocity = Vector3.ZERO
	_update_physics_freeze()
	_restore_view_camera()
	if not silent:
		_say("All debug movement modes returned to normal.", 0)

func _restore_view_camera() -> void:
	_cam_suspended = false
	if _debug_camera != null:
		_debug_camera.current = false
	if _freecam or _unlock:
		return
	var rig := _rig()
	var camera := _rig_camera()
	if camera != null:
		camera.current = true
	if _cutscene_active():
		return
	if rig != null and rig.has_method("reset"):
		rig.call("reset")

func _ensure_debug_camera() -> void:
	if _debug_camera != null and is_instance_valid(_debug_camera):
		return
	_debug_camera = Camera3D.new()
	_debug_camera.name = "DebugCamera"
	_debug_camera.near = 0.05
	_debug_camera.far = 500.0
	_debug_camera.fov = 70.0
	_debug_camera.current = false
	add_child(_debug_camera)

func _zoom_camera(up: bool) -> void:
	if not _unlock:
		return
	var factor := 1.12 if up else 1.0 / 1.12
	_unlock_distance = clampf(_unlock_distance * factor, MIN_ZOOM, MAX_ZOOM)

## Shared lookups ---------------------------------------------------------

func _player() -> CharacterBody3D:
	if _player_ref != null and is_instance_valid(_player_ref) and _player_ref.is_inside_tree():
		return _player_ref
	if _player_ref != null:
		_physics_held = false
		_physics_was_on = false
	_player_ref = get_tree().get_first_node_in_group(PLAYER_GROUP) as CharacterBody3D
	return _player_ref

func _rig() -> Node3D:
	var player := _player()
	if player == null:
		return null
	return player.get_node_or_null(CAMERA_RIG_NAME) as Node3D

func _rig_camera() -> Camera3D:
	var rig := _rig()
	if rig == null:
		return null
	return rig.get_node_or_null(CAMERA_NAME) as Camera3D

func _active_camera() -> Camera3D:
	if (_freecam or _unlock) and _debug_camera != null and is_instance_valid(_debug_camera):
		return _debug_camera
	return _rig_camera()

func _cutscene_active() -> bool:
	var director := get_node_or_null("/root/CutsceneDirector")
	return director != null and bool(director.call("is_active"))

func _dialogue_open() -> bool:
	var dialogue := get_node_or_null("/root/DialogueManager")
	return dialogue != null and bool(dialogue.get("dialogue_open"))

func _console_open() -> bool:
	return _console != null and bool(_console.call("is_open"))

func _require_player() -> bool:
	if _player() == null:
		_say("No player in the current scene.", 2)
		return false
	return true

func _parse_bool(text: String) -> int:
	match text.to_lower():
		"true", "1", "on", "yes":
			return 1
		"false", "0", "off", "no":
			return 0
	return -1

func _say(text: String, kind: int = 0) -> void:
	if _console != null:
		_console.call("write_line", text, kind)
