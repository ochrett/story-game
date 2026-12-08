extends CanvasLayer

## Pause card. Escape is handled by SceneFlow; this layer only renders the
## choices and the hidden developer jump.
var _card: PanelContainer

func _ready() -> void:
	name = "PauseMenu"
	layer = 45
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()

func _build() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	root.add_child(CreamUI.backdrop(Color(0.11, 0.09, 0.07, 0.55)))
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	_card = CreamUI.card(34, 28)
	_card.custom_minimum_size = Vector2(600, 0)
	center.add_child(_card)
	var column := CreamUI.vbox(12)
	_card.add_child(column)
	column.add_child(CreamUI.title("Paused", 44))
	column.add_child(CreamUI.spacer(8))
	var resume := CreamUI.button("Resume", 24, 520)
	resume.pressed.connect(func() -> void: SceneFlow.close_pause())
	column.add_child(resume)
	var settings := CreamUI.button("Settings", 24, 520)
	settings.pressed.connect(_open_settings)
	column.add_child(settings)
	var menu := CreamUI.button("Back to Main Menu", 24, 520)
	menu.pressed.connect(func() -> void: _to_menu())
	column.add_child(menu)
	var quit := CreamUI.button("Quit Game", 24, 520)
	quit.pressed.connect(func() -> void: SceneFlow.quit_game())
	column.add_child(quit)
	if GameState.dev_mode:
		_build_dev_jump(column)
	resume.grab_focus()

func _build_dev_jump(column: VBoxContainer) -> void:
	column.add_child(CreamUI.spacer(10))
	column.add_child(CreamUI.label("Developer jump", 20, CreamUI.TEXT_SOFT))
	var row := HBoxContainer.new()
	row.name = "DevRow"
	row.add_theme_constant_override("separation", 8)
	column.add_child(row)
	var chapters := CreamUI.option_button(150)
	chapters.name = "DevChapter"
	row.add_child(chapters)
	for chapter_id in [1, 2, 3]:
		if not GameState.chapter_script_exists(chapter_id):
			continue
		chapters.add_item("Chapter %d" % chapter_id)
		chapters.set_item_metadata(chapters.item_count - 1, chapter_id)
	var beats := CreamUI.option_button(300)
	beats.name = "DevBeat"
	row.add_child(beats)
	var jump := CreamUI.button("Jump", 20, 120)
	row.add_child(jump)
	chapters.item_selected.connect(func(_index: int) -> void: _fill_beats(beats, _picked_chapter(chapters)))
	jump.pressed.connect(func() -> void: _dev_jump(_picked_chapter(chapters), beats))
	_fill_beats(beats, _picked_chapter(chapters))

func _picked_chapter(picker: OptionButton) -> int:
	if picker.item_count == 0:
		return 1
	return int(picker.get_item_metadata(max(picker.selected, 0)))

func _fill_beats(picker: OptionButton, chapter_id: int) -> void:
	picker.clear()
	var rows: Array = GameState.BEAT_LABELS.get(chapter_id, [])
	for row in rows:
		picker.add_item("%s  %s" % [String(row[0]), String(row[1])])
		picker.set_item_metadata(picker.item_count - 1, String(row[0]))
	if picker.item_count > 0:
		picker.select(0)

func _dev_jump(chapter_id: int, picks: OptionButton) -> void:
	var beat_id := "%d.1" % chapter_id
	if picks != null and picks.item_count > 0:
		beat_id = String(picks.get_item_metadata(max(picks.selected, 0)))
	print("DEV JUMP chapter=%d beat=%s" % [chapter_id, beat_id])
	get_tree().paused = false
	SceneFlow.close_pause()
	await SceneFlow.begin_chapter(chapter_id, beat_id)

func _open_settings() -> void:
	var scene := load("res://scenes/ui/settings_menu.tscn") as PackedScene
	if scene == null:
		return
	_card.visible = false
	var menu := scene.instantiate() as Control
	add_child(menu)
	menu.closed.connect(func() -> void: _card.visible = true)

func _to_menu() -> void:
	get_tree().paused = false
	SceneFlow.return_to_menu()


