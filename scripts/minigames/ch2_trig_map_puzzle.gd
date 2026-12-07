class_name Ch2TrigMapPuzzle
extends MinigameBase

## The Chapter 2 mathematics beat. Every number here is measured from the
## real village anchors at runtime - the triangle is the church, the school
## gate and Indah's house porch, and the router check reads Spot_Router and
## the R4-C6 desk anchor. Nothing is baked, so the map cannot lie.

const STEPS := 5
const DESK_ROW := 3
const DESK_COLUMN := 5

var _a := Vector3.ZERO
var _b := Vector3.ZERO
var _c := Vector3.ZERO
var _ab := 0.0
var _ac := 0.0
var _bc := 0.0
var _angle_a := 0.0
var _angle_b := 0.0
var _slant := 0.0
var _floor_d := 0.0
var _manhattan := 0.0
var _step := 0
var _done := false
var _canvas: Control
var _question: VBoxContainer
var _hint: Label
var _close_button: Button
var _correct_index := 0

func _build() -> void:
	closable = false
	_measure()
	header("Fastest Route Home", "Mathematics - Law of Cosines and Law of Sines on the village map")
	_canvas = Control.new()
	_canvas.custom_minimum_size = Vector2(880, 200)
	_canvas.draw.connect(_draw_map)
	content.add_child(_canvas)
	var panel := CreamUI.card(16, 16, CreamUI.BG)
	content.add_child(panel)
	_question = CreamUI.vbox(7)
	panel.add_child(_question)
	_close_button = add_button("Use this route home", _on_close, true)
	_close_button.disabled = true
	_show_step()

func _measure() -> void:
	_a = _door("Door_Village_to_Church")
	_b = _waypoint("Waypoint_SchoolGate")
	_c = _door("Door_Village_to_IndahHome")
	_ab = _flat(_a, _b)
	_ac = _flat(_a, _c)
	_bc = _flat(_b, _c)
	_angle_a = _angle_at(_ab, _ac, _bc)
	_angle_b = _angle_at(_ab, _bc, _ac)
	var router := _spot("Spot_Router")
	var desk := Vector3(float(VillageLayout.DESK_COLUMNS[DESK_COLUMN]), VillageLayout.DESK_TOP_Y, float(VillageLayout.DESK_ROWS[DESK_ROW]))
	var dx := absf(router.x - desk.x)
	var dz := absf(router.z - desk.z)
	var dy := router.y - desk.y
	_slant = sqrt(dx * dx + dy * dy + dz * dz)
	_floor_d = sqrt(dx * dx + dz * dz)
	_manhattan = dx + dy + dz
	print("CH2 MAP AB=%.2f AC=%.2f BC=%.2f A=%.1f B=%.1f SLANT=%.2f" % [_ab, _ac, _bc, _angle_a, _angle_b, _slant])

func _flat(p: Vector3, q: Vector3) -> float:
	return Vector2(p.x, p.z).distance_to(Vector2(q.x, q.z))

func _angle_at(side_1: float, side_2: float, opposite: float) -> float:
	var cos_value := (side_1 * side_1 + side_2 * side_2 - opposite * opposite) / (2.0 * side_1 * side_2)
	return rad_to_deg(acos(clampf(cos_value, -1.0, 1.0)))

func _door(door_name: String) -> Vector3:
	for entry in VillageLayout.DOORS:
		var data: Dictionary = entry
		if String(data.get("name", "")) == door_name:
			return data.get("pos", Vector3.ZERO) as Vector3
	return Vector3.ZERO

func _waypoint(waypoint_name: String) -> Vector3:
	for entry in VillageLayout.ROUTE_POINTS:
		var data: Dictionary = entry
		if String(data.get("name", "")) == waypoint_name:
			return data.get("pos", Vector3.ZERO) as Vector3
	return Vector3.ZERO

func _spot(spot_name: String) -> Vector3:
	for entry in VillageLayout.SPOTS:
		var data: Dictionary = entry
		if String(data.get("name", "")) == spot_name:
			return data.get("pos", Vector3.ZERO) as Vector3
	return Vector3.ZERO

