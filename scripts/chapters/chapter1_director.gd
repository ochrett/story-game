extends Node

## Chapter 1 - The Technological Divide. A linear director: every beat waits for
## the player, a door or a teaching window, then advances the quest.
signal finished(chapter: int)

const K = preload("res://scripts/village_kit.gd")
const BEATS := ["1.1", "1.2", "1.3", "1.4", "1.5", "1.6", "1.7", "1.8"]
const GATE := Vector3(30.0, 0.0, 4.0)
const HOME_DOOR := Vector3(-79.0, 0.0, -8.45)
const HOME_PATH := Vector3(-79.0, 0.0, 2.0)
const CLASSROOM_DOOR := Vector3(11.5, 0.0, -17.95)
const WALL_MAP_MARKER := Vector3(-2.85, 1.30, -3.05)
const BOX_MARKER := Vector3(1.6, 0.20, 1.40)

var beat := "1.1"
var root: Node3D
var player: CharacterBody3D
var _extras: Array = []
var _hidden_ambient: Array = []

func begin(from_beat: String) -> void:
	beat = from_beat if from_beat != "" else BEATS[0]
	root = SceneFlow.root
	player = SceneFlow.player
	GameState.chapter = 1
	await get_tree().create_timer(0.25).timeout
	var start := BEATS.find(beat)
	if start < 0:
		start = 0
	# A Chapter Select jump has none of the earlier beats behind it, so put the
	# player where the beat opens and give the house the props those beats
	# would have left there.
	if start > 0:
		await _prepare_jump(start)
	for index in range(start, BEATS.size()):
		if index > start and GameState.test_mode:
			await _after_jump(start)
		beat = BEATS[index]
		set_meta("beat_started", beat)
		print("CH1 BEAT " + beat)
		GameState.set_beat(1, beat)
		SaveManager.save_game()
		await call("_beat_" + beat.replace(".", "_"))
	_cleanup()
	GameState.set_flag("chapter_1_complete", true)
	SaveManager.save_game()
	print("CH1 DONE")
	finished.emit(1)

## Keeps a glowing quest beacon on the spot the player must stand, so an
## invisible use-point is never a blind corner. It only moves the marker: the
## quest card keeps its title and step while the player is inside the zone.
func _beacon_at(room_id: String, at: Vector3) -> void:
	if room_id == "":
		return
	if SceneFlow.current_room != room_id:
		return
	QuestManager.set_waypoint(at)

## Chapter Select can start the chapter at any beat, so put the player where
## that beat opens instead of leaving them at the village spawn. The props that
## the skipped beats would have set up (the open box and the gifted laptop) are
## applied in GameState.BEAT_PRECONDITIONS before the scene is even built.
func _prepare_jump(index: int) -> void:
	match index:
		2: # 1.3 - morning arrival at the school gate
			await SceneFlow.teleport_village("Spawn_SchoolGate_1")
		3: # 1.4 - the walk home starts, the house is still closed and the box is unopened
			await SceneFlow.teleport_village("Spawn_IndahHome_2")
		4, 5, 6, 7: # 1.5 to 1.8 open at home, beside the desk
			await SceneFlow.teleport_room("indah_home", "Spawn_IndahHome_1")

## In a test run every walk-in returns at once, so without this the next beat
## opened while this one was still moving the player into place. The waits are
## the ones this beat really spends before its walk-in, and nothing outside a
## test run ever reaches them.
func _after_jump(index: int) -> void:
	await get_tree().create_timer(2.0 if index == 2 or index == 7 else 1.0).timeout
func _cleanup() -> void:
	QuestManager.clear_objective()
	DialogueManager.clear_bubbles()
	for node in _extras:
		if is_instance_valid(node):
			node.queue_free()
	_extras.clear()
	# Give the ambient villagers back to the village after the chapter.
	for node in _hidden_ambient:
		if is_instance_valid(node):
			node.visible = true
	_hidden_ambient.clear()

# --- beats ---------------------------------------------------------------

