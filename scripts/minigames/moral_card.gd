class_name MoralCard
extends MinigameBase

## The quiet card that closes a chapter: one value, held on screen until the
## player presses Continue.
var quote := ""
var heading := "Moral Value"
var closing_text := "Continue"

func _build() -> void:
	header(heading, "")
	closable = false
	var text := CreamUI.label(quote, 27, CreamUI.TEXT, true)
	text.custom_minimum_size = Vector2(880, 150)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	content.add_child(CreamUI.spacer(14))
	content.add_child(text)
	content.add_child(CreamUI.spacer(14))
	add_continue(closing_text)
