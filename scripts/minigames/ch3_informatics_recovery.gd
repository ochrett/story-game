class_name Ch3InformaticsRecovery
extends MinigameBase

## Informatics recovery: sixteen number-system challenges with the retry and
## step-back rule, IPO ordering with notebook logging, then the reboot and the
## sticky-note password.

const PROMPTS := 16

var _index := 0
var _streak := 0
var _stage := 0
var _done := false
var _log_entries := 0
var _ipo_order: Array = []
var _challenges: Array = []
var _prompt: Label
var _progress: Label
var _options: Array = []
var _correct_index := 0
var _feedback: Label
var _log_text: Label
var _ipo_row: HBoxContainer
var _boot_box: VBoxContainer
var _password: OptionButton
var _notebook: Node3D

func _init() -> void:
	card_anchor = "center"
	shade_alpha = 0.26

func attach_notebook(node: Node3D) -> void:
	_notebook = node

func _build() -> void:
	header("Manual recovery", "POST and UEFI passed, then the system stopped. Clear sixteen conversions, order the pipeline, and reboot.")
	_build_challenges()
	_progress = CreamUI.label("", 20, CreamUI.TEXT)
	content.add_child(_progress)
	_prompt = CreamUI.label("", 24, CreamUI.TEXT, true)
	_prompt.custom_minimum_size = Vector2(860, 0)
	content.add_child(_prompt)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	content.add_child(grid)
	for i in range(4):
		var button := CreamUI.button("", 20, 400)
		button.pressed.connect(_answer.bind(i))
		grid.add_child(button)
		_options.append(button)
	_feedback = CreamUI.label("", 19, CreamUI.TEXT_SOFT, true)
	content.add_child(_feedback)
	_ipo_row = CreamUI.hbox(10)
	content.add_child(_ipo_row)
	_ipo_row.add_child(CreamUI.label("Pipeline: ", 19, CreamUI.TEXT))
	for part in ["Input", "Process", "Output"]:
		var button := CreamUI.button(String(part), 19, 170)
		button.pressed.connect(_ipo_pick.bind(String(part)))
		_ipo_row.add_child(button)
	_boot_box = CreamUI.vbox(8)
	content.add_child(_boot_box)
	_boot_box.add_child(CreamUI.label("Sticky note: RUANG10", 19, CreamUI.ACCENT))
	_password = CreamUI.option_button(260)
	_password.add_item("Choose a password")
	for candidate in ["RUANG10", "SUKAMAJU10", "INDONESIA10"]:
		_password.add_item(String(candidate))
	_boot_box.add_child(_password)
	var enter := CreamUI.button("Enter password", 20, 240)
	enter.pressed.connect(_enter_password)
	_boot_box.add_child(enter)
	_log_text = CreamUI.label("", 16, CreamUI.TEXT_SOFT, true)
	_log_text.custom_minimum_size = Vector2(860, 50)
	content.add_child(_log_text)
	_show_prompt()

func _build_challenges() -> void:
	var specs := [
		[146, 2, 10], [157, 10, 2], [47, 16, 2], [60, 16, 10],
		[255, 10, 16], [11, -1, -1], [13, -2, -1], [255, 2, 10],
		[167, 10, 16], [92, 10, 2], [41, 16, 2], [109, 2, 16],
		[9, -1, -1], [39, -2, -1], [64, 10, 16], [255, 16, 10],
	]
	for spec in specs:
		var value := int(spec[0])
		var from_base := int(spec[1])
		var to_base := int(spec[2])
		var prompt := ""
		var answer := ""
		if from_base == -1:
			var addend := 6 if value == 11 else 9
			prompt = "Binary %s + %s = ?" % [_to_base(value, 2), _to_base(addend, 2)]
			answer = _to_base(value + addend, 2)
		elif from_base == -2:
			var subtrahend := 5 if value == 13 else 11
			prompt = "Binary %s - %s = ?" % [_to_base(value, 2), _to_base(subtrahend, 2)]
			answer = _to_base(value - subtrahend, 2)
		else:
			var names := {"2": "Binary", "10": "Decimal", "16": "Hex"}
			prompt = "%s %s -> %s" % [String(names[str(from_base)]), _to_base(value, from_base), String(names[str(to_base)])]
			answer = _to_base(value, to_base)
		_challenges.append({"prompt": prompt, "answer": answer})

func _to_base(value: int, base: int) -> String:
	var digits := "0123456789ABCDEF"
	if value <= 0:
		return "0"
	var out := ""
	var rest := value
	while rest > 0:
		out = digits[rest % base] + out
		rest = int(rest / base)
	return out

