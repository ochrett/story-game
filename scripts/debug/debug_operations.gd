extends Node

## Recovery, story-navigation and display commands for the debug overlay.
##
## This is the only file in the debug layer that talks to SceneFlow, GameState,
## DialogueManager, CutsceneDirector and SaveManager. It uses their existing
## public entry points; no gameplay script is modified. When porting the debug
## folder, this is the single adapter to review if those autoload APIs change.

const PLAYER_GROUP := "player"
const CAMERA_RIG_NAME := "CameraPivot"
const CAMERA_NAME := "Camera3D"
const SAFE_SAMPLE_INTERVAL := 0.20
const LOW_RENDER_SCALE := 0.60

var _overlay: Node
var _safe_position := Vector3.ZERO
var _safe_rotation_y := 0.0
var _safe_location := ""
var _has_safe_position := false
var _safe_sample_timer := 0.0
var _transitioning := false
var _low_quality := false
var _quality_snapshot: Dictionary = {}

func setup(overlay: Node) -> void:
	_overlay = overlay

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_physics_process(true)

func execute(command: String, args: PackedStringArray) -> void:
	match command:
		"recover":
			_cmd_recover(args)
		"unstuck":
			_cmd_unstuck(args)
		"restart":
			await _cmd_restart(args)
		"next":
			await _cmd_next(args)
		"perf":
			_cmd_perf(args)
		"fullscreen":
			_cmd_fullscreen(args)

## Recovery ---------------------------------------------------------------

func _cmd_recover(args: PackedStringArray) -> void:
	if not _no_args(args, "/recover"):
		return
	_reset_runtime(true)
	_say("Recovered controls, camera, pause, dialogue, mouse and debug modes. Story progress was not changed.", 1)

func _cmd_unstuck(args: PackedStringArray) -> void:
	if not _no_args(args, "/unstuck"):
		return
	var player := _player()
	if player == null:
		_say("No player in the current scene.", 2)
		return
	var location := _location_key()
	if not _has_safe_position or location == "" or location != _safe_location:
		_say("No safe grounded position has been recorded here yet. Stand on the floor briefly, or use /restart.", 2)
		return
	_reset_runtime(false)
	player = _player()
	if player == null:
		_say("The player disappeared during recovery; nothing was moved.", 2)
		return
	player.global_position = _safe_position
	player.rotation.y = _safe_rotation_y
	player.velocity = Vector3.ZERO
	_reset_player_camera(player)
	_say("Returned to the last safe grounded position (%.2f, %.2f, %.2f); velocity and camera reset." % [
		_safe_position.x, _safe_position.y, _safe_position.z,
	], 1)

## Reset transient state only. This deliberately never writes chapter, beat,
## flags, inventory, quests or save data.
func _reset_runtime(close_ui: bool) -> void:
	var flow := get_node_or_null("/root/SceneFlow")
	if close_ui:
		if flow != null and flow.has_method("close_pause"):
			flow.call("close_pause")
		get_tree().paused = false
		var dialogue := get_node_or_null("/root/DialogueManager")
		if dialogue != null:
			if dialogue.has_method("box_hide"):
				dialogue.call("box_hide")
			if dialogue.has_method("clear_bubbles"):
				dialogue.call("clear_bubbles")
			dialogue.set("dialogue_open", false)

	if _overlay != null and is_instance_valid(_overlay):
		_overlay.call("_disable_modes", true)

	var director := get_node_or_null("/root/CutsceneDirector")
	if director != null and director.has_method("is_active") and bool(director.call("is_active")):
		director.call("end")

	var player := _player()
	if player != null:
		if player.has_method("set_controls"):
			player.call("set_controls", true)
		elif player.get("controls_enabled") != null:
			player.set("controls_enabled", true)
		player.velocity = Vector3.ZERO
		_reset_player_camera(player)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if _overlay != null and is_instance_valid(_overlay):
		_overlay.call("_update_physics_freeze")