func _draw_map() -> void:
	if _canvas == null:
		return
	var width := _canvas.size.x
	var height := _canvas.size.y
	var min_x := minf(_a.x, minf(_b.x, _c.x)) - 6.0
	var max_x := maxf(_a.x, maxf(_b.x, _c.x)) + 6.0
	var min_z := minf(_a.z, minf(_b.z, _c.z)) - 6.0
	var max_z := maxf(_a.z, maxf(_b.z, _c.z)) + 6.0
	var scale_x := width / maxf(0.001, max_x - min_x)
	var scale_z := height / maxf(0.001, max_z - min_z)
	var scale := minf(scale_x, scale_z) * 0.86
	var offset := Vector2((width - (max_x - min_x) * scale) * 0.5, (height - (max_z - min_z) * scale) * 0.5)
	var pa := _map_point(_a, min_x, max_z, scale, offset)
	var pb := _map_point(_b, min_x, max_z, scale, offset)
	var pc := _map_point(_c, min_x, max_z, scale, offset)
	_canvas.draw_line(pb, pc, CreamUI.BORDER_DARK, 3.0)
	_canvas.draw_line(pa, pb, CreamUI.BORDER_DARK, 3.0)
	_canvas.draw_line(pa, pc, CreamUI.ACCENT, 4.0)
	var font := ThemeDB.fallback_font
	var dot_label := [[pa, "CHURCH (A)"], [pb, "SCHOOL GATE (B)"], [pc, "HOME (C)"]]
	for entry in dot_label:
		var point: Vector2 = entry[0]
		_canvas.draw_circle(point, 7.0, CreamUI.TEXT)
		_canvas.draw_string(font, point + Vector2(12, 5), String(entry[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, CreamUI.TEXT)
	_canvas.draw_string(font, (pa + pb) * 0.5 + Vector2(-40, -8), "AB %.2f m" % _ab, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, CreamUI.TEXT_SOFT)
	_canvas.draw_string(font, (pa + pc) * 0.5 + Vector2(-70, 18), "AC %.2f m" % _ac, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, CreamUI.TEXT_SOFT)
	var bc_text := "BC = ?" if not _done else "BC %.2f m" % _bc
	_canvas.draw_string(font, (pb + pc) * 0.5 + Vector2(10, -6), bc_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, CreamUI.ACCENT)
	_canvas.draw_string(font, pa + Vector2(12, 26), "angle A %.1f deg" % _angle_a, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, CreamUI.TEXT_SOFT)
	_canvas.draw_string(font, pb + Vector2(12, 26), "angle B %.1f deg" % _angle_b, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, CreamUI.TEXT_SOFT)

func _map_point(p: Vector3, min_x: float, max_z: float, scale: float, offset: Vector2) -> Vector2:
	return Vector2((p.x - min_x) * scale, (max_z - p.z) * scale) + offset

func _clear(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()

func _show_step() -> void:
	_clear(_question)
	var prompt := ""
	var options: Array = []
	match _step:
		0:
			prompt = "You know two sides of the triangle and the angle between them. Which rule finds the missing side BC?"
			options = ["Law of Cosines", "Law of Sines", "Pythagorean theorem", "Simple average of the two sides"]
		1:
			prompt = "Apply BC^2 = AB^2 + AC^2 - 2 x AB x AC x cos(A), with angle A = %.1f deg. What is BC?" % _angle_a
			options = [_m2(_bc), _m2(_ab + _ac), _m2(absf(_ac - _ab)), _m2(sqrt(_ab * _ab + _ac * _ac))]
		2:
			prompt = "The direct line is known. To find the angle at the school gate (B), which measurement does the Law of Sines need?"
			options = ["BC, the side opposite angle A", "AB only, because it touches B", "The perimeter of the triangle", "No angle can be found from these measurements"]
		3:
			prompt = "Use sin(B) / AC = sin(A) / BC. What is angle B?"
			options = [_deg1(_angle_b), _deg1(_angle_a), _deg1(180.0 - _angle_b), "90.0 deg"]
		_:
			prompt = "Last check: the classroom router signal to desk R4-C6. How far does the beam actually travel?"
			options = [_m2(_slant), _m2(_floor_d), _m2(_manhattan), _m2(_slant * 2.0)]
	var question := CreamUI.label(prompt, 21, CreamUI.TEXT, true)
	question.custom_minimum_size = Vector2(840, 0)
	_question.add_child(question)
	# The correct answer used to be option 0 in every question. Keep the
	# answer text, shuffle the display order, and remember where it landed.
	var correct_text := String(options[0])
	options.shuffle()
	_correct_index = maxi(0, options.find(correct_text))
	for i in options.size():
		var button := CreamUI.button(String(options[i]), 19, 0)
		button.custom_minimum_size = Vector2(840, 0)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_pick.bind(i))
		_question.add_child(button)
	_hint = CreamUI.label("", 19, CreamUI.TEXT_SOFT, true)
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
	_hint.text = "Solved. The straight line from the church to your porch is shorter than walking the other two sides."
	_hint.add_theme_color_override("font_color", CreamUI.ACCENT)
	_close_button.disabled = false
	_canvas.queue_redraw()

func _hint_for(step: int) -> String:
	match step:
		0:
			return "Two sides and the included angle is exactly the case for the Law of Cosines."
		1:
			return "cos(%.1f deg) = %.3f - subtract 2 x %.2f x %.2f x that value, then take the square root." % [_angle_a, cos(deg_to_rad(_angle_a)), _ab, _ac]
		2:
			return "The Law of Sines needs one complete pair: an angle and the side opposite it."
		3:
			return "sin(B) / %.2f = sin(%.1f deg) / %.2f, so sin(B) = %.3f." % [_ac, _angle_a, _bc, _ac * sin(deg_to_rad(_angle_a)) / _bc]
		_:
			return "The beam leaves the wall at height, so combine the horizontal %.2f m with the vertical drop." % _floor_d

func _on_close() -> void:
	close(1)

func _m2(value: float) -> String:
	return "%.2f m" % value

func _deg1(value: float) -> String:
	return "%.1f deg" % value

func _autoplay() -> void:
	await get_tree().process_frame
	for i in STEPS:
		_pick(_correct_index)
		await get_tree().process_frame
		if _done:
			break
	_test_close(1)

