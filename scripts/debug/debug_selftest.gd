extends Node

## Headless check for the debug overlay. Run it after a port to prove the
## autoload, the F1+F2+F3 chord, the console and the three movement commands
## still work against the current player/camera scripts.
##
##   godot --headless --path . scenes/debug/debug_overlay_selftest.tscn

var _overlay: Node
var _player: CharacterBody3D
var _rig_camera: Camera3D
var _wall: StaticBody3D
var _failures := 0
var _checks := 0

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	await get_tree().process_frame
	_overlay = get_node_or_null("/root/DebugOverlay")
	_check(_overlay != null, "DebugOverlay autoload exists")
	if _overlay == null:
		_finish()
		return
	_build_player()
	_build_wall()
	await get_tree().process_frame
	await get_tree().physics_frame

	_press_chord()
	await get_tree().process_frame
	_check(bool(_overlay.get("_shown")), "F1+F2+F3 opens the overlay")
	_check(_overlay.get("_panel") != null, "debug panel was built")

	var panel := _overlay.get("_panel") as Control
	var body := _overlay.get("_body") as Control
	var graph := _overlay.get("_graph") as Control
	var expanded_height := panel.size.y if panel != null else 0.0
	_check(panel != null and body != null and graph != null and body.visible and graph.visible, "panel starts expanded")
	if panel != null and body != null and graph != null:
		_press_key(KEY_F4, 0)
		await get_tree().process_frame
		_check(bool(_overlay.get("_minimized")), "F4 minimizes the panel")
		_check(not body.visible and not graph.visible, "minimized panel hides the details")
		_check(panel.size.y < expanded_height, "minimized panel is shorter")
		var min_button := _overlay.get("_min_button") as Button
		_check(min_button != null and min_button.text == "+", "header button shows restore")
		if min_button != null:
			await _click_control(min_button)
		await get_tree().process_frame
		_check(not bool(_overlay.get("_minimized")) and body.visible and graph.visible, "header button restores the panel")

	_overlay.call("_on_command", "/freecam true")
	await get_tree().physics_frame
	_check(bool(_overlay.get("_freecam")), "/freecam true sets the mode")
	_check(not _player.is_physics_processing(), "freecam freezes the player")
	_check(_debug_camera_current(), "freecam makes the debug camera current")

	_overlay.call("_on_command", "/freecam false")
	await get_tree().physics_frame
	_check(not bool(_overlay.get("_freecam")), "/freecam false clears the mode")
	_check(_player.is_physics_processing(), "freecam false restores player physics")
	_check(_rig_camera.current, "freecam false restores the rig camera")

	_overlay.call("_on_command", "/noclip true")
	await get_tree().physics_frame
	_check(bool(_overlay.get("_noclip")), "/noclip true sets the mode")
	_check(not _player.is_physics_processing(), "noclip freezes the built-in player loop")
	_check(not bool(_overlay.get("_freecam")) and not bool(_overlay.get("_fly")), "noclip excludes freecam and fly")
	_player.global_position = Vector3(0.0, 1.0, 0.0)
	Input.action_press("move_forward")
	for i in range(20):
		await get_tree().physics_frame
	Input.action_release("move_forward")
	_check(_player.global_position.z < -1.2, "noclip passes through the test wall")

	_overlay.call("_on_command", "/noclip false")
	await get_tree().physics_frame
	_check(not bool(_overlay.get("_noclip")) and _player.is_physics_processing(), "noclip false restores collision and physics")

	_overlay.call("_on_command", "/noclip true")
	await get_tree().physics_frame
	_overlay.call("_on_command", "/fly true")
	await get_tree().physics_frame
	_check(bool(_overlay.get("_fly")) and not bool(_overlay.get("_noclip")), "/fly true excludes noclip")
	_player.global_position = Vector3(0.0, 1.0, 0.0)
	Input.action_press("move_forward")
	for i in range(20):
		await get_tree().physics_frame
	Input.action_release("move_forward")
	_check(_player.global_position.z > -1.2, "fly still collides with the test wall")
	_overlay.call("_on_command", "/fly false")
	await get_tree().physics_frame
	_player.global_position = Vector3(0.0, 1.0, 0.0)
	if _wall != null:
		_wall.queue_free()
		_wall = null
	await get_tree().physics_frame

	_overlay.call("_on_command", "/fly true")
	await get_tree().physics_frame
	_check(bool(_overlay.get("_fly")), "/fly true sets the mode")
	_check(not _player.is_physics_processing(), "fly freezes the built-in player loop")

	_overlay.call("_on_command", "/camera_unlock true")
	await get_tree().physics_frame
	_check(bool(_overlay.get("_unlock")), "/camera_unlock true sets the mode")
	_check(_debug_camera_current(), "camera_unlock makes the debug camera current")
	_check(bool(_overlay.get("_fly")), "camera_unlock keeps fly active")

	_overlay.call("_on_command", "/camera_unlock false")
	await get_tree().physics_frame
	_check(not bool(_overlay.get("_unlock")), "/camera_unlock false clears the mode")
	_check(not _debug_camera_current() or not bool(_overlay.get("_freecam")), "camera_unlock false hands the view back")

	_overlay.call("_on_command", "/fly false")
	await get_tree().physics_frame
	_check(not bool(_overlay.get("_fly")), "/fly false clears the mode")
	_check(_player.is_physics_processing(), "fly false restores player physics")

	_overlay.call("_on_command", "/speed 20")
	_check(is_equal_approx(float(_overlay.get("_fly_speed")), 20.0), "/speed sets fly speed")
	_check(is_equal_approx(float(_overlay.get("_freecam_speed")), 20.0), "/speed sets freecam speed")

	_overlay.call("_on_command", "/freecam maybe")
	_overlay.call("_on_command", "/nonsense")
	_check(not bool(_overlay.get("_freecam")), "invalid input does not enable a mode")

	_overlay.call("_on_command", "/freecam true")
	_overlay.call("_on_command", "/fly true")
	await get_tree().physics_frame
	_check(bool(_overlay.get("_fly")) and not bool(_overlay.get("_freecam")), "/fly true excludes freecam")

	_overlay.call("_on_command", "/fly false")
	await get_tree().physics_frame
	_check(_player.is_physics_processing(), "fly false restores physics before the console test")

	# Recovery, story-navigation and display commands ----------------------
	var ops: Node = _overlay.get("_operations")
	_check(ops != null, "debug operations module is attached")

	GameState.chapter = 2
	GameState.beat = "2.3"
	_overlay.call("_on_command", "/freecam true")
	await get_tree().physics_frame
	_overlay.call("_on_command", "/recover")
	await get_tree().physics_frame
	_check(not bool(_overlay.get("_freecam")), "/recover clears movement modes")
	_check(_player.is_physics_processing(), "/recover restores player physics")
	_check(GameState.chapter == 2 and GameState.beat == "2.3", "/recover leaves story progress untouched")

	if ops != null:
		ops.set("_has_safe_position", true)
		ops.set("_safe_location", String(ops.call("_location_key")))
		ops.set("_safe_position", Vector3(2.0, 1.0, 3.0))
		ops.set("_safe_rotation_y", 0.5)
		_player.global_position = Vector3(-4.0, 1.0, -4.0)
		_overlay.call("_on_command", "/unstuck")
		_check(_player.global_position.is_equal_approx(Vector3(2.0, 1.0, 3.0)), "/unstuck returns to the last safe position")
		ops.set("_has_safe_position", false)

	var viewport := _overlay.get_viewport()
	var scale_before: float = viewport.scaling_3d_scale
	var msaa_before := viewport.msaa_3d
	var aa_before := viewport.screen_space_aa
	var taa_before: bool = viewport.use_taa
	_overlay.call("_on_command", "/perf low")
	_check(viewport.scaling_3d_scale < scale_before and viewport.msaa_3d == Viewport.MSAA_DISABLED, "/perf low applies the emergency preset")
	_overlay.call("_on_command", "/perf high")
	_check(is_equal_approx(viewport.scaling_3d_scale, scale_before) and viewport.msaa_3d == msaa_before and viewport.screen_space_aa == aa_before and viewport.use_taa == taa_before, "/perf high restores the previous settings")

	var mode_before := DisplayServer.window_get_mode()
	_overlay.call("_on_command", "/fullscreen")
	_check(DisplayServer.window_get_mode() == mode_before, "/fullscreen is a safe no-op on a headless display")

	_overlay.call("_on_command", "/restart")
	await get_tree().process_frame
	_overlay.call("_on_command", "/next")
	await get_tree().process_frame
	_check(ops == null or not bool(ops.get("_transitioning")), "/restart and /next stay idle without a running chapter")
	GameState.chapter = 0
	GameState.beat = ""

	_press_key(KEY_SLASH, 47)
	await get_tree().process_frame
	var console: Node = _overlay.get("_console") as Node
	_check(console != null and bool(console.call("is_open")), "/ opens the command console")
	if console != null and bool(console.call("is_open")):
		var entry: LineEdit = console.get("_entry") as LineEdit
		if entry != null:
			entry.text = "/speed 9"
			entry.text_submitted.emit(entry.text)
			await get_tree().process_frame
			_check(is_equal_approx(float(_overlay.get("_fly_speed")), 9.0), "console Enter dispatches a command")
			_check(bool(console.call("is_open")), "console stays open after a command")
		console.call("close_console")
	await get_tree().process_frame
	_check(_player.is_physics_processing(), "closing the console unfreezes play")

	_release_chord()
	await get_tree().process_frame
	_press_chord()
	await get_tree().process_frame
	_check(not bool(_overlay.get("_shown")), "F1+F2+F3 closes the overlay")
	_check(not bool(_overlay.get("_freecam")) and not bool(_overlay.get("_fly")), "closing returns modes to normal")

	_finish()

