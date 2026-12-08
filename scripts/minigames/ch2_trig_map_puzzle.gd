class_name Ch2TrigMapPuzzle
extends MinigameBase

## Chapter 2 mathematics beat ("Fastest Route Home").
## Q1-Q3 use a clean integer triangle (AB = 50 m, AC = 80 m, angle A = 60 deg -> BC = 70 m).
## Q4-Q5 use isosceles 120-30-30 estimation triangles (60 m and 50 m).

const STEPS := 5
const FORMULA_TEXT := "BC Formula = √(AB² + AC² - 2 × AB × AC × cos(A))"

var _step := 0
var _done := false
var _canvas: Control
var _question: VBoxContainer
var _hint: Label
var _close_button: Button
var _correct_index := 0

func _build() -> void:
	closable = false
	header("Fastest Route Home", "Mathematics - Map Distance & Angle Estimation")
	var formula_card := CreamUI.card(12, 8, CreamUI.BG)
	var formula_label := CreamUI.label(FORMULA_TEXT, 18, CreamUI.ACCENT, false)
	formula_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	formula_label.custom_minimum_size = Vector2(856, 0)
	formula_card.add_child(formula_label)
	content.add_child(formula_card)

	_canvas = Control.new()
	_canvas.custom_minimum_size = Vector2(880, 196)
	_canvas.draw.connect(_draw_map)
	content.add_child(_canvas)

	var panel := CreamUI.card(16, 14, CreamUI.BG)
	content.add_child(panel)
	_question = CreamUI.vbox(7)
	panel.add_child(_question)
	_close_button = add_button("Use this route home", _on_close, true)
	_close_button.disabled = true
	_show_step()

func _draw_map() -> void:
	if _canvas == null:
		return
	if _step <= 2:
		_draw_q1_q3_triangle()
	else:
		_draw_q4_q5_isosceles(60 if _step == 3 else 50)

