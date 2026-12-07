class_name Ch1Exam
extends MinigameBase

## The digital exam: three short questions, an exam clock, and two Wi-Fi drops
## that the player reconnects calmly.
const QUESTIONS := [
	{"q": "Which storage device keeps its data with no moving parts?",
		"choices": ["SSD", "HDD", "Floppy disk"], "answer": 0},
	{"q": "A laptop battery loses 3 percent every 10 minutes. How much charge is lost in one hour?",
		"choices": ["9 percent", "18 percent", "30 percent"], "answer": 1},
	{"q": "Why does the older Wi-Fi adapter drop the signal first?",
		"choices": ["It supports older, weaker wireless standards", "It has too much memory", "It is plugged into the wall"], "answer": 0},
]

var _question_index := 0
var _correct := 0
var _minutes := 0.0
var _clock: Label
var _counter: Label
var _question_label: Label
var _choice_box: VBoxContainer
var _drop_panel: PanelContainer
var _reconnect: Button
var _exit_button: Button
var _waiting := false
var _exam_done := false

func _build() -> void:
	closable = false
	header("Digital Exam - Class X-4", "You may begin. Breathe, read each question twice, and reconnect calmly if the signal drops.")
	var top := CreamUI.hbox(16)
	content.add_child(top)
	_counter = CreamUI.label("", 20, CreamUI.ACCENT)
	top.add_child(_counter)
	_clock = CreamUI.label("00:00", 20, CreamUI.NAVY)
	_clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_clock.custom_minimum_size = Vector2(760, 0)
	top.add_child(_clock)
	_question_label = CreamUI.label("", 22, CreamUI.TEXT, true)
	_question_label.custom_minimum_size = Vector2(880, 64)
	content.add_child(_question_label)
	_choice_box = CreamUI.vbox(8)
	content.add_child(_choice_box)
	_drop_panel = PanelContainer.new()
	_drop_panel.add_theme_stylebox_override("panel", CreamUI.style(CreamUI.BG_LIGHT, CreamUI.ALERT, 16, 14))
	_drop_panel.visible = false
	var drop_col := CreamUI.vbox(6)
	_drop_panel.add_child(drop_col)
	drop_col.add_child(CreamUI.label("Wi-Fi Disconnected - the older adapter lost the signal.", 21, CreamUI.ALERT, true))
	_reconnect = CreamUI.button("Reconnect", 20, 240)
	_reconnect.pressed.connect(_reconnect_pressed)
	drop_col.add_child(_reconnect)
	content.add_child(_drop_panel)
	_show_question()

func _autoplay() -> void:
	await get_tree().create_timer(0.05).timeout
	while _question_index < QUESTIONS.size():
		var entry: Dictionary = QUESTIONS[_question_index]
		_answer(int(entry["answer"]), null)
		if _waiting:
			await get_tree().create_timer(0.05).timeout
			await _reconnect_pressed()
			await get_tree().create_timer(0.05).timeout
	if is_instance_valid(self):
		_test_close(_correct)

func _process(delta: float) -> void:
	_minutes += delta / 60.0
	if _clock and not _exam_done:
		_clock.text = "exam clock %02d:%02d" % [int(_minutes), int(fmod(_minutes, 1.0) * 60.0)]

func _show_question() -> void:
	if _question_index >= QUESTIONS.size():
		_finish_exam()
		return
	var entry: Dictionary = QUESTIONS[_question_index]
	_counter.text = "Question %d of %d" % [_question_index + 1, QUESTIONS.size()]
	_question_label.text = String(entry["q"])
	for child in _choice_box.get_children():
		child.queue_free()
	var choices: Array = entry["choices"]
	for i in range(choices.size()):
		var button := CreamUI.button(String(choices[i]), 20, 860)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var captured := i
		button.pressed.connect(func() -> void: _answer(captured, button))
		_choice_box.add_child(button)

## The final question used to call a test-only close, so a normal run had no
## way out: the card stayed up with no hand-in button, no Escape and no pause.
func _finish_exam() -> void:
	if _exam_done:
		return
	_exam_done = true
	_waiting = false
	if _drop_panel:
		_drop_panel.visible = false
	_counter.text = "Exam complete"
	_question_label.text = "Your answers are recorded. Score: %d of %d." % [_correct, QUESTIONS.size()]
	for child in _choice_box.get_children():
		child.queue_free()
	_exit_button = add_button("Hand in and leave", func() -> void: close(_correct), true)
	_exit_button.grab_focus()

func _answer(index: int, _button: Button) -> void:
	if _waiting:
		return
	var entry: Dictionary = QUESTIONS[_question_index]
	if index == int(entry["answer"]):
		_correct += 1
		AudioManager.play_sfx("sfx_ui_confirm.wav", -6.0)
	else:
		AudioManager.play_sfx("sfx_ui_blip.wav", -6.0)
	for child in _choice_box.get_children():
		if child is Button:
			(child as Button).disabled = true
	if _question_index < 2:
		_trigger_drop()
	else:
		_question_index += 1
		_show_question()

func _trigger_drop() -> void:
	_waiting = true
	_drop_panel.visible = true
	AudioManager.play_sfx("sfx_notification.wav", -4.0)
	_reconnect.grab_focus()

func _reconnect_pressed() -> void:
	_reconnect.disabled = true
	_reconnect.text = "Reconnecting..."
	await get_tree().create_timer(1.5).timeout
	if not is_instance_valid(self):
		return
	_reconnect.disabled = false
	_reconnect.text = "Reconnect"
	_drop_panel.visible = false
	_waiting = false
	AudioManager.play_sfx("sfx_ui_confirm.wav", -8.0)
	_question_index += 1
	_show_question()
