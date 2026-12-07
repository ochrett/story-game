class_name Ch1HddPhysicsDemo
extends MinigameBase

## Physics 12.5 - magnetic storage and electromagnetic induction. This is a
## short animated cutscene, not a report or a quiz: the platter, the voice-coil
## arm, the domains and the induced-voltage pulses carry the explanation while
## four captions advance on their own.

const SCENES := [
	{"title": "A stack of spinning platters",
		"body": "Inside the laptop, glass platters spin at thousands of revolutions per minute. A thin ferromagnetic film on each platter stores the data."},
	{"title": "Writing a bit with an electromagnet",
		"body": "Current in the head coil creates a magnetic field. It flips the domain underneath one way for a 1 and the other way for a 0."},
	{"title": "Reading with Faraday's law",
		"body": "Magnetised domains sweep under the head and the flux changes. That changing flux induces a voltage pulse, and the pulses decode back into bits."},
	{"title": "Why this drive clicks",
		"body": "The arm jams, so the flux stops changing and no pulses reach the head. The SSD beside it keeps its bits as charge, with no moving parts to stall."},
]
const SCENE_SECONDS := 7.0

class HddView extends Control:
	var scene := 0
	var phase := 0.0

	func _process(delta: float) -> void:
		phase += delta
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		draw_rect(Rect2(Vector2.ZERO, size), Color("#FFFDF3"), true)
		draw_rect(Rect2(Vector2.ZERO, size), Color("#E7D9BE"), false, 2.0)
		draw_rect(Rect2(12, 12, w - 24, h - 24), Color("#F4ECDA"), true)
		draw_rect(Rect2(12, 12, w - 24, h - 24), Color("#DCCDB3"), false, 1.0)
		draw_string(ThemeDB.fallback_font, Vector2(24, 34), "laptop HDD - cutaway", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#8A7A62"))
		draw_string(ThemeDB.fallback_font, Vector2(24, 56), "warm red = north pole    cool blue = south pole", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#8A7A62"))
		var centre := Vector2(300.0, 176.0)
		var radius := 116.0
		var spin := phase * (0.55 if scene < 3 else 0.10)
		draw_circle(centre + Vector2(6, 8), radius + 6.0, Color(0.55, 0.47, 0.36, 0.10))
		draw_circle(centre, radius + 5.0, Color("#CFC3AA"))
		draw_circle(centre, radius, Color("#EAE4D7"))
		for ring in range(1, 5):
			var rr := radius * float(ring) / 4.0
			draw_arc(centre, rr, 0.0, TAU, 64, Color("#C9BFA9"), 1.2, true)
		for ring in range(4):
			var rr := 34.0 + float(ring) * 22.0
			for i in range(16):
				var ang := spin * (1.0 + float(ring) * 0.18) + TAU * float(i) / 16.0
				var pole := Color("#C97A5F") if (i + ring) % 2 == 0 else Color("#6E8FB8")
				var dot := centre + Vector2(cos(ang), sin(ang)) * rr
				draw_circle(dot, 3.2, pole)
		draw_circle(centre, 12.0, Color("#B6A88E"))
		draw_circle(centre, 5.0, Color("#8A7A62"))
		var pivot := Vector2(612.0, 78.0)
		var sweep := sin(phase * 0.8) * 0.05
		if scene == 3:
			sweep = sin(phase * 14.0) * 0.025
		var arm_angle := 2.82 + sweep
		var arm_len := 222.0
		var head := pivot + Vector2(cos(arm_angle), sin(arm_angle)) * arm_len
		draw_line(pivot, head, Color("#7E6D55"), 12.0)
		draw_line(pivot, head, Color("#A79374"), 6.0)
		draw_circle(pivot, 15.0, Color("#9C8A6D"))
		draw_circle(pivot, 7.0, Color("#5B4636"))
		draw_rect(Rect2(head - Vector2(10, 7), Vector2(20, 14)), Color("#5B6F7A"), true)
		draw_circle(head, 4.0, Color("#F4D58A") if scene != 3 else Color("#C96A50"))
		if scene == 0:
			_label(Vector2(628.0, 44.0), "voice-coil arm", Color("#7C6A50"))
			draw_line(Vector2(678, 48), pivot + Vector2(12, -12), Color("#B6A88E"), 1.2)
		elif scene == 1:
			for i in range(3):
				draw_arc(head, 18.0 + float(i) * 9.0, -0.9, 0.7, 20, Color(0.79, 0.48, 0.35, 0.65 - float(i) * 0.12), 2.0)
			_label(Vector2(628.0, 250.0), "write head flips domains", Color("#A9714F"))
			_label(Vector2(628.0, 276.0), "1  =  north     0  =  south", Color("#5B4636"))
		elif scene == 2:
			var left := 628.0
			var mid := 212.0
			draw_line(Vector2(left, mid), Vector2(w - 26.0, mid), Color("#CBD5DC"), 1.0)
			var prev := Vector2.ZERO
			for i in range(90):
				var x := left + (w - 40.0 - left) * float(i) / 89.0
				var pulse := sin(float(i) * 0.55 + phase * 5.0) * (9.0 if (i / 12) % 2 == 0 else 2.0)
				var point := Vector2(x, mid - pulse)
				if i > 0:
					draw_line(prev, point, Color("#5B7B8C"), 2.0)
				prev = point
			_label(Vector2(left, 238.0), "induced voltage pulses", Color("#4F6E8C"))
			_label(Vector2(left, 266.0), "... 1  0  1  1  0 ...", Color("#5B4636"))
		else:
			for i in range(3):
				var r := 24.0 + float(i) * 16.0
				draw_arc(head, r, -0.8 + float(i) * 0.25, 0.5 + float(i) * 0.25, 16, Color(0.78, 0.32, 0.24, 0.7), 2.4)
			_label(Vector2(628.0, 128.0), "CLICK", Color("#B04334"))
			_label(Vector2(628.0, 156.0), "arm jammed, no flux change", Color("#B04334"))
			draw_rect(Rect2(654, 206, 168, 64), Color("#E6EDE8"), true)
			draw_rect(Rect2(654, 206, 168, 64), Color("#9DB5A6"), false, 2.0)
			_label(Vector2(670, 230), "SSD", Color("#4F6E8C"))
			_label(Vector2(670, 252), "charge, no moving parts", Color("#6C7C70"))
		_label(Vector2(24, h - 18.0), "platter + ferromagnetic film", Color("#7C6A50"))

	func _label(at: Vector2, text: String, color: Color) -> void:
		draw_string(ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, color)

var _view: HddView
var _caption_title: Label
var _caption_body: Label
var _progress: Label
var _scene := -1
var _elapsed := 0.0
var _done := false

func _build() -> void:
	min_skip_seconds = 5.0
	header("Inside the Hard Drive", "Physics: a short visual explanation of magnetic storage, the head and Faraday's law.")
	_view = HddView.new()
	_view.custom_minimum_size = Vector2(880, 330)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(_view)
	_caption_title = CreamUI.label("", 22, CreamUI.NAVY)
	content.add_child(_caption_title)
	_caption_body = CreamUI.label("", 19, CreamUI.TEXT, true)
	_caption_body.custom_minimum_size = Vector2(880, 54)
	content.add_child(_caption_body)
	_progress = CreamUI.label("", 17, CreamUI.TEXT_SOFT)
	content.add_child(_progress)
	add_button("Watch again", _replay, false)
	add_continue("Back to the study desk")
	_show_scene(0)

func _process(delta: float) -> void:
	if _done:
		return
	_elapsed += delta
	var index := mini(int(_elapsed / SCENE_SECONDS), SCENES.size() - 1)
	if index != _scene:
		_show_scene(index)

func _show_scene(index: int) -> void:
	if index < 0 or index >= SCENES.size():
		return
	_scene = index
	_view.scene = index
	_view.phase = 0.0
	var row: Dictionary = SCENES[index]
	_caption_title.text = String(row["title"])
	_caption_body.text = String(row["body"])
	_progress.text = "Scene %d of %d" % [index + 1, SCENES.size()]
	if index == SCENES.size() - 1:
		_done = true
		GameState.set_flag("ch1_hdd_understood", true)

func _replay() -> void:
	_done = false
	_elapsed = 0.0
	_show_scene(0)

func _autoplay() -> void:
	await get_tree().create_timer(0.05).timeout
	_show_scene(SCENES.size() - 1)
	GameState.set_flag("ch1_hdd_understood", true)
	print("CH1 HDD CUTSCENE")
	_test_close(0)