class_name Ch1HddPhysicsDemo
extends MinigameBase

## Physics 12.5 - magnetic storage and electromagnetic induction. The exploded
## HDD mesh stays visible behind the card while the panel animates the platters,
## the voice-coil arm sweep and the live induced-voltage pulses.

const STEPS := [
	{"title": "1. Ferromagnetic storage",
		"body": "The platter carries a ferromagnetic film. Millions of microscopic domains keep their poles pointing one way or the other, and the two orientations are read as 0 and 1 long before any current flows."},
	{"title": "2. Writing with electromagnetism",
		"body": "Current through the coil in the read/write head creates a magnetic field. Where the field is strong enough it flips the domains underneath, so the head writes new bits along the track as the platter spins."},
	{"title": "3. Reading with Faraday and GMR",
		"body": "As magnetised domains sweep beneath the head, the magnetic flux through the head changes. Faradays law turns that changing flux into a voltage pulse, and a giant-magnetoresistance sensor decodes each pulse back into a bit."},
]

class PlatterView extends Control:
	var spin := 0.0
	var arm := 0.5
	var stalled := false
	func _process(delta: float) -> void:
		if not stalled:
			spin += delta * 2.4
		arm = 0.5 + 0.34 * sin(spin * 0.55)
		queue_redraw()
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#FFFDF3"))
		draw_rect(Rect2(Vector2.ZERO, size), Color("#E7D9BE"), false, 2.0)
		var centre := Vector2(size.x * 0.34, size.y * 0.52)
		for ring in range(4):
			var radius := 34.0 + float(ring) * 22.0
			draw_arc(centre, radius, 0.0, TAU, 64, Color("#D9D2C2"), 1.5)
			for i in range(18):
				var angle := spin * (1.0 + float(ring) * 0.35) + TAU * float(i) / 18.0
				var pole := Color("#C97A5F") if (i + ring) % 2 == 0 else Color("#6E8FB8")
				draw_circle(centre + Vector2(cos(angle), sin(angle)) * radius, 3.4, pole)
		draw_circle(centre, 9.0, Color("#B6A88E"))
		var pivot := Vector2(size.x * 0.74, size.y * 0.2)
		var angle2 := PI * 0.72 + arm * 0.55
		var arm_end := pivot + Vector2(cos(angle2), sin(angle2)) * 140.0
		draw_line(pivot, arm_end, Color("#8A7A62"), 6.0)
		draw_circle(pivot, 7.0, Color("#5B4636"))
		draw_circle(arm_end, 5.0, Color("#5B7B8C"))
		draw_string(ThemeDB.fallback_font, Vector2(14, size.y - 12), "warm red = North    cool blue = South", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#8A7A62"))
		if stalled:
			draw_string(ThemeDB.fallback_font, Vector2(centre.x + 150, centre.y + 78), "head stalled", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#A9714F"))

class WaveView extends Control:
	var phase := 0.0
	var amplitude := 1.0
	var stalled := false
	func _process(delta: float) -> void:
		if not stalled:
			phase += delta * 3.2
		queue_redraw()
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#F4F7F9"))
		draw_rect(Rect2(Vector2.ZERO, size), Color("#E7D9BE"), false, 2.0)
		var mid := size.y * 0.54
		draw_line(Vector2(10, mid), Vector2(size.x - 10, mid), Color("#CBD5DC"), 1.0)
		var prev := Vector2.ZERO
		for i in range(160):
			var x := 12.0 + (size.x - 24.0) * float(i) / 159.0
			var pulse := 0.0
			if not stalled:
				var gate := int((float(i) + phase * 6.0) / 22.0) % 3
				pulse = sin(float(i) * 0.42 + phase) * (0.62 if gate == 0 else 0.07)
			var point := Vector2(x, mid - pulse * amplitude * (size.y * 0.32))
			if i > 0:
				draw_line(prev, point, Color("#5B7B8C"), 2.2)
			prev = point
		draw_string(ThemeDB.fallback_font, Vector2(14, 20), "induced voltage V(t)  ->  bits", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#5B6B74"))

var _platter: PlatterView
var _wave: WaveView
var _step_title: Label
var _step_body: Label
var _status: Label
var _seen := {}
var _tested := false

func _build() -> void:
	header("Inside the Hard Drive", "Physics: ferromagnetic domains, the voice-coil arm and Faraday law on a spinning platter.")
	var views := CreamUI.hbox(10)
	content.add_child(views)
	_platter = PlatterView.new()
	_platter.custom_minimum_size = Vector2(560, 250)
	views.add_child(_platter)
	_wave = WaveView.new()
	_wave.custom_minimum_size = Vector2(310, 250)
	views.add_child(_wave)
	var nav := CreamUI.hbox(8)
	content.add_child(nav)
	for i in range(STEPS.size()):
		var button := CreamUI.button("Step %d" % (i + 1), 19, 150)
		var captured := i
		button.pressed.connect(func() -> void: _show_step(captured))
		nav.add_child(button)
	_step_title = CreamUI.label("", 21, CreamUI.NAVY)
	content.add_child(_step_title)
	_step_body = CreamUI.label("", 19, CreamUI.TEXT, true)
	_step_body.custom_minimum_size = Vector2(880, 62)
	content.add_child(_step_body)
	_status = CreamUI.label("", 19, CreamUI.ALERT, true)
	_status.custom_minimum_size = Vector2(880, 34)
	content.add_child(_status)
	add_button("Test the damaged drive", _test_drive, false)
	var done := add_continue("Back to the study desk")
	done.disabled = true
	done.name = "ContinueButton"
	_show_step(0)

func _autoplay() -> void:
	await get_tree().create_timer(0.05).timeout
	_show_step(0)
	_show_step(1)
	_show_step(2)
	_test_drive()
	if is_instance_valid(self):
		close(0)

func _show_step(index: int) -> void:
	var step: Dictionary = STEPS[index]
	_step_title.text = String(step["title"])
	_step_body.text = String(step["body"])
	_seen[index] = true
	_check_ready()

func _test_drive() -> void:
	_tested = true
	AudioManager.play_sfx("sfx_hdd_click.wav", -2.0)
	AudioManager.play_sfx("sfx_hdd_click.wav", -8.0)
	_platter.stalled = true
	_wave.stalled = true
	_status.text = "The arm sweeps, then jams against the platter: click, click, click. No steady flux change reaches the head, so there are no voltage pulses and no data. The SSD in the same laptop keeps its bits as charge, with no moving parts at all."
	_check_ready()

func _check_ready() -> void:
	if _seen.size() < STEPS.size() or not _tested:
		return
	GameState.set_flag("ch1_hdd_understood", true)
	var done := footer.get_node_or_null("ContinueButton") as Button
	if done:
		done.disabled = false
		done.grab_focus()
