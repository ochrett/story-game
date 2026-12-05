class_name MinigameBase
extends CanvasLayer

## Cream teaching windows. Each minigame subclasses this, fills `content` and
## closes with a result code; the chapter director waits for `finished`.
signal finished(result: int)

var content: VBoxContainer
var footer: HBoxContainer
var title_label: Label
var subtitle_label: Label
var card: PanelContainer
var button_text := "Continue"
var closable := true
## Layout knobs: "center" is the reading card; "bottom" leaves the 3D world
## visible above the card, which the fluid lab needs to show its apparatus.
var card_anchor := "center"
var shade_alpha := 0.42

func _ready() -> void:
	layer = 22
	process_mode = Node.PROCESS_MODE_ALWAYS
	CreamUI.set_cursor(true)
	build_shell()
	_build()
	if GameState.test_mode:
		_autoplay.call_deferred()

func build_shell() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var shade := CreamUI.backdrop(Color(0.10, 0.08, 0.06, shade_alpha))
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	card = CreamUI.card(26, 24)
	card.custom_minimum_size = Vector2(940, 0)
	center.add_child(card)
	if card_anchor == "bottom":
		center.anchor_left = 0.0
		center.anchor_right = 1.0
		center.anchor_top = 0.45
		center.anchor_bottom = 1.0
		center.offset_top = 0.0
		center.offset_bottom = -24.0
		card.custom_minimum_size = Vector2(980, 0)
	var column := CreamUI.vbox(10)
	card.add_child(column)
	title_label = CreamUI.title("", 34, CreamUI.TEXT)
	column.add_child(title_label)
	subtitle_label = CreamUI.label("", 20, CreamUI.TEXT_SOFT, true)
	subtitle_label.custom_minimum_size = Vector2(880, 0)
	column.add_child(subtitle_label)
	content = CreamUI.vbox(8)
	column.add_child(content)
	footer = CreamUI.hbox(12)
	footer.alignment = BoxContainer.ALIGNMENT_END
	column.add_child(footer)

func header(text: String, sub: String) -> void:
	title_label.text = text
	subtitle_label.text = sub
	subtitle_label.visible = sub != ""

func add_button(text: String, on_press: Callable, primary := false) -> Button:
	var button := CreamUI.button(text, 22, 0)
	if primary:
		button.add_theme_stylebox_override("normal", CreamUI.style(CreamUI.ACCENT, CreamUI.ACCENT, 16, 14))
		button.add_theme_color_override("font_color", CreamUI.BG_LIGHT)
		button.add_theme_color_override("font_hover_color", CreamUI.BG_LIGHT)
	button.pressed.connect(on_press)
	footer.add_child(button)
	return button

func add_continue(text := "Continue") -> Button:
	return add_button(text, func() -> void: close(0), true)

func close(result := 0) -> void:
	CreamUI.set_cursor(false)
	finished.emit(result)
	queue_free()

func _build() -> void:
	pass

## Automated walkthrough hook: subclasses drive their own happy path.
func _autoplay() -> void:
	close(0)

func _unhandled_input(event: InputEvent) -> void:
	if not closable:
		return
	if event.is_action_pressed("ui_cancel"):
		close(0)
		get_viewport().set_input_as_handled()
