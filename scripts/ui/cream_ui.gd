class_name CreamUI
extends RefCounted

## One cream UI language for the whole game: rounded panels, warm borders,
## soft brown type, sage/navy accents. Every menu, HUD corner and mini-game
## card is built from these helpers so the palette cannot drift.

const BG := Color("#FBF4E4")
const BG_LIGHT := Color("#FFFDF3")
const BG_DIM := Color(0.98, 0.96, 0.89, 0.92)
const TEXT := Color("#5B4636")
const TEXT_SOFT := Color("#8B7258")
const BORDER := Color("#E7D9BE")
const BORDER_DARK := Color("#D9C9A8")
const ACCENT := Color("#4FA277")
const NAVY := Color("#2E3F63")
const ALERT := Color("#C0503E")
const BACKDROP := Color("#1E1915")
const SHADOW := Color(0.16, 0.12, 0.08, 0.16)

static func style(bg: Color = BG_LIGHT, border: Color = BORDER, radius: int = 22, pad: int = 20, border_px: int = 3) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_px)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad
	sb.content_margin_right = pad
	sb.content_margin_top = maxi(8, pad - 6)
	sb.content_margin_bottom = maxi(8, pad - 6)
	sb.shadow_color = SHADOW
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0, 3)
	return sb

static func card(pad: int = 20, radius: int = 24, bg: Color = BG_LIGHT) -> PanelContainer:
	var c := PanelContainer.new()
	c.add_theme_stylebox_override("panel", style(bg, BORDER, radius, pad))
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	return c

static func label(text: String, size: int = 22, color: Color = TEXT, wrap: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(420, 0)
	return l

static func title(text: String, size: int = 46, color: Color = TEXT) -> Label:
	var l := label(text, size, color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

static func _button_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := style(bg, border, 16, 18, 2)
	sb.shadow_size = 4
	return sb

static func button(text: String, size: int = 24, min_width: int = 260) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(min_width, 52)
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", TEXT)
	b.add_theme_color_override("font_hover_color", NAVY)
	b.add_theme_color_override("font_pressed_color", NAVY)
	b.add_theme_color_override("font_focus_color", NAVY)
	b.add_theme_stylebox_override("normal", _button_style(BG_LIGHT, BORDER))
	b.add_theme_stylebox_override("hover", _button_style(Color("#F4EAD2"), ACCENT))
	b.add_theme_stylebox_override("pressed", _button_style(Color("#EADFC4"), ACCENT))
	b.add_theme_stylebox_override("focus", _button_style(Color("#FDF6E6"), BORDER_DARK))
	b.add_theme_stylebox_override("disabled", _button_style(Color("#EFE8D8"), Color("#DCD2BE")))
	b.add_theme_color_override("font_disabled_color", Color("#A79A85"))
	b.mouse_entered.connect(func() -> void: AudioManager.play_ui_blip())
	b.pressed.connect(func() -> void: AudioManager.play_ui_confirm())
	return b

static func option_button(min_width: int = 280) -> OptionButton:
	var b := OptionButton.new()
	b.custom_minimum_size = Vector2(min_width, 40)
	b.add_theme_font_size_override("font_size", 18)
	b.add_theme_color_override("font_color", TEXT)
	b.add_theme_color_override("font_hover_color", NAVY)
	b.add_theme_stylebox_override("normal", _button_style(BG_LIGHT, BORDER))
	b.add_theme_stylebox_override("hover", _button_style(Color("#F4EAD2"), ACCENT))
	b.add_theme_stylebox_override("pressed", _button_style(Color("#EADFC4"), ACCENT))
	b.add_theme_stylebox_override("focus", _button_style(Color("#FDF6E6"), BORDER_DARK))
	b.add_theme_stylebox_override("disabled", _button_style(Color("#EFE8D8"), Color("#DCD2BE")))
	b.add_theme_color_override("font_disabled_color", Color("#A79A85"))
	style_popup(b.get_popup())
	return b

static func style_popup(popup: PopupMenu, font_size: int = 18) -> void:
	popup.add_theme_stylebox_override("panel", style(BG_LIGHT, BORDER, 14, 10, 2))
	popup.add_theme_stylebox_override("hover", style(Color("#F4EAD2"), ACCENT, 10, 8, 1))
	popup.add_theme_color_override("font_color", TEXT)
	popup.add_theme_color_override("font_hover_color", NAVY)
	popup.add_theme_color_override("font_disabled_color", Color("#A79A85"))
	popup.add_theme_font_size_override("font_size", font_size)

static func pill(text: String, size: int = 20, tint: Color = ACCENT, pad: int = 14) -> PanelContainer:
	var holder := PanelContainer.new()
	holder.add_theme_stylebox_override("panel", style(BG_DIM, BORDER, 18, pad))
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := label(text, size, tint)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	holder.add_child(l)
	return holder

static func icon(tex_name: String, size: int = 36) -> TextureRect:
	var r := TextureRect.new()
	r.texture = Style.texture(tex_name)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(size, size)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

static func hbox(sep: int = 10) -> HBoxContainer:
	var b := HBoxContainer.new()
	b.add_theme_constant_override("separation", sep)
	return b

static func vbox(sep: int = 10) -> VBoxContainer:
	var b := VBoxContainer.new()
	b.add_theme_constant_override("separation", sep)
	return b

static func spacer(height: int = 8) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, height)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

static func backdrop(color: Color = BACKDROP) -> ColorRect:
	var r := ColorRect.new()
	r.color = color
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	return r

## The glove cursor appears whenever a menu owns the pointer and hides again
## during free roam, per the STYLE.md UI rules.
static func set_cursor(on: bool) -> void:
	if on:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		Input.set_custom_mouse_cursor(Style.texture("cursor_glove.png"), Input.CURSOR_ARROW, Vector2(6, 4))
	else:
		Input.set_custom_mouse_cursor(null)
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)

static func slider_row(text: String, value: float, on_change: Callable) -> HBoxContainer:
	var row := hbox(14)
	var name_label := label(text, 22)
	name_label.custom_minimum_size = Vector2(210, 0)
	row.add_child(name_label)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.01
	slider.value = value
	slider.custom_minimum_size = Vector2(280, 28)
	slider.add_theme_stylebox_override("slider", style(Color("#EFE4CB"), BORDER_DARK, 8, 6, 2))
	slider.add_theme_stylebox_override("grabber_area", style(Color("#9CC7AE"), BORDER_DARK, 8, 6, 2))
	slider.value_changed.connect(on_change)
	row.add_child(slider)
	var readout := label("%d%%" % int(round(value * 100.0)), 20, TEXT_SOFT)
	readout.custom_minimum_size = Vector2(64, 0)
	row.add_child(readout)
	slider.value_changed.connect(func(v: float) -> void: readout.text = "%d%%" % int(round(v * 100.0)))
	return row
