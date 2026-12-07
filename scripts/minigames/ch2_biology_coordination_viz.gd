class_name Ch2BiologyCoordinationViz
extends MinigameBase

## The biology coordination panel from the Chapter 2 design: receptor,
## nervous processing, endocrine response, then one matching check.

const STEPS := [
	{
		"tab": "1  Sensory reception",
		"title": "Sensory reception",
		"body": "The screen is the stimulus: bright light from the group chat, a notification tone, and the tightness in Indah's shoulders. Photoreceptors in her eyes and hair cells in her ears convert light and sound into nerve impulses.",
		"signal": "Receptors (eyes, ears, skin)  ->  sensory neurons",
	},
	{
		"tab": "2  Central processing",
		"title": "Central processing",
		"body": "The impulses travel up the spinal cord to the brain. The amygdala flags the words as a threat before the thinking cortex has finished reading them. The hypothalamus then acts as the control centre that links the nervous system to the endocrine system.",
		"signal": "Sensory neurons  ->  spinal cord  ->  brain (amygdala, hypothalamus)",
	},
	{
		"tab": "3  Endocrine response",
		"title": "Endocrine response",
		"body": "The hypothalamus signals the adrenal glands. The adrenal medulla releases adrenaline within seconds: faster heart rate, quicker breathing, tense muscles. The adrenal cortex releases cortisol more slowly, keeping blood sugar high and sleep light for hours afterwards.",
		"signal": "Hypothalamus  ->  adrenal glands  ->  adrenaline (fast) + cortisol (slow)",
	},
]

const OPTIONS := [
	"Sensory receptors -> brain -> endocrine glands -> adrenaline and cortisol",
	"Endocrine glands -> brain -> sensory receptors -> adrenaline",
	"Sensory receptors -> muscles -> spinal cord -> cortisol",
]

var _step := 0
var _tabs: Array[Button] = []
var _body_title: Label
var _body_text: Label
var _signal: Label
var _feedback: Label
var _done := false

func _build() -> void:
	min_skip_seconds = 5.0
	header("How Your Body Reacts to Digital Stress", "Biology - coordination between the nervous system and the endocrine system")
	var tabs := CreamUI.hbox(8)
	content.add_child(tabs)
	for i in STEPS.size():
		var button := CreamUI.button(String(STEPS[i]["tab"]), 20, 0)
		button.custom_minimum_size = Vector2(268, 0)
		button.pressed.connect(_show_step.bind(i))
		tabs.add_child(button)
		_tabs.append(button)
	var panel := CreamUI.card(18, 18, CreamUI.BG)
	panel.custom_minimum_size = Vector2(880, 190)
	content.add_child(panel)
	var column := CreamUI.vbox(8)
	panel.add_child(column)
	_body_title = CreamUI.title("", 26, CreamUI.TEXT)
	column.add_child(_body_title)
	_body_text = CreamUI.label("", 21, CreamUI.TEXT_SOFT, true)
	_body_text.custom_minimum_size = Vector2(840, 96)
	column.add_child(_body_text)
	_signal = CreamUI.label("", 19, CreamUI.ACCENT, true)
	column.add_child(_signal)
	content.add_child(CreamUI.spacer(4))
	var check := CreamUI.card(16, 16, CreamUI.BG)
	content.add_child(check)
	var check_column := CreamUI.vbox(6)
	check.add_child(check_column)
	check_column.add_child(CreamUI.label("Matching check: which sequence matches how the body answers digital stress?", 21, CreamUI.TEXT, true))
	for i in OPTIONS.size():
		var option := CreamUI.button(String(OPTIONS[i]), 19, 0)
		option.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		option.custom_minimum_size = Vector2(850, 0)
		option.alignment = HORIZONTAL_ALIGNMENT_LEFT
		option.pressed.connect(_answer.bind(i))
		check_column.add_child(option)
	_feedback = CreamUI.label("", 20, CreamUI.TEXT_SOFT, true)
	_feedback.custom_minimum_size = Vector2(850, 0)
	check_column.add_child(_feedback)
	var close_button := add_button("Close the panel", _on_close, true)
	close_button.disabled = true
	_show_step(0)

func _show_step(index: int) -> void:
	_step = clampi(index, 0, STEPS.size() - 1)
	var step: Dictionary = STEPS[_step]
	_body_title.text = String(step["title"])
	_body_text.text = String(step["body"])
	_signal.text = String(step["signal"])
	for i in _tabs.size():
		var active := i == _step
		_tabs[i].add_theme_stylebox_override("normal", CreamUI.style(CreamUI.ACCENT if active else CreamUI.BG_LIGHT, CreamUI.ACCENT if active else CreamUI.BORDER, 14, 12))
		_tabs[i].add_theme_color_override("font_color", CreamUI.BG_LIGHT if active else CreamUI.TEXT)
		_tabs[i].add_theme_color_override("font_hover_color", CreamUI.BG_LIGHT if active else CreamUI.TEXT)

func _answer(index: int) -> void:
	if _done:
		return
	if index == 0:
		_done = true
		_feedback.text = "Correct. The body receives, the brain decides, and the endocrine glands release adrenaline and cortisol."
		_feedback.add_theme_color_override("font_color", CreamUI.ACCENT)
		var buttons := footer.get_children()
		if not buttons.is_empty() and buttons[0] is Button:
			(buttons[0] as Button).disabled = false
		print("CH2 BIOLOGY CORRECT 1")
	else:
		_feedback.text = "Look again: the body receives first, decides second, and releases hormones last."
		_feedback.add_theme_color_override("font_color", CreamUI.ALERT)
		print("CH2 BIOLOGY CORRECT 0")

func _on_close() -> void:
	close(1 if _done else 0)

func _autoplay() -> void:
	await get_tree().process_frame
	for i in STEPS.size():
		_show_step(i)
		await get_tree().process_frame
	_answer(0)
	await get_tree().process_frame
	_test_close(1)