func _build_player() -> void:
	_player = CharacterBody3D.new()
	_player.name = "Player"
	_player.add_to_group("player")
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.55
	shape.shape = capsule
	shape.position = Vector3(0.0, 0.8, 0.0)
	_player.add_child(shape)
	var rig := Node3D.new()
	rig.name = "CameraPivot"
	rig.top_level = true
	_player.add_child(rig)
	_rig_camera = Camera3D.new()
	_rig_camera.name = "Camera3D"
	_rig_camera.position = Vector3(0.0, 0.0, 6.1)
	_rig_camera.current = true
	rig.add_child(_rig_camera)
	add_child(_player)
	_player.set_physics_process(true)
	_player.global_position = Vector3(0.0, 1.0, 0.0)

func _build_wall() -> void:
	_wall = StaticBody3D.new()
	_wall.name = "TestWall"
	_wall.position = Vector3(0.0, 1.0, -1.5)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(4.0, 4.0, 0.4)
	shape.shape = box
	_wall.add_child(shape)
	add_child(_wall)

func _click_control(control: Control) -> void:
	var pos := control.get_global_rect().get_center()
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.button_mask = MOUSE_BUTTON_MASK_LEFT
	press.pressed = true
	press.position = pos
	press.global_position = pos
	get_viewport().push_input(press, true)
	await get_tree().process_frame
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = pos
	release.global_position = pos
	get_viewport().push_input(release, true)
	await get_tree().process_frame

func _press_chord() -> void:
	_press_key(KEY_F1, 0)
	_press_key(KEY_F2, 0)
	_press_key(KEY_F3, 0)

func _release_chord() -> void:
	_release_key(KEY_F1)
	_release_key(KEY_F2)
	_release_key(KEY_F3)

func _press_key(key: Key, unicode: int) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.keycode = key
	event.unicode = unicode
	event.pressed = true
	get_viewport().push_input(event)

func _release_key(key: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.keycode = key
	event.pressed = false
	get_viewport().push_input(event)

func _debug_camera_current() -> bool:
	var camera = _overlay.get("_debug_camera") as Camera3D
	return camera != null and camera.current

func _check(condition: bool, label: String) -> void:
	_checks += 1
	if condition:
		print("DEBUGTEST OK   ", label)
	else:
		_failures += 1
		printerr("DEBUGTEST FAIL ", label)

func _finish() -> void:
	if _failures == 0:
		print("DEBUGTEST PASS (%d checks)" % _checks)
	else:
		printerr("DEBUGTEST FAIL (%d/%d checks failed)" % [_failures, _checks])
	get_tree().quit(0 if _failures == 0 else 1)
