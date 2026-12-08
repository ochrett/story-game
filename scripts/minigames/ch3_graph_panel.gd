class_name Ch3GraphPanel
extends Control

## Small Cream graph used by the Chapter 3 physics mini-games: axes, ticks,
## up to three polylines and a live readout. Everything is drawn, nothing is
## pre-baked, so the curves always match the numbers the player set.

var plot_title := ""
var value_label := ""
var x_max := 1.0
var y_min := 0.0
var y_max := 1.0
var lines: Array = []

func setup(p_title: String, p_y_label: String, p_y_min: float, p_y_max: float) -> void:
	plot_title = p_title
	value_label = p_y_label
	y_min = p_y_min
	y_max = p_y_max
	custom_minimum_size = Vector2(0, 96)
	queue_redraw()

func set_x_max(value: float) -> void:
	x_max = max(value, 0.1)
	queue_redraw()

func set_lines(p_lines: Array) -> void:
	lines = p_lines
	queue_redraw()

func _draw() -> void:
	var rect := Rect2(Vector2(42, 26), Vector2(maxf(size.x - 54, 20), maxf(size.y - 44, 20)))
	draw_rect(rect, Color(1, 1, 1, 0.55), true)
	draw_rect(rect, CreamUI.BORDER, false, 1.5)
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(6, 14), plot_title, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, CreamUI.TEXT_SOFT)
	draw_string(font, Vector2(6, size.y - 5), value_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, CreamUI.TEXT_SOFT)
	draw_string(font, Vector2(rect.end.x - 26, size.y - 5), "t (s)", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, CreamUI.TEXT_SOFT)
	for i in range(5):
		var t := float(i) / 4.0
		var y := rect.position.y + rect.size.y * t
		draw_line(Vector2(rect.position.x, y), Vector2(rect.end.x, y), Color(0.36, 0.28, 0.21, 0.14), 1.0)
		var label := "%0.1f" % lerp(y_max, y_min, t)
		draw_string(font, Vector2(4, y + 4), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, CreamUI.TEXT_SOFT)
	for line in lines:
		var points: PackedVector2Array = line.get("points", PackedVector2Array())
		var color: Color = line.get("color", CreamUI.ACCENT)
		if points.size() < 2:
			continue
		var mapped := PackedVector2Array()
		for point: Vector2 in points:
			var px: float = rect.position.x + clampf(point.x / maxf(x_max, 0.0001), 0.0, 1.0) * rect.size.x
			var norm: float = (point.y - y_min) / maxf(y_max - y_min, 0.0001)
			var py: float = rect.end.y - clampf(norm, 0.0, 1.0) * rect.size.y
			mapped.append(Vector2(px, py))
		draw_polyline(mapped, color, 2.0, true)

