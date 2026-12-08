extends Node

## Chapter 2 - Words That Spread. Same director shape as Chapter 1: each
## beat waits for the player, a door or a teaching window, then advances the
## quest. The church rest beat is the one the master prompt adds to the
## phase document, so the dusk timing lives here rather than on a bench.
signal finished(chapter: int)

const BEATS := ["2.1", "2.2", "2.3", "2.4", "2.5", "2.6", "2.7", "2.8", "2.9", "2.10"]
const GATE := Vector3(30.0, 0.0, 4.0)
const HOME_DOOR := Vector3(-79.0, 0.0, -8.45)
const CLASSROOM_DOOR := Vector3(11.5, 0.0, -17.95)
const CHURCH_DOOR := Vector3(14.0, 0.0, 34.012)
const SCIENCE_DOOR := Vector3(38.0, 0.0, -30.95)
const BK_DOOR := Vector3(24.5, 0.0, -30.95)
const STAFF_DOOR := Vector3(12.5, 0.0, -30.95)
const CORRIDOR_EAST := Vector3(16.0, 0.0, 0.0)
const CORRIDOR_DOOR := Vector3(9.0, 0.0, -17.55)

var beat := "2.1"
var root: Node3D
var player: CharacterBody3D
var _extras: Array = []
var _chat: ChatOverlay

func begin(from_beat: String) -> void:
	beat = from_beat if from_beat != "" else BEATS[0]
	root = SceneFlow.root
	player = SceneFlow.player
	GameState.chapter = 2
	await get_tree().create_timer(0.25).timeout
	var start := BEATS.find(beat)
	if start < 0:
		start = 0
	# A Chapter Select jump has none of the earlier beats behind it, so put the
	# player where this one opens instead of leaving them in the yard.
	if start > 0:
		await _prepare_jump(start)
	for index in range(start, BEATS.size()):
		if index > start and GameState.test_mode:
			await _after_jump(start)
		beat = BEATS[index]
		set_meta("beat_started", beat)
		print("CH2 BEAT " + beat)
		GameState.set_beat(2, beat)
		SaveManager.save_game()
		await call("_beat_" + beat.replace(".", "_"))
	_cleanup()
	GameState.set_flag("chapter_2_complete", true)
	SaveManager.save_game()
	print("CH2 DONE")
	finished.emit(2)

## Keeps a glowing quest beacon on the spot the player must stand, so an
## invisible use-point is never a blind corner.
func _beacon_at(room_id: String, at: Vector3) -> void:
	if room_id == "":
		return
	if SceneFlow.current_room != room_id:
		return
	# Move the marker only: blanking the title here hid the quest card exactly
	# when the player walked into the interact zone (the science notebook step).
	QuestManager.set_waypoint(at)

func _cleanup() -> void:
	QuestManager.clear_objective()
	DialogueManager.clear_bubbles()
	if _chat != null and is_instance_valid(_chat):
		_chat.close(0)
	_chat = null
	for node in _extras:
		if is_instance_valid(node):
			node.queue_free()
	_extras.clear()

## In a test run the jump's teleports are instant, so the beat after the jump
## would otherwise open while the jump beat's own walk-in plays. Give it the
## frames that walk-in asks for; nothing here has a visible effect in play.
func _after_jump(index: int) -> void:
	# 2.1 runs its opening cutscene; 2.4 waits out the "2 Hours Later" clock.
	await get_tree().create_timer(2.2 if BEATS[index] == "2.1" or BEATS[index] == "2.4" else 0.9).timeout

