extends Node

## Chapter Select audit for Chapters 1-3. Every beat is launched through the
## real Chapter Select path (SceneFlow.begin_chapter, with only the pre-beat
## flags and items applied, as a reloaded save has them), then checked for a
## visible top-left objective and the exact room or exterior spot the beat
## opens in. Run with `--headless --path . -- --select-audit`.

## Some beats open on a card or a cutscene and only then set their objective,
## which takes longer than the default in a real-time run too.
const SETTLE := {"1.5": 3.0, "1.7": 3.0, "1.8": 3.0, "2.4": 2.6, "2.10": 2.6, "3.9": 3.0}
const SETTLE_DEFAULT := 2.0

var _beat := ""
var _beat_target := ""
var _had_save := false
var _save_backup := PackedByteArray()
var _trace := 0.0
var _shed_reported := ""
var _beat_seen := false
var _snapshot_taken := false
var _elapsed := 0.0
var _failures := 0
var _levels := 0
var _done := false

## beat id -> [room for the beat, position or spot name where that beat
## prints its first "CH BEAT" line, quest word or words that must show]
const EXPECTATIONS := {
	"1.1": ["", "Spawn_IndahHome_2", ["Jalan Melati"]],
	"1.2": ["", "Spawn_IndahHome_2", ["Jalan Melati"]],
	"1.3": ["", "Spawn_SchoolGate_1", ["SMAN 1", "Classroom X-4"]],
	"1.4": ["", "Spawn_IndahHome_2", ["home"]],
	"1.5": ["indah_home", "Spawn_IndahHome_1", ["laptop"]],
	"1.6": ["indah_home", "Spawn_IndahHome_1", ["laptop"]],
	"1.7": ["indah_home", "Spawn_IndahHome_1", ["exam", "class", "bag"]],
	"1.8": ["indah_home", "Spawn_IndahHome_1", ["exam", "results"]],
	"2.1": ["classroom_x4", "Spawn_ClassroomX4_1", ["seat", "lesson"]],
	"2.2": ["", "Spawn_Corridor_2", ["corridor"]],
	"2.3": ["", "Spawn_Corridor_2", ["breath", "yard"]],
	"2.4": ["", "Spawn_Church_2", ["church"]],
	"2.5": ["church", "Spawn_Church_1", ["map"]],
	"2.6": ["", "Spawn_IndahHome_2", ["home", "house"]],
	"2.7": ["indah_home", "Spawn_IndahHome_1", ["lab", "worksheet"]],
	"2.8": ["", "Spawn_BKRoom_2", ["counselling"]],
	"2.9": ["", "Spawn_SchoolGate_1", ["staff room"]],
	"2.10": ["staff_room", "Spawn_StaffRoom_1", ["mediation", "staff room"]],
	"3.1": ["", "Spawn_ClassroomX4_2", ["bicycle"]],
	"3.2": ["", "Spawn_IndahHome_2", ["house", "bag"]],
	"3.3": ["", "Spawn_IndahHome_2", ["door", "porch"]],
	"3.4": ["", "Spawn_IndahHome_2", ["post"]],
	"3.5": ["", "POST_OFFICE_GATE", ["home", "pack"]],
	"3.6": ["ewaste_shed", "Spawn_EWasteShed_1", ["Joko", "conveyor", "shed"]],
	"3.7": ["", "Spawn_IndahHome_2", ["house", "laptop"]],
	"3.8": ["", "Spawn_IndahHome_2", ["school"]],
	"3.9": ["", "Spawn_Warehouse_2", ["scrap", "workshop"]],
}

var _queue: Array = []

func _ready() -> void:
	_capture_save()
	GameState.test_mode = false
	SceneFlow.auto_chain = false
	DialogueManager.auto_advance = true
	DialogueManager.auto_choice = 0
	AudioManager.set_bus_linear("Master", 0.0)
	for chapter_id in [1, 2, 3]:
		for row in GameState.BEAT_LABELS[chapter_id]:
			_queue.append(String(row[0]))
	print("SELECTAUDIT START beats=%d" % _queue.size())
	_run_all.call_deferred()

func _run_all() -> void:
	for beat_id in _queue:
		await _audit_beat(beat_id)
	await _restore_save()
	print("SELECTAUDIT BEATS %d LEVELS %d FAILURES %d" % [_queue.size(), _levels, _failures])
	_finish(0 if _failures == 0 and _levels == _queue.size() else 1)

func _audit_beat(beat_id: String) -> void:
	GameState.reset_progress()
	GameState.apply_beat_preconditions(beat_id)
	GameState.apply_beat_items(beat_id)
	_beat_target = beat_id
	_beat = ""
	_beat_seen = false
	_snapshot_taken = false
	_shed_reported = ""
	# begin_chapter fades out, swaps the scene, and fades in (0.55s). Meanwhile
	# the director starts in main.tscn's _ready(), so we monitor _process() for
	# the exact frame beat_started == beat_id instead of waiting for fade_in.
	SceneFlow.begin_chapter(int(beat_id.split(".")[0]), beat_id)
	var start_wait := 0.0
	while not _beat_seen and start_wait < 6.0:
		await get_tree().process_frame
		start_wait += get_process_delta_time()
	if not _beat_seen:
		_fail(beat_id, "jump did not start %s (saw %s)" % [beat_id, _wanted_beat()])
		return
	var shed := beat_id == "3.6"
	var settle := float(SETTLE.get(beat_id, SETTLE_DEFAULT))
	var waited := 0.0
	while not _snapshot_taken and waited < settle:
		await get_tree().process_frame
		waited += get_process_delta_time()
		if shed and not String(QuestManager.title).to_lower().contains("ride home") and not String(QuestManager.title).to_lower().contains("dusk"):
			_check_cutscene_in_room(beat_id)
	if not _snapshot_taken:
		_fail(beat_id, "no quest card %.1f s into the beat" % settle)
	while SceneFlow._busy:
		await get_tree().process_frame
	GameState.playing = false
	if SceneFlow.runner != null and is_instance_valid(SceneFlow.runner):
		SceneFlow.runner.queue_free()
	SceneFlow.runner = null
	for i in range(3):
		await get_tree().process_frame

