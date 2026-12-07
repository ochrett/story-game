class_name Ch3ConveyorSorting
extends MinigameBase

## GLB and GLBB on the recycling belt: twenty items, two bins, three
## mistakes allowed before the run restarts. The belt speed model is real:
## v = v0 + a * t while the motor is accelerating, then constant.

const HAZARD_ITEMS := [
	"Swollen lithium cell", "Leaking electrolytic capacitor", "CRT leaded glass",
	"Mercury tilt switch", "Cracked Li-ion pack", "Corroded button cell",
	"Charred charger board", "Swollen pouch battery", "Fire-damaged board",
	"Lead solder scraps",
]

const SAFE_ITEMS := [
	"Clean aluminium casing", "Copper wire coil", "Brushless fan",
	"Steel heatsink", "ABS plastic frame", "Clean glass panel",
	"Rubber power cable", "Tin can", "Cardboard tray", "Plastic keyboard shell",
]

const BELT_LENGTH := 1.6
const BASE_SPEED := 0.8
## Each item has to be sorted inside five seconds; the bar is the timer.
const ANSWER_SECONDS := 5.0

var _queue: Array = []
var _index := 0
var _wrong := 0
var _run := 1
var _answer_elapsed := 0.0
var _speed := BASE_SPEED
var _v0 := 0.8
var _accel := 0.4
var _t_accel := 2.0
var _item_label: Label
var _counter: Label
var _feedback: Label
var _readout: Label
var _graph: Ch3GraphPanel
var _progress: ProgressBar
var _bins: Node3D
var _completed := false

func attach_bins(node: Node3D) -> void:
	_bins = node

func _init() -> void:
	card_anchor = "center"
	shade_alpha = 0.26

func _build() -> void:
	closable = false
	header("Belt sorting", "Twenty items, five seconds each. Left takes the hazard bin, right takes the safe bin. Three mistakes and the run restarts.")
	_build_queue()
	_counter = CreamUI.label("Items Remaining: %d / 20" % (_queue.size() - _index), 22, CreamUI.TEXT)
	content.add_child(_counter)
	_item_label = CreamUI.label("", 26, CreamUI.TEXT)
	content.add_child(CreamUI.label("Answer timer - five seconds per item.", 18, CreamUI.TEXT_SOFT))
	content.add_child(_item_label)
	_progress = ProgressBar.new()
	_progress.custom_minimum_size = Vector2(720, 18)
	_progress.max_value = ANSWER_SECONDS
	_progress.show_percentage = false
	content.add_child(_progress)
	var buttons := CreamUI.hbox(12)
	content.add_child(buttons)
	var left := CreamUI.button("Left  A - Hazard bin", 20, 260)
	left.pressed.connect(_sort.bind(true))
	buttons.add_child(left)
	var right := CreamUI.button("Right  D - Safe bin", 20, 260)
	right.pressed.connect(_sort.bind(false))
	buttons.add_child(right)
	_feedback = CreamUI.label("", 19, CreamUI.TEXT_SOFT, true)
	content.add_child(_feedback)
	var panel := CreamUI.card(12, 14)
	content.add_child(panel)
	var column := CreamUI.vbox(4)
	panel.add_child(column)
	column.add_child(CreamUI.label("Belt motor: GLB at 0.8 m/s, then GLBB while it re-accelerates", 18, CreamUI.ACCENT))
	_graph = Ch3GraphPanel.new()
	_graph.setup("v (m/s) against t (s)", "belt speed", 0.0, 3.0)
	column.add_child(_graph)
	_readout = CreamUI.label("", 17, CreamUI.TEXT_SOFT)
	column.add_child(_readout)
	add_button("Retry run", _restart_run, false)
	add_button("Leave the belt", _leave, true)
	_show_item()

