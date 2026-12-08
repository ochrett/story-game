extends Node

## Owns the playing state: fade, title cards, doors, the cream HUD, the pause
## menu and the active chapter director. Nothing here runs for the Phase 1
## screenshot contract because `wants_gameplay` only turns on from the menus.

signal gameplay_started()
signal room_entered(room_id: String, room_root: Node3D)
signal village_entered()
signal transition_started()
signal transition_finished()
signal chapter_finished(chapter: int)

## Automated chapter harnesses switch this off so a verified chapter does not
## start the next one while the harness is quitting.
var auto_chain := true

const DoorScript := preload("res://scripts/systems/interactable_door.gd")

const ROOM_LABELS := {
	"indah_home": "home",
	"classroom_x4": "Classroom X-4",
	"school_corridor": "the school corridor",
	"staff_room": "the staff room",
	"bk_room": "the counselling room",
	"science_lab": "the science lab",
	"school_warehouse": "the warehouse",
	"ewaste_shed": "the e-waste shed",
	"church": "the church",
}

const ROOM_AMBIENCE := {
	"classroom_x4": "amb_classroom",
	"school_corridor": "amb_corridor",
	"school_warehouse": "amb_warehouse",
	"ewaste_shed": "amb_shed",
}

var wants_gameplay := false
var root: Node3D
var player: CharacterBody3D
var current_room := ""
var room_root: Node3D
var hud: CanvasLayer
var runner: Node

var _overlay: CanvasLayer
var _fade: ColorRect
var _card: Control
var _card_title: Label
var _card_sub: Label
var _pause: CanvasLayer
var _busy := false
## True only for the fade of a door transition, so a beat can wait for the
## player to actually be standing in the new room before it starts a scene.
var _door_busy := false
var _door_nodes: Array = []
var _spawn_override := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_overlay = CanvasLayer.new()
	_overlay.name = "SceneFlowOverlay"
	_overlay.layer = 40
	_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_overlay)
	_fade = ColorRect.new()
	_fade.name = "Fade"
	_fade.color = Color(0.11, 0.09, 0.07, 0.0)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(_fade)
	_build_card()
	chapter_finished.connect(_on_chapter_finished)

func _on_chapter_finished(chapter: int) -> void:
	print("SCENEFLOW CHAPTER FINISHED %d" % chapter)
	var next_id := chapter + 1
	if not auto_chain:
		return
	if GameState.chapter_script_exists(next_id):
		await begin_chapter(next_id, first_beat(next_id))
		return
	await _run_ending()

## Final card of the game: moral value, credits, completion unlock, menu.
func _run_ending() -> void:
	GameState.set_flag("game_completed", true)
	SaveManager.mark_completed()
	SaveManager.save_game()
	var path := "res://scenes/ui/ending_credits.tscn"
	if ResourceLoader.exists(path):
		var packed := load(path) as PackedScene
		if packed != null:
			var credits := packed.instantiate() as Node
			add_child(credits)
			if credits.has_signal("finished"):
				var out: Signal = credits.get("finished")
				await out
			if is_instance_valid(credits):
				credits.queue_free()
	print("SCENEFLOW ENDING DONE")
	if GameState.test_mode:
		return
	notify("Thank you for playing RUANG 10.")
	await get_tree().create_timer(1.2).timeout
	await return_to_menu()

func first_beat(chapter: int) -> String:
	var rows: Array = GameState.BEAT_LABELS.get(chapter, [])
	if rows.size() > 0:
		return String(rows[0][0])
	return "%d.1" % chapter

func _build_card() -> void:
	_card = Control.new()
	_card.name = "TitleCard"
	_card.set_anchors_preset(Control.PRESET_FULL_RECT)
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.modulate.a = 0.0
	# A transparent Control still owns a hit rectangle. Hide the whole card at
	# rest so its centre column cannot swallow clicks in a teaching window.
	_card.visible = false
	_overlay.add_child(_card)
	var shade := ColorRect.new()
	shade.color = Color(0.10, 0.08, 0.06, 0.94)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.add_child(shade)
	var holder := CenterContainer.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.add_child(holder)
	var column := CreamUI.vbox(12)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	holder.add_child(column)
	_card_title = CreamUI.title("", 64, CreamUI.BG)
	_card_title.custom_minimum_size = Vector2(900, 0)
	column.add_child(_card_title)
	_card_sub = CreamUI.title("", 30, Color("#CBB894"))
	_card_sub.custom_minimum_size = Vector2(900, 0)
	column.add_child(_card_sub)

func register_root(new_root: Node3D) -> void:
	root = new_root
	current_room = ""
	room_root = null
	player = root.get_node_or_null("Player") as CharacterBody3D
	var legacy := root.get_node_or_null("HUD")
	if legacy:
		legacy.queue_free()
	_attach_hud()
	QuestManager.attach_to(root)
	CutsceneDirector.setup(player)
	_enter_village_doors()
	# Free roam is keyboard-driven, so the system pointer stays on screen: the
	# old hide-while-playing switch left the cursor dead after every quiz.
	CreamUI.set_cursor(true)
	AudioManager.play_music("music_village", 1.2)
	AudioManager.play_ambience("amb_village_day", 1.2)
	gameplay_started.emit()
	_launch_director(GameState.chapter, GameState.beat)

