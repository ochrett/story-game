class_name Ch3GlbbBikeSim
extends MinigameBase

## Parameterised GLBB ride. The player sets initial position, acceleration,
## speed limit and pedal time, watches the three graphs, then brakes inside
## the last 50 m. One model serves every Chapter 3 bicycle run.

var route_name := "Home route"
var start_pos := Vector3.ZERO
var end_pos := Vector3.ZERO
var distance := 0.0
var s0_max := 20.0
var brake_unlock_dist := 50.0
var wheel_radius := 0.34
var bike: Node3D

var _s0 := 0.0
var _accel := 0.6
var _vmax := 6.0
var _pedal_time := 4.0
var _brake := 1.0

var _running := false
var _solved := false
var _t := 0.0
var _pos := 0.0
var _vel := 0.0
var _acc := 0.0
var _phase := 0
var _peak := 0.0
var _samples: Array = []
var _auto_brake_set := false

var _s0_slider: HSlider
var _accel_slider: HSlider
var _vmax_slider: HSlider
var _time_slider: HSlider
var _brake_slider: HSlider
var _setup_box: VBoxContainer
var _status: Label
var _readout: Label
var _brake_note: Label
var _graph: Ch3GraphPanel
var _graph_s: Ch3GraphPanel
var _graph_a: Ch3GraphPanel
var _s_samples: Array = []
var _a_samples: Array = []
var _summary: VBoxContainer
var _summary_text: Label

func _init() -> void:
	card_anchor = "center"
	shade_alpha = 0.30

func setup(p_name: String, p_start: Vector3, p_end: Vector3, p_s0_max := 20.0) -> void:
	route_name = p_name
	start_pos = p_start
	end_pos = p_end
	distance = start_pos.distance_to(end_pos)
	s0_max = p_s0_max
	## A 20 m lane cannot spend 50 m braking, so the window scales down on short routes.
	brake_unlock_dist = min(50.0, max(6.0, distance * 0.45))

func attach_bike(node: Node3D) -> void:
	bike = node
	if bike != null:
		bike.global_position = start_pos

func _build() -> void:
	header("Kinematics ride", "%s - %.1f m. Set the four values, press Start Ride, then brake inside the last %.0f m." % [route_name, distance, brake_unlock_dist])
	print("CH3 GLBB ROUTE %s DIST %.2f" % [route_name, distance])
	_graph = Ch3GraphPanel.new()
	_graph.setup("v (m/s) against t (s)", "v", -2.0, max(_vmax, 8.0) + 2.0)
	content.add_child(_graph)
	var pair := CreamUI.hbox(10)
	content.add_child(pair)
	_graph_s = Ch3GraphPanel.new()
	_graph_s.setup("s (m) against t (s)", "s", -10.0, distance + 15.0)
	_graph_s.custom_minimum_size = Vector2(430, 84)
	pair.add_child(_graph_s)
	_graph_a = Ch3GraphPanel.new()
	_graph_a.setup("a (m/s2) against t (s)", "a", -3.5, 3.5)
	_graph_a.custom_minimum_size = Vector2(430, 84)
	pair.add_child(_graph_a)
	_setup_box = CreamUI.vbox(6)
	content.add_child(_setup_box)
	_s0_slider = _add_row(_setup_box, "Initial position s0 (m)", 0.0, s0_max, 0.5, _s0, func(v: float) -> void: _s0 = v)
	_accel_slider = _add_row(_setup_box, "Acceleration a (m/s2)", 0.2, 2.0, 0.1, _accel, func(v: float) -> void: _accel = v)
	_vmax_slider = _add_row(_setup_box, "Velocity limit vmax (m/s)", 2.0, 12.0, 0.5, _vmax, func(v: float) -> void: _vmax = v)
	_time_slider = _add_row(_setup_box, "Pedal time t (s)", 0.5, 10.0, 0.5, _pedal_time, func(v: float) -> void: _pedal_time = v)
	_brake_slider = _add_row(_setup_box, "Braking a (m/s2)", 0.2, 3.0, 0.05, _brake, func(v: float) -> void: _brake = v)
	_brake_slider.editable = false
	_brake_note = CreamUI.label("Braking unlocks once you are inside 50 m of the stop line.", 18, CreamUI.TEXT_SOFT, true)
	_setup_box.add_child(_brake_note)
	_readout = CreamUI.label("", 19, CreamUI.TEXT_SOFT)
	content.add_child(_readout)
	_status = CreamUI.label("", 21, CreamUI.TEXT)
	content.add_child(_status)
	_summary = CreamUI.vbox(4)
	_summary.visible = false
	content.add_child(_summary)
	_summary_text = CreamUI.label("", 19, CreamUI.TEXT, true)
	_summary.add_child(_summary_text)
	add_button("Start Ride", _begin_ride, true)
	add_continue("Finish")
	_refresh_readout()

