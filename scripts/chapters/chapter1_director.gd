extends Node

## Chapter 1 - The Technological Divide. A linear director: every beat waits for
## the player, a door or a teaching window, then advances the quest.
signal finished(chapter: int)

const BEATS := ["1.1", "1.2", "1.3", "1.4", "1.5", "1.6", "1.7", "1.8"]
const GATE := Vector3(30.0, 0.0, 4.0)
const HOME_DOOR := Vector3(-79.0, 0.0, -8.45)
const HOME_PATH := Vector3(-79.0, 0.0, 2.0)
const CLASSROOM_DOOR := Vector3(11.5, 0.0, -17.95)

var beat := "1.1"
var root: Node3D
var player: CharacterBody3D
var _extras: Array = []

func begin(from_beat: String) -> void:
	beat = from_beat if from_beat != "" else BEATS[0]
	root = SceneFlow.root
	player = SceneFlow.player
	GameState.chapter = 1
	await get_tree().create_timer(0.25).timeout
	var start := BEATS.find(beat)
	if start < 0:
		start = 0
	for index in range(start, BEATS.size()):
		beat = BEATS[index]
		print("CH1 BEAT " + beat)
		GameState.set_beat(1, beat)
		SaveManager.save_game()
		await call("_beat_" + beat.replace(".", "_"))
	_cleanup()
	GameState.set_flag("chapter_1_complete", true)
	SaveManager.save_game()
	print("CH1 DONE")
	finished.emit(1)

func _cleanup() -> void:
	QuestManager.clear_objective()
	DialogueManager.clear_bubbles()
	for node in _extras:
		if is_instance_valid(node):
			node.queue_free()
	_extras.clear()

# --- beats ---------------------------------------------------------------

func _beat_1_1() -> void:
	await SceneFlow.show_title_card("CHAPTER 1", "The Technological Divide", 2.0)
	await SceneFlow.teleport_village("Spawn_IndahHome_2")
	CutsceneDirector.begin()
	var shot: Dictionary = VillageLayout.CAMS["CamShot_HomeRemote"]
	CutsceneDirector.frame(shot["pos"], shot["look"], float(shot["fov"]))
	var indah := CutsceneDirector.player_node()
	if indah:
		indah.global_position = HOME_DOOR + Vector3(0.0, 0.07, 0.0)
		CutsceneDirector.face(indah, HOME_PATH)
	await CutsceneDirector.glide(shot["pos"], shot["look"], 1.6, float(shot["fov"]))
	await _say("opening_1")
	await _say("opening_2")
	CutsceneDirector.end()
	_quest("Follow Jalan Melati east to SMAN 1 Suka Maju.", "Walk to the school gate", GATE, "SMAN 1 Suka Maju")

func _beat_1_2() -> void:
	_spawn_flavour()
	await _reach(GATE, 7.0)

func _beat_1_3() -> void:
	CutsceneDirector.begin()
	var shot: Dictionary = VillageLayout.CAMS["CamShot_SchoolExterior"]
	CutsceneDirector.frame(shot["pos"], shot["look"], float(shot["fov"]))
	AudioManager.play_sfx("sfx_bell_school.wav", -3.0)
	AudioManager.play_music("music_school.wav")
	AudioManager.play_ambience("amb_school_yard.wav")
	await CutsceneDirector.hold(0.7)
	await _say("school_arrive")
	CutsceneDirector.end()
	_quest("Enter Wing A and reach Classroom X-4.", "Use the classroom door", CLASSROOM_DOOR, "Classroom X-4")
	await _goto_room("classroom_x4", "Spawn_ClassroomX4_1")
	_quest("Study the wall map at the front of the classroom.", "Geography: Desa and Kota", _spot("Spot_WallMap"), "Wall map")
	await _interact("Study the wall map", _spot("Spot_WallMap") + Vector3(0.0, -1.2, 0.9), "classroom_x4")
	await _minigame(Ch1GeographyMap.new())
	_quest("Take your seat in the back row, window side.", "Sit at desk R5-C6", _spot("Spot_SeatIndah"), "Your seat")
	await _reach(_spot("Spot_SeatIndah"), 1.6)
	CutsceneDirector.begin()
	var seat: Dictionary = VillageLayout.CAMS["CamShot_ClassroomBack"]
	CutsceneDirector.glide(seat["pos"], seat["look"], 1.2, float(seat["fov"]))
	await _say("bu_ratna_announce")
	DialogueManager.bubble(_prop_node("Prop_Blackboard"), "Semester exam: digital, next week.", 2.4)
	await _say("indah_worried")
	CutsceneDirector.end()
	_quest("Leave class and head home to tell Ibu Sri and Pak Darto.", "Go home through the village", HOME_DOOR, "Indah house")