## Chapter Select can start the chapter at any beat. Every beat that opens in
## a room used to wait on a door the player had no quest for, so the run began
## in the yard beside the house with a blank tracker: the spawn now happens
## here, before the beat's own quest is set.
func _prepare_jump(index: int) -> void:
	match BEATS[index]:
		"2.2", "2.3":
			await SceneFlow.teleport_village("Spawn_Corridor_2")
		"2.4":
			await SceneFlow.teleport_village("Spawn_Church_2")
		"2.5":
			await SceneFlow.teleport_room("church", "Spawn_Church_1")
		"2.6":
			await SceneFlow.teleport_village("Spawn_IndahHome_2")
		"2.7":
			await SceneFlow.teleport_room("indah_home", "Spawn_IndahHome_1")
		"2.8":
			await SceneFlow.teleport_village("Spawn_BKRoom_2")
		"2.9":
			await SceneFlow.teleport_village("Spawn_SchoolGate_1")
		"2.10":
			await SceneFlow.teleport_room("staff_room", "Spawn_StaffRoom_1")

# --- beats ---------------------------------------------------------------

func _beat_2_1() -> void:
	# Open inside X-4. Previously this waited for the player to walk through a
	# door with no quest or marker telling them to do it.
	SceneFlow.teleport_room("classroom_x4", "Spawn_ClassroomX4_1")
	await get_tree().process_frame
	# The spawn sits beside the exit door and the title card holds for two
	# seconds with the player free to move. One tap of E there sent the whole
	# opening scene - and the three students in it - out into the yard.
	if player != null and is_instance_valid(player):
		player.set_controls(false)
	await SceneFlow.show_title_card("CHAPTER 2", "Words That Spread", 2.0)
	_room_guard("classroom_x4", "Spawn_ClassroomX4_1")
	# The opening scene is long, so the tracker names it from the first frame
	# instead of showing the bare chapter pill until the bell rings.
	_quest("Sit through the morning lesson in Class X-4.", "Stay in your seat", _spot("Spot_SeatIndah"), "Your seat")
	AudioManager.play_music("music_worry.wav")
	AudioManager.play_ambience("amb_classroom.wav")
	CutsceneDirector.begin()
	var shot: Dictionary = VillageLayout.CAMS["CamShot_ClassroomBack"]
	CutsceneDirector.frame(shot["pos"], shot["look"], float(shot["fov"]))
	var indah := CutsceneDirector.player_node()
	if indah:
		indah.global_position = _spot("Spot_SeatIndah") + Vector3(0.0, 0.07, 0.0)
	await CutsceneDirector.glide(shot["pos"], shot["look"], 1.4, float(shot["fov"]))
	# Side aisles and centre gaps are clear of desk/cupboard colliders; the
	# old spots put three students inside furniture.
	# Everyone in X-4 has a whisper ready, so the talk prompt always answers.
	_visible("dimas", "Dimas", Vector3(-4.65, 0.0, 0.65), 180.0, "face_teen_smug.png", [["Dimas", "Must have borrowed the answers. Nobody's that quick on a museum piece.", ""]])
	_visible("rizki", "Rizki", Vector3(0.0, 0.0, 2.15), 200.0, "face_teen_smug.png", [["Rizki", "Careful, do not catch the lag!", ""]])
	_visible("student_c", "Classmate", Vector3(4.7, 0.0, 3.45), 180.0, "face_teen_smug.png", [["Classmate", "Looks like a fossil on her desk.", ""]])
	await _say("rizki_taunt")
	await _say("dimas_taunt")
	AudioManager.play_sfx("sfx_laptop_open.wav", -8.0)
	await _say("indah_closes")
	CutsceneDirector.end()
	GameState.set_flag("ch2_conflict", true)
	_quest("Step out into the school corridor and the yard.", "Leave Classroom X-4", CLASSROOM_DOOR, "School corridor")