func _attach_hud() -> void:
	if hud != null and is_instance_valid(hud):
		hud.queue_free()
	var scene := load("res://scenes/ui/game_hud.tscn") as PackedScene
	if scene == null:
		push_warning("SceneFlow: game_hud.tscn missing")
		return
	hud = scene.instantiate() as CanvasLayer
	add_child(hud)
	if hud.has_method("setup"):
		hud.call("setup", player)

func _launch_director(chapter: int, beat: String) -> void:
	if runner != null and is_instance_valid(runner):
		runner.queue_free()
	runner = null
	if chapter <= 0:
		return
	var path := String(GameState.CHAPTER_SCRIPTS.get(chapter, ""))
	if path == "" or not ResourceLoader.exists(path):
		push_warning("SceneFlow: no director for chapter %d" % chapter)
		return
	var runner_script := load("res://scripts/chapters/chapter_runner.gd") as Script
	runner = runner_script.new()
	runner.name = "ChapterRunner"
	add_child(runner)
	runner.call("start", chapter, beat)

## Boot flow -------------------------------------------------------------

func start_new_game() -> void:
	GameState.reset_progress()
	SaveManager.delete_save()
	await _launch(1, "1.1")

func continue_game() -> bool:
	if not SaveManager.load_game():
		return false
	await _launch(GameState.chapter, GameState.beat)
	return true

func begin_chapter(chapter: int, beat: String) -> void:
	GameState.chapter = chapter
	GameState.beat = beat
	# Before the scene exists: interiors are built with the flags already read.
	# The backpack is filled too, so a mid-chapter beat opens with the items a
	# full playthrough would already be carrying.
	GameState.apply_beat_preconditions(beat)
	GameState.apply_beat_items(beat)
	await _launch(chapter, beat)

func _launch(chapter: int, beat: String) -> void:
	if _busy:
		return
	_busy = true
	_door_busy = false
	wants_gameplay = true
	GameState.playing = true
	GameState.chapter = chapter
	GameState.beat = beat
	root = null
	# The director that was running belongs to the scene being replaced. Drop
	# it first (as return_to_menu does), so an outgoing chapter cannot finish
	# its beats over the top of the next jump.
	if runner != null and is_instance_valid(runner):
		runner.queue_free()
	runner = null
	QuestManager.clear_objective()
	CutsceneDirector.end()
	DialogueManager.dialogue_open = false
	await fade_out(0.45)
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	var waited := 0.0
	while root == null and waited < 10.0:
		await get_tree().process_frame
		waited += 0.016
	await fade_in(0.55)
	_busy = false

func return_to_menu() -> void:
	if _busy:
		return
	_busy = true
	_door_busy = false
	close_pause()
	if runner != null and is_instance_valid(runner):
		runner.queue_free()
	runner = null
	if hud != null and is_instance_valid(hud):
		hud.queue_free()
	hud = null
	QuestManager.clear_objective()
	DialogueManager.box_hide()
	DialogueManager.dialogue_open = false
	CutsceneDirector.end()
	wants_gameplay = false
	GameState.playing = false
	AudioManager.stop_ambience(0.4)
	await fade_out(0.5)
	root = null
	player = null
	get_tree().change_scene_to_file("res://scenes/boot/main_menu.tscn")
	await fade_in(0.5)
	_busy = false

func quit_game() -> void:
	await fade_out(0.4)
	get_tree().quit(0)

## Fades and cards -------------------------------------------------------

func fade_out(duration: float = 0.5) -> void:
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, maxf(duration, 0.01))
	await tween.finished

func fade_in(duration: float = 0.5) -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 0.0, maxf(duration, 0.01))
	await tween.finished
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE

func show_title_card(card_title: String, card_sub: String = "", hold: float = 2.2) -> void:
	_card_title.text = card_title
	_card_sub.text = card_sub
	if DialogueManager.auto_advance:
		hold = 0.02
	_card.visible = true
	var tween := create_tween()
	tween.tween_property(_card, "modulate:a", 1.0, 0.45)
	await tween.finished
	await get_tree().create_timer(maxf(hold, 0.01)).timeout
	var out := create_tween()
	out.tween_property(_card, "modulate:a", 0.0, 0.45)
	await out.finished
	_card.visible = false

## Doors -----------------------------------------------------------------

func _clear_doors() -> void:
	for node in _door_nodes:
		if is_instance_valid(node):
			node.queue_free()
	_door_nodes.clear()

func _spawn_doors(room_filter: String, parent: Node3D) -> void:
	if parent == null:
		return
	for door in VillageLayout.DOORS:
		if String(door["room"]) != room_filter:
			continue
		var node := DoorScript.new() as Node3D
		node.name = String(door["name"])
		node.set("door", door)
		parent.add_child(node)
		node.position = door["pos"]
		node.rotation = Vector3(0.0, deg_to_rad(float(door["yaw"])), 0.0)
		_door_nodes.append(node)