func _show_prompt() -> void:
	if _index >= PROMPTS:
		_stage1_done()
		return
	var item: Dictionary = _challenges[_index]
	_prompt.text = String(item["prompt"])
	_progress.text = "Challenge %d / %d" % [_index + 1, PROMPTS]
	var answer := String(item["answer"])
	var distractors := ["", "", ""]
	if answer.is_valid_int():
		var n := answer.to_int()
		distractors = [str(n + 1), str(n - 1), str(n + 2)]
	else:
		distractors = [answer + "0", answer.substr(0, max(answer.length() - 1, 1)), "0" + answer]
	var choices: Array = [answer] + distractors
	var rng := RandomNumberGenerator.new()
	rng.seed = 100 + _index
	for i in range(choices.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swap: Variant = choices[i]
		choices[i] = choices[j]
		choices[j] = swap
	_correct_index = choices.find(answer)
	for i in range(_options.size()):
		var button := _options[i] as Button
		button.text = String(choices[i])
		button.disabled = false

func _answer(option: int) -> void:
	if _stage != 0:
		return
	var expected := String((_challenges[_index] as Dictionary)["answer"])
	var number := _index + 1
	if option == _correct_index:
		_streak = 0
		_index += 1
		print("CH3 INFO RIGHT %d/%d" % [_index, PROMPTS])
		_feedback.text = "Correct"
		_write_log("SUCCESS", expected, number)
		_show_prompt()
	else:
		_streak += 1
		print("CH3 INFO WRONG idx=%d streak=%d" % [_index, _streak])
		_feedback.text = "Wrong. " + ("Try the same one again." if _streak == 1 else "That is twice; stepping back one challenge.")
		_write_log("FAIL", expected, number)
		if _streak >= 2:
			_index = max(_index - 1, 0)
			_streak = 0
			print("CH3 INFO STEPBACK idx=%d" % _index)
		_show_prompt()

func _write_log(actual: String, expected: String, number: int = -1) -> void:
	_log_entries += 1
	var process_name := "base conversion" if _stage == 0 else ("IPO pipeline" if _stage == 1 else "boot loader")
	var input_label := "challenge %d" % (number if number > 0 else _index + 1)
	if _stage == 1:
		input_label = "pipeline step %d" % (_ipo_order.size())
	elif _stage == 2:
		input_label = "boot password"
	var line := "Input: %s | Process: %s | Expected: %s | Actual: %s" % [input_label, process_name, expected, actual]
	print("CH3 LOG %d %s" % [_log_entries, line])
	if _log_text != null:
		_log_text.text = (line + "\n" + _log_text.text).substr(0, 220)
	if _notebook != null:
		var page := _notebook.find_child("PageR", true, false)
		if page is Label3D:
			(page as Label3D).text = "IPO LOG\n" + line

func _stage1_done() -> void:
	if _stage != 0:
		return
	_stage = 1
	print("CH3 INFO 16/16")
	_print_line("MAIN AUTO RECOVERY RECEIVED")
	_prompt.text = "MAIN AUTO RECOVERY RECEIVED".to_upper()
	_progress.text = "Challenge 16 / 16 complete"
	for button in _options:
		(button as Button).disabled = true
	_feedback.text = "Order the pipeline to finish the recovery."
	_ipo_order.clear()

func _print_line(text: String) -> void:
	_progress.text = text

func _ipo_pick(part: String) -> void:
	if _stage != 1:
		return
	var expected: String = ["Input", "Process", "Output"][_ipo_order.size()]
	if part == expected:
		_ipo_order.append(part)
		print("CH3 IPO %d/3 %s" % [_ipo_order.size(), part])
		_write_log("SUCCESS" if _ipo_order.size() == 3 else "%s added (%d/3)" % [part, _ipo_order.size()], "Input > Process > Output")
		if _ipo_order.size() == 3:
			print("CH3 IPO COMPLETE")
			_stage = 2
			_feedback.text = "Pipeline ordered. The system can reboot now."
	else:
		_ipo_order.clear()
		_feedback.text = "That is not the next stage. Input comes first."
		print("CH3 IPO RESET %s" % part)

func _enter_password() -> void:
	if _stage != 2:
		return
	var chosen := _password.get_item_text(max(_password.selected, 0))
	if chosen == "RUANG10":
		print("CH3 BOOT SUCCESS %s" % chosen)
		_done = true
		_write_log("SUCCESS", "boot")
		_feedback.text = "Desktop loaded. Welcome back."
		_stage = 3
		close(1)
	else:
		print("CH3 BOOT FAIL %s" % chosen)
		_feedback.text = "Rejected. Read the sticky note again."
		_write_log("FAIL", "boot")

func _autoplay() -> void:
	await get_tree().process_frame
	_answer((_correct_index + 1) % 4)
	_answer((_correct_index + 1) % 4)
	var guard := 0
	while _index < PROMPTS and guard < 80:
		_answer(_correct_index)
		guard += 1
	for part in ["Input", "Process", "Output"]:
		_ipo_pick(String(part))
	_password.select(1)
	_enter_password()
	if not _done:
		print("CH3 INFO AUTOPLAY FAILED idx=%d stage=%d" % [_index, _stage])
		close(0)