func _reset_player_camera(player: CharacterBody3D) -> void:
	if player == null:
		return
	var rig := player.get_node_or_null(CAMERA_RIG_NAME) as Node3D
	if rig == null:
		return
	if rig.has_method("cutscene_end"):
		rig.call("cutscene_end")
	else:
		if rig.get("debug_freeze") != null:
			rig.set("debug_freeze", false)
		if rig.get("overview") != null:
			rig.set("overview", false)
		if rig.has_method("reset"):
			rig.call("reset")
	var camera := rig.get_node_or_null(CAMERA_NAME) as Camera3D
	if camera != null:
		camera.current = true

## Last safe grounded position -------------------------------------------

func _physics_process(delta: float) -> void:
	if _transitioning or get_tree().paused or _movement_debug_active() or _cutscene_active():
		return
	var player := _player()
	if player == null:
		return
	var location := _location_key()
	if location != _safe_location:
		_safe_location = location
		_has_safe_position = false
		_safe_sample_timer = 0.0
	if not player.is_on_floor() or absf(player.velocity.y) > 0.5 or not player.global_position.is_finite():
		_safe_sample_timer = 0.0
		return
	_safe_sample_timer -= delta
	if _safe_sample_timer > 0.0:
		return
	_safe_sample_timer = SAFE_SAMPLE_INTERVAL
	_safe_position = player.global_position
	_safe_rotation_y = player.rotation.y
	_has_safe_position = true

func _location_key() -> String:
	var scene := get_tree().current_scene
	if scene == null:
		return ""
	var room := ""
	var flow := get_node_or_null("/root/SceneFlow")
	if flow != null:
		room = str(flow.get("current_room"))
	return "%d:%s" % [scene.get_instance_id(), room]

func _movement_debug_active() -> bool:
	if _overlay == null or not is_instance_valid(_overlay):
		return false
	return bool(_overlay.get("_freecam")) or bool(_overlay.get("_fly")) or bool(_overlay.get("_noclip"))

func _cutscene_active() -> bool:
	var director := get_node_or_null("/root/CutsceneDirector")
	return director != null and director.has_method("is_active") and bool(director.call("is_active"))

## Chapter/beat recovery --------------------------------------------------

func _cmd_restart(args: PackedStringArray) -> void:
	if not _no_args(args, "/restart"):
		return
	var progress := _current_progress()
	if progress.is_empty():
		return
	await _load_beat(int(progress["chapter"]), String(progress["beat"]), "Restarted")

func _cmd_next(args: PackedStringArray) -> void:
	if not _no_args(args, "/next"):
		return
	var progress := _current_progress()
	if progress.is_empty():
		return
	var chapter := int(progress["chapter"])
	var beat := String(progress["beat"])
	var rows: Array = GameState.BEAT_LABELS.get(chapter, [])
	for index in range(rows.size()):
		if String(rows[index][0]) != beat:
			continue
		if index + 1 >= rows.size():
			_say("%s is the last beat in chapter %d; there is no next beat in this chapter." % [beat, chapter], 2)
			return
		var next_beat := String(rows[index + 1][0])
		await _load_beat(chapter, next_beat, "Advanced to")
		return
	_say("Current beat %s is not listed for chapter %d; use /restart or Chapter Select." % [beat, chapter], 2)

func _current_progress() -> Dictionary:
	var state := get_node_or_null("/root/GameState")
	if state == null or not bool(state.get("playing")):
		_say("No active chapter. Start or continue a game first.", 2)
		return {}
	var chapter := int(state.get("chapter"))
	var beat := str(state.get("beat"))
	if chapter <= 0 or beat == "":
		_say("No active chapter and beat to recover.", 2)
		return {}
	return {"chapter": chapter, "beat": beat}