func _beat_2_2() -> void:
	# The corridor is a door away, so the step that leads through it is set
	# before the wait: otherwise Chapter Select opened on a blank tracker.
	_quest("Step out into the school corridor.", "Enter the school corridor", CORRIDOR_DOOR, "Corridor door")
	await _goto_room("school_corridor", "Spawn_Corridor_1")
	AudioManager.play_ambience("amb_corridor.wav")
	_quest("Walk the corridor and cross the yard.", "Reach the east end of the corridor", CORRIDOR_EAST, "Corridor east")
	await _whisper_walk(CORRIDOR_EAST, 2.2)
	CutsceneDirector.begin()
	# Close two-shot at the east end: the player stops within 2.2 m of the
	# marker, so pin her to the end and turn her toward Ayu before framing.
	var indah := CutsceneDirector.player_node()
	if indah:
		indah.global_position = Vector3(15.9, 0.07, 0.0)
		# Both turn in toward each other; before this they faced the walls.
		indah.rotation.y = deg_to_rad(-90.0)
	_visible("ayu", "Ayu", CORRIDOR_EAST + Vector3(0.85, 0.0, 0.0), 90.0, "face_happy.png", [])
	var shot: Dictionary = VillageLayout.CAMS["CamShot_CorridorTwoShot"]
	await CutsceneDirector.glide(shot["pos"], shot["look"], 1.2, float(shot["fov"]))
	await _say("ayu_support")
	CutsceneDirector.end()
	var posts: Array = []
	for i in 5:
		var entry := Chapter2Dialogue.line("chat_post_%d" % (i + 1))
		posts.append([String(entry[0]), String(entry[1]), "icon_phone.png"])
	var overlay := _open_chat()
	await overlay.run_feed("Class X-4 Study Group", posts, "13 members online", 12, 28)
	await _say("chat_pressure_note")
	await _close_chat()
	GameState.set_flag("ch2_chat_seen", true)
	# Forty metres of corridor, one door at the west end. The old objective
	# pointed at the classroom wall, which cannot be reached from inside, so
	# the beat stalled for five minutes.
	_quest("Find some quiet air away from the class.", "Walk back to the corridor door", Vector3(-19.96, 0.0, 0.0), "Corridor door")
	await _reach(Vector3(-19.96, 0.0, 0.0), 2.6)
	await _goto_village("Spawn_Corridor_2")
	_quest("Find some quiet air away from the class.", "Walk out to the school yard", Vector3(15.0, 0.0, -8.5), "School yard")
	await _reach(Vector3(15.0, 0.0, -8.5), 4.0)

func _beat_2_3() -> void:
	# The clouds have rolled in while the player was in class: grey first, then
	# the shower that turns the school yard cold.
	SceneFlow.set_sky("ch2_overcast", 2.0)
	AudioManager.play_music("music_worry.wav")
	_quest("Catch your breath in the school yard.", "Stay in the yard until the ringing stops", Vector3(15.0, 0.0, -8.5), "School yard")
	await _say("body_reacts")
	await _minigame(Ch2BiologyCoordinationViz.new())
	await _say("indah_needs_air")
	GameState.set_flag("ch2_biology_understood", true)
	_quest("Walk to the church at the north end of Jalan Melati.", "Sit on the last pew and rest", CHURCH_DOOR, "Church")
	await _reach(CHURCH_DOOR, 3.0)

