class_name Ch3GlbbBikeSim
extends MinigameBase

## A one-button braking demo, not a quiz. The bike pedals at a fixed speed;
## the player only presses Brake near the stop line. The formula is shown in
## plain language, and a miss never blocks the story.

const CRUISE_SPEED := 10.0
const BRAKE_DECEL := 2.5
const SUCCESS_WINDOW := 8.0
const BRAKE_ANIMATION := 0.9

var route_name := ""
var start_pos := Vector3.ZERO
var end_pos := Vector3.ZERO
var distance := 100.0
var s0_max := 0.0
var brake_unlock_dist := 0.0
var wheel_radius := 0.34
var bike: Node3D

var _pos := 0.0
var _speed := CRUISE_SPEED
var _running := false
var _braking := false
var _solved := false
var _zone_announced := false
var _brake_from := 0.0
var _brake_to := 0.0
var _brake_t := 0.0
var _bar: ProgressBar
var _readout: Label
var _hint: Label
var _result: Label
var _start_button: Button
var _brake_button: Button
var _finish_button: Button
var _skip_button: Button

func setup(route: String, start: Vector3, end: Vector3, start_max: float) -> void:
	route_name = route
	start_pos = start
	end_pos = end
	distance = maxf(start.distance_to(end), 1.0)
	s0_max = start_max
	brake_unlock_dist = clampf(stopping_distance() + SUCCESS_WINDOW, 6.0, minf(50.0, distance * 0.8))

func attach_bike(node: Node3D) -> void:
	bike = node
	if bike == null:
		return
	bike.global_position = start_pos
	var delta := end_pos - start_pos
	if Vector2(delta.x, delta.z).length() > 0.05:
		bike.rotation.y = atan2(delta.x, delta.z)

func stopping_distance() -> float:
	return CRUISE_SPEED * CRUISE_SPEED / (2.0 * BRAKE_DECEL)

func _init() -> void:
	card_anchor = "center"
	shade_alpha = 0.26

func _build() -> void:
	header("Bike ride", "%s - %.0f m. A short physics demo, not a test. You cannot fail the story." % [route_name, distance])
	content.add_child(CreamUI.label("Steady pedalling. Brake once, near the stop line.", 22, CreamUI.TEXT))
	_bar = ProgressBar.new()
	_bar.custom_minimum_size = Vector2(820, 20)
	_bar.max_value = distance
	_bar.value = 0.0
	_bar.show_percentage = false
	content.add_child(_bar)
	var ends := CreamUI.hbox(10)
	content.add_child(ends)
	ends.add_child(CreamUI.label("START", 17, CreamUI.TEXT_SOFT))
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ends.add_child(gap)
	ends.add_child(CreamUI.label("STOP LINE", 17, CreamUI.ACCENT))
	_readout = CreamUI.label("", 21, CreamUI.TEXT)
	content.add_child(_readout)
	_hint = CreamUI.label("", 18, CreamUI.TEXT_SOFT, true)
	_hint.custom_minimum_size = Vector2(860, 0)
	content.add_child(_hint)
	_result = CreamUI.label("", 21, CreamUI.TEXT, true)
	_result.custom_minimum_size = Vector2(860, 0)
	content.add_child(_result)
	_start_button = add_button("Start riding", _start_ride, true)
	_brake_button = add_button("Brake", _brake_now, true)
	_brake_button.visible = false
	_finish_button = add_button("Finish", func() -> void: close(1), true)
	_finish_button.visible = false
	_skip_button = add_button("Skip demo", func() -> void: close(1), false)
	_update_ui()

func _start_ride() -> void:
	if _running or _braking or _solved:
		return
	_running = true
	_zone_announced = false
	_pos = 0.0
	_speed = CRUISE_SPEED
	_start_button.visible = false
	_start_button.disabled = true
	_brake_button.visible = true
	_finish_button.visible = false
	_result.text = ""
	_hint.text = "Pedal steadily. Watch the distance count down; the Brake button unlocks near the line."
	_update_ui()

func _process(delta: float) -> void:
	if _braking:
		_brake_t = minf(_brake_t + delta / BRAKE_ANIMATION, 1.0)
		_pos = lerpf(_brake_from, _brake_to, _brake_t)
		_speed = lerpf(CRUISE_SPEED, 0.0, _brake_t)
		_update_bike()
		_update_ui()
		if _brake_t >= 1.0:
			_finish_result()
		return
	if not _running:
		return
	_pos += _speed * delta
	if not _zone_announced and _pos >= distance - brake_unlock_dist:
		_zone_announced = true
		_hint.text = "Brake zone. Press Brake when about %.0f m remain." % stopping_distance()
	if _pos >= distance + 20.0:
		_missed_stop()
		return
	_update_bike()
	_update_ui()

func _brake_now() -> void:
	if not _running or _braking:
		return
	_running = false
	_braking = true
	_brake_from = _pos
	_brake_to = _pos + stopping_distance()
	_brake_t = 0.0
	_brake_button.visible = false
	_hint.text = "Braking..."

func _missed_stop() -> void:
	_running = false
	_braking = false
	_speed = 0.0
	_solved = false
	_brake_button.visible = false
	_result.text = "You rolled past the stop line. The ride still ends at the gate."
	_finish_button.visible = true
	_skip_button.visible = false
	_hint.text = "Story progress does not depend on this demo."
	print("CH3 GLBB RESULT route=%s distance=%.1f pos=%.1f ok=false" % [route_name, distance, _pos])

func _finish_result() -> void:
	_braking = false
	_running = false
	_speed = 0.0
	var error := _brake_to - distance
	_solved = absf(error) <= SUCCESS_WINDOW
	if _solved:
		_result.text = "Close enough: stopped %.1f m from the line. The ride ends at the gate." % absf(error)
	else:
		_result.text = "Missed the stop line by %.1f m, but the ride still ends at the gate." % absf(error)
	_finish_button.visible = true
	_skip_button.visible = false
	_hint.text = "Stopping distance = speed x speed / (2 x brake strength) = %.1f m. Story progress does not depend on this demo." % stopping_distance()
	_update_ui()
	print("CH3 GLBB RESULT route=%s distance=%.1f stop=%.1f error=%.1f ok=%s" % [route_name, distance, _brake_to, error, str(_solved)])

func _update_ui() -> void:
	if _bar == null:
		return
	_bar.max_value = distance
	_bar.value = clampf(_pos, 0.0, distance)
	var remaining := maxf(distance - _pos, 0.0)
	if _readout:
		_readout.text = "Distance left: %.0f m  |  Speed: %.0f m/s  |  Stop line: %.0f m" % [remaining, _speed, distance]
	if _brake_button and _brake_button.visible:
		_brake_button.disabled = _pos < distance - brake_unlock_dist
	if _hint and not _running and not _braking and not _solved and _start_button and _start_button.visible:
		_hint.text = "Stopping distance = speed x speed / (2 x brake strength) = %.1f m. Press Brake when about that far from the line." % stopping_distance()

func _update_bike() -> void:
	if bike == null:
		return
	var ratio := clampf(_pos / distance, 0.0, 1.15)
	bike.global_position = start_pos.lerp(end_pos, ratio)

func _autoplay() -> void:
	await get_tree().process_frame
	_start_ride()
	_pos = maxf(distance - stopping_distance(), 0.0)
	_update_bike()
	_brake_now()
	_pos = _brake_to
	_update_bike()
	_brake_t = 1.0
	_finish_result()
	close(1)
