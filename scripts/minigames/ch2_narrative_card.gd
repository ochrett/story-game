class_name Ch2NarrativeCard
extends MinigameBase

## The mediation beat also names its own structure: the Chapter 2 report
## asks for an English recount card (Orientation, Complication, Resolution).

const PARTS := [
	{
		"tab": "Orientation",
		"title": "Orientation",
		"body": "Where and when: SMAN 1 Suka Maju, Class X-4, the week the semester exam moved to laptops. Indah Pradipta's parents worked extra shifts to buy her a second-hand machine.",
	},
	{
		"tab": "Complication",
		"title": "Complication",
		"body": "Then a photo of that laptop was posted in the Class X-4 group chat with a mocking caption. Jealousy turned into online mockery, the whole class felt the pressure, and Indah's body carried the stress before her mind could answer it.",
	},
	{
		"tab": "Resolution",
		"title": "Resolution",
		"body": "Indah documented the messages instead of replying, reported them to Bu Sari, and sat in a mediation with Bu Ratna, Dimas and Rizki. The messages were deleted, the group chat was moderated, and the students understood what their words had spread.",
	},
]

const OPTIONS := ["Orientation", "Complication", "Resolution"]

var _step := 0
var _body_title: Label
var _body_text: Label
var _feedback: Label
var _part_buttons: Array[Button] = []
var _close_button: Button
var _done := false

func _build() -> void:
	closable = false
	header("The Story of the Week", "English - recount text structure in the mediation session")
	var tabs := CreamUI.hbox(10)
	content.add_child(tabs)
	for i in PARTS.size():
		var button := CreamUI.button(String(PARTS[i]["tab"]), 21, 0)
		button.custom_minimum_size = Vector2(280, 0)
		button.pressed.connect(_show_step.bind(i))
		tabs.add_child(button)
		_part_buttons.append(button)
	var panel := CreamUI.card(18, 18, CreamUI.BG)
	panel.custom_minimum_size = Vector2(880, 170)
	content.add_child(panel)
	var column := CreamUI.vbox(8)
	panel.add_child(column)
	_body_title = CreamUI.title("", 25, CreamUI.TEXT)
	column.add_child(_body_title)
	_body_text = CreamUI.label("", 21, CreamUI.TEXT_SOFT, true)
	_body_text.custom_minimum_size = Vector2(840, 100)
	column.add_child(_body_text)
	content.add_child(CreamUI.label("Check: which part names the cause of the conflict?", 20, CreamUI.TEXT, true))
	var option_row := CreamUI.hbox(10)
	content.add_child(option_row)
	for i in OPTIONS.size():
		var option := CreamUI.button(String(OPTIONS[i]), 20, 0)
		option.custom_minimum_size = Vector2(280, 0)
		option.pressed.connect(_answer.bind(i))
		option_row.add_child(option)
	_feedback = CreamUI.label("", 19, CreamUI.TEXT_SOFT, true)
	_feedback.custom_minimum_size = Vector2(880, 0)
	content.add_child(_feedback)
	_close_button = add_button("Close the card", _on_close, true)
	_close_button.disabled = true
	_show_step(0)

func _show_step(index: int) -> void:
	_step = clampi(index, 0, PARTS.size() - 1)
	var part: Dictionary = PARTS[_step]
	_body_title.text = String(part["title"])
	_body_text.text = String(part["body"])
	for i in _part_buttons.size():
		var active := i == _step
		_part_buttons[i].add_theme_stylebox_override("normal", CreamUI.style(CreamUI.ACCENT if active else CreamUI.BG_LIGHT, CreamUI.ACCENT if active else CreamUI.BORDER, 14, 12))
		_part_buttons[i].add_theme_color_override("font_color", CreamUI.BG_LIGHT if active else CreamUI.TEXT)
		_part_buttons[i].add_theme_color_override("font_hover_color", CreamUI.BG_LIGHT if active else CreamUI.TEXT)

func _answer(index: int) -> void:
	if _done:
		return
	if index == 1:
		_done = true
		_feedback.text = "Correct. The complication breaks the ordinary situation - here, the mocking post in the group chat."
		_feedback.add_theme_color_override("font_color", CreamUI.ACCENT)
		_close_button.disabled = false
		print("CH2 RECOUNT CORRECT 1")
	else:
		_feedback.text = "Orientation sets the scene and Resolution closes it. Which part introduces the problem?"
		_feedback.add_theme_color_override("font_color", CreamUI.ALERT)
		print("CH2 RECOUNT CORRECT 0")

func _on_close() -> void:
	close(1 if _done else 0)

func _autoplay() -> void:
	await get_tree().process_frame
	for i in PARTS.size():
		_show_step(i)
		await get_tree().process_frame
	_answer(1)
	await get_tree().process_frame
	_test_close(1)