func _beat_1_1() -> void:
	await SceneFlow.show_title_card("CHAPTER 1", "The Technological Divide", 2.0)
	await SceneFlow.teleport_village("Spawn_IndahHome_2")
	# Early morning: the sun is just up over the rice fields, so the walk to
	# school keeps the long low light and the flare in the corner of the eye.
	SceneFlow.set_sky("ch1_morning", 0.0)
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
	# Repeated here so a Chapter Select jump to 1.2 still says where to go.
	_quest("Follow Jalan Melati east to SMAN 1 Suka Maju.", "Walk to the school gate", GATE, "SMAN 1 Suka Maju")
	_spawn_flavour()
	await _reach(GATE, 7.0)

func _beat_1_3() -> void:
	_quest("Arrive at SMAN 1 Suka Maju for morning class.", "Listen to the school bell", GATE, "SMAN 1 Suka Maju")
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
	_spawn_classroom_flavour()
	_quest("Study the wall map at the front of the classroom.", "Geography: Desa and Kota", _spot("Spot_WallMap"), "Wall map")
	# Marker sits on the floor directly under the map, so the beacon and the
	# glowing spot line up with the poster instead of the far corner.
	await _interact("Study the wall map", WALL_MAP_MARKER, "classroom_x4")
	await _minigame(Ch1GeographyMap.new())
	_quest("Take your seat in the back row, window side.", "Sit at desk R4-C6", _spot("Spot_SeatIndah"), "Your seat")
	await _reach(_spot("Spot_SeatIndah"), 1.6)
	CutsceneDirector.begin()
	var seat: Dictionary = VillageLayout.CAMS["CamShot_ClassroomBack"]
	await CutsceneDirector.glide(seat["pos"], seat["look"], 1.2, float(seat["fov"]))
	await _say("bu_ratna_announce")
	DialogueManager.bubble(_prop_node("Prop_Blackboard"), "Semester exam: digital, next week.", 2.4)
	await _say("indah_worried")
	CutsceneDirector.end()
	_quest("Leave class and head home to tell Ibu Sri and Pak Darto.", "Leave through the classroom door", _door("Door_ClassroomX4_to_Village"), "Classroom door")
	await _goto_village("Spawn_ClassroomX4_2")
	_quest("Leave class and head home to tell Ibu Sri and Pak Darto.", "Go home through the village", HOME_DOOR, "Indah house")

func _beat_1_4() -> void:
	# Late afternoon by the time the walk home is done, so the classroom doubt
	# lands in a warmer, longer light than the morning it started in.
	SceneFlow.set_sky("ch1_afternoon", 3.0)
	# Set here as well as at the end of 1.3: a Chapter Select jump to 1.4 used to
	# leave the player with no quest telling them to go home.
	_quest("Head home to tell Ibu Sri and Pak Darto about the exam.", "Go home through the village", HOME_DOOR, "Indah house")
	await _goto_room("indah_home", "Spawn_IndahHome_1")
	_room_guard("indah_home", "Spawn_IndahHome_1")
	CutsceneDirector.begin()
	var shot: Dictionary = VillageLayout.CAMS["CamShot_HomeInterior"]
	await CutsceneDirector.glide(shot["pos"], shot["look"], 1.3, float(shot["fov"]))
	await _say("indah_asks_home")
	await _say("pak_darto_promise")
	await _say("ibu_sri_promise")
	CutsceneDirector.end()
	_quest("Rest for the evening. Your parents have a surprise.", "Look at the box on the table", _spot("Spot_BoxUnmarked"), "Box")
	# Stand on the far side of the table so her head is not between the camera
	# and the box during the cutscene.
	await _interact("Look at the box", BOX_MARKER, "indah_home")