func _build_queue() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 10
	var items: Array = []
	for name in HAZARD_ITEMS:
		items.append({"name": name, "hazard": true})
	for name in SAFE_ITEMS:
		items.append({"name": name, "hazard": false})
	for i in range(items.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swap: Variant = items[i]
		items[i] = items[j]
		items[j] = swap
	_queue = items

func _show_item() -> void:
	if _index >= _queue.size():
		_item_label.text = "Belt clear. Nothing left to sort."
		_counter.text = "Items Remaining: 0 / 20"
		return
	var item: Dictionary = _queue[_index]
	_item_label.text = String(item["name"])
	_counter.text = "Items Remaining: %d / 20" % (_queue.size() - _index)
	_answer_elapsed = 0.0
	_progress.value = 0.0

func _process(delta: float) -> void:
	if _index >= _queue.size() or _completed:
		return
	var motor_time := float(_index % 6) * 0.5
	_speed = _v0 + _accel * minf(motor_time, _t_accel)
	_update_graph()
	_answer_elapsed += delta
	_progress.value = minf(_answer_elapsed, ANSWER_SECONDS)
	if _answer_elapsed >= ANSWER_SECONDS:
		_time_out()

func _time_out() -> void:
	if _index >= _queue.size() or _completed:
		return
	var item: Dictionary = _queue[_index]
	_wrong += 1
	print("CH3 CONVEYOR TIMEOUT %d %s" % [_wrong, String(item["name"])])
	if _wrong >= 3:
		_restart_run()
		return
	_feedback.text = "Five seconds gone: %s reached the end of the belt. Mistake %d of 3." % [String(item["name"]), _wrong]
	_answer_elapsed = 0.0
	_progress.value = 0.0

func _update_graph() -> void:
	var points := PackedVector2Array()
	for i in range(0, 61):
		var t := float(i) * 0.1
		var v: float = _v0 + _accel * min(t, _t_accel)
		points.append(Vector2(t, v))
	_graph.set_x_max(6.0)
	_graph.set_lines([{"points": points, "color": CreamUI.ACCENT}])
	_readout.text = "v0 %.2f m/s | a %.2f m/s2 | motor on %.1f s | v(6 s) %.2f m/s | belt %.1f m" % [_v0, _accel, _t_accel, _v0 + _accel * _t_accel, BELT_LENGTH]

func _sort(left: bool) -> void:
	if _index >= _queue.size():
		return
	var item: Dictionary = _queue[_index]
	var want_left := bool(item["hazard"])
	if left == want_left:
		_index += 1
		_nudge_bin(left)
		_feedback.text = "%s -> %s. Counted." % [String(item["name"]), "hazard bin" if left else "safe bin"]
	else:
		_wrong += 1
		_feedback.text = "%s was %s. Wrong bin, mistake %d of 3." % [String(item["name"]), "hazardous" if want_left else "safe", _wrong]
		print("CH3 CONVEYOR WRONG %d %s" % [_wrong, String(item["name"])])
		if _wrong >= 3:
			_restart_run()
			return
	if _index >= _queue.size():
		_completed = true
		print("CH3 CONVEYOR SORTED 20 WRONG %d RUN %d" % [_wrong, _run])
		_feedback.text = "Clean run. Twenty of twenty sorted. Press Leave the belt."
		_item_label.text = "Belt clear. Nothing left to sort."
		_counter.text = "Items Remaining: 0 / 20"
		return
	_show_item()
	_update_graph()

func _leave() -> void:
	print("CH3 CONVEYOR LEAVE completed=%s" % str(_completed))
	if not _completed:
		_feedback.text = "Sort all twenty items first - the report needs the whole run."
		return
	close(1)

func _nudge_bin(left: bool) -> void:
	if _bins == null or not is_instance_valid(_bins):
		return
	var target := _bins.find_child("BinHazard" if left else "BinSafe", true, false) as Node3D
	if target == null:
		return
	var lid := target.find_child("Lid", true, false) as Node3D
	var node: Node3D = lid if lid != null else target
	var start := node.rotation.z
	var tween := create_tween()
	tween.tween_property(node, "rotation:z", start - 0.30, 0.12)
	tween.tween_property(node, "rotation:z", start, 0.18)

func _restart_run() -> void:
	_run += 1
	_wrong = 0
	_index = 0
	_build_queue()
	print("CH3 CONVEYOR RESTART run=%d" % _run)
	_feedback.text = "Three mistakes. The belt resets and the run starts again."
	_show_item()

func _unhandled_input(event: InputEvent) -> void:
	# Escape is the global skip and belongs to the base class: the belt sorting
	# card is not allowed to swallow it just because its own keys are A and D.
	if event.is_action_pressed("ui_cancel"):
		super(event)
		return
	if _index >= _queue.size():
		return
	if not (event is InputEventKey) or not event.pressed:
		return
	var key_event := event as InputEventKey
	if key_event.physical_keycode == KEY_A or key_event.keycode == KEY_A:
		_sort(true)
		get_viewport().set_input_as_handled()
	elif key_event.physical_keycode == KEY_D or key_event.keycode == KEY_D:
		_sort(false)
		get_viewport().set_input_as_handled()

func _autoplay() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	while _index < _queue.size():
		var item: Dictionary = _queue[_index]
		_sort(bool(item["hazard"]))
	if _index >= _queue.size():
		print("CH3 CONVEYOR PASS %d" % _queue.size())
	_test_close(1 if _index >= _queue.size() else 0)