func _beat_2_4() -> void:
	# The rain breaks over the walk to the church: drizzle on the way, the storm
	# at its worst once she is inside, so the thunder rolls through the nave.
	SceneFlow.set_sky("ch2_rain", 0.0)
	# The shower builds into the thunderstorm on the way. The interior keeps the
	# flash and the thunder (see Atmosphere._weather_tick), so dragging the peak
	# back to the walk gives the player the bolts outside and then the rumble
	# under the church roof.
	await get_tree().create_timer(2.0).timeout
	SceneFlow.set_sky("ch2_storm", 3.0)
	_quest("Walk to the church at the north end of Jalan Melati.", "Enter the church", CHURCH_DOOR, "Church")
	await _goto_room("church", "Spawn_Church_1")
	_quest("Sit on the last pew and let the quiet settle.", "Rest at the church pew", _spot("Spot_ChurchPew"), "Church pew")
	await _reach(_spot("Spot_ChurchPew"), 2.2)
	CutsceneDirector.begin()
	AudioManager.play_music("music_hope.wav")
	var shot: Dictionary = VillageLayout.CAMS["CamShot_Church"]
	CutsceneDirector.glide(shot["pos"], shot["look"], 1.5, float(shot["fov"]))
	await _say("church_rest")
	await _say("indah_prayer")
	CutsceneDirector.end()
	await SceneFlow.show_title_card("2 Hours Later...", "The afternoon has gone quiet", 2.0)
	# The storm has blown through; the sun comes back low and orange in time
	# for the walk home.
	SceneFlow.set_sky("ch2_breaking", 2.0)
	await get_tree().create_timer(1.2).timeout
	SceneFlow.set_sky("ch2_sunset", 6.0)
	await get_tree().create_timer(2.5).timeout
	var overlay := _open_chat()
	var message := Chapter2Dialogue.line("pak_hendra_message")
	await overlay.run_feed("Science Project - X-4", [[String(message[0]), String(message[1]), "icon_notebook.png"]], "Homework reminder", 1, 1)
	if not GameState.test_mode:
		await get_tree().create_timer(2.4).timeout
	await _close_chat()
	await _say("indah_dusk_hurry")
	GameState.set_flag("ch2_dusk", true)
	_quest("Open the digital map on your tablet before leaving.", "Study the village map", _spot("Spot_ChurchPew"), "Tablet map")

func _beat_2_5() -> void:
	_quest("Open the digital map on your tablet before leaving.", "Study the village map", _spot("Spot_ChurchPew"), "Tablet map")
	await _say("route_triangle")
	var result: int = await _minigame(Ch2TrigMapPuzzle.new())
	print("CH2 ROUTE RESULT %d" % result)
	GameState.set_flag("ch2_route_solved", result > 0)
	_quest("Take the calculated route home before dark.", "Walk home through Desa Suka Maju", HOME_DOOR, "Indah house")
	await _reach(HOME_DOOR, 3.0)

func _beat_2_6() -> void:
	# The last of the light goes while she is at the desk.
	SceneFlow.set_sky("ch2_dusk", 4.0)
	_quest("Get home and open the science notebook on your desk.", "Enter your house", HOME_DOOR, "Front door")
	await _goto_room("indah_home", "Spawn_IndahHome_1")
	AudioManager.play_ambience("amb_village_day.wav")
	_quest("Open the science notebook on your desk.", "Run the Pascal's Law simulation", _spot("Spot_Notebook"), "Notebook")
	await _interact("Open the science notebook", _spot("Spot_Notebook") + Vector3(0.0, -0.5, 0.4), "indah_home")
	await _say("indah_notebook")
	await _minigame(Ch2PascalFluidLab.new())
	await _say("indah_sleep")
	GameState.set_flag("ch2_pascal_understood", true)

