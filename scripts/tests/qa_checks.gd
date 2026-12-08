extends Node

## Phase 4 automated QA: the teaching maths, physics and chemistry solvers,
## the save/load round-trip and all three chapter directors, checked without
## opening a window. Run with `--headless -- --qa-check`.

var _failures := 0
var _count := 0
var _save_backup := PackedByteArray()
var _had_save := false

func _ready() -> void:
	GameState.test_mode = true
	_had_save = FileAccess.file_exists("user://save_game.cfg")
	if _had_save:
		_save_backup = FileAccess.get_file_as_bytes("user://save_game.cfg")
	AudioManager.set_bus_linear("Master", 0.0)
	print("QA START")
	_check_dirs()
	_check_quadratic()
	_check_glbb()
	_check_chemistry()
	_check_conveyor()
	_check_informatics()
	_check_save()
	_check_unlock()
	_check_dialogue()
	_check_credits()
	_check_camera_rig()
	await _check_title_card()
	_check_quest_beacon()
	_restore_save()
	print("QA CHECKS %d" % _count)
	if _failures == 0:
		print("QA PASS")
	else:
		print("QA FAIL %d" % _failures)
	get_tree().quit(0 if _failures == 0 else 1)

func _check(label: String, ok: bool, detail: String = "") -> void:
	_count += 1
	if not ok:
		_failures += 1
	print("QA %s %s%s" % ["OK" if ok else "FAIL", label, (" " + detail) if detail != "" else ""])

func _check_dirs() -> void:
	for id in [1, 2, 3]:
		var path := String(GameState.CHAPTER_SCRIPTS.get(id, ""))
		var script: Script = null
		if ResourceLoader.exists(path):
			script = load(path) as Script
		var ok := script != null and script.can_instantiate()
		_check("DIRECTOR chapter %d" % id, ok, path)
	var beats: Array = GameState.BEAT_LABELS.get(3, [])
	_check("BEATS chapter 3", beats.size() == 9, "count=%d" % beats.size())

func _check_quadratic() -> void:
	var puzzle := Ch3QuadraticPuzzle.new()
	var first: Array = puzzle._solve(1.0, -3.0, -10.0)
	var second: Array = puzzle._solve(1.0, -1.0, -12.0)
	var ok := first.size() == 2 and absf(float(first[0]) - 5.0) < 0.001 and absf(float(first[1]) + 2.0) < 0.001
	_check("QUAD x(x-3)=10", ok, "roots=%.2f,%.2f" % [float(first[0]), float(first[1])])
	var ok2 := second.size() == 2 and absf(float(second[0]) - 4.0) < 0.001 and absf(float(second[1]) + 3.0) < 0.001
	_check("QUAD x(x-1)=12", ok2, "roots=%.2f,%.2f" % [float(second[0]), float(second[1])])
	_check("TICKET code 5243", String(puzzle._code) == "5243", String(puzzle._code))
	puzzle.free()

func _check_glbb() -> void:
	var sim := Ch3GlbbBikeSim.new()
	sim.setup("QA", Vector3(-79.0, 0.0, 6.5), Vector3(30.0, 0.0, 6.5), 20.0)
	var dist_ok := absf(sim.distance - 109.0) < 0.01
	_check("GLBB distance 109 m", dist_ok, "%.2f" % sim.distance)
	var window_ok := sim.brake_unlock_dist >= 6.0 and sim.brake_unlock_dist <= 50.0
	_check("GLBB brake window", window_ok, "unlock=%.1f m" % sim.brake_unlock_dist)
	sim.free()