func _add_row(parent: VBoxContainer, text: String, min_v: float, max_v: float, step: float, value: float, on_change: Callable) -> HSlider:
	var row := CreamUI.hbox(14)
	parent.add_child(row)
	var name_label := CreamUI.label(text, 20)
	name_label.custom_minimum_size = Vector2(260, 0)
	row.add_child(name_label)
	var slider := HSlider.new()
	slider.min_value = min_v
	slider.max_value = max_v
	slider.step = step
	slider.value = value
	slider.custom_minimum_size = Vector2(330, 26)
	slider.add_theme_stylebox_override("slider", CreamUI.style(Color("#EFE4CB"), CreamUI.BORDER_DARK, 8, 6, 2))
	slider.add_theme_stylebox_override("grabber_area", CreamUI.style(Color("#9CC7AE"), CreamUI.BORDER_DARK, 8, 6, 2))
	row.add_child(slider)
	var readout := CreamUI.label("", 19, CreamUI.TEXT_SOFT)
	readout.custom_minimum_size = Vector2(90, 0)
	row.add_child(readout)
	var apply := func(v: float) -> void:
		readout.text = "%.2f" % v
		on_change.call(v)
	slider.value_changed.connect(apply)
	apply.call(value)
	return slider

func _begin_ride() -> void:
	if _running or _solved:
		return
	_running = true
	closable = false
	_t = 0.0
	_pos = _s0
	_vel = 0.0
	_acc = 0.0
	_peak = 0.0
	_phase = 0
	_samples.clear()
	_s_samples.clear()
	_a_samples.clear()
	_auto_brake_set = false
	_s0_slider.editable = false
	_accel_slider.editable = false
	_vmax_slider.editable = false
	_time_slider.editable = false
	_status.text = "Riding..."
	_summary.visible = false

func _process(delta: float) -> void:
	if not _running:
		return
	_step(delta)

func _step(delta: float) -> void:
	if not _running:
		return
	_t += delta
	match _phase:
		0:
			_acc = _accel
			_vel = min(_vel + _acc * delta, _vmax)
			_pos += _vel * delta
			if _t >= _pedal_time or _vel >= _vmax:
				_phase = 1
				_acc = 0.0
		1:
			_acc = 0.0
			_pos += _vel * delta
			if _vel < 0.05:
				_finish_ride()
				return
			if _pos > distance + 25.0:
				_finish_ride()
				return
			if distance - _pos <= brake_unlock_dist:
				_phase = 2
				_unlock_brake()
		2:
			_acc = -_brake
			_vel = max(_vel - _brake * delta, 0.0)
			_pos += _vel * delta
			if _vel <= 0.25:
				_vel = 0.0
				_acc = 0.0
				_phase = 3
				_finish_ride()
	_peak = maxf(_peak, _vel)
	_push_sample()
	_move_bike(delta)
	_refresh_readout()

func _unlock_brake() -> void:
	_brake_slider.editable = true
	_brake_note.text = "Brake now: the stop line is inside 50 m. Pick a deceleration that lands on the line."

func _push_sample() -> void:
	var point := Vector2(_t, _vel)
	if _samples.size() == 0 or _samples[-1].x < point.x - 0.02:
		_samples.append(point)
	if _samples.size() > 240:
		_samples.pop_front()
	_graph.set_x_max(max(_t, 1.0))
	_graph.set_lines([{"points": PackedVector2Array(_samples), "color": CreamUI.ACCENT}])
	_s_samples.append(Vector2(_t, _pos))
	_a_samples.append(Vector2(_t, _acc))
	if _s_samples.size() > 240:
		_s_samples.pop_front()
	if _a_samples.size() > 240:
		_a_samples.pop_front()
	if _graph_s != null and _graph_a != null:
		_graph_s.set_x_max(max(_t, 1.0))
		_graph_a.set_x_max(max(_t, 1.0))
		_graph_s.set_lines([{"points": PackedVector2Array(_s_samples), "color": CreamUI.ACCENT}])

