class_name EndingCredits
extends CanvasLayer

## The last card of RUANG 10: moral value, credits, and the way back to the
## main menu. Shown by SceneFlow when the final chapter finishes.
signal finished

const FALLBACK_MORAL := "Technology is not only about having a device. It is about knowing what it costs, who it touches, and what we throw away."

var _timer := 0.0
var _closed := false

func _ready() -> void:
	layer = 45
	process_mode = Node.PROCESS_MODE_ALWAYS
	CreamUI.set_cursor(true)
	build()
	print("CH3 CREDITS SHOWN")

func build() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var shade := CreamUI.backdrop(CreamUI.BG_LIGHT)
	root.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var card := CreamUI.card(34, 26)
	card.custom_minimum_size = Vector2(880, 0)
	center.add_child(card)
	var column := CreamUI.vbox(6)
	card.add_child(column)
	column.add_child(CreamUI.title("RUANG 10", 56, CreamUI.TEXT))
	column.add_child(CreamUI.label("What We Throw Away", 24, CreamUI.TEXT_SOFT))
	column.add_child(CreamUI.spacer(8))
	var quote := CreamUI.label(_moral_text(), 21, CreamUI.TEXT, true)
	quote.custom_minimum_size = Vector2(800, 0)
	column.add_child(quote)
	column.add_child(CreamUI.spacer(8))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(800, 300)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var body := CreamUI.label(_credits_text(), 16, CreamUI.TEXT, true)
	body.custom_minimum_size = Vector2(770, 0)
	scroll.add_child(body)
	column.add_child(CreamUI.spacer(10))
	var back := CreamUI.button("Return to Main Menu", 22, 320)
	back.pressed.connect(_close)
	column.add_child(back)
	column.add_child(CreamUI.label("Chapter replay is unlocked in Chapter Select.", 17, CreamUI.TEXT_SOFT))

func _moral_text() -> String:
	var entry := Chapter3Dialogue.line("moral")
	var text := String(entry[1])
	return text if text != "" else FALLBACK_MORAL

## The card renders CREDITS.md itself, so the file stays the single source.
func _credits_text() -> String:
	var text := FileAccess.get_file_as_string("res://CREDITS.md")
	if text.strip_edges() == "":
		return "RUANG 10\nCredits file missing."
	var rows: Array[String] = []
	for raw in text.split("\n"):
		var line := String(raw).strip_edges().replace("**", "")
		if line.begins_with("## "):
			rows.append(line.substr(3).to_upper())
		elif line.begins_with("# "):
			rows.append(line.substr(2).to_upper())
		elif line.begins_with("- "):
			rows.append("  " + line.substr(2))
		else:
			rows.append(line)
	return "\n".join(rows).strip_edges()

func _process(delta: float) -> void:
	if _closed:
		return
	_timer += delta
	if GameState.test_mode and _timer > 0.5:
		_close()
		return
	if _timer > 45.0:
		_close()

func _close() -> void:
	if _closed:
		return
	_closed = true
	CreamUI.set_cursor(false)
	print("CH3 CREDITS CLOSED")
	finished.emit()
	queue_free()