func _beat_2_7() -> void:
	# Morning light, the school track and the new objective are all set before
	# the card lifts. Previously the card cleared onto the dusk music and the
	# old task, and both only changed once the player walked outside.
	# The washed-out morning after a night of rain.
	SceneFlow.set_sky("ch2_fresh_morning", 1.2)
	AudioManager.play_music("music_school.wav")
	AudioManager.play_ambience("amb_village_day.wav")
	_quest("Go into the science lab and check your worksheet.", "Enter the science lab", SCIENCE_DOOR, "Science lab")
	await SceneFlow.show_title_card("A few days later...", "School, first period", 1.9)
	await _goto_village("Spawn_ScienceLab_2")
	await _reach(SCIENCE_DOOR, 3.2)
	await _goto_room("science_lab", "Spawn_ScienceLab_1")
	_quest("Compare the worksheet with the real apparatus.", "Read the gauge at the fluid apparatus", _spot("Spot_FluidDemo"), "Fluid apparatus")
	await _reach(_spot("Spot_FluidDemo"), 2.4)
	CutsceneDirector.begin()
	AudioManager.play_ambience("amb_classroom.wav")
	var shot: Dictionary = VillageLayout.CAMS["CamShot_ScienceLab"]
	CutsceneDirector.glide(shot["pos"], shot["look"], 1.3, float(shot["fov"]))
	await _say("lab_check")
	CutsceneDirector.end()
	var lab := Ch2PascalFluidLab.new()
	var rig := _prop_node("Prop_FluidDemo")
	if rig:
		lab.attach_rig(rig)
	var result: int = await _minigame(lab)
	print("CH2 LAB CHECK %d" % result)
	AudioManager.play_sfx("sfx_plunger.wav", -6.0)
	await _say("pak_hendra_lab")
	_quest("Read the new direct message on your tablet.", "Walk into the school corridor", CORRIDOR_DOOR, "Corridor door")
	await _goto_village("Spawn_ScienceLab_2")
	await _reach(CORRIDOR_DOOR, 2.5)
	await _goto_room("school_corridor", "Spawn_Corridor_1")
	AudioManager.play_music("music_worry.wav")
	var overlay := _open_chat()
	var harsh := Chapter2Dialogue.line("harsh_message")
	await overlay.run_feed("Direct Message", [["Unknown", String(harsh[1]), "icon_phone.png"]], "Unknown sender", 1, 1)
	await _say("indah_freeze")
	var captured: bool = await overlay.await_evidence(String(Chapter2Dialogue.line("evidence_prompt")[1]))
	await _say("evidence_saved")
	GameState.set_flag("ch2_evidence_saved", captured)
	print("CH2 EVIDENCE CAPTURED %s" % str(captured))
	await _close_chat()
	await _say("indah_determined")
	_quest("Walk to the counselling room and report the messages.", "Enter the BK room", BK_DOOR, "Counselling room")
	await _reach(BK_DOOR, 3.0)

func _beat_2_8() -> void:
	# The counselling room is on the west wall of the yard, so walking there
	# is part of the beat. Before this the step was only set after the player
	# had already found the right door on their own.
	_quest("Walk to the counselling room and report the messages.", "Enter the BK room", BK_DOOR, "Counselling room")
	await _reach(BK_DOOR, 3.0)
	await _goto_room("bk_room", "Spawn_BKRoom_1")
	var chair := _spot("Spot_BKChairs")
	var sari_at := chair + Vector3(0.9, 0.0, -0.7)
	# Bu Sari is already waiting when the door opens. She used to be created
	# only once the cutscene took the camera, so the seat the quest arrow
	# pointed at looked empty the whole way across the room.
	var sari := _visible("bu_sari", "Bu Sari", sari_at, _yaw_to(sari_at, chair), "face_adult_kind.png", [])
	_quest("Sit with Bu Sari and report what happened.", "Take a seat in the counselling room", chair, "BK room")
	await _reach(chair, 2.2)
	AudioManager.play_music("music_hope.wav")
	CutsceneDirector.begin()
	var indah_at := chair
	var seated := CutsceneDirector.player_node()
	if seated != null:
		indah_at = seated.global_position
	if sari != null and is_instance_valid(sari):
		# She turns to the student who has just sat down beside her.
		sari.rotation.y = deg_to_rad(_yaw_to(sari_at, indah_at))
	var shot: Dictionary = VillageLayout.CAMS["CamShot_BKRoom"]
	CutsceneDirector.glide(shot["pos"], shot["look"], 1.3, float(shot["fov"]))
	await _say("bu_sari_report")
	await _say("bu_sari_answer")
	CutsceneDirector.end()
	GameState.set_flag("ch2_reported", true)
	_quest("Return after class tomorrow for the mediation session.", "Meet Bu Ratna and Bu Sari in the staff room", STAFF_DOOR, "Staff room")