func _draw_q1_q3_triangle() -> void:
	var w := _canvas.size.x
	var h := _canvas.size.y
	var pa := Vector2(w * 0.36, 36.0)
	var pb := Vector2(w * 0.68, 72.0)
	var pc := Vector2(w * 0.24, h - 34.0)

	_canvas.draw_line(pb, pc, CreamUI.BORDER_DARK, 3.0)
	_canvas.draw_line(pa, pb, CreamUI.BORDER_DARK, 3.0)
	_canvas.draw_line(pa, pc, CreamUI.ACCENT, 4.0)

	var dir_ab := (pb - pa).angle()
	var dir_ac := (pc - pa).angle()
	_draw_angle_arc(pa, dir_ab, dir_ac, 24.0, CreamUI.TEXT_SOFT)

	var font := ThemeDB.fallback_font
	var dots := [
		[pa, "CHURCH (A)", Vector2(-38, -14)],
		[pb, "SCHOOL GATE (B)", Vector2(12, 6)],
		[pc, "HOME (C)", Vector2(-84, 22)],
	]
	for entry in dots:
		var pt: Vector2 = entry[0]
		var offset: Vector2 = entry[2]
		_canvas.draw_circle(pt, 6.5, CreamUI.TEXT)
		_canvas.draw_string(font, pt + offset, String(entry[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, CreamUI.TEXT)

	_canvas.draw_string(font, (pa + pb) * 0.5 + Vector2(-20, -10), "AB 50 m", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, CreamUI.TEXT_SOFT)
	_canvas.draw_string(font, (pa + pc) * 0.5 + Vector2(-78, 4), "AC 80 m", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, CreamUI.TEXT_SOFT)
	_canvas.draw_string(font, (pb + pc) * 0.5 + Vector2(8, 18), "BC = ?", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, CreamUI.ACCENT)
	_canvas.draw_string(font, pa + Vector2(6, 36), "60°", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, CreamUI.TEXT)

func _draw_q4_q5_isosceles(side_m: int) -> void:
	var w := _canvas.size.x
	var h := _canvas.size.y
	var pa := Vector2(w * 0.50, 38.0)
	var pc := Vector2(w * 0.22, h - 38.0)
	var pb := Vector2(w * 0.78, h - 38.0)

	var green_line := Color(0.32, 0.53, 0.41)
	var tan_line := Color(0.75, 0.56, 0.34)
	_canvas.draw_line(pa, pc, green_line, 3.5)
	_canvas.draw_line(pa, pb, tan_line, 3.5)
	_canvas.draw_line(pc, pb, tan_line, 3.5)

	_draw_angle_arc(pa, (pb - pa).angle(), (pc - pa).angle(), 26.0, CreamUI.TEXT_SOFT)
	_draw_angle_arc(pc, (pa - pc).angle(), (pb - pc).angle(), 36.0, CreamUI.TEXT_SOFT)
	_draw_angle_arc(pb, (pc - pb).angle(), (pa - pb).angle(), 36.0, CreamUI.TEXT_SOFT)

	var font := ThemeDB.fallback_font
	for pt in [pa, pb, pc]:
		_canvas.draw_circle(pt, 6.5, CreamUI.TEXT)

	_canvas.draw_string(font, pa + Vector2(-90, -14), "CHURCH (A)", HORIZONTAL_ALIGNMENT_CENTER, 180, 16, CreamUI.TEXT)
	_canvas.draw_string(font, pc + Vector2(-70, 22), "HOME (C)", HORIZONTAL_ALIGNMENT_CENTER, 140, 16, CreamUI.TEXT)
	_canvas.draw_string(font, pb + Vector2(-90, 22), "SCHOOL GATE (B)", HORIZONTAL_ALIGNMENT_CENTER, 180, 16, CreamUI.TEXT)

	_canvas.draw_string(font, pa + Vector2(-40, 44), "120°", HORIZONTAL_ALIGNMENT_CENTER, 80, 16, CreamUI.TEXT)
	_canvas.draw_string(font, pc + Vector2(42, -6), "30°", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, CreamUI.TEXT)
	_canvas.draw_string(font, pb + Vector2(-72, -6), "30°", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, CreamUI.TEXT)

	_canvas.draw_string(font, (pa + pc) * 0.5 + Vector2(-92, -4), "AC = %d m" % side_m, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, CreamUI.TEXT_SOFT)
	_canvas.draw_string(font, (pa + pb) * 0.5 + Vector2(18, -4), "AB = %d m" % side_m, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, CreamUI.TEXT_SOFT)
	_canvas.draw_string(font, (pc + pb) * 0.5 + Vector2(-50, 22), "BC = ?", HORIZONTAL_ALIGNMENT_CENTER, 100, 17, CreamUI.ACCENT)

func _draw_angle_arc(center: Vector2, a_start: float, a_end: float, radius: float, color: Color) -> void:
	var diff := wrapf(a_end - a_start, -PI, PI)
	_canvas.draw_arc(center, radius, a_start, a_start + diff, 20, color, 2.0)

func _clear(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()

func _show_step() -> void:
	_clear(_question)
	var prompt := ""
	var options: Array = []
	var shuffle_options := true
	var fixed_correct := 0
	match _step:
		0:
			prompt = "You know two sides of the triangle and the angle between them. Which rule finds the missing side BC?"
			options = ["Law of Cosines", "Law of Sines", "Pythagorean theorem", "Simple average of the two sides"]
		1:
			prompt = "Apply the BC Formula with AB = 50 m, AC = 80 m, and angle A = 60°. What is BC?"
			options = ["70 m", "130 m", "94 m", "30 m"]
		2:
			prompt = "Now that you have side BC, you want to find the angle at School Gate (B) using the Law of Sines. Which measurement must you pair with angle A to solve for angle B?"
			options = ["BC, the side opposite angle A", "AB only, because it touches B", "The perimeter of the triangle", "No angle can be found from these measurements"]
		3:
			prompt = "Angle A (120°) is the widest corner on the map, while AB and AC are both 60 m. What distance makes the most sense for BC?"
			options = ["A. 45 m", "B. 60 m", "C. 85 m", "D. 104 m"]
			shuffle_options = false
			fixed_correct = 3
		_:
			prompt = "Angle A (120°) is the widest corner on the map, while AB and AC are both 50 m. What distance makes the most sense for BC?"
			options = ["A. 35 m", "B. 50 m", "C. 71 m", "D. 87 m"]
			shuffle_options = false
			fixed_correct = 3
	var question := CreamUI.label(prompt, 20, CreamUI.TEXT, true)
	question.custom_minimum_size = Vector2(840, 0)
	_question.add_child(question)
	if shuffle_options:
		var correct_text := String(options[0])
		options.shuffle()
		_correct_index = maxi(0, options.find(correct_text))
	else:
		_correct_index = fixed_correct
	for i in options.size():
		var button := CreamUI.button(String(options[i]), 18, 0)
		button.custom_minimum_size = Vector2(840, 0)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_pick.bind(i))
		_question.add_child(button)
	_hint = CreamUI.label("", 18, CreamUI.TEXT_SOFT, true)
	_hint.custom_minimum_size = Vector2(840, 0)
	_question.add_child(_hint)

func _pick(index: int) -> void:
	if _done:
		return
	if index != _correct_index:
		_hint.text = _hint_for(_step)
		_hint.add_theme_color_override("font_color", CreamUI.ALERT)
		print("CH2 MAP WRONG step=%d" % _step)
		return
	print("CH2 MAP RIGHT step=%d" % _step)
	if _step < STEPS - 1:
		_step += 1
		_show_step()
		_canvas.queue_redraw()
		return
	_done = true
	_hint.text = "Solved. You can now use the calculated route home."
	_hint.add_theme_color_override("font_color", CreamUI.ACCENT)
	_close_button.disabled = false
	_canvas.queue_redraw()

func _hint_for(step: int) -> String:
	match step:
		0:
			return "Two sides and the included angle is exactly the case for the Law of Cosines."
		1:
			return "cos(60°) = 0.5, so BC = √(50² + 80² - 2 × 50 × 80 × 0.5) = √4900."
		2:
			return "The Law of Sines needs one complete pair: an angle and the side opposite it."
		3:
			return "Angle A (120°) is the widest angle, so BC must be the longest side (√(60² + 60² - 2 × 60 × 60 × cos(120°)) ≈ 104 m)."
		_:
			return "Angle A (120°) is the widest angle, so BC must be the longest side (√(50² + 50² - 2 × 50 × 50 × cos(120°)) ≈ 87 m)."

func _on_close() -> void:
	close(1)

func _autoplay() -> void:
	await get_tree().process_frame
	for i in STEPS:
		_pick(_correct_index)
		await get_tree().process_frame
		if _done:
			break
	_test_close(1)
