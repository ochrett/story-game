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
## Reading windows (demos and diagrams) stay up this long before a skip counts.
var min_skip_seconds := 0.0
var _opened_msec := 0
var _closing := false
var _footer_hint: Label = null
## Layout knobs: "center" is the reading card; "bottom" leaves the 3D world
## visible above the card, which the fluid lab needs to show its apparatus.
var card_anchor := "center"
var shade_alpha := 0.42

func _ready() -> void:
	_opened_msec = Time.get_ticks_msec()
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
	var button := add_button(text, func() -> void: _request_close(0), true)
	if min_skip_seconds > 0.0:
		button.disabled = true
		# Weak capture: the quiz can close before the reading timer fires, and a
		# hard lambda capture of a freed button raises a script error.
		var weak_button: WeakRef = weakref(button)
		get_tree().create_timer(min_skip_seconds).timeout.connect(func() -> void:
			var target: Button = weak_button.get_ref()
			if is_instance_valid(target):
				target.disabled = false)
	return button

## True once the reading window has been on screen long enough to earn a skip.
func can_skip() -> bool:
	return elapsed_seconds() >= min_skip_seconds

func close(result := 0) -> void:
	# A reading window cannot be dismissed before its timer has run out, no
	# matter which path asks to close it.
	if not can_skip():
		return
	_close_now(result)

## Automated walkthrough bypass for reading timers; never reachable in play.
func _test_close(result := 0) -> void:
	if GameState.test_mode:
		_close_now(result)

func _close_now(result: int) -> void:
	if _closing:
		return
	_closing = true
	# Back to free roam, where the keyboard drives everything: leave the system
	# pointer on screen instead of hiding it behind the player's back.
	CreamUI.set_cursor(true)
	finished.emit(result)
	queue_free()

func _build() -> void:
	pass

## Automated walkthrough hook: subclasses drive their own happy path.
func _autoplay() -> void:
	_test_close(0)

## The physical Escape key is the developer skip. It closes any quiz,
## minigame or demo immediately, with no visible button, and it never leaks to
## the pause menu behind the card. The task still reads as mandatory to a
## regular player, who is never told the key exists.
func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if SceneFlow.is_paused():
		# The pause overlay gets Escape: it closes the menu, not the quiz.
		return
	get_viewport().set_input_as_handled()
	_close_now(0)

## Button path. Until a reading window's timer is up the press says why it
## cannot be dismissed yet instead of looking broken.
func _request_close(result := 0) -> void:
	if can_skip():
		_close_now(result)
	elif _footer_hint == null:
		_footer_hint = Label.new()
		_footer_hint.name = "SkipHint"
		_footer_hint.add_theme_color_override("font_color", CreamUI.ALERT)
		_footer_hint.text = "Read this through - it can be skipped in %d s." % int(ceil(min_skip_seconds - elapsed_seconds()))
		footer.add_child(_footer_hint)
	else:
		_footer_hint.text = "Read this through - it can be skipped in %d s." % int(ceil(min_skip_seconds - elapsed_seconds()))

func elapsed_seconds() -> float:
	return float(Time.get_ticks_msec() - _opened_msec) / 1000.0
