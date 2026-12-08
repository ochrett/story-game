class_name Ch3QuadraticPuzzle
extends MinigameBase

## The newspaper ticket: two rectangles, two quadratics, four digits.
## The roots are solved for real and the digit order is stated on the ticket.

var _p1_roots: Array = []
var _p2_roots: Array = []
var _code := "5243"
var _p1_pick: OptionButton
var _p2_pick: OptionButton
var _digits: Array = []
var _status: Label
var _close_button: Button
var _unlocked := false

func _init() -> void:
	card_anchor = "center"
	shade_alpha = 0.26

func _build() -> void:
	closable = false
	header("Entrance ticket", "E-WASTE RECYCLING CENTRE - free refurbished laptop for visitors who solve the ticket. The two lengths are the four digits, in order.")
	_p1_roots = _solve(1.0, -3.0, -10.0)
	_p2_roots = _solve(1.0, -1.0, -12.0)
	print("CH3 QUAD P1 ROOTS %.2f,%.2f" % [_p1_roots[0], _p1_roots[1]])
	print("CH3 QUAD P2 ROOTS %.2f,%.2f" % [_p2_roots[0], _p2_roots[1]])
	content.add_child(_problem_card("Problem 1 - sorting tub", "The tub covers 10 m2. Length = x metres, width = x - 3 metres.\nBuild the model: x(x - 3) = 10, so x2 - 3x - 10 = 0. Reject the negative root.", 1))
	content.add_child(_problem_card("Problem 2 - tray partition", "The tray partition satisfies x(x - 1) = 12, so x2 - x - 12 = 0. The positive root is the first digit of the last pair.", 2))
	var row := CreamUI.hbox(12)
	content.add_child(row)
	var labels := ["P1 length", "P1 width", "P2 length", "P2 width"]
	for i in range(4):
		var column := CreamUI.vbox(4)
		row.add_child(column)
		column.add_child(CreamUI.label(String(labels[i]), 16, CreamUI.TEXT_SOFT))
		var picker := CreamUI.option_button(110)
		for digit in range(10):
			picker.add_item(str(digit))
		column.add_child(picker)
		_digits.append(picker)
	_status = CreamUI.label("", 20, CreamUI.TEXT)
	content.add_child(_status)
	add_button("Check code", _check_code, true)
	_close_button = add_continue("Close")
	_close_button.disabled = true

func _problem_card(title: String, body: String, which: int) -> PanelContainer:
	var card := CreamUI.card(14, 16)
	var column := CreamUI.vbox(6)
	card.add_child(column)
	column.add_child(CreamUI.label(title, 19, CreamUI.ACCENT))
	var text := CreamUI.label(body, 18, CreamUI.TEXT, true)
	text.custom_minimum_size = Vector2(760, 0)
	column.add_child(text)
	var picker := CreamUI.option_button(360)
	picker.add_item("Choose a root pair")
	var roots := _p1_roots if which == 1 else _p2_roots
	var options: Array = [
		"x = %.0f or x = %.0f" % [roots[0], roots[1]],
		"x = %.0f or x = %.0f" % [roots[0] + 1.0, roots[1] - 1.0],
		"x = %.0f or x = %.0f" % [roots[0] - 1.0, roots[1] + 2.0],
	]
	for option in options:
		picker.add_item(String(option))
	column.add_child(picker)
	if which == 1:
		_p1_pick = picker
	else:
		_p2_pick = picker
	return card

func _solve(a: float, b: float, c: float) -> Array:
	var disc := b * b - 4.0 * a * c
	if disc < 0.0:
		return []
	var root := sqrt(disc)
	var first := (-b + root) / (2.0 * a)
	var second := (-b - root) / (2.0 * a)
	if first < second:
		return [second, first]
	return [first, second]

func _digit_value(index: int) -> int:
	var picker := _digits[index] as OptionButton
	return max(picker.selected, 0)

func _check_code() -> void:
	var entered := "%d%d%d%d" % [_digit_value(0), _digit_value(1), _digit_value(2), _digit_value(3)]
	print("CH3 QUAD CODE %s" % entered)
	var roots_ok := _p1_pick.selected == 1 and _p2_pick.selected == 1
	if entered == _code and roots_ok:
		_unlocked = true
		_status.text = "TICKET UNLOCKED - the code is 5243. Take it to the recycling centre."
		_close_button.disabled = false
		print("CH3 QUAD UNLOCKED %s" % entered)
	else:
		_status.text = "Hmm... I should double-check that."
		print("CH3 QUAD WRONG %s roots_ok=%s" % [entered, str(roots_ok)])

func _autoplay() -> void:
	await get_tree().process_frame
	_p1_pick.select(1)
	_p2_pick.select(1)
	_digits[0].select(5)
	_digits[1].select(2)
	_digits[2].select(4)
	_digits[3].select(3)
	_check_code()
	await get_tree().process_frame
	_test_close(1 if _unlocked else 0)