func _beat_1_4() -> void:
	_spawn_classroom_flavour()
	await _goto_room("indah_home", "Spawn_IndahHome_1")
	CutsceneDirector.begin()
	var shot: Dictionary = VillageLayout.CAMS["CamShot_HomeInterior"]
	CutsceneDirector.glide(shot["pos"], shot["look"], 1.3, float(shot["fov"]))
	await _say("indah_asks_home")
	await _say("pak_darto_promise")
	await _say("ibu_sri_promise")
	CutsceneDirector.end()
	_quest("Rest for the evening. Your parents have a surprise.", "Look at the box on the table", _spot("Spot_BoxUnmarked"), "Box")

func _beat_1_5() -> void:
	await SceneFlow.show_title_card("A few days later...", "", 1.9)
	CutsceneDirector.begin()
	var box := _prop_node("Prop_BoxUnmarked")
	var at := _spot("Spot_BoxUnmarked") if box == null else box.global_position
	CutsceneDirector.glide(at + Vector3(0.4, 1.35, 1.7), at, 1.4, 36.0)
	await _say("box_arrives")
	AudioManager.play_sfx("sfx_pop.wav", -4.0)
	await _say("box_question")
	AudioManager.play_sfx("sfx_page.wav", -6.0)
	await _say("gift_reveal")
	CutsceneDirector.end()
	_quest("Take the used laptop to your study desk and check its condition.", "Open the laptop", _spot("Spot_Laptop"), "Laptop")

func _beat_1_6() -> void:
	await _interact("Open the used laptop", _spot("Spot_Laptop") + Vector3(-0.6, -0.7, 0.5), "indah_home")
	AudioManager.play_sfx("sfx_laptop_open.wav", -3.0)
	await _say("laptop_open")
	AudioManager.play_ambience("sfx_typing_loop.wav", 0.5)
	await get_tree().create_timer(1.6).timeout
	AudioManager.stop_ambience(0.4)
	AudioManager.play_sfx("sfx_fan_spinup.wav", -5.0)
	await _say("laptop_slow")
	await _minigame(Ch1LaptopInspector.new())
	CutsceneDirector.begin()
	_frame_prop(_prop_node("Prop_HDD"), 0.95, 0.5)
	await CutsceneDirector.hold(0.6)
	await _minigame(Ch1HddPhysicsDemo.new())
	var battery := _spawn_prop("res://scenes/props/prop_battery_swollen.tscn", Vector3(3.35, 0.78, -2.05), "Prop_BatteryModule")
	_frame_prop(battery, 0.8, 0.42)
	await CutsceneDirector.hold(0.5)
	await _minigame(Ch1BatteryChemDemo.new())
	GameState.set_flag("ch1_cell_understood", true)
	CutsceneDirector.end()
	await _say("after_study")
	_quest("Sleep well. The digital exam is tomorrow morning.", "End the day", _spot("Spot_Laptop"), "Bedroom")

func _beat_1_7() -> void:
	await SceneFlow.show_title_card("Exam Day", "", 1.9)
	await SceneFlow.teleport_room("indah_home", "Spawn_IndahHome_1")
	_quest("Pack your notebook, pencil case and laptop into your school bag.", "Pack everything on the desk", _spot("Spot_Notebook"), "Desk")
	await _pack_items()
	_quest("Walk to Classroom X-4 with your bag.", "Reach your seat", _spot("Spot_SeatIndah"), "Classroom X-4")
	await _goto_room("classroom_x4", "Spawn_ClassroomX4_1")
	await _reach(_spot("Spot_SeatIndah"), 1.6)
	CutsceneDirector.begin()
	var seat: Dictionary = VillageLayout.CAMS["CamShot_ClassroomBack"]
	CutsceneDirector.glide(seat["pos"], seat["look"], 1.2, float(seat["fov"]))
	await _say("exam_compare")
	await _say("bu_ratna_begin")
	var correct: int = await _minigame(Ch1Exam.new())
	print("CH1 EXAM CORRECT %d" % correct)
	AudioManager.play_sfx("sfx_bell_school.wav", -3.0)
	await _say("exam_survived")
	CutsceneDirector.end()
	_quest("Pack the laptop away and walk out of the school gate.", "Leave through the gate", CLASSROOM_DOOR, "School gate")
	await _interact("Pack the laptop into your bag", _spot("Spot_Bag") + Vector3(0.0, -0.5, 0.0), "classroom_x4")
	await _goto_village("Spawn_ClassroomX4_2")
	await _reach(GATE, 7.0)

func _beat_1_8() -> void:
	await SceneFlow.show_title_card("Next Day", "", 1.9)
	await SceneFlow.teleport_room("indah_home", "Spawn_IndahHome_1")
	_quest("Return to Classroom X-4 for the exam results.", "Sit at desk R5-C6 again", _spot("Spot_SeatIndah"), "Classroom X-4")
	await _goto_room("classroom_x4", "Spawn_ClassroomX4_1")
	await _reach(_spot("Spot_SeatIndah"), 1.6)
	CutsceneDirector.begin()
	var seat: Dictionary = VillageLayout.CAMS["CamShot_ClassroomBack"]
	CutsceneDirector.glide(seat["pos"], seat["look"], 1.4, float(seat["fov"]))
	AudioManager.play_music("music_hope.wav")
	await _say("results_reveal")
	DialogueManager.bubble(_prop_node("Prop_Blackboard"), "Highest score: Indah Pradipta", 2.6)
	await _say("results_indah")
	CutsceneDirector.end()
	await SceneFlow.show_title_card("FIN - CHAPTER 1", "The Technological Divide", 2.5)
	var card := MoralCard.new()
	card.heading = "Moral Value"
	card.quote = String(Chapter1Dialogue.line("moral")[1])
	await _minigame(card)
	QuestManager.clear_objective()