func _refresh_readout() -> void:
	_readout.text = "t %.1f s   s %.1f m   v %.2f m/s   a %.2f m/s2" % [_t, _pos, _vel, _acc]

func _move_bike(delta: float) -> void:
	if bike == null:
		return
	var ratio: float = clampf(_pos / maxf(distance, 0.01), 0.0, 1.2)
	bike.global_position = start_pos.lerp(end_pos, ratio)
	var spin: float = _vel * delta / maxf(wheel_radius, 0.05)
	for wheel_name in ["WheelF", "WheelR"]:
		var wheel := bike.find_child(wheel_name, true, false)
		if wheel is Node3D:
			(wheel as Node3D).rotate_object_local(Vector3.RIGHT, spin)

func _finish_ride() -> void:
	_running = false
	closable = true
	var error: float = _pos - distance
	var ok: bool = absf(error) <= 3.0
	print("CH3 GLBB RESULT %s STOP %.2f TARGET %.2f ERROR %.2f OK %s" % [route_name, _pos, distance, error, str(ok)])
	_s0_slider.editable = true
	_accel_slider.editable = true
	_vmax_slider.editable = true
	_time_slider.editable = true
	if ok:
		_solved = true
		_status.text = "On the line. Ride complete."
		_summary.visible = true
		_summary_text.text = "Full kinematics table\ns0 %.1f m | a %.2f m/s2 | vmax %.1f m/s | pedal %.1f s | brake %.2f m/s2\npeak %.2f m/s | stop %.2f m | target %.1f m | error %.2f m" % [_s0, _accel, _vmax, _pedal_time, _brake, _peak, _pos, distance, error]
		_graph.set_lines([{"points": PackedVector2Array(_samples), "color": CreamUI.ACCENT}])
		print("CH3 GLBB PASS %s" % route_name)
	else:
		_brake_slider.editable = false
		if error < 0.0:
			_status.text = "Stopped short by %.1f m. Pedal longer, raise vmax, or brake later." % abs(error)
		else:
			_status.text = "Overshot by %.1f m. Try braking earlier or lowering acceleration time." % error
		await get_tree().create_timer(1.2).timeout
		_reset_ride()

func _reset_ride() -> void:
	_t = 0.0
	_pos = 0.0
	_vel = 0.0
	_acc = 0.0
	_phase = 0
	_samples.clear()
	_s_samples.clear()
	_a_samples.clear()
	_graph.set_lines([])
	if _graph_s != null:
		_graph_s.set_lines([])
	if _graph_a != null:
		_graph_a.set_lines([])
	_brake_slider.editable = false
	_brake_note.text = "Braking unlocks once you are inside 50 m of the stop line."
	_refresh_readout()
	if bike != null:
		bike.global_position = start_pos

func _set_controls(s0: float, accel: float, vmax: float, pedal: float) -> void:
	_s0 = s0
	_accel = accel
	_vmax = vmax
	_pedal_time = pedal
	_s0_slider.value = s0
	_accel_slider.value = accel
	_vmax_slider.value = vmax
	_time_slider.value = pedal

func _set_brake(value: float) -> void:
	_brake = clamp(value, 0.2, 3.0)
	_brake_slider.value = _brake

func _autoplay() -> void:
	await get_tree().process_frame
	var peak: float = minf(6.0, sqrt(2.0 * 0.70 * brake_unlock_dist))
	var guard_plan := 0
	while peak * peak / (2.0 * 0.6) >= max(distance - brake_unlock_dist, 0.5) and guard_plan < 20:
		peak *= 0.8
		guard_plan += 1
	var pedal: float = clampf(peak / 0.6, 0.5, 10.0)
	print("CH3 GLBB PLAN %s peak=%.2f pedal=%.1f unlock=%.1f" % [route_name, peak, pedal, brake_unlock_dist])
	_set_controls(0.0, 0.6, peak, pedal)
	_begin_ride()
	var guard := 0
	while _running and guard < 6000:
		if _phase == 2 and not _auto_brake_set:
			var remaining: float = maxf(distance - _pos, 0.2)
			_set_brake(_vel * _vel / (2.0 * remaining))
			print("CH3 GLBB AUTOBRAKE %s %.2f" % [route_name, _brake])
			_auto_brake_set = true
		_step(1.0 / 60.0)
		guard += 1
	if _solved:
		close(1)
	else:
		print("CH3 GLBB AUTOPLAY FAILED %s" % route_name)
		close(0)

