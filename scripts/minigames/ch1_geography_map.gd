class_name Ch1GeographyMap
extends MinigameBase

## Grade 12 Geography: rural-urban spatial interaction. Inspect the three map
## pins, then answer one question to earn the Spatial Note.

class MapSketch extends Control:
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#FBF4E4"))
		draw_rect(Rect2(Vector2.ZERO, size), Color("#E7D9BE"), false, 2.0)
		var terrace := Color("#BFD3A8")
		for i in range(9):
			draw_line(Vector2(40, 60 + i * 22), Vector2(240, 40 + i * 22), terrace, 6.0)
		draw_rect(Rect2(60, 214, 180, 40), Color("#DCE6C8"))
		draw_rect(Rect2(70, 218, 44, 30), Color("#C9A27A"))
		draw_rect(Rect2(124, 218, 44, 30), Color("#C9A27A"))
		draw_line(Vector2(150, 196), Vector2(430, 176), Color("#CDBB97"), 20.0)
		draw_line(Vector2(430, 176), Vector2(742, 148), Color("#CDBB97"), 20.0)
		draw_line(Vector2(430, 176), Vector2(742, 148), Color("#E2D2B4"), 3.0)
		var block := Color("#CBD7E4")
		for i in range(6):
			for j in range(2):
				draw_rect(Rect2(660 + i * 26, 92 + j * 34, 20, 26), block)
		draw_line(Vector2(0, 268), Vector2(880, 268), Color("#B9C7D6"), 2.0)
		draw_string(ThemeDB.fallback_font, Vector2(300, 250), "14 km", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#8A7A62"))
		draw_string(ThemeDB.fallback_font, Vector2(672, 232), "Kota", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#5B4636"))
		draw_string(ThemeDB.fallback_font, Vector2(60, 40), "Desa Suka Maju", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#5B4636"))

const PINS := [
	{"id": "edge", "pos": Vector2(150, 196), "text": "Village Edge",
		"body": "Desa Suka Maju sits on the western edge of the region: rice terraces, a small market and one paved lane. The nearest repair shop, library and fibre cabinet are 14 km east."},
	{"id": "corridor", "pos": Vector2(430, 176), "text": "Jalan Melati Corridor",
		"body": "Jalan Melati is the only corridor linking village to city. Buses, motorbikes and delivery vans share one lane, so travel time and data costs both feel much longer than the distance suggests."},
	{"id": "hub", "pos": Vector2(742, 148), "text": "City Hub",
		"body": "Kota concentrates the fibre hub, electronics retail, the hospital and the university. It buys farm produce from the villages and sells back devices and connectivity, so each side depends on the other."},
]

const QUESTION := "Which sentence best explains the rural-urban link in this region?"
const CHOICES := [
	{"text": "The village supplies food and labour while the city supplies services, devices and digital infrastructure.", "ok": true},
	{"text": "The city grows all of the rice and the village builds the fibre network.", "ok": false},
	{"text": "The two areas are independent, so distance never matters.", "ok": false},
]

var _seen := {}
var _detail: Label
var _progress: Label
var _question_box: VBoxContainer
var _feedback: Label

func _build() -> void:
	closable = false
	header("Geography - Rural and Urban Space", "Study the map, inspect all three pins, then answer the check question.")
	var sketch := MapSketch.new()
	sketch.custom_minimum_size = Vector2(880, 280)
	content.add_child(sketch)
	for pin in PINS:
		var spot: Vector2 = pin["pos"]
		var button := CreamUI.button("", 16, 0)
		button.text = "?"
		button.position = spot
		button.size = Vector2(34, 34)
		button.tooltip_text = String(pin["text"])
		button.add_theme_stylebox_override("normal", CreamUI.style(CreamUI.ACCENT, CreamUI.ACCENT, 17, 0))
		button.add_theme_color_override("font_color", CreamUI.BG_LIGHT)
		button.add_theme_color_override("font_hover_color", CreamUI.BG_LIGHT)
		var pin_id := String(pin["id"])
		button.pressed.connect(func() -> void: _inspect(pin_id))
		sketch.add_child(button)
	var row := CreamUI.hbox(10)
	content.add_child(row)
	_detail = CreamUI.label("Click a pin on the map to read what happens there.", 19, CreamUI.TEXT, true)
	_detail.custom_minimum_size = Vector2(690, 78)
	row.add_child(_detail)
	_progress = CreamUI.label("Pins inspected 0 / 3", 19, CreamUI.NAVY)
	_progress.custom_minimum_size = Vector2(180, 0)
	_progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(_progress)
	_question_box = CreamUI.vbox(8)
	_question_box.visible = false
	content.add_child(_question_box)
	_feedback = CreamUI.label("", 19, CreamUI.ALERT, true)
	_feedback.custom_minimum_size = Vector2(880, 0)
	content.add_child(_feedback)
	var done := add_continue("Add Spatial Note")
	done.disabled = true
	done.name = "ContinueButton"

func _autoplay() -> void:
	await get_tree().create_timer(0.05).timeout
	for pin in PINS:
		_inspect(String(pin["id"]))
	_answer(true, null)

func _inspect(pin_id: String) -> void:
	for pin in PINS:
		if String(pin["id"]) != pin_id:
			continue
		_detail.text = String(pin["text"]) + " - " + String(pin["body"])
	_seen[pin_id] = true
	_progress.text = "Pins inspected %d / 3" % _seen.size()
	if _seen.size() >= 3 and not _question_box.visible:
		_show_question()

func _show_question() -> void:
	_question_box.visible = true
	_question_box.add_child(CreamUI.label(QUESTION, 21, CreamUI.TEXT, true))
	for choice in CHOICES:
		var ok := bool(choice["ok"])
		var button := CreamUI.button(String(choice["text"]), 19, 860)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(func() -> void: _answer(ok, button))
		_question_box.add_child(button)

func _answer(ok: bool, button: Button) -> void:
	if ok:
		_feedback.add_theme_color_override("font_color", CreamUI.NAVY)
		_feedback.text = "Correct. Dependence runs both ways: food and labour travel east, services and connectivity travel west. Spatial Note added to your notebook."
		for child in _question_box.get_children():
			if child is Button:
				(child as Button).disabled = true
		var done := footer.get_node_or_null("ContinueButton") as Button
		if done:
			done.disabled = false
			done.grab_focus()
		if GameState.test_mode:
			_test_close(0)
		GameState.set_flag("ch1_spatial_note", true)
	else:
		_feedback.text = "Not quite. Think about what the village can produce and what only the city can provide."
		if button != null:
			button.add_theme_stylebox_override("normal", CreamUI.style(CreamUI.ALERT, CreamUI.ALERT, 16, 12))
			button.add_theme_color_override("font_color", CreamUI.BG_LIGHT)
