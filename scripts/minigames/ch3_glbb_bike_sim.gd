class_name Ch3GlbbBikeSim
extends MinigameBase

## Chapter 3 physics demo: the four GLBB controls from the original build.
## The rider sets the start offset, the acceleration, the velocity limit and
## the pedalling time, starts the ride and watches those four numbers move the
## bike. Braking is the negative half of the acceleration slider and unlocks
## once the stop line is close. A miss never blocks the story: it explains
## what went wrong, resets the bike to 0 m so the numbers can be adjusted, and
## the physical Escape key skips the demo outright.

const ACCEL_MAX := 2.0
const ACCEL_MIN := -2.0
const SPEED_MIN := 3.0
const SPEED_MAX := 14.0
const PEDAL_MIN := 0.5
const PEDAL_MAX := 12.0
const START_MAX := 20.0
const STOP_WINDOW := 3.0
const BRAKE_UNLOCK_MAX := 50.0

var route_name := ""
var start_pos := Vector3.ZERO
var end_pos := Vector3.ZERO
var distance := 100.0
var s0_max := START_MAX
var brake_unlock_dist := BRAKE_UNLOCK_MAX
var bike: Node3D

var _phase := "setup" # setup | ride | stopped | missed
var _pos := 0.0
var _speed := 0.0
var _time := 0.0
var _pedal_left := 0.0
var _braking := false
var _unlocked := false
var _solved := false
var _auto_brake := false

var _s0 := 0.0
var _accel := 1.0
var _vmax := 8.0
var _pedal_time := 4.0

var _s0_slider: HSlider
var _accel_slider: HSlider
var _vmax_slider: HSlider
var _time_slider: HSlider
var _readouts := {}
var _bar: ProgressBar
var _readout: Label
var _hint: Label
var _result: Label
var _start_button: Button
var _finish_button: Button

func setup(route: String, start: Vector3, end: Vector3, start_max: float) -> void:
	route_name = route
	start_pos = start
	end_pos = end
	distance = maxf(start.distance_to(end), 1.0)
	s0_max = maxf(start_max, 0.0)
	if s0_max <= 0.0:
		s0_max = START_MAX
	# The stop line is the destination: the negative half of the acceleration
	# slider unlocks within this distance, capped so short rides still work.
	brake_unlock_dist = clampf(distance * 0.45, 6.0, minf(BRAKE_UNLOCK_MAX, distance * 0.8))

func attach_bike(node: Node3D) -> void:
	bike = node
	if bike == null:
		return
	bike.global_position = start_pos
	var delta := end_pos - start_pos
	if Vector2(delta.x, delta.z).length() > 0.05:
		bike.rotation.y = atan2(delta.x, delta.z)

func _init() -> void:
	card_anchor = "center"
	shade_alpha = 0.26

func _build() -> void:
	header("Bike ride", "%s - %.0f m. Set the four GLBB controls, then start the ride. This is a physics demo, not a test." % [route_name, distance])
	content.add_child(CreamUI.label("s = s0 + v0 t + 1/2 a t^2. The stop line is the destination; you cannot lose the story here.", 19, CreamUI.TEXT_SOFT, true))
	_s0_slider = _add_control("Initial position (s0)", 0.0, s0_max, 1.0, _s0)
	_s0_slider.value_changed.connect(_on_s0_changed)
	_accel_slider = _add_control("Acceleration (a)", 0.0, ACCEL_MAX, 0.1, _accel)
	_accel_slider.value_changed.connect(_on_accel_changed)
	_vmax_slider = _add_control("Velocity limit (v_max)", SPEED_MIN, SPEED_MAX, 0.5, _vmax)
	_vmax_slider.value_changed.connect(_on_vmax_changed)
	_time_slider = _add_control("Acceleration time (t)", PEDAL_MIN, PEDAL_MAX, 0.5, _pedal_time)
	_time_slider.value_changed.connect(_on_time_changed)
	_refresh_readouts()
	_bar = ProgressBar.new()
	_bar.custom_minimum_size = Vector2(860, 18)
	_bar.max_value = distance
	_bar.value = 0.0
	_bar.show_percentage = false
	content.add_child(_bar)
	var ends := CreamUI.hbox(10)
	content.add_child(ends)
	ends.add_child(CreamUI.label("START", 16, CreamUI.TEXT_SOFT))
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ends.add_child(gap)
	ends.add_child(CreamUI.label("STOP LINE", 16, CreamUI.ACCENT))
	_readout = CreamUI.label("", 20, CreamUI.TEXT)
	content.add_child(_readout)
	_hint = CreamUI.label("", 18, CreamUI.TEXT_SOFT, true)
	_hint.custom_minimum_size = Vector2(880, 0)
	content.add_child(_hint)
	_result = CreamUI.label("", 20, CreamUI.TEXT, true)
	_result.custom_minimum_size = Vector2(880, 0)
	content.add_child(_result)
	_start_button = add_button("Start riding", _start_ride, true)
	_finish_button = add_button("Finish", func() -> void: close(1), true)
	_finish_button.visible = false
	_hint.text = "Pedal for t seconds, then coast. Braking unlocks on the negative half of the acceleration slider near the line."
	_update_ui()

