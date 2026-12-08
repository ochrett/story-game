class_name Ch1LaptopInspector
extends MinigameBase

## Informatics + Grade 12 Mathematics: read the drive report, then use the
## discharge model R(p) = E / (a + b p^2) to pick a power mode that survives
## a 90 minute digital exam while staying fast enough for the exam app.

const E_WH := 24.0
const A_DRAW := 5.0
const B_DRAW := 34.0
const REQUIRED_PERFORMANCE := 0.55
const EXAM_MINUTES := 90.0

const MODES := [
	{"name": "Turbo", "p": 1.00},
	{"name": "Balanced", "p": 0.75},
	{"name": "Eco", "p": 0.55},
	{"name": "Power Saver", "p": 0.30},
]

class BatteryGraph extends Control:
	var selected := 2
	func runtime(p: float) -> float:
		return 60.0 * 24.0 / (5.0 + 34.0 * p * p)
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#FFFDF3"))
		draw_rect(Rect2(Vector2.ZERO, size), Color("#E7D9BE"), false, 2.0)
		var pad := Vector2(46, 18)
		var plot := Rect2(pad, size - pad * 2.0)
		for i in range(5):
			var y := plot.position.y + plot.size.y * float(i) / 4.0
			draw_line(Vector2(plot.position.x, y), Vector2(plot.end.x, y), Color("#EFE4CC"), 1.0)
		var prev := Vector2.ZERO
		for i in range(81):
			var frac := float(i) / 80.0
			var value := runtime(frac)
			var point := Vector2(plot.position.x + plot.size.x * frac, plot.end.y - plot.size.y * clampf(value / 200.0, 0.0, 1.0))
			if i > 0:
				draw_line(prev, point, Color("#5B7B8C"), 3.0)
			prev = point
		var limit_x := plot.position.x + plot.size.x * 0.55
		draw_line(Vector2(limit_x, plot.position.y), Vector2(limit_x, plot.end.y), Color("#C98B6B"), 2.0)
		var exam_y := plot.end.y - plot.size.y * (90.0 / 200.0)
		draw_line(Vector2(plot.position.x, exam_y), Vector2(plot.end.x, exam_y), Color("#C9A84C"), 2.0)
		draw_string(ThemeDB.fallback_font, Vector2(limit_x + 6, plot.position.y + 18), "exam minimum 55%", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#A9714F"))
		draw_string(ThemeDB.fallback_font, Vector2(plot.position.x + 6, exam_y - 6), "90 min exam", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#9C8340"))
		var mode_values := [1.0, 0.75, 0.55, 0.30]
		for index in range(mode_values.size()):
			var p_value: float = mode_values[index]
			var point := Vector2(plot.position.x + plot.size.x * p_value, plot.end.y - plot.size.y * clampf(runtime(p_value) / 200.0, 0.0, 1.0))
			var colour := Color("#5B4636") if index == selected else Color("#B6A88E")
			draw_circle(point, 7.0 if index == selected else 5.0, colour)
		draw_string(ThemeDB.fallback_font, Vector2(plot.position.x, plot.end.y + 32), "CPU performance 0%", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#8A7A62"))
		draw_string(ThemeDB.fallback_font, Vector2(plot.end.x - 130, plot.end.y + 32), "100%", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#8A7A62"))
		draw_string(ThemeDB.fallback_font, Vector2(4, 14), "min", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#8A7A62"))

var _storage_page: VBoxContainer
var _battery_page: VBoxContainer
var _graph: BatteryGraph
var _mode_note: Label
var _storage_status: Label
var _selected := 2
var _scanned := false
var _applied := false

func _build() -> void:
	closable = false
	header("Diagnosing the Used Laptop", "Informatics: compare storage. Mathematics: choose the power mode that keeps the exam running.")
	var tabs := CreamUI.hbox(10)
	content.add_child(tabs)
	var storage_tab := CreamUI.button("Storage", 20, 180)
	storage_tab.pressed.connect(func() -> void: _show_page(0))
	tabs.add_child(storage_tab)
	var battery_tab := CreamUI.button("Battery and Maths", 20, 240)
	battery_tab.pressed.connect(func() -> void: _show_page(1))
	tabs.add_child(battery_tab)
	_storage_page = CreamUI.vbox(8)
	content.add_child(_storage_page)
	_battery_page = CreamUI.vbox(8)
	content.add_child(_battery_page)
	_build_storage()
	_build_battery()
	add_button("Run drive test", _scan_drives, false)
	add_button("Apply mode", _apply_mode, false)
	var done := add_continue("Close diagnosis")
	done.disabled = true
	done.name = "ContinueButton"
	_show_page(0)

func _build_storage() -> void:
	_storage_page.add_child(CreamUI.label("Drive report  -  vintage 2013 laptop", 22, CreamUI.NAVY))
	_storage_page.add_child(_drive_row("SSD", "64 GB", "Healthy - active boot drive", CreamUI.NAVY))
	_storage_page.add_child(_drive_row("HDD", "500 GB", "Read error - not detected", CreamUI.ALERT))
	_storage_status = CreamUI.label("Storage: 41 GB free on the SSD. The 500 GB mechanical drive does not answer the controller.", 19, CreamUI.TEXT, true)
	_storage_status.custom_minimum_size = Vector2(860, 40)
	_storage_page.add_child(_storage_status)

func _drive_row(device: String, size: String, state: String, colour: Color) -> PanelContainer:
	var row := PanelContainer.new()
	row.add_theme_stylebox_override("panel", CreamUI.style(CreamUI.BG_LIGHT, CreamUI.BORDER, 14, 12))
	var line := CreamUI.hbox(12)
	row.add_child(line)
	line.add_child(CreamUI.label(device, 22, CreamUI.TEXT))
	line.add_child(CreamUI.label(size, 20, CreamUI.TEXT_SOFT))
	line.add_child(CreamUI.label(state, 20, colour))
	return row

func _build_battery() -> void:
	_battery_page.add_child(CreamUI.label("Battery health 48%  -  usable charge 24.0 Wh. Drain model  dR/dp < 0: slower CPU means longer runtime.", 19, CreamUI.TEXT, true))
	_graph = BatteryGraph.new()
	_graph.custom_minimum_size = Vector2(880, 240)
	_battery_page.add_child(_graph)
	var row := CreamUI.hbox(8)
	_battery_page.add_child(row)
	for index in range(MODES.size()):
		var mode: Dictionary = MODES[index]
		var p_value: float = mode["p"]
		var minutes := 60.0 * E_WH / (A_DRAW + B_DRAW * p_value * p_value)
		var button := CreamUI.button("%s  %d%%  %.0f min" % [String(mode["name"]), int(round(p_value * 100.0)), minutes], 18, 208)
		var captured := index
		button.pressed.connect(func() -> void: _select_mode(captured))
		row.add_child(button)
	_mode_note = CreamUI.label("", 19, CreamUI.TEXT, true)
	_mode_note.custom_minimum_size = Vector2(860, 44)
	_battery_page.add_child(_mode_note)
	_select_mode(2)

func _autoplay() -> void:
	await get_tree().create_timer(0.05).timeout
	_scan_drives()
	_select_mode(2)
	_apply_mode()
	if is_instance_valid(self):
		_test_close(0)

func _show_page(index: int) -> void:
	_storage_page.visible = index == 0
	_battery_page.visible = index == 1

func _scan_drives() -> void:
	AudioManager.play_sfx("sfx_hdd_click.wav", -4.0)
	_storage_status.text = "Drive test complete. The SSD answers instantly. Inside the HDD the platters click and stall: the read head never reaches the data, so the 500 GB drive is unusable. Only the small SSD still works."
	_scanned = true

func _select_mode(index: int) -> void:
	_selected = index
	if _graph:
		_graph.selected = index
		_graph.queue_redraw()
	var mode: Dictionary = MODES[index]
	var p_value: float = mode["p"]
	var hours := E_WH / (A_DRAW + B_DRAW * p_value * p_value)
	var slope := -2.0 * B_DRAW * E_WH * p_value / pow(A_DRAW + B_DRAW * p_value * p_value, 2.0)
	_mode_note.text = "%s at %d%% performance: draw %.1f W, runtime %.0f min.  dR/dp at this point = %.0f min per unit of performance." % [String(mode["name"]), int(round(p_value * 100.0)), A_DRAW + B_DRAW * p_value * p_value, hours * 60.0, slope * 60.0]

func _apply_mode() -> void:
	var mode: Dictionary = MODES[_selected]
	var p_value: float = mode["p"]
	var minutes := 60.0 * E_WH / (A_DRAW + B_DRAW * p_value * p_value)
	if minutes < EXAM_MINUTES:
		_mode_note.text = "Too risky: at %d%% performance the battery lasts about %.0f minutes, and the exam runs for 90." % [int(round(p_value * 100.0)), minutes]
		AudioManager.play_sfx("sfx_ui_blip.wav", -6.0)
		return
	if p_value < REQUIRED_PERFORMANCE:
		_mode_note.text = "Long runtime, but the exam application needs at least 55% performance. At %d%% the typing and the test timer stutter." % int(round(p_value * 100.0))
		AudioManager.play_sfx("sfx_ui_blip.wav", -6.0)
		return
	_applied = true
	_mode_note.text = "Eco mode applied: 55 percent performance is exactly what the exam app asks for, and the battery now lasts about %.0f minutes - enough for the 90 minute test with a margin." % minutes
	AudioManager.play_sfx("sfx_ui_confirm.wav", -4.0)
	GameState.set_flag("ch1_power_mode", true)
	var done := footer.get_node_or_null("ContinueButton") as Button
	if done:
		done.disabled = false
		done.grab_focus()
