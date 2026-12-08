class_name Ch1BatteryChemDemo
extends MinigameBase

## Chemistry: the lithium-ion pack as a galvanic cell. Animated Li+ ions cross
## the electrolyte while electrons travel the external circuit.

class CellView extends Control:
	var flow := 0.0
	func _process(delta: float) -> void:
		flow += delta
		queue_redraw()
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#FFFDF3"))
		draw_rect(Rect2(Vector2.ZERO, size), Color("#E7D9BE"), false, 2.0)
		var left := size.x * 0.24
		var right := size.x * 0.76
		var top := size.y * 0.34
		var bottom := size.y * 0.86
		draw_rect(Rect2(left - 26.0, top, 52.0, bottom - top), Color("#C97A5F"))
		draw_rect(Rect2(right - 22.0, top, 44.0, bottom - top), Color("#6E8FB8"))
		draw_rect(Rect2(left, top, right - left, bottom - top), Color(0.90, 0.93, 0.90, 0.75))
		draw_rect(Rect2(left, top, right - left, bottom - top), Color("#BCC9BE"), false, 1.5)
		var sep := (left + right) * 0.5
		draw_line(Vector2(sep, top + 8.0), Vector2(sep, bottom - 8.0), Color("#9EA99C"), 3.0)
		draw_string(ThemeDB.fallback_font, Vector2(left - 44.0, top - 12.0), "Anode (-)", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#A9714F"))
		draw_string(ThemeDB.fallback_font, Vector2(right - 26.0, top - 12.0), "Cathode (+)", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#4F6E8C"))
		draw_string(ThemeDB.fallback_font, Vector2(sep - 46.0, bottom + 22.0), "electrolyte", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#7C8A7E"))
		for i in range(9):
			var t := fposmod(flow * 0.28 + float(i) / 9.0, 1.0)
			var point := Vector2(lerpf(left + 12.0, right - 12.0, t), top + 22.0 + float(i % 3) * 34.0)
			draw_circle(point, 6.0, Color("#5B7B8C"))
			draw_string(ThemeDB.fallback_font, point + Vector2(-11.0, 5.0), "Li+", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#FFFDF3"))
		var wire_y := top - 34.0
		draw_line(Vector2(left, top), Vector2(left, wire_y), Color("#8A7A62"), 3.0)
		draw_line(Vector2(left, wire_y), Vector2(right, wire_y), Color("#8A7A62"), 3.0)
		draw_line(Vector2(right, wire_y), Vector2(right, top), Color("#8A7A62"), 3.0)
		draw_rect(Rect2(size.x * 0.5 - 34.0, wire_y - 20.0, 68.0, 40.0), Color("#E2D2B4"))
		draw_rect(Rect2(size.x * 0.5 - 34.0, wire_y - 20.0, 68.0, 40.0), Color("#B6A88E"), false, 1.5)
		draw_string(ThemeDB.fallback_font, Vector2(size.x * 0.5 - 26.0, wire_y + 7.0), "laptop", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#5B4636"))
		for i in range(7):
			var t := fposmod(flow * 0.42 + float(i) / 7.0, 1.0)
			var x := lerpf(right, left, t)
			draw_circle(Vector2(x, wire_y), 4.6, Color("#C9A84C"))
		draw_string(ThemeDB.fallback_font, Vector2(12, size.y - 12), "electrons e- travel anode -> external circuit -> cathode", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#8A7A62"))

var _cell: CellView

func _build() -> void:
	min_skip_seconds = 5.0
	header("The Battery: A Galvanic Cell", "Chemistry: spontaneous redox reactions push electrons through the laptop while Li+ ions cross the electrolyte.")
	_cell = CellView.new()
	_cell.custom_minimum_size = Vector2(880, 268)
	content.add_child(_cell)
	content.add_child(CreamUI.label("Oxidation at the anode releases electrons. Reduction at the cathode accepts them, so chemical energy becomes electrical energy.", 19, CreamUI.TEXT, true))
	content.add_child(CreamUI.label("After many cycles the electrodes hold less charge, which is why this pack reports 48% health. Lithium, nickel and cobalt are recoverable, so the pack belongs in a recycling bin, never a bin for mixed waste.", 19, CreamUI.TEXT_SOFT, true))
	add_continue("I understand the cell")