func _beat_2_9() -> void:
	_quest("Go to the staff room for the mediation session.", "Walk to the staff room", STAFF_DOOR, "Staff room")
	await SceneFlow.show_title_card("Next Day...", "", 1.9)
	# Bu Sari's "next day" closes the counselling room scene. Put the player
	# back at the school gate for the mediation morning instead of leaving
	# them standing in the BK room.
	SceneFlow.set_sky("day", 1.2)
	await _goto_village("Spawn_SchoolGate_1")
	_quest("Go to the staff room for the mediation session.", "Walk to the staff room", STAFF_DOOR, "Staff room")
	await _reach(STAFF_DOOR, 3.0)
	await _goto_room("staff_room", "Spawn_StaffRoom_1")
	_quest("Join the mediation session at the table.", "Sit at the mediation table", _spot("Spot_MediationTable"), "Mediation table")
	# Seat the panel before the walk-in, so the room is occupied the moment the
	# player steps through the door instead of filling in on approach.
	var table := _spot("Spot_MediationTable")
	var bu_ratna_at := table + Vector3(-1.7, 0.0, 0.2)
	var bu_sari_at := table + Vector3(1.7, 0.0, 0.2)
	var dimas_at := table + Vector3(-0.7, 0.0, -1.5)
	var rizki_at := table + Vector3(0.9, 0.0, -1.5)
	_visible("bu_ratna", "Bu Ratna", bu_ratna_at, _yaw_to(bu_ratna_at, table), "face_adult_kind.png", [])
	_visible("bu_sari", "Bu Sari", bu_sari_at, _yaw_to(bu_sari_at, table), "face_adult_kind.png", [])
	var dimas := _visible("dimas", "Dimas", dimas_at, _yaw_to(dimas_at, table), "face_teen_smug.png", [])
	var rizki := _visible("rizki", "Rizki", rizki_at, _yaw_to(rizki_at, table), "face_teen_smug.png", [])
	# Beacon first, walk-in second: the empty table used to give no hint that
	# it was the next stop.
	_beacon_at("staff_room", table + Vector3(0.0, 0.0, 1.0))
	await _reach(table + Vector3(0.0, 0.0, 1.4), 2.2)
	CutsceneDirector.begin()
	AudioManager.play_music("music_hope.wav")
	var shot: Dictionary = VillageLayout.CAMS["CamShot_StaffRoom"]
	CutsceneDirector.glide(shot["pos"], shot["look"], 1.3, float(shot["fov"]))
	await _say("mediation_open")
	await _say("mediation_orientation")
	await _say("mediation_complication")
	await _minigame(Ch2NarrativeCard.new())
	await _say("dimas_walk_in")
	await _say("dimas_denial")
	await _say("bu_sari_gentle")
	await _say("indah_effect")
	_set_face(dimas, "face_teen_sorry.png")
	_set_face(rizki, "face_teen_sorry.png")
	await _say("dimas_sorry")
	await _say("rizki_sorry")
	await _say("bu_sari_close")
	await _say("indah_resolution")
	CutsceneDirector.end()
	GameState.set_flag("ch2_mediation_done", true)

func _beat_2_10() -> void:
	# Dusk closes the chapter on a lighter note than the storm that opened it.
	SceneFlow.set_sky("ch2_night", 6.0)
	_quest("Reflect on the mediation in the staff room.", "Listen to the closing thoughts", _spot("Spot_MediationTable"), "Staff room")
	await _say("chapter2_finale")
	await SceneFlow.show_title_card("FIN - CHAPTER 2", "Words That Spread", 2.5)
	AudioManager.play_music("music_ending.wav")
	var card := MoralCard.new()
	card.heading = "Moral Value"
	card.quote = String(Chapter2Dialogue.line("moral")[1])
	await _minigame(card)
	QuestManager.clear_objective()

# --- helpers -------------------------------------------------------------

func _say(key: String) -> void:
	var entry := Chapter2Dialogue.line(key)
	if String(entry[1]) == "":
		return
	await DialogueManager.say(String(entry[0]), String(entry[1]), String(entry[2]))

func _quest(title: String, step: String, at: Vector3, label: String) -> void:
	QuestManager.set_objective(title, step, at, label)