func _beat_1_5() -> void:
	# The card lifts onto the house, so the player has to already be inside it:
	# the laptop reveal used to play out in the yard when she walked back out.
	_room_guard("indah_home", "Spawn_IndahHome_1")
	await SceneFlow.show_title_card("A few days later...", "", 1.9)
	_room_guard("indah_home", "Spawn_IndahHome_1")
	CutsceneDirector.begin()
	var box := _prop_node("Prop_BoxUnmarked")
	var at := _spot("Spot_BoxUnmarked") if box == null else box.global_position
	await CutsceneDirector.glide(at + Vector3(0.4, 1.35, 1.7), at, 1.4, 36.0)
	await _say("box_arrives")
	AudioManager.play_sfx("sfx_pop.wav", -4.0)
	await _say("box_question")
	AudioManager.play_sfx("sfx_page.wav", -6.0)
	# The box becomes the laptop on camera, then the laptop is carried to the
	# study desk when the cutscene ends. The old code left the box alive until
	# the beat ended and never actually placed the gift on the desk.
	GameState.set_flag("ch1_box_opened", true)
	GameState.set_flag("ch1_laptop_gifted", true)
	var laptop := _prop_node("Prop_Laptop")
	if laptop == null:
		laptop = _spawn_prop("res://scenes/props/prop_laptop_old.tscn", _spot("Spot_Laptop"), "Prop_Laptop")
	if box and is_instance_valid(box):
		if laptop:
			laptop.global_position = box.global_position
			laptop.rotation_degrees = Vector3(0.0, 180.0, 0.0)
		box.queue_free()
	await _say("gift_reveal")
	CutsceneDirector.end()
	if laptop and is_instance_valid(laptop):
		laptop.global_position = _spot("Spot_Laptop")
	_quest("Take the used laptop to your study desk and check its condition.", "Open the laptop", _spot("Spot_Laptop"), "Laptop")

func _beat_1_6() -> void:
	_room_guard("indah_home", "Spawn_IndahHome_1")
	_quest("Check the used laptop on your study desk.", "Open the used laptop", _spot("Spot_Laptop"), "Laptop")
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
	await _frame_prop(_prop_node("Prop_HDD"), 0.95, 0.5)
	await CutsceneDirector.hold(0.6)
	await _minigame(Ch1HddPhysicsDemo.new())
	var battery := _spawn_prop("res://scenes/props/prop_battery_swollen.tscn", Vector3(4.58, 0.79, -2.22), "Prop_BatteryModule")
	await _frame_prop(battery, 0.8, 0.42)
	await CutsceneDirector.hold(0.5)
	await _minigame(Ch1BatteryChemDemo.new())
	GameState.set_flag("ch1_cell_understood", true)
	CutsceneDirector.end()
	await _say("after_study")
	_quest("Sleep well. The digital exam is tomorrow morning.", "Go to bed", _spot("Spot_Bed"), "Bedroom")
	await _interact("Sleep", _spot("Spot_Bed") + Vector3(0.0, -0.5, 0.7), "indah_home")

func _beat_1_7() -> void:
	await SceneFlow.show_title_card("Exam Day", "", 1.9)
	await SceneFlow.teleport_room("indah_home", "Spawn_IndahHome_1")
	SceneFlow.set_sky("ch1_dawn", 0.0)
	_quest("Pack your notebook, pencil case and laptop into your school bag.", "Pack everything on the desk", _spot("Spot_Notebook"), "Desk")
	await _pack_items()
	await _walk_to_classroom("Walk to Classroom X-4 with your bag.")
	CutsceneDirector.begin()
	var seat: Dictionary = VillageLayout.CAMS["CamShot_ClassroomBack"]
	await CutsceneDirector.glide(seat["pos"], seat["look"], 1.2, float(seat["fov"]))
	await _say("exam_compare")
	await _say("bu_ratna_begin")
	var correct: int = await _minigame(Ch1Exam.new())
	print("CH1 EXAM CORRECT %d" % correct)
	AudioManager.play_sfx("sfx_bell_school.wav", -3.0)
	await _say("exam_survived")
	CutsceneDirector.end()
	_quest("Pack the laptop into your bag.", "Pack the laptop from your desk", _spot("Spot_Laptop"), "Your laptop")
	await _interact("Pack the laptop into your bag", _spot("Spot_Laptop") + Vector3(0.0, -0.5, 0.0), "classroom_x4")
	_hide_prop("Prop_ClassLaptop")
	_hide_prop("Prop_ClassBag")
	_quest("Leave Classroom X-4 and walk out of the school gate.", "Use the classroom door", _door("Door_ClassroomX4_to_Village"), "Classroom door")
	await _goto_village("Spawn_ClassroomX4_2")
	_quest("Walk out of the school gate.", "Leave through the gate", GATE, "School gate")
	await _reach(GATE, 7.0)