func _load_beat(chapter: int, beat: String, verb: String) -> void:
	if _transitioning:
		_say("A chapter recovery is already loading; please wait.", 2)
		return
	var flow := get_node_or_null("/root/SceneFlow")
	if flow == null or not flow.has_method("begin_chapter"):
		_say("SceneFlow.begin_chapter is unavailable in this branch.", 2)
		return
	if bool(flow.get("_busy")):
		_say("A scene transition is already running; try again when it finishes.", 2)
		return
	_transitioning = true
	_reset_runtime(true)
	_say("Loading chapter %d, beat %s from its beginning…" % [chapter, beat], 0)
	await flow.call("begin_chapter", chapter, beat)
	_transitioning = false
	_say("%s chapter %d, beat %s." % [verb, chapter, beat], 1)

## Rendering and window recovery -----------------------------------------

## The vista keeps its own quality switch beside the viewport one, so the
## expensive atmosphere extras follow /perf low and /perf high.
func _sky_low_quality(value: bool) -> void:
	var root_node := SceneFlow.root
	if root_node != null and root_node.has_method("set_low_quality"):
		root_node.call("set_low_quality", value)

func _cmd_perf(args: PackedStringArray) -> void:
	if args.size() != 1 or (args[0].to_lower() != "low" and args[0].to_lower() != "high"):
		_say("usage: /perf <low|high>", 2)
		return
	var preset := args[0].to_lower()
	var viewport := get_viewport()
	if preset == "low":
		if _low_quality:
			_say("Emergency low-quality preset is already active. /perf high restores your previous settings.", 0)
			return
		_quality_snapshot = {
			"scaling_3d_scale": viewport.get("scaling_3d_scale"),
			"msaa_3d": viewport.get("msaa_3d"),
			"screen_space_aa": viewport.get("screen_space_aa"),
			"use_taa": viewport.get("use_taa"),
		}
		viewport.set("scaling_3d_scale", LOW_RENDER_SCALE)
		viewport.set("msaa_3d", Viewport.MSAA_DISABLED)
		viewport.set("screen_space_aa", Viewport.SCREEN_SPACE_AA_DISABLED)
		viewport.set("use_taa", false)
		_low_quality = true
		# The vista gives up its costliest extras with the resolution: sun
		# shadows, the sun flare, the second rain sheet and the spot bolts.
		_sky_low_quality(true)
		_say("Emergency low-quality preset on: 60% 3D resolution, MSAA/FXAA/TAA off, sun shadows and weather extras off. /perf high restores the previous settings.", 1)
		return
	if not _low_quality:
		_say("Quality is already at its normal settings; there is no emergency preset to restore.", 0)
		return
	for property_name in _quality_snapshot:
		viewport.set(String(property_name), _quality_snapshot[property_name])
	_quality_snapshot.clear()
	_low_quality = false
	_sky_low_quality(false)
	_say("Previous 3D resolution and anti-aliasing settings restored.", 1)

func _cmd_fullscreen(args: PackedStringArray) -> void:
	if not _no_args(args, "/fullscreen"):
		return
	if DisplayServer.get_name() == "headless":
		_say("Fullscreen cannot be toggled on a headless display.", 2)
		return
	var mode := DisplayServer.window_get_mode()
	var was_full := mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	var target_name := "windowed" if was_full else "fullscreen"
	var save := get_node_or_null("/root/SaveManager")
	if save != null and save.has_method("set_value"):
		# Keep the Settings menu and its persisted window preference in sync.
		save.call("set_value", "window_mode", target_name)
		if save.has_method("save_settings"):
			save.call("save_settings")
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if was_full else DisplayServer.WINDOW_MODE_FULLSCREEN)
	_say("Display switched to %s mode." % target_name, 1)

## Shared helpers ---------------------------------------------------------

func _player() -> CharacterBody3D:
	return get_tree().get_first_node_in_group(PLAYER_GROUP) as CharacterBody3D

func _no_args(args: PackedStringArray, usage: String) -> bool:
	if args.is_empty():
		return true
	_say("usage: " + usage, 2)
	return false

func _say(text: String, kind: int = 0) -> void:
	if _overlay != null and is_instance_valid(_overlay):
		_overlay.call("_say", text, kind)