# --- helpers -------------------------------------------------------------

func _say(key: String) -> void:
	var entry := Chapter1Dialogue.line(key)
	if String(entry[1]) == "":
		return
	await DialogueManager.say(String(entry[0]), String(entry[1]), String(entry[2]))

func _quest(title: String, step: String, at: Vector3, label: String) -> void:
	QuestManager.set_objective(title, step, at, label)

func _spot(spot_name: String) -> Vector3:
	for entry in VillageLayout.SPOTS:
		if String(entry["name"]) == spot_name:
			return entry["pos"]
	return Vector3.ZERO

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

func _frame_prop(prop: Node3D, distance: float, height: float) -> void:
	var at := Vector3(0.0, 0.8, -2.4) if prop == null else prop.global_position
	if prop == null:
		return
	CutsceneDirector.glide(at + Vector3(distance, height, distance), at + Vector3(0.0, 0.1, 0.0), 1.3, 34.0)

func _spawn_prop(scene_path: String, at: Vector3, node_name: String) -> Node3D:
	var holder := _holder()
	if holder == null:
		return null
	var packed := load(scene_path) as PackedScene
	if packed == null:
		return null
	var inst := packed.instantiate() as Node3D
	inst.name = node_name
	holder.add_child(inst)
	inst.global_position = at
	_extras.append(inst)
	return inst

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
	var marker := InteractableProp.new()
	marker.position = at
	marker.prompt = prompt
	marker.on_use = func(_node: Node) -> void: used[0] = true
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

func _goto_village(spawn: String) -> void:
	await _goto_room("", spawn)

func _npc(display: String, at: Vector3, lines: Array, face: String) -> Node3D:
	var holder := _holder()
	if holder == null:
		return null
	var actor := NPCActor.new()
	actor.position = at
	holder.add_child(actor)
	actor.setup(display.to_lower().replace(" ", "_"), display, null, face)
	actor.lines = lines
	_extras.append(actor)
	return actor

func _spawn_flavour() -> void:
	var bike := _spot("Spot_Bicycle")
	_npc("Bicycle", bike, [["Indah", "Dad repaired the chain last week - today I am walking with time to spare.", "face_indah_neutral.png"]], "face_indah_neutral.png")
	_npc("Neighbour", Vector3(-52.0, 0.0, -6.0), [["Neighbour", "Off to school early again, Indah? Have a great day!", "face_adult_kind.png"]], "face_adult_kind.png")
	_npc("Neighbour", Vector3(-58.0, 0.0, -12.0), [["Neighbour", "Keep up the hard work, Indah.", "face_adult_kind.png"]], "face_adult_kind.png")
	_npc("Pak Umar", Vector3(22.0, 0.0, 2.4), [["Pak Umar", "Good morning, Indah! Almost assembly time - Class X-4 is waiting inside Wing A.", "face_adult_kind.png"]], "face_adult_kind.png")

func _spawn_classroom_flavour() -> void:
	_npc("Dimas", Vector3(2.4, 0.0, 1.2), [["Dimas", "Wait, you do not have a laptop yet? Better ask your parents quick.", "face_teen_smug.png"]], "face_teen_smug.png")
	_npc("Ayu", Vector3(1.0, 0.0, 2.6), [["Ayu", "Hey Indah, let me know if you need notes!", "face_happy.png"]], "face_happy.png")
	_npc("Bu Ratna", _spot("Spot_NPC_BuRatna_Class"), [["Bu Ratna", "Remember, prepare your devices early so there are no surprises.", "face_adult_kind.png"]], "face_adult_kind.png")

func _pack_items() -> void:
	var want := [
		["notebook", "Notebook", "icon_notebook.png", "Pack the notebook"],
		["pencil_case", "Pencil case", "icon_pencil_case.png", "Pack the pencil case"],
		["laptop", "Used laptop", "icon_laptop_old.png", "Pack the used laptop"],
		["bag", "School bag", "icon_bag.png", "Zip the school bag"],
	]
	var index := 0
	for entry in want:
		var at: Vector3 = _spot("Spot_Notebook") if index < 2 else (_spot("Spot_Laptop") if index == 2 else _spot("Spot_Bag"))
		await _interact(String(entry[3]), at + Vector3(0.0, -0.6, 0.25), "indah_home")
		GameState.add_item(String(entry[0]), String(entry[1]), String(entry[2]))
		AudioManager.play_sfx("sfx_ui_confirm.wav", -6.0)
		SceneFlow.notify(String(entry[1]) + " packed")
		index += 1
