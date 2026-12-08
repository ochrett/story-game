extends Node

## Title screen: a live village backdrop behind a cream card.
var _backdrop: Node3D
var _layer: CanvasLayer
var _first_button: Button
var _replay: Control

func _ready() -> void:
	name = "MainMenu"
	process_mode = Node.PROCESS_MODE_ALWAYS
	CreamUI.set_cursor(true)
	_backdrop = load("res://scenes/main.tscn").instantiate() as Node3D
	add_child(_backdrop)
	_layer = CanvasLayer.new()
	_layer.name = "MenuUI"
	_layer.layer = 10
	add_child(_layer)
	_await_backdrop.call_deferred()

func _await_backdrop() -> void:
	await get_tree().process_frame
	if _backdrop and _backdrop.has_method("show_menu_backdrop"):
		_backdrop.call("show_menu_backdrop")
	var player := _backdrop.get_node_or_null("Player") as CharacterBody3D
	if player:
		player.set_physics_process(false)
		player.visible = false
	_build_ui()

func _build_ui() -> void:
	var root := Control.new()
	root.name = "MenuRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_layer.add_child(root)
	var card := CreamUI.card(36, 28)
	card.position = Vector2(64, 96)
	card.custom_minimum_size = Vector2(500, 0)
	root.add_child(card)
	var column := CreamUI.vbox(10)
	card.add_child(column)
	var title := CreamUI.label("RUANG 10", 74, CreamUI.TEXT)
	column.add_child(title)
	var subtitle := CreamUI.label("A story about the technological divide", 23, CreamUI.TEXT_SOFT, true)
	subtitle.custom_minimum_size = Vector2(420, 0)
	column.add_child(subtitle)
	var version := CreamUI.label("v" + String(ProjectSettings.get_setting("application/config/version", "10.0")), 18, CreamUI.TEXT_SOFT)
	version.name = "VersionLabel"
	version.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	version.offset_left = -180.0
	version.offset_right = -24.0
	version.offset_top = 20.0
	version.offset_bottom = 52.0
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	version.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	version.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(version)
	column.add_child(CreamUI.spacer(22))
	var save_summary := SaveManager.save_summary()
	var continue_button := CreamUI.button("Continue", 25, 420)
	continue_button.disabled = save_summary == ""
	if save_summary != "":
		continue_button.tooltip_text = save_summary
	continue_button.pressed.connect(func() -> void: _continue())
	column.add_child(continue_button)
	var replay := CreamUI.button("Chapter Select", 25, 420)
	replay.tooltip_text = "Jump to any chapter or beat at any time."
	replay.pressed.connect(_open_replay)
	column.add_child(replay)
	var new_game := CreamUI.button("New Game", 25, 420)
	new_game.pressed.connect(func() -> void: _new_game())
	column.add_child(new_game)
	var settings := CreamUI.button("Settings", 25, 420)
	settings.pressed.connect(_open_settings)
	column.add_child(settings)
	var quit := CreamUI.button("Quit", 25, 420)
	quit.pressed.connect(func() -> void: SceneFlow.quit_game())
	column.add_child(quit)
	if save_summary != "":
		column.add_child(CreamUI.spacer(8))
		column.add_child(CreamUI.label("Saved: " + save_summary, 18, CreamUI.TEXT_SOFT, true))
	column.add_child(CreamUI.spacer(4))
	column.add_child(CreamUI.label("WASD move  |  Shift sprint  |  E interact  |  Esc pause", 17, CreamUI.TEXT_SOFT))
	_first_button = new_game if continue_button.disabled else continue_button
	_first_button.grab_focus()

func _new_game() -> void:
	if _backdrop:
		_backdrop.queue_free()
		_backdrop = null
	await SceneFlow.start_new_game()

func _continue() -> void:
	if _backdrop:
		_backdrop.queue_free()
		_backdrop = null
	await SceneFlow.continue_game()

## Free chapter replay, available from the first launch ---------------

func _open_replay() -> void:
	if _replay != null and is_instance_valid(_replay):
		return
	var overlay := Control.new()
	overlay.name = "ChapterSelect"
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_layer.add_child(overlay)
	_replay = overlay
	var shade := CreamUI.backdrop(Color(0.10, 0.08, 0.06, 0.45))
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var card := CreamUI.card(28, 24)
	card.custom_minimum_size = Vector2(620, 0)
	center.add_child(card)
	var column := CreamUI.vbox(8)
	card.add_child(column)
	column.add_child(CreamUI.title("Chapter Select", 34, CreamUI.TEXT))
	column.add_child(CreamUI.label("Start a chapter from its opening scene, or replay one individual beat.", 19, CreamUI.TEXT_SOFT, true))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(560, 420)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var rows := CreamUI.vbox(6)
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	for id in [1, 2, 3]:
		var chapter_id: int = id
		rows.add_child(CreamUI.label(GameState.chapter_title(id), 22, CreamUI.TEXT))
		var start_button := CreamUI.button("Start Chapter %d" % chapter_id, 22, 540)
		start_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		start_button.pressed.connect(func() -> void: _start_replay(chapter_id, ""))
		rows.add_child(start_button)
		rows.add_child(CreamUI.label("Replay a specific beat", 17, CreamUI.TEXT_SOFT))
		for row in GameState.BEAT_LABELS.get(id, []):
			var beat_id := String(row[0])
			var button := CreamUI.button("  %s  %s" % [beat_id, String(row[1])], 18, 540)
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.pressed.connect(func() -> void: _start_replay(chapter_id, beat_id))
			rows.add_child(button)
	var back := CreamUI.button("Back", 21, 180)
	back.pressed.connect(_close_replay)
	column.add_child(back)

func _close_replay() -> void:
	if _replay != null and is_instance_valid(_replay):
		_replay.queue_free()
	_replay = null
	if _first_button:
		_first_button.grab_focus()

func _start_replay(chapter_id: int, beat_id: String) -> void:
	print("MENU REPLAY chapter %d beat %s" % [chapter_id, beat_id])
	GameState.reset_progress()
	SaveManager.delete_save()
	if _backdrop:
		_backdrop.queue_free()
		_backdrop = null
	await SceneFlow.begin_chapter(chapter_id, beat_id)

func _open_settings() -> void:
	var scene := load("res://scenes/ui/settings_menu.tscn") as PackedScene
	if scene == null:
		return
	_layer.add_child(scene.instantiate())