func _enter_village_doors() -> void:
	_clear_doors()
	var world := root.get_node_or_null("World") as Node3D
	_spawn_doors("", world)

func _room_for_scene(scene_path: String) -> String:
	for id in VillageLayout.ROOMS:
		if String(VillageLayout.ROOMS[id]["scene"]) == scene_path:
			return String(id)
	return ""

func prompt_for_door(door: Dictionary) -> String:
	var target := String(door.get("to", ""))
	if target.ends_with("main.tscn"):
		return "Go outside"
	var room_id := _room_for_scene(target)
	return "Enter " + String(ROOM_LABELS.get(room_id, "the building"))

func use_door(door: Dictionary) -> void:
	if _busy or _door_busy or root == null:
		return
	_door_busy = true
	transition_started.emit()
	var target_scene := String(door.get("to", ""))
	var spawn := String(door.get("spawn", ""))
	if player:
		player.call("set_controls", false)
	AudioManager.play_sfx("sfx_page", -16.0)
	await fade_out(0.32)
	if target_scene.ends_with("main.tscn"):
		_exit_room(spawn)
	else:
		var room_id := _room_for_scene(target_scene)
		if room_id == "":
			push_warning("SceneFlow: unknown room for " + target_scene)
		else:
			_enter_room(room_id, spawn)
	await get_tree().process_frame
	await fade_in(0.32)
	if player:
		# A beat can start its cutscene while the fade is still running. The
		# cutscene's lock is the newer intent, so the fade must not hand the
		# player back to free roam (that let them slip back out the door in
		# the middle of a scene and run the rest of it outside).
		player.call("set_controls", not CutsceneDirector.is_active())
	_door_busy = false
	transition_finished.emit()

## True while a door is fading in or out. Directors check it before they
## take the camera, so the fade's own control restore never lands mid-scene.
func is_transitioning() -> bool:
	return _door_busy

func _enter_room(room_id: String, spawn: String) -> void:
	if root == null or not root.has_method("enter_room"):
		return
	_clear_doors()
	room_root = root.call("enter_room", room_id) as Node3D
	current_room = room_id
	if spawn != "":
		root.call("place_player_at_spot", spawn, room_id)
	if room_root != null:
		_spawn_doors(room_id, room_root)
	var ambience := String(ROOM_AMBIENCE.get(room_id, ""))
	if ambience != "":
		AudioManager.play_ambience(ambience, 0.8)
	else:
		AudioManager.stop_ambience(0.5)
	room_entered.emit(room_id, room_root)

func _exit_room(spawn: String) -> void:
	if root == null or not root.has_method("exit_room"):
		return
	_clear_doors()
	root.call("exit_room")
	current_room = ""
	room_root = null
	if spawn != "":
		root.call("place_player_at_spot", spawn)
	_enter_village_doors()
	AudioManager.play_ambience("amb_village_day", 0.9)
	village_entered.emit()

## Teleport helpers used by the directors -------------------------------

func teleport_village(spot_name: String) -> bool:
	if root == null:
		return false
	if current_room != "":
		_exit_room(spot_name)
		return true
	return bool(root.call("place_player_at_spot", spot_name))

func teleport_room(room_id: String, spot_name: String) -> bool:
	if root == null:
		return false
	if current_room == room_id and room_root != null:
		return bool(root.call("place_player_at_spot", spot_name, room_id))
	_enter_room(room_id, spot_name)
	return true

## Sky and light ----------------------------------------------------------

func set_sky(mode: String, seconds: float = 2.0) -> void:
	if root == null or not root.has_method("set_sky"):
		return
	root.call("set_sky", mode, seconds)

## Pause and settings ----------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if not GameState.playing or root == null:
		return
	if event.is_action_pressed("ui_cancel"):
		if CutsceneDirector.is_active():
			return
		if _pause != null and is_instance_valid(_pause):
			close_pause()
		else:
			open_pause()
		get_viewport().set_input_as_handled()

func open_pause() -> void:
	if _pause != null and is_instance_valid(_pause):
		return
	var scene := load("res://scenes/ui/pause_menu.tscn") as PackedScene
	if scene == null:
		return
	_pause = scene.instantiate() as CanvasLayer
	add_child(_pause)
	get_tree().paused = true
	CreamUI.set_cursor(true)

func close_pause() -> void:
	if _pause != null and is_instance_valid(_pause):
		_pause.queue_free()
	_pause = null
	if get_tree().paused:
		get_tree().paused = false
	# Whatever is underneath still needs the pointer (a quiz card, usually), and
	# free roam keeps it too, so closing the menu never blanks the cursor.
	CreamUI.set_cursor(true)

func is_paused() -> bool:
	return _pause != null and is_instance_valid(_pause)

func notify(text: String) -> void:
	if hud != null and is_instance_valid(hud) and hud.has_method("toast"):
		hud.call("toast", text)