func _check_chemistry() -> void:
	var hazard: Array = ["Li|O", "F|Li", "C|H", "O|Si"]
	var safe: Array = ["H|O", "Cl|Na", "C|O"]
	var ok := true
	for key in hazard:
		var row: Dictionary = Ch3ChemistryBonding.COMPOUNDS.get(String(key), {})
		if row.is_empty() or not bool(row.get("hazard", false)):
			ok = false
	for key in safe:
		var row: Dictionary = Ch3ChemistryBonding.COMPOUNDS.get(String(key), {})
		if row.is_empty() or bool(row.get("hazard", true)):
			ok = false
	_check("CHEM hazard and safe compounds", ok, "7 compounds")
	var elements: Dictionary = Ch3ChemistryBonding.ELEMENTS
	_check("CHEM valence table", elements.size() >= 7, "elements=%d" % elements.size())

func _check_conveyor() -> void:
	var hazards: Array = Ch3ConveyorSorting.HAZARD_ITEMS
	var safe: Array = Ch3ConveyorSorting.SAFE_ITEMS
	_check("CONVEYOR 20 items", hazards.size() + safe.size() == 20, "%d+%d" % [hazards.size(), safe.size()])
	_check("CONVEYOR belt speed", absf(float(Ch3ConveyorSorting.BASE_SPEED) - 0.8) < 0.001, "%.1f m/s" % float(Ch3ConveyorSorting.BASE_SPEED))

func _check_informatics() -> void:
	var rec := Ch3InformaticsRecovery.new()
	var ok := String(rec._to_base(146, 2)) == "10010010"
	_check("INFO 146 to base 2", ok, String(rec._to_base(146, 2)))
	var ok2 := String(rec._to_base(157, 10)) == "157"
	_check("INFO 157 to base 10", ok2, String(rec._to_base(157, 10)))
	var ok3 := String(rec._to_base(47, 16)) == "2F"
	_check("INFO 47 to base 16", ok3, String(rec._to_base(47, 16)))
	_check("INFO 6 challenges", int(Ch3InformaticsRecovery.PROMPTS) == 6, "%d" % int(Ch3InformaticsRecovery.PROMPTS))
	rec.free()

func _check_save() -> void:
	GameState.reset_progress()
	GameState.chapter = 2
	GameState.beat = "2.6"
	GameState.set_flag("qa_round_trip", true)
	GameState.add_item("qa_item", "QA item", "icon_notebook.png")
	var saved := SaveManager.save_game()
	GameState.reset_progress()
	GameState.chapter = 0
	var loaded := SaveManager.load_game()
	var ok := saved and loaded and GameState.chapter == 2 and GameState.beat == "2.6"
	ok = ok and bool(GameState.flag("qa_round_trip", false)) and GameState.has_item("qa_item")
	_check("SAVE round trip", ok, "chapter=%d beat=%s" % [GameState.chapter, GameState.beat])
	GameState.reset_progress()

func _check_unlock() -> void:
	SaveManager.save_game()
	SaveManager.mark_completed()
	var first := SaveManager.has_completed_game()
	SaveManager.delete_save()
	var survived := SaveManager.has_completed_game()
	_check("UNLOCK completion seal", first and survived, "after delete_save=%s" % str(survived))
	_check("UNLOCK no stale save", not SaveManager.has_save(), "save_summary empty")

func _check_dialogue() -> void:
	var lines: Dictionary = Chapter3Dialogue.LINES
	_check("DIALOGUE chapter 3 keys", lines.size() >= 50, "keys=%d" % lines.size())
	var moral: Array = Chapter3Dialogue.line("moral")
	_check("DIALOGUE moral quote", moral.size() == 3 and String(moral[1]) != "", "speaker=%s" % String(moral[0]))

func _check_credits() -> void:
	var script := load("res://scripts/ui/ending_credits.gd") as Script
	var card: Node = null
	if script != null and script.can_instantiate():
		card = script.new()
	var body := ""
	var moral_ok := false
	if card != null:
		body = String(card.call("_credits_text"))
		var moral: Array = Chapter3Dialogue.line("moral")
		moral_ok = String(card.call("_moral_text")) == String(moral[1])
	_check("CREDITS markdown source", body.find("Thank you for playing") >= 0, "chars=%d" % body.length())
	_check("CREDITS moral quote", moral_ok, "matches beat 3.9")
	if card != null:
		card.free()

