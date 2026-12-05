extends Node

## Boots the real main menu, presses New Game, then opens and closes the
## pause menu. Verifies the menu hands control to SceneFlow cleanly.

var _done := false
var _continue_mode := false

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if String(arg) == "--continue-test":
			_continue_mode = true
	_run()

func _run() -> void:
	var expected_chapter := 0
	var expected_beat := ""
	var expected_flags := 0
	if _continue_mode:
		var cfg := ConfigFile.new()
		if cfg.load(SaveManager.SAVE_PATH) == OK:
			expected_chapter = int(cfg.get_value("progress", "chapter", 1))
			expected_beat = String(cfg.get_value("progress", "beat", "1.1"))
			var saved_flags: Dictionary = cfg.get_value("progress", "flags", {})
			expected_flags = saved_flags.size()
	var target := "Continue" if _continue_mode else "New Game"
	var button := _find_button(target)
	for i in range(300):
		if button != null:
			break
		await get_tree().process_frame
		button = _find_button(target)
	if button == null:
		_fail(target + " button missing")
		return
	print("MENUTEST FOUND " + target)
	button.pressed.emit()
	var started := false
	for i in range(900):
		await get_tree().process_frame
		if GameState.playing and SceneFlow.root != null:
			started = true
			break
	if not started:
		_fail("gameplay did not start")
		return
	print("MENUTEST STARTED chapter=%d beat=%s" % [GameState.chapter, GameState.beat])
	if _continue_mode:
		var restored := expected_chapter > 0 and GameState.chapter == expected_chapter and GameState.beat == expected_beat and GameState.flags.size() == expected_flags
		print("MENUTEST RESTORED %s chapter=%d/%d beat=%s/%s flags=%d/%d" % [str(restored), GameState.chapter, expected_chapter, GameState.beat, expected_beat, GameState.flags.size(), expected_flags])
		if not restored:
			_fail("save not restored")
			return
	await get_tree().create_timer(1.0).timeout
	SceneFlow.open_pause()
	await get_tree().create_timer(0.4).timeout
	var paused := SceneFlow.is_paused()
	print("MENUTEST PAUSED %s" % str(paused))
	var dev_rows := 0
	for node in get_tree().root.find_children("DevBeat", "OptionButton", true, false):
		var picker := node as OptionButton
		if picker != null and picker.item_count > 0:
			dev_rows = picker.item_count
	print("MENUTEST DEV_BEATS %d" % dev_rows)
	var dev_chapter2 := 0
	for node in get_tree().root.find_children("DevChapter", "OptionButton", true, false):
		var chapters := node as OptionButton
		if chapters != null and chapters.item_count > 1:
			chapters.select(1)
			chapters.item_selected.emit(1)
			await get_tree().create_timer(0.1).timeout
	for node in get_tree().root.find_children("DevBeat", "OptionButton", true, false):
		var beats := node as OptionButton
		if beats != null:
			dev_chapter2 = beats.item_count
	print("MENUTEST DEV_BEATS_CH2 %d" % dev_chapter2)
	var dev_chapter3 := 0
	for node in get_tree().root.find_children("DevChapter", "OptionButton", true, false):
		var chapters3 := node as OptionButton
		if chapters3 != null and chapters3.item_count > 2:
			chapters3.select(2)
			chapters3.item_selected.emit(2)
			await get_tree().create_timer(0.1).timeout
	for node in get_tree().root.find_children("DevBeat", "OptionButton", true, false):
		var beats3 := node as OptionButton
		if beats3 != null:
			dev_chapter3 = beats3.item_count
	print("MENUTEST DEV_BEATS_CH3 %d" % dev_chapter3)
	var before_speed := String(SaveManager.settings["text_speed"])
	var settings_button := _find_button("Settings")
	if settings_button != null:
		settings_button.pressed.emit()
	await get_tree().create_timer(0.4).timeout
	var speed_button: Button = null
	for node in get_tree().root.find_children("*", "Button", true, false):
		var candidate := node as Button
		if candidate != null and candidate.text.begins_with("Text speed:"):
			speed_button = candidate
	if speed_button != null:
		speed_button.pressed.emit()
		await get_tree().create_timer(0.2).timeout
	var after_speed := String(SaveManager.settings["text_speed"])
	print("MENUTEST SETTINGS %s -> %s" % [before_speed, after_speed])
	SaveManager.set_value("text_speed", before_speed)
	SaveManager.save_settings()
	var back := _find_button("Back")
	if back != null:
		back.pressed.emit()
	await get_tree().create_timer(0.4).timeout
	var settings_closed := _find_button("Text speed:  " + after_speed.capitalize()) == null
	print("MENUTEST SETTINGS_CLOSED %s" % str(settings_closed))
	var minimap_ready := false
	for node in get_tree().root.find_children("Minimap", "Control", true, false):
		var map := node as Control
		if map != null and map.is_visible_in_tree():
			minimap_ready = true
	print("MENUTEST MINIMAP %s" % str(minimap_ready))
	SceneFlow.close_pause()
	await get_tree().create_timer(0.4).timeout
	var resumed := not SceneFlow.is_paused()
	print("MENUTEST RESUMED %s" % str(resumed))
	var hud_ready := SceneFlow.hud != null
	print("MENUTEST HUD %s" % str(hud_ready))
	var player_ready := SceneFlow.player != null
	print("MENUTEST PLAYER %s" % str(player_ready))
	var dev_ok := (dev_rows > 0) == GameState.dev_mode
	var settings_ok := after_speed != before_speed and settings_closed
	if paused and resumed and hud_ready and player_ready and dev_ok and settings_ok and minimap_ready:
		print("MENUTEST PASS")
		_finish(0)
	else:
		_fail("state check")

func _find_button(text: String) -> Button:
	for node in get_tree().root.find_children("*", "Button", true, false):
		var button := node as Button
		if button != null and button.text == text and button.is_visible_in_tree():
			return button
	return null

func _fail(reason: String) -> void:
	print("MENUTEST FAIL " + reason)
	_finish(1)

func _finish(code: int) -> void:
	if _done:
		return
	_done = true
	AudioManager.stop_all()
	if SceneFlow.runner != null and is_instance_valid(SceneFlow.runner):
		SceneFlow.runner.queue_free()
	if SceneFlow.hud != null and is_instance_valid(SceneFlow.hud):
		SceneFlow.hud.queue_free()
	var scene := get_tree().current_scene
	if scene != null:
		scene.queue_free()
	for i in range(3):
		await get_tree().process_frame
	get_tree().quit(code)
