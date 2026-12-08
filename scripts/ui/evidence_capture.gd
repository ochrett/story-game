class_name EvidenceCapture
extends Control

## The shutter flash and the evidence stamp for Chapter 2. Capturing writes
## the item into the backpack so the HUD chip proves the player has it.

signal captured()

var item_id := "chat_evidence"
var display_name := "Chat Evidence"
var icon_name := "icon_evidence.png"
var stamp_title := "EVIDENCE SAVED"
var stamp_line := "Timestamped Chat Log"

var _flash: ColorRect
var _stamp: PanelContainer

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash = ColorRect.new()
	_flash.color = Color(1.0, 1.0, 1.0, 0.0)
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash)
	_stamp = CreamUI.card(16, 18, CreamUI.BG_LIGHT)
	var row := CreamUI.hbox(12)
	_stamp.add_child(row)
	row.add_child(CreamUI.icon(icon_name, 42))
	var column := CreamUI.vbox(2)
	column.add_child(CreamUI.label(stamp_title, 23, CreamUI.TEXT))
	column.add_child(CreamUI.label(stamp_line, 18, CreamUI.TEXT_SOFT))
	row.add_child(column)
	_stamp.visible = false
	add_child(_stamp)

func capture() -> void:
	if GameState.has_item(item_id):
		_stamp.visible = true
		return
	GameState.add_item(item_id, display_name, icon_name)
	AudioManager.play_sfx("sfx_shutter.wav", -6.0)
	var flash_tween := create_tween()
	_flash.color = Color(1.0, 1.0, 1.0, 0.0)
	flash_tween.tween_property(_flash, "color", Color(1.0, 1.0, 1.0, 0.82), 0.07)
	flash_tween.tween_property(_flash, "color", Color(1.0, 1.0, 1.0, 0.0), 0.38)
	_stamp.visible = true
	_stamp.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_stamp.size = _stamp.get_combined_minimum_size()
	var view := get_viewport_rect().size
	_stamp.position = Vector2(view.x * 0.5 - _stamp.size.x * 0.5, view.y - 210.0)
	var stamp_tween := create_tween()
	stamp_tween.tween_property(_stamp, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.22)
	captured.emit()