func _check_camera_rig() -> void:
	var packed := load("res://scenes/player.tscn") as PackedScene
	if packed == null:
		_check("CAMERA rig scene", false, "player.tscn missing")
		return
	var actor := packed.instantiate() as Node3D
	add_child(actor)
	var rig := actor.get_node_or_null("CameraPivot")
	var cam: Camera3D = rig.get_node_or_null("Camera3D") as Camera3D if rig != null else null
	if rig == null or cam == null:
		_check("CAMERA rig nodes", false, "CameraPivot/Camera3D missing")
		remove_child(actor)
		actor.free()
		return
	cam.position = Vector3(1.0, 2.0, 3.0)
	cam.rotation = Vector3(0.4, 0.3, 0.2)
	rig.call("reset")
	var distance_ok := absf(cam.position.z - float(rig.get("distance"))) < 0.01
	var fov_ok := absf(cam.fov - float(rig.get("fov"))) < 0.01
	var reset_ok := cam.rotation.is_zero_approx() and distance_ok and fov_ok
	_check("CAMERA reset clears cutscene tilt", reset_ok, "rot=%s z=%.2f" % [str(cam.rotation), cam.position.z])
	var feet_ok := float(rig.get("follow_height")) <= 1.5
	_check("CAMERA keeps feet in frame", feet_ok, "follow_height=%.2f" % float(rig.get("follow_height")))
	rig.set("overview", true)
	rig.set("_overview_blend", 1.0)
	rig.call("cutscene_begin")
	rig.call("cutscene_end")
	var overview_ok := not bool(rig.get("overview")) and cam.rotation.is_zero_approx()
	_check("CAMERA overview exits on cutscene", overview_ok, "overview=%s" % str(bool(rig.get("overview"))))
	remove_child(actor)
	actor.free()

func _check_title_card() -> void:
	var card := SceneFlow.get("_card") as Control
	_check("TITLE hidden before card", card != null and not card.visible)
	if card == null:
		return
	await SceneFlow.show_title_card("QA TITLE", "overlay input guard", 0.01)
	_check("TITLE hidden after card", not card.visible)

func _check_quest_beacon() -> void:
	var holder := Node3D.new()
	add_child(holder)
	QuestManager.attach_to(holder)
	var old_room := SceneFlow.current_room
	# The waypoint ring is a ground marker only; rooms mark their spots with
	# InteractableProp rings instead, so it stays hidden in interiors.
	SceneFlow.current_room = "classroom_x4"
	QuestManager.set_objective("QA", "QA", Vector3(3.9, 0.0, 2.9), "Desk")
	QuestManager._process(0.016)
	var beacon := QuestManager.get("_beacon") as Node3D
	var beacon_ok := beacon != null and not beacon.visible
	var ring_ok := false
	if beacon != null:
		var marker := beacon.get_node_or_null("Marker") as MeshInstance3D
		ring_ok = marker != null and marker.mesh is TorusMesh
	_check("QUEST beacon hidden indoors", beacon_ok and ring_ok, "ring=%s" % str(ring_ok))
	SceneFlow.current_room = ""
	QuestManager._process(0.016)
	_check("QUEST beacon visible outdoors", beacon_ok and beacon != null and beacon.visible)
	QuestManager.clear_objective()
	remove_child(holder)
	holder.free()
	SceneFlow.current_room = old_room

func _restore_save() -> void:
	var dir := DirAccess.open("user://")
	if _had_save:
		var file := FileAccess.open("user://save_game.cfg", FileAccess.WRITE)
		if file:
			file.store_buffer(_save_backup)
			file.close()
	elif dir and dir.file_exists("save_game.cfg"):
		dir.remove("save_game.cfg")
