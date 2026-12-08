extends Control

## Tiny FPS sparkline for the debug overlay. Owns its own drawing so the
## overlay panel only has to push one number per refresh.

const CAPACITY := 160
const GRID_FPS := [30.0, 60.0, 120.0, 144.0, 240.0]

var _samples: PackedFloat32Array = PackedFloat32Array()
var _ceiling := 60.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(0.0, 44.0)

func push_sample(fps: float) -> void:
	_samples.append(maxf(fps, 0.0))
	while _samples.size() > CAPACITY:
		_samples.remove_at(0)
	var top := 60.0
	for v in _samples:
		top = maxf(top, v)
	_ceiling = ceilf(top / 30.0) * 30.0
	queue_redraw()

func clear() -> void:
	_samples.clear()
	_ceiling = 60.0
	queue_redraw()

func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	draw_rect(rect, Color(0.0, 0.0, 0.0, 0.28))
	for raw_target in GRID_FPS:
		var target := float(raw_target)
		if target > _ceiling + 0.1:
			continue
		var y := size.y * (1.0 - target / _ceiling)
		var col := Color(1.0, 1.0, 1.0, 0.07)
		if is_equal_approx(target, 60.0):
			col = Color(0.85, 0.75, 0.35, 0.25)
		draw_line(Vector2(0.0, y), Vector2(size.x, y), col, 1.0)
	if _samples.size() < 2:
		return
	var pts := PackedVector2Array()
	var n := _samples.size()
	var denom := float(maxi(CAPACITY - 1, 1))
	var offset := CAPACITY - n
	for i in range(n):
		var x := size.x * float(offset + i) / denom
		var y := size.y * (1.0 - clampf(_samples[i] / _ceiling, 0.0, 1.0))
		pts.append(Vector2(x, y))
	var last := _samples[n - 1]
	var color := Color("#8fe08a")
	if last < 30.0:
		color = Color("#ff7b72")
	elif last < 55.0:
		color = Color("#e7c86b")
	draw_polyline(pts, color, 1.5, true)
	draw_circle(pts[n - 1], 2.0, color)