func _add_control(caption: String, minimum: float, maximum: float, step: float, value: float) -> HSlider:
	var row := CreamUI.hbox(14)
	content.add_child(row)
	var caption_label := CreamUI.label(caption, 21, CreamUI.TEXT)
	caption_label.custom_minimum_size = Vector2(300, 0)
	row.add_child(caption_label)
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = step
	slider.value = value
	slider.custom_minimum_size = Vector2(360, 28)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.add_theme_stylebox_override("slider", CreamUI.style(Color("#EFE4CB"), CreamUI.BORDER_DARK, 8, 6, 2))
	slider.add_theme_stylebox_override("grabber_area", CreamUI.style(Color("#9CC7AE"), CreamUI.BORDER_DARK, 8, 6, 2))
	row.add_child(slider)
	var readout := CreamUI.label("", 20, CreamUI.ACCENT)
	readout.custom_minimum_size = Vector2(150, 0)
	readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(readout)
	_readouts[slider] = readout
	return slider

func _refresh_readouts() -> void:
	if _readouts.has(_s0_slider):
		_readouts[_s0_slider].text = "%.0f m" % _s0
	if _readouts.has(_accel_slider):
		_readouts[_accel_slider].text = "%+.1f m/s2" % _accel
	if _readouts.has(_vmax_slider):
		_readouts[_vmax_slider].text = "%.1f m/s" % _vmax
	if _readouts.has(_time_slider):
		_readouts[_time_slider].text = "%.1f s" % _pedal_time

func _on_s0_changed(value: float) -> void:
	if _phase == "ride":
		return
	_s0 = value
	_refresh_readouts()

func _on_accel_changed(value: float) -> void:
	_accel = value
	if _phase != "ride" and _accel < 0.0:
		# Locked until the brake zone: the slider cannot go negative early.
		_accel = 0.0
		_accel_slider.set_value_no_signal(0.0)
	_refresh_readouts()
	if _phase == "ride" and _accel < 0.0:
		_braking = true

func _on_vmax_changed(value: float) -> void:
	_vmax = value
	_refresh_readouts()

func _on_time_changed(value: float) -> void:
	_pedal_time = value
	_refresh_readouts()

func _start_ride() -> void:
	if _phase == "ride":
		return
	if _accel <= 0.01:
		_result.text = "Acceleration is zero, so the bike never moves. Push the acceleration slider to the right first."
		return
	_pos = clampf(_s0, 0.0, maxf(distance - 1.0, 0.0))
	_speed = 0.0
	_time = 0.0
	_pedal_left = _pedal_time
	_braking = false
	_phase = "ride"
	_result.text = ""
	_start_button.visible = false
	_finish_button.visible = false
	_set_sliders_enabled(false)
	_update_bike()
	_update_ui()

func _process(delta: float) -> void:
	_step(delta)

func _step(delta: float) -> void:
	if _phase != "ride":
		return
	_time += delta
	var remaining := distance - _pos
	if not _unlocked and remaining <= brake_unlock_dist:
		_unlock_brake()
	var a := 0.0
	# The walkthrough brakes by physics as soon as the zone opens; a player
	# brakes by pulling the slider into its negative half.
	if _unlocked and (_auto_brake or _accel < 0.0):
		_braking = true
	if _braking and _auto_brake:
		# The walkthrough brakes by physics, not by a guessed number.
		_accel = -clampf(_speed * _speed / (2.0 * maxf(remaining, 0.05)), 0.2, absf(ACCEL_MIN))
		_accel_slider.set_value_no_signal(_accel)
		_refresh_readouts()
		a = _accel
	elif _braking:
		a = _accel
	elif _pedal_left > 0.0:
		a = _accel
		_pedal_left = maxf(_pedal_left - delta, 0.0)
	_speed = clampf(_speed + a * delta, 0.0, _vmax)
	_pos += _speed * delta
	_update_bike()
	_update_ui()
	if _pos > distance + STOP_WINDOW:
		_finish_ride()
		return
	if _speed <= 0.001 and _time > 0.2:
		_finish_ride()

func _unlock_brake() -> void:
	_unlocked = true
	_accel_slider.min_value = ACCEL_MIN
	# The rider has to be able to reach the negative half, so the only control
	# that switches back on mid-ride is the acceleration slider.
	_accel_slider.editable = true
	_hint.text = "Brake zone. Drag a left (negative) to brake: stopping needs about v^2 / (2 x |a|) metres. Release it to coast."

func _finish_ride() -> void:
	var error := _pos - distance
	_solved = absf(error) <= STOP_WINDOW
	print("CH3 GLBB RESULT route=%s distance=%.1f stop=%.1f error=%.1f ok=%s" % [route_name, distance, _pos, error, str(_solved)])
	_speed = 0.0
	_set_sliders_enabled(true)
	_finish_button.visible = true
	if _solved:
		_phase = "stopped"
		_result.text = "Stopped %.1f m from the line, inside the +/-%.0f m stop window. s = s0 + v0 t + 1/2 a t^2, and the bike ends at the gate." % [absf(error), STOP_WINDOW]
		_hint.text = "Braking distance = speed^2 / (2 x brake strength). Story progress does not depend on this demo."
	else:
		_phase = "missed"
		if error < 0.0:
			_result.text = "Stopped short! You stopped %.1f m before the line. Pedal longer, brake later or raise the acceleration." % absf(error)
		else:
			_result.text = "Overshot! Try braking earlier or lowering acceleration time."
		_hint.text = "The bike resets to 0 m so the four numbers can be adjusted."
		_reset_ride()
	_update_ui()

func _reset_ride() -> void:
	_pos = 0.0
	_speed = 0.0
	_time = 0.0
	_pedal_left = 0.0
	_braking = false
	_unlocked = false
	_auto_brake = false
	_phase = "setup"
	_accel_slider.min_value = 0.0
	_accel_slider.editable = true
	if _accel < 0.0:
		_accel = 0.0
		_accel_slider.set_value_no_signal(0.0)
	_start_button.visible = true
	_finish_button.visible = true
	_refresh_readouts()
	_update_bike()

func _set_sliders_enabled(on: bool) -> void:
	for slider in [_s0_slider, _vmax_slider, _time_slider]:
		if slider:
			slider.editable = on
	if _accel_slider:
		# Braking is the negative half of this slider, so it stays live once
		# the brake zone has opened even while the bike is moving.
		_accel_slider.editable = on or _unlocked

func _update_ui() -> void:
	if _bar == null:
		return
	_bar.max_value = distance
	_bar.value = clampf(_pos, 0.0, distance)
	var remaining := maxf(distance - _pos, 0.0)
	if _readout:
		_readout.text = "Distance left: %.0f m  |  Speed: %.1f m/s  |  Ride time: %.1f s  |  a = %+.1f m/s2" % [remaining, _speed, _time, _accel]

func _update_bike() -> void:
	if bike == null:
		return
	var ratio := clampf(_pos / distance, 0.0, 1.15)
	bike.global_position = start_pos.lerp(end_pos, ratio)

## Automated walkthrough: pick a pedal plan that lands on the line, then let
## the same step function drive the bike. The plan is simulated first so the
## harness can never sit through a missed stop.
func _autoplay() -> void:
	await get_tree().process_frame
	var plan := _plan_autopilot()
	if plan.is_empty():
		_test_close(1)
		return
	_accel = float(plan["accel"])
	_vmax = float(plan["vmax"])
	_pedal_time = float(plan["pedal"])
	_accel_slider.set_value_no_signal(_accel)
	_vmax_slider.set_value_no_signal(_vmax)
	_time_slider.set_value_no_signal(_pedal_time)
	_s0_slider.set_value_no_signal(0.0)
	_s0 = 0.0
	_refresh_readouts()
	_auto_brake = true
	_start_ride()
	var guard := 0
	while _phase == "ride" and guard < 12000:
		_step(1.0 / 60.0)
		guard += 1
	_test_close(1)

func _plan_autopilot() -> Dictionary:
	for accel in [1.0, 1.4, 0.8, 0.6]:
		for vmax in [8.0, 9.0, 10.0, 7.0, 11.0]:
			for pedal in [4.0, 5.0, 3.0, 6.0, 2.5]:
				if _simulate(accel, vmax, pedal):
					return {"accel": accel, "vmax": vmax, "pedal": pedal}
	return {}

## Pure replay of the step function with the automatic brake, used only to
## choose the autoplay numbers. Returns true when the bike stops on the line.
func _simulate(accel: float, vmax: float, pedal: float) -> bool:
	var dt := 1.0 / 60.0
	var pos := 0.0
	var speed := 0.0
	var pedal_left := pedal
	var braking := false
	var brake := 0.0
	for step in range(9000):
		var remaining := distance - pos
		var a := 0.0
		if braking:
			a = -brake
		elif pedal_left > 0.0:
			a = accel
			pedal_left = maxf(pedal_left - dt, 0.0)
		elif remaining <= brake_unlock_dist and speed > 0.0:
			braking = true
			brake = clampf(speed * speed / (2.0 * maxf(remaining, 0.05)), 0.2, absf(ACCEL_MIN))
			a = -brake
		speed = clampf(speed + a * dt, 0.0, vmax)
		pos += speed * dt
		if pos > distance + STOP_WINDOW:
			return false
		if speed <= 0.001 and step > 2:
			return absf(pos - distance) <= STOP_WINDOW * 0.5
	return false
