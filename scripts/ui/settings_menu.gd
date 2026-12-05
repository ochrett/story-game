class_name SettingsMenu
extends Control

## Shared settings card, used by the main menu and the pause menu. Volumes are
## applied live through SaveManager so the mixers answer while the slider moves.
signal closed()

var _speed_button: Button
var _window_button: Button

func _ready() -> void:
	name = "SettingsMenu"
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build()

func _build() -> void:
	var shade := CreamUI.backdrop(Color(0.11, 0.09, 0.07, 0.62))
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var card := CreamUI.card(30, 26)
	card.custom_minimum_size = Vector2(660, 0)
	center.add_child(card)
	var column := CreamUI.vbox(14)
	card.add_child(column)
	column.add_child(CreamUI.title("Settings", 40))
	column.add_child(CreamUI.spacer(6))
	_add_slider(column, "Master volume", "master")
	_add_slider(column, "Music volume", "music")
	_add_slider(column, "Ambience volume", "ambience")
	_add_slider(column, "Sound effects", "sfx")
	column.add_child(CreamUI.spacer(6))

	_speed_button = CreamUI.button("", 22, 560)
	_speed_button.pressed.connect(_cycle_text_speed)
	column.add_child(_speed_button)
	_window_button = CreamUI.button("", 22, 560)
	_window_button.pressed.connect(_cycle_window_mode)
	column.add_child(_window_button)
	_update_labels()
	column.add_child(CreamUI.spacer(10))
	var back := CreamUI.button("Back", 24, 560)
	back.pressed.connect(func() -> void: _close())
	column.add_child(back)
	back.grab_focus()

func _add_slider(parent: VBoxContainer, text: String, key: String) -> void:
	parent.add_child(CreamUI.slider_row(text, float(SaveManager.settings[key]), func(value: float) -> void: _on_slider(key, value)))

func _on_slider(key: String, value: float) -> void:
	SaveManager.set_value(key, value)
	SaveManager.save_settings()

func _cycle_text_speed() -> void:
	var order := ["normal", "fast", "instant"]
	var current := String(SaveManager.settings["text_speed"])
	var next_index := (order.find(current) + 1) % order.size()
	SaveManager.set_value("text_speed", order[next_index])
	SaveManager.save_settings()
	_update_labels()

func _cycle_window_mode() -> void:
	var full := String(SaveManager.settings["window_mode"]) == "fullscreen"
	SaveManager.set_value("window_mode", "windowed" if full else "fullscreen")
	SaveManager.save_settings()
	_update_labels()

func _update_labels() -> void:
	var speed := String(SaveManager.settings["text_speed"]).capitalize()
	_speed_button.text = "Text speed:  " + speed
	var full := String(SaveManager.settings["window_mode"]) == "fullscreen"
	_window_button.text = "Window:  " + ("Fullscreen" if full else "Windowed")

func _close() -> void:
	SaveManager.save_settings()
	closed.emit()
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_close()
		get_viewport().set_input_as_handled()