func _spot(spot_name: String) -> Vector3:
	# Several anchors share a name across rooms (the study laptop exists at home
	# and in Class X-4). Prefer the room the player is standing in, otherwise
	# the classroom laptop quest pointed at the desk under the wall clock.
	var fallback := Vector3.ZERO
	for entry in VillageLayout.SPOTS:
		if String(entry["name"]) != spot_name:
			continue
		if String(entry["room"]) == SceneFlow.current_room:
			return entry["pos"]
		if fallback == Vector3.ZERO:
			fallback = entry["pos"]
	return fallback

func _holder() -> Node3D:
	if SceneFlow.current_room != "" and SceneFlow.room_root != null and is_instance_valid(SceneFlow.room_root):
		return SceneFlow.room_root
	if root == null:
		return null
	return root.get_node_or_null("World") as Node3D

func _prop_node(prop_name: String) -> Node3D:
	var holder := _holder()
	if holder == null:
		return null
	return holder.find_child(prop_name, true, false) as Node3D

func _reach(target: Vector3, radius: float) -> void:
	if player == null or not is_instance_valid(player):
		player = SceneFlow.player
	if GameState.test_mode:
		if player:
			player.global_position = target + Vector3(0.0, 0.07, 0.0)
		await get_tree().process_frame
		return
	var waited := 0.0
	while player != null and player.global_position.distance_to(target) > radius:
		await get_tree().process_frame
		waited += get_process_delta_time()
		if waited > 300.0:
			break

func _interact(prompt: String, at: Vector3, room_id: String) -> void:
	var holder := _holder()
	if holder == null:
		return
	if room_id != "" and SceneFlow.current_room != room_id:
		return
	var used := [false]
	_beacon_at(room_id, at)
	var marker := InteractableProp.new()
	marker.position = at
	marker.prompt = prompt
	marker.on_use = func(_node: Node) -> void: used[0] = true
	# Indoor beacons stay hidden, so the use point gets its own floor ring.
	var ring := InteractableProp.make_ring(Color("#F2C66D"), 0.52)
	ring.position = Vector3(0.0, -at.y + 0.03, 0.0)
	marker.add_child(ring)
	holder.add_child(marker)
	if GameState.test_mode:
		marker.interact(player)
	else:
		while not used[0]:
			await get_tree().process_frame
	if is_instance_valid(marker):
		marker.queue_free()

func _minigame(node: Node) -> int:
	if node == null:
		return 0
	var result := [0]
	var done := [false]
	node.connect("finished", func(value: int) -> void:
		result[0] = value
		done[0] = true
	)
	SceneFlow.add_child(node)
	if player:
		player.set_controls(false)
	while not done[0]:
		await get_tree().process_frame
	if player:
		player.set_controls(true)
	return int(result[0])

func _open_chat() -> ChatOverlay:
	var packed := load("res://scenes/ui/chat_overlay.tscn") as PackedScene
	var overlay: ChatOverlay = null
	if packed:
		overlay = packed.instantiate() as ChatOverlay
	if overlay == null:
		overlay = ChatOverlay.new()
	SceneFlow.add_child(overlay)
	_chat = overlay
	return overlay

func _close_chat() -> void:
	if _chat != null and is_instance_valid(_chat):
		_chat.close(0)
	_chat = null
	await get_tree().process_frame

func _goto_room(room_id: String, spawn: String) -> void:
	if SceneFlow.current_room == room_id:
		return
	if GameState.test_mode:
		if room_id == "":
			await SceneFlow.teleport_village(spawn)
		else:
			await SceneFlow.teleport_room(room_id, spawn)
		return
	var waited := 0.0
	while SceneFlow.current_room != room_id:
		await get_tree().process_frame
		waited += get_process_delta_time()
		if waited > 300.0:
			break
	# Let the door fade finish: it ends by handing the player their controls,
	# and a scene camera taken before that would be overridden on the next
	# frame (or simply left behind by an exit).
	while SceneFlow.is_transitioning():
		await get_tree().process_frame

## A classroom beat must run inside the classroom: staging it from the yard
## put the students and the camera down on the school grass instead.
func _room_guard(room_id: String, spawn: String) -> void:
	if room_id == "" or SceneFlow.current_room == room_id:
		return
	SceneFlow.teleport_room(room_id, spawn)