func _beat_1_8() -> void:
	SceneFlow.set_sky("ch1_late_morning", 0.0)
	await SceneFlow.show_title_card("Next Day", "", 1.9)
	await SceneFlow.teleport_room("indah_home", "Spawn_IndahHome_1")
	await _walk_to_classroom("Return to Classroom X-4 for the exam results.", "Sit at desk R4-C6 again")
	CutsceneDirector.begin()
	var seat: Dictionary = VillageLayout.CAMS["CamShot_ClassroomBack"]
	await CutsceneDirector.glide(seat["pos"], seat["look"], 1.4, float(seat["fov"]))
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

func _door(door_name: String) -> Vector3:
	for entry in VillageLayout.DOORS:
		if String(entry["name"]) == door_name:
			return entry["pos"]
	return Vector3.ZERO

## The school approach is three objectives, not one. The old code pointed at
## the interior seat while the player was still at home, so the compass led to
## a coordinate that only exists inside the classroom.
func _walk_to_classroom(title: String, final_step: String = "Reach your seat") -> void:
	_quest(title, "Leave home and walk back to school", GATE, "SMAN 1 Suka Maju")
	await _reach(GATE, 7.0)
	_quest(title, "Enter Classroom X-4", CLASSROOM_DOOR, "Classroom X-4")
	await _goto_room("classroom_x4", "Spawn_ClassroomX4_1")
	_quest(title, final_step, _spot("Spot_SeatIndah"), "Your seat")
	await _reach(_spot("Spot_SeatIndah"), 1.6)

func _holder() -> Node3D:
	if SceneFlow.current_room != "" and SceneFlow.room_root != null and is_instance_valid(SceneFlow.room_root):
		return SceneFlow.room_root
	if root == null:
		return null
	return root.get_node_or_null("World") as Node3D

func _hide_prop(prop_name: String) -> void:
	var prop := _prop_node(prop_name)
	if prop and is_instance_valid(prop):
		prop.visible = false

func _prop_node(prop_name: String) -> Node3D:
	var holder := _holder()
	if holder == null:
		return null
	return holder.find_child(prop_name, true, false) as Node3D

func _frame_prop(prop: Node3D, distance: float, height: float) -> void:
	if prop == null:
		return
	var at := prop.global_position
	await CutsceneDirector.glide(at + Vector3(distance, height, distance), at + Vector3(0.0, 0.1, 0.0), 1.3, 34.0)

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
	_beacon_at(room_id, at)
	var marker := InteractableProp.new()
	marker.position = at
	marker.prompt = prompt
	marker.on_use = func(_node: Node) -> void: used[0] = true
	# A floor ring under the stand-here point: the beacon is hidden indoors, so
	# the classroom wall map and the desk props need a visible marker of their own.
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
	# The door fade still has its fade-in to finish, and the end of that fade
	# hands the player back their controls. Wait it out, so the cutscene that
	# follows is the last thing to touch them and the door stays shut.
	while SceneFlow.is_transitioning():
		await get_tree().process_frame

func _goto_village(spawn: String) -> void:
	await _goto_room("", spawn)

## A house beat must run inside the house. If the player slipped back out,
## the interior camera framed the yard and the laptop, the battery and the
## box were staged at interior coordinates out in the village, where they
## floated over the lane for the rest of the chapter. Pull her back in.
func _room_guard(room_id: String, spawn: String) -> void:
	if room_id == "" or SceneFlow.current_room == room_id:
		return
	SceneFlow.teleport_room(room_id, spawn)