func _wanted_beat() -> String:
	var runner: Node = SceneFlow.runner
	var director: Node = null
	if runner != null and is_instance_valid(runner):
		director = runner.get("director")
	if director != null and is_instance_valid(director):
		return str(director.get_meta("beat_started", ""))
	# While a jump tears the old scene down, the runner is already freed but
	# its director is holding at a beat: that one must not count as opened.
	if SceneFlow.is_transitioning() or SceneFlow.root == null:
		return ""
	return "<gone>"

## Where the jump lands: the exact room (or the exterior) and the spot the
## beat opens on.
func _check_place(beat_id: String) -> void:
	var want: Array = EXPECTATIONS[beat_id]
	var room := String(want[0])
	var at_wait := String(want[1])
	_levels += 1
	var player := SceneFlow.player
	var pos := Vector3(9999.0, 0.0, 0.0)
	if player != null and is_instance_valid(player):
		pos = player.global_position
	if SceneFlow.current_room != room:
		_fail(beat_id, "room %s, expected %s" % [SceneFlow.current_room if SceneFlow.current_room != "" else "exterior", room if room != "" else "exterior"])
	var spawn_target := _spot_pos(at_wait, room)
	var off := Vector2(pos.x - spawn_target.x, pos.z - spawn_target.z).length()
	var limit := 14.0 if room == "" else 5.0
	if off > limit:
		_fail(beat_id, "spawn %.1f m from %s at %s" % [off, at_wait, str(pos)])
	else:
		print("SELECTAUDIT LEVEL %s room=%s spawn=%s off=%.2f m" % [beat_id, room if room != "" else "exterior", at_wait, off])

func _check_quest(beat_id: String) -> bool:
	var hud: CanvasLayer = SceneFlow.hud
	var title := String(QuestManager.title)
	var step := String(QuestManager.step)
	var text := (title + " " + step).to_lower()
	var hud_ok: bool = hud != null and is_instance_valid(hud) and bool(hud.get("visible"))
	var card: Control = null
	if hud_ok:
		card = hud.get("_objective_card") as Control
	var shown: bool = card != null and is_instance_valid(card) and card.visible
	var words: Array = EXPECTATIONS[beat_id][2]
	var matched := false
	for word in words:
		if text.contains(String(word).to_lower()):
			matched = true
	if title == "" or step == "" or not hud_ok or not shown or not matched:
		return false
	print("SELECTAUDIT QUEST %s '%s' / '%s'" % [beat_id, title, step])
	return true

## 3.6 has to play inside the shed: no cutscene camera and no player outside
## the shed box while the workshop beat is opening.
func _check_cutscene_in_room(beat_id: String) -> void:
	var player := SceneFlow.player
	if player == null or not is_instance_valid(player):
		return
	var pos := player.global_position
	var inside := absf(pos.x) < 6.0 and absf(pos.z) < 6.0
	var cam := get_viewport().get_camera_3d()
	var cam_inside := true
	if cam != null:
		var cam_pos := cam.global_position
		cam_inside = absf(cam_pos.x) < 8.0 and absf(cam_pos.z) < 8.0
	if inside and cam_inside:
		return
	var key := beat_id + str(cam_inside) + str(inside)
	if _shed_reported == key:
		return
	_shed_reported = key
	_fail(beat_id, "camera/player left the shed: player=%s" % str(pos))

func _spot_pos(spot_name: String, room: String) -> Vector3:
	if spot_name == "POST_OFFICE_GATE":
		return Vector3(80.0, 0.0, 6.0)
	for entry in VillageLayout.SPOTS:
		if String(entry["name"]) != spot_name:
			continue
		if room != "" and String(entry["room"]) != room:
			continue
		return entry["pos"]
	return Vector3.ZERO

func _fail(beat_id: String, text: String) -> void:
	_failures += 1
	print("SELECTAUDIT FAIL %s %s" % [beat_id, text])

func _capture_save() -> void:
	var file := FileAccess.open("user://save_game.cfg", FileAccess.READ)
	if file:
		_had_save = true
		_save_backup = file.get_buffer(file.get_length())
		file.close()

func _restore_save() -> void:
	var dir := DirAccess.open("user://")
	if _had_save:
		var file := FileAccess.open("user://save_game.cfg", FileAccess.WRITE)
		if file:
			file.store_buffer(_save_backup)
			file.close()
	elif dir and dir.file_exists("save_game.cfg"):
		dir.remove("save_game.cfg")

func _finish(code: int) -> void:
	if _done:
		return
	_done = true
	await _restore_save()
	get_tree().quit(code)

func _process(delta: float) -> void:
	_elapsed += delta
	if _done or _beat_target == "":
		return
	if not _beat_seen:
		if _wanted_beat() == _beat_target:
			_beat = _beat_target
			_beat_seen = true
			_check_place(_beat)
			if _beat == "3.6":
				_check_cutscene_in_room(_beat)
		else:
			return
	if _snapshot_taken:
		return
	# Blocks until the beat sets its objective, which some beats do only after
	# an opening card or cutscene, so the wait is capped at settle seconds.
	if _check_quest(_beat):
		_snapshot_taken = true