func _yaw_to(from: Vector3, target: Vector3) -> float:
	var dir := target - from
	return rad_to_deg(atan2(-dir.x, -dir.z))

func _goto_village(spawn: String) -> void:
	await _goto_room("", spawn)

func _visible(character_id: String, display: String, at: Vector3, yaw: float, face: String, lines: Array) -> Node3D:
	var holder := _holder()
	if holder == null:
		return null
	var visual := VillageKit.place_character(holder, character_id, at, Vector3(0.0, yaw, 0.0), "NPC_%s_%d" % [display.to_pascal_case(), _extras.size()])
	if visual == null:
		return null
	_set_face(visual, face)
	var actor := NPCActor.new()
	actor.position = at
	holder.add_child(actor)
	actor.setup(character_id, display, visual, face)
	actor.set_lines(lines)
	# Talkable cast get a small floor ring so "press E" is visible in the world.
	if not lines.is_empty():
		holder.add_child(_cast_ring(at))
	_extras.append(visual)
	_extras.append(actor)
	return visual

func _cast_ring(at: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "CastRing"
	root.position = Vector3(at.x, 0.02, at.z)
	root.add_child(InteractableProp.make_ring(Color("#8FC7D6"), 0.50))
	return root

func _set_face(node: Node3D, texture_name: String) -> void:
	if node == null or not is_instance_valid(node) or texture_name == "":
		return
	var sprite := node.find_child("Face", true, false) as Sprite3D
	if sprite == null:
		return
	var path := "res://textures/" + texture_name
	if ResourceLoader.exists(path):
		sprite.texture = load(path) as Texture2D

func _whisper_walk(target: Vector3, radius: float) -> void:
	var spots := [Vector3(-8.0, 0.0, -0.7), Vector3(-2.0, 0.0, 0.7), Vector3(4.0, 0.0, -0.6), Vector3(9.0, 0.0, 0.7), Vector3(13.5, 0.0, -0.5)]
	var cast := [
		{"id": "student_a", "name": "Nia", "yaw": 180.0, "face": "face_student_neutral.png"},
		{"id": "student_b", "name": "Bima", "yaw": 0.0, "face": "face_happy.png"},
		{"id": "student_c", "name": "Citra", "yaw": 165.0, "face": "face_student_neutral.png"},
		{"id": "rizki", "name": "Rizki", "yaw": 200.0, "face": "face_teen_smug.png"},
		{"id": "sinta", "name": "Sinta", "yaw": 340.0, "face": "face_happy.png"},
	]
	var entries: Array = []
	for i in spots.size():
		var line := String(Chapter2Dialogue.line("whisper_%d" % (i + 1))[1])
		var member: Dictionary = cast[i]
		var visual := _visible(String(member["id"]), String(member["name"]), spots[i], float(member["yaw"]), String(member["face"]), [[String(member["name"]), line, ""]])
		if visual:
			entries.append({"visual": visual, "line": line, "fired": false})
	if GameState.test_mode:
		for entry in entries:
			entry["fired"] = true
			DialogueManager.spawn_world_bubble(entry["visual"], String(entry["line"]), 1.0)
		await get_tree().create_timer(0.25).timeout
		await _reach(target, radius)
		return
	var waited := 0.0
	while player != null and player.global_position.distance_to(target) > radius:
		for entry in entries:
			if bool(entry["fired"]):
				continue
			var visual: Node3D = entry["visual"]
			if visual == null or not is_instance_valid(visual):
				continue
			if player.global_position.distance_to(visual.global_position) <= 4.5:
				entry["fired"] = true
				DialogueManager.spawn_world_bubble(visual, String(entry["line"]), 3.0)
				AudioManager.play_sfx("sfx_ui_blip.wav", -16.0)
		await get_tree().process_frame
		waited += get_process_delta_time()
		if waited > 300.0:
			break