## The old ambient actors were invisible interaction points: they had a name
## and dialogue but no model. Every ambient actor now owns a real character
## scene and an idle-look component so the world feels populated.
func _npc(display: String, at: Vector3, lines: Array, face: String, yaw: float = 180.0, visual_id: String = "") -> Node3D:
	var holder := _holder()
	if holder == null:
		return null
	# The village pass already places ambient villagers on the same anchors.
	# Clear the one standing here before adding the talking version, otherwise
	# two bodies and two faces clip through each other.
	# Hide it rather than delete it: the village keeps the same actor for the
	# rest of the game, and _cleanup turns the ambient villager back on when
	# chapter 1 ends.
	for child in holder.get_children():
		if child is Node3D and child.name.begins_with("NPC_") and (child as Node3D).global_position.distance_to(at) < 0.35 and not _hidden_ambient.has(child):
			child.visible = false
			_hidden_ambient.append(child)
	var actor := NPCActor.new()
	actor.position = at
	holder.add_child(actor)
	var id := visual_id
	if id == "":
		id = display.to_lower().replace(" ", "_")
	var visual: Node3D = null
	if id != "" and id != "bicycle" and K.character_scene(id) != null:
		visual = K.place_character(actor, id, Vector3.ZERO, Vector3(0.0, yaw, 0.0), "Visual", true)
	else:
		id = ""
	actor.setup(id, display, visual, face)
	actor.lines = lines
	_extras.append(actor)
	return actor

func _spawn_flavour() -> void:
	var bike := _spot("Spot_Bicycle")
	_npc("Bicycle", bike, [["Indah", "Dad repaired the chain last week - today I am walking with time to spare.", "face_indah_neutral.png"]], "face_indah_neutral.png", 0.0)
	_npc("Neighbour", Vector3(-52.0, 0.0, -6.0), [["Neighbour", "Off to school early again, Indah? Have a great day!", "face_adult_kind.png"]], "face_adult_kind.png", -80.0, "neighbour_a")
	_npc("Neighbour", Vector3(-58.0, 0.0, -12.0), [["Neighbour", "Keep up the hard work, Indah.", "face_adult_kind.png"]], "face_adult_kind.png", -135.0, "neighbour_b")
	_npc("Pak Umar", Vector3(22.0, 0.0, 2.4), [["Pak Umar", "Good morning, Indah! Almost assembly time - Class X-4 is waiting inside Wing A.", "face_adult_kind.png"]], "face_adult_kind.png", 155.0)

func _spawn_classroom_flavour() -> void:
	_npc("Dimas", Vector3(5.25, 0.0, 0.35), [["Dimas", "Wait, you do not have a laptop yet? Better ask your parents quick.", "face_teen_smug.png"]], "face_teen_smug.png", 270.0)
	_npc("Ayu", Vector3(-5.35, 0.0, 1.65), [["Ayu", "Hey Indah, let me know if you need notes!", "face_happy.png"]], "face_happy.png", 90.0)

func _pack_items() -> void:
	var want := [
		["notebook", "Notebook", "icon_notebook.png", "Pack the notebook"],
		["pencil_case", "Pencil case", "icon_pencil_case.png", "Pack the pencil case"],
		["laptop", "Used laptop", "icon_laptop_old.png", "Pack the used laptop"],
		["bag", "School bag", "icon_bag.png", "Zip the school bag"],
	]
	var index := 0
	for entry in want:
		var at := Vector3.ZERO
		match index:
			0:
				at = _spot("Spot_Notebook")
			1:
				at = _spot("Spot_PencilCase")
			2:
				at = _spot("Spot_Laptop")
			_:
				at = _spot("Spot_Bag")
		_quest("Pack your notebook, pencil case and laptop into your school bag.", String(entry[3]), at, String(entry[1]))
		await _interact(String(entry[3]), at + Vector3(0.0, -0.6, 0.25), "indah_home")
		match index:
			0:
				_hide_prop("Prop_Notebook")
			1:
				_hide_prop("Prop_PencilCase")
			2:
				_hide_prop("Prop_Laptop")
			3:
				_hide_prop("Prop_Bag")
		GameState.add_item(String(entry[0]), String(entry[1]), String(entry[2]))
		AudioManager.play_sfx("sfx_ui_confirm.wav", -6.0)
		SceneFlow.notify(String(entry[1]) + " packed")
		index += 1
