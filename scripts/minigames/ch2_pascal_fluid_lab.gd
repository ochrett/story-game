class_name Ch2PascalFluidLab
extends MinigameBase

## Pascal's Law worksheet. The panel computes areas and pressure from the
## real cylinder diameters and, when the science lab apparatus is attached,
## drives its plungers, needle and float while the player watches.

const D1 := 0.14
const D2 := 0.28

var rig: Node3D = null
var force := 12.0
var _a1 := 0.0
var _a2 := 0.0
var _stats: Label
var _question_label: Label
var _lift_label: Label
var _feedback: Label
var _options: Array[Button] = []
var _close_button: Button
var _done := false
var _plunger_a: Node3D
var _plunger_b: Node3D
var _needle: Node3D
var _float: Node3D
var _rest_a := 0.0
var _rest_b := 0.0
var _rest_needle := 0.0
var _rest_float := 0.0

func _init() -> void:
	card_anchor = "bottom"
	shade_alpha = 0.22

func attach_rig(prop: Node3D) -> Ch2PascalFluidLab:
	rig = prop
	return self

func _build() -> void:
	closable = false
	_a1 = PI * pow(D1 * 0.5, 2.0)
	_a2 = PI * pow(D2 * 0.5, 2.0)
	header("Pascal's Law - Hydraulic Lift", "Science project - connected cylinders, pressure transmitted undiminished")
	var row := CreamUI.hbox(18)
	content.add_child(row)
	var left := CreamUI.vbox(4)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(left)
	_stats = CreamUI.label("", 20, CreamUI.TEXT, true)
	_stats.custom_minimum_size = Vector2(560, 122)
	left.add_child(_stats)
	var right := CreamUI.vbox(6)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(right)
	_lift_label = CreamUI.label("", 27, CreamUI.TEXT)
	right.add_child(_lift_label)
	var slider := HSlider.new()
	slider.min_value = 5.0
	slider.max_value = 40.0
	slider.step = 1.0
	slider.value = force
	slider.custom_minimum_size = Vector2(380, 26)
	slider.add_theme_stylebox_override("slider", CreamUI.style(Color("#EFE4CB"), CreamUI.BORDER_DARK, 8, 6, 2))
	slider.add_theme_stylebox_override("grabber_area", CreamUI.style(Color("#9CC7AE"), CreamUI.BORDER_DARK, 8, 6, 2))
	slider.value_changed.connect(_on_force)
	right.add_child(slider)
	right.add_child(CreamUI.label("Push force F1 on the narrow plunger (N)", 17, CreamUI.TEXT_SOFT))
	var question := CreamUI.vbox(6)
	content.add_child(question)
	_question_label = CreamUI.label("", 20, CreamUI.TEXT, true)
	_question_label.custom_minimum_size = Vector2(900, 0)
	question.add_child(_question_label)
	var option_row := CreamUI.hbox(10)
	question.add_child(option_row)
	for i in 4:
		var button := CreamUI.button("", 19, 0)
		button.custom_minimum_size = Vector2(210, 0)
		button.pressed.connect(_answer.bind(i))
		option_row.add_child(button)
		_options.append(button)
	_feedback = CreamUI.label("", 19, CreamUI.TEXT_SOFT, true)
	_feedback.custom_minimum_size = Vector2(900, 0)
	question.add_child(_feedback)
	_close_button = add_button("Close the panel", _on_close, true)
	_close_button.disabled = true
	_grab_rig()
	_refresh()

func _grab_rig() -> void:
	if rig == null or not is_instance_valid(rig):
		return
	_plunger_a = rig.find_child("PlungerA", true, false) as Node3D
	_plunger_b = rig.find_child("PlungerB", true, false) as Node3D
	_needle = rig.find_child("Needle", true, false) as Node3D
	_float = rig.find_child("Bob", true, false) as Node3D
	if _plunger_a:
		_rest_a = _plunger_a.position.y
	if _plunger_b:
		_rest_b = _plunger_b.position.y
	if _needle:
		_rest_needle = _needle.rotation.z
	if _float:
		_rest_float = _float.position.y

func _on_force(value: float) -> void:
	force = value
	_refresh()

func _refresh() -> void:
	var pressure := force / _a1
	var lift := force * (_a2 / _a1)
	_stats.text = "Cylinder A: d1 = %.2f m, A1 = %.4f m2\nCylinder B: d2 = %.2f m, A2 = %.4f m2\nA2 / A1 = %.1f\nPressure P = F1 / A1 = %.0f Pa" % [D1, _a1, D2, _a2, _a2 / _a1, pressure]
	_question_label.text = "If F1 = %.0f N, what force lifts the wide plunger?" % force
	var texts := ["%.0f N" % force, "%.0f N" % (force * 2.0), "%.0f N" % lift, "%.0f N" % (force * 8.0)]
	for i in _options.size():
		_options[i].text = String(texts[i])
	if _done:
		_lift_label.text = "F2 = P x A2 = %.0f N" % lift
	else:
		_lift_label.text = "F2 = P x A2 = ?"

func _answer(index: int) -> void:
	if _done:
		return
	if index == 2:
		_done = true
		_feedback.text = "Correct: the same pressure acting on four times the area gives four times the force."
		_feedback.add_theme_color_override("font_color", CreamUI.ACCENT)
		_close_button.disabled = false
		_refresh()
		_animate_rig()
		print("CH2 PASCAL CORRECT 1 f1=%.1f f2=%.1f" % [force, force * (_a2 / _a1)])
	else:
		_feedback.text = "Use P = F1 / A1 first, then F2 = P x A2. With A2 = 4 x A1 the force multiplies by four."
		_feedback.add_theme_color_override("font_color", CreamUI.ALERT)
		print("CH2 PASCAL CORRECT 0")

func _animate_rig() -> void:
	if _plunger_a == null and _plunger_b == null and _needle == null and _float == null:
		return
	var tween := create_tween().set_parallel(true)
	if _plunger_a:
		tween.tween_property(_plunger_a, "position:y", _rest_a - 0.05, 0.45)
	if _plunger_b:
		tween.tween_property(_plunger_b, "position:y", _rest_b + 0.0125, 0.45)
	if _needle:
		tween.tween_property(_needle, "rotation:z", _rest_needle - deg_to_rad(46.0), 0.45)
	if _float:
		tween.tween_property(_float, "position:y", _rest_float + 0.03, 0.45)

func _on_close() -> void:
	close(1 if _done else 0)

func _autoplay() -> void:
	await get_tree().process_frame
	_on_force(16.0)
	await get_tree().process_frame
	_answer(2)
	await get_tree().process_frame
	_test_close(1)
