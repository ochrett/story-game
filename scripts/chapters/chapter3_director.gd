extends Node

## Chapter 3 - What We Throw Away. Same director shape as Chapters 1 and 2:
## each beat waits for the player, a door or a teaching window, then advances
## the quest. The four bicycle rides all reuse Ch3GlbbBikeSim with real map
## distances, and the ending hands over to the credits overlay in SceneFlow.
signal finished(chapter: int)

const BEATS := ["3.1", "3.2", "3.3", "3.4", "3.5", "3.6", "3.7", "3.8", "3.9"]
const SCHOOL_RACK := Vector3(33.0, 0.0, 0.5)
const SCHOOL_GATE := Vector3(30.0, 0.0, 6.5)
const HOME_GATE := Vector3(-79.0, 0.0, 6.5)
const HOME_DOOR := Vector3(-79.0, 0.0, -8.45)
const CLASSROOM_DOOR := Vector3(11.5, 0.0, -17.95)
const POST_OFFICE_GATE := Vector3(80.0, 0.0, 6.5)
const RECYCLING_END := Vector3(79.0, 0.0, 27.0)
const SHED_DOOR := Vector3(79.0, 0.0, 24.55)
const PORCH_SPOT := Vector3(-78.4, 0.45, -4.7)
const PORCH_TIMER := 600.0

var beat := "3.1"
var root: Node3D
var player: CharacterBody3D
var _extras: Array = []

func begin(from_beat: String) -> void:
	beat = from_beat if from_beat != "" else BEATS[0]
	root = SceneFlow.root
	player = SceneFlow.player
	GameState.chapter = 3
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
		print("CH3 BEAT " + beat)
		GameState.set_beat(3, beat)
		SaveManager.save_game()
		await call("_beat_" + beat.replace(".", "_"))
	_cleanup()
	GameState.set_flag("chapter_3_complete", true)
	SaveManager.save_game()
	print("CH3 DONE")
	finished.emit(3)

func _yaw_to(from: Vector3, target: Vector3) -> float:
	var dir := target - from
	return rad_to_deg(atan2(-dir.x, -dir.z))

## Keeps a glowing quest beacon on the spot the player must stand, so an
## invisible use-point is never a blind corner.
func _beacon_at(room_id: String, at: Vector3) -> void:
	if room_id == "":
		return
	if SceneFlow.current_room != room_id:
		return
	# Move the marker only: blanking the title here hid the quest card exactly
	# when the player walked into the interact zone (the desk and delivery steps).
	QuestManager.set_waypoint(at)

## In a test run every walk-in returns at once, so without this the next beat
## opened while this one was still moving the player into place. The waits are
## the ones this beat really spends before its walk-in, and nothing outside a
## test run ever reaches them.
func _after_jump(index: int) -> void:
	# 3.1 rides the bicycle; 3.9 opens on the moral card.
	match BEATS[index]:
		"3.1":
			await get_tree().create_timer(2.0).timeout
		"3.9":
			await get_tree().create_timer(2.6).timeout
		_:
			await get_tree().create_timer(1.0).timeout

func _cleanup() -> void:
	# A chapter jump or a quit during the ride must not leave the bicycle
	# parented to a player who is about to walk indoors.
	if player and bool(player.get("riding")):
		_dismount_bike(player.get_node("Visual").get_node_or_null("Prop_Bicycle"))
	QuestManager.clear_objective()
	DialogueManager.clear_bubbles()
	for node in _extras:
		if is_instance_valid(node):
			node.queue_free()
	_extras.clear()

## Chapter Select can start the chapter at any beat. Every beat that opens in
## a room used to wait on a door the player had no quest for, so the run began
## in the yard beside the house with a blank tracker: the spawn now happens
## here, before the beat's own quest is set.
func _prepare_jump(index: int) -> void:
	match BEATS[index]:
		"3.2", "3.4":
			await SceneFlow.teleport_village("Spawn_IndahHome_2")
			_stage_bike(HOME_GATE, 90.0)
		"3.5":
			await SceneFlow.teleport_village("Spawn_SchoolGate_1")
			if SceneFlow.player:
				SceneFlow.player.global_position = POST_OFFICE_GATE + Vector3(0.0, 0.07, 0.0)
			_stage_bike(POST_OFFICE_GATE, 90.0)
		"3.6":
			await SceneFlow.teleport_room("ewaste_shed", "Spawn_EWasteShed_1")
		"3.7", "3.8":
			await SceneFlow.teleport_village("Spawn_IndahHome_2")
		"3.9":
			await SceneFlow.teleport_village("Spawn_Warehouse_2")

# --- beats ---------------------------------------------------------------

func _beat_3_1() -> void:
	await _goto_village("Spawn_ClassroomX4_2")
	await SceneFlow.show_title_card("CHAPTER 3", "What We Throw Away", 2.0)
	AudioManager.play_music("music_village.wav", 1.0)
	AudioManager.play_ambience("amb_village_day.wav")
	# Midday heat: a hard white sun, so the ride home is the hottest part of
	# the day and the walk to the recycling yard feels like work.
	SceneFlow.set_sky("ch3_heat_haze", 1.2)
	_stage_bike(SCHOOL_RACK + Vector3(0.0, 0.0, 1.35), 90.0)
	_quest("Take the bicycle from the school rack.", "Take the bicycle from the rack", SCHOOL_RACK, "Bicycle rack")
	await _reach(SCHOOL_RACK, 2.6)
	await _interact("Take the bicycle", SCHOOL_RACK + Vector3(0.0, 0.9, 0.0), "")
	CutsceneDirector.begin()
	var shot: Dictionary = VillageLayout.CAMS["CamShot_SchoolExterior"]
	CutsceneDirector.glide(shot["pos"], shot["look"], 1.2, float(shot["fov"]))
	AudioManager.play_sfx("sfx_bike_bell.wav", -6.0)
	await _say("bike_quest")
	await _say("bike_mount")
	CutsceneDirector.end()
	await _ride("School gate to home", SCHOOL_GATE, HOME_GATE, 20.0, true)
	await _say("bike_ok")
	_quest("Walk inside and put your bag down.", "Enter your house", HOME_DOOR, "Front door")
	await _reach(HOME_DOOR, 3.0)

func _beat_3_2() -> void:
	# The front door is set before the walk through it, so the tracker is never
	# empty while the player looks for the way inside.
	_quest("Get inside and put your bag down.", "Enter your house", HOME_DOOR, "Front door")
	await _goto_room("indah_home", "Spawn_IndahHome_1")
	AudioManager.play_music("music_worry.wav", 1.0)
	AudioManager.play_ambience("amb_village_day.wav")
	var old_box := _prop_node("Prop_BoxUnmarked")
	if old_box:
		GameState.set_flag("ch1_box_opened", true)
		old_box.queue_free()
	CutsceneDirector.begin()
	var shot: Dictionary = VillageLayout.CAMS["CamShot_HomeInterior"]
	CutsceneDirector.frame(shot["pos"], shot["look"], float(shot["fov"]))
	# The house already places Pak Darto by the television. Spawning another
	# actor here put two of him in the same room.
	var bag := _prop_node("Prop_Bag")
	if bag:
		bag.global_position = _spot("Spot_Bag")
	await _say("home_enter")
	var battery := _spawn_prop("res://scenes/props/prop_battery_swollen.tscn", Vector3(4.55, 0.78, -2.15), "Prop_BatterySwollen")
	if battery:
		CutsceneDirector.frame(Vector3(2.4, 1.5, -1.2), battery.global_position + Vector3(0.0, 0.08, 0.0), 34.0)
	await _say("smell")
	AudioManager.play_sfx("sfx_ui_blip.wav", -10.0)
	await _say("battery_swollen")
	await _say("tv_report")
	await _say("tv_report_2")
	await _say("indah_shock")
	var crate := _spawn_prop("res://scenes/props/prop_crate.tscn", Vector3(-3.5, 0.0, -3.2), "Prop_SafetyBox")
	if battery and crate:
		battery.global_position = crate.global_position + Vector3(0.0, 0.42, 0.0)
	await _say("safe_box")
	CutsceneDirector.end()
	GameState.set_flag("ch3_battery_found", true)
	GameState.add_item("battery_swollen", "Swollen battery", "icon_battery.png")
	print("CH3 BATTERY %s" % str(battery != null))
	_quest("Step outside the front door for the newspaper delivery.", "Go to the front door", HOME_DOOR, "Front door")
	await _reach(HOME_DOOR, 2.6)
	await _goto_village("Spawn_IndahHome_2")

func _beat_3_3() -> void:
	await SceneFlow.teleport_village("Spawn_IndahHome_2")
	# Delivered onto the path a couple of metres short of the porch, so the
	# player is not standing in the door when the pickup prompt appears.
	var paper := _spawn_prop("res://scenes/props/prop_newspaper.tscn", Vector3(-78.95, 0.16, -4.55), "Prop_PorchNewspaper")
	var book := _spawn_prop("res://scenes/props/prop_booklet.tscn", Vector3(-78.05, 0.16, -4.75), "Prop_PorchBooklet")
	# Soft gold rings so the two paper props on the path read as a pickup.
	if paper:
		paper.add_child(InteractableProp.make_ring(Color("#F2C66D"), 0.62))
	if book:
		book.add_child(InteractableProp.make_ring(Color("#F2C66D"), 0.62))
	_quest("Collect the delivered newspaper and Mini Science Guidebook from the porch.", "Pick up the delivery", PORCH_SPOT, "Porch")
	var picked := await _porch_pickup()
	if not picked:
		await _say("timer_expired")
		await _beat_3_2()
		picked = await _porch_pickup()
	print("CH3 PORCH PICKED %s" % str(picked))
	# Both models and their gold pickup rings belong to the porch, not to the
	# rest of the game: once the delivery is in her bag they are taken away.
	_despawn(paper)
	_despawn(book)
	GameState.add_item("newspaper", "Newspaper", "icon_newspaper.png")
	GameState.add_item("booklet", "Mini Science Guidebook", "icon_booklet.png")
	# Read by the 3.6 workshop: a Chapter Select jump into it (or into 3.3 and
	# 3.5) still has to hold the battery the boxed one stands in for.
	GameState.add_item("battery_swollen", "Swollen battery", "icon_battery.png")
	await _say("newspaper_grabbed")
	await _say("booklet_grabbed")
	# The delivery quest used to sit on "Pick up the delivery" until the player
	# had already walked through the door on their own; point them home now.
	_quest("Take the newspaper and the guidebook back inside your house.", "Go back inside the house", HOME_DOOR, "Front door")
	await _goto_room("indah_home", "Spawn_IndahHome_1")
	_spawn_prop("res://scenes/props/prop_newspaper.tscn", Vector3(0.85, 0.79, 2.24), "Prop_DeskNewspaper")
	_spawn_prop("res://scenes/props/prop_booklet.tscn", Vector3(1.62, 0.79, 2.24), "Prop_DeskBooklet")
	_quest("Analyze the fire compounds at your study desk.", "Open the newspaper and the guidebook", _spot("Spot_Notebook"), "Study desk")
	await _reach(_spot("Spot_Notebook"), 2.3)
	await _interact("Open the newspaper and guidebook", _spot("Spot_Notebook") + Vector3(0.0, -0.3, 0.35), "indah_home")
	CutsceneDirector.begin()
	await _say("desk_analyze")
	CutsceneDirector.frame(Vector3(0.6, 1.9, 3.9), Vector3(1.2, 0.8, 2.35), 36.0)
	var result: int = await _minigame(Ch3ChemistryBonding.new())
	CutsceneDirector.end()
	print("CH3 CHEM RESULT %d" % result)
	GameState.set_flag("ch3_chem_report", result > 0)
	GameState.add_item("chem_report", "Chemical report", "icon_booklet.png")
	await _say("chem_report_done")
	GameState.remove_item("newspaper")

func _beat_3_4() -> void:
	# The afternoon burns down toward evening while she rides across the
	# village, so the light is already going gold at the counter.
	SceneFlow.set_sky("ch3_smoke_afternoon", 6.0)
	_quest("Ride east along Jalan Melati and submit the report at the Post Office.", "Ride to the Post Office", POST_OFFICE_GATE, "Post Office")
	await _goto_village("Spawn_IndahHome_2")
	_stage_bike(HOME_GATE, 90.0)
	await _ride("Home to Post Office", HOME_GATE, POST_OFFICE_GATE, 20.0)
	await _say("ride_post_office")
	# Pak Sigit stands at the side counter from the moment the player arrives,
	# so the order to "Talk to Pak Sigit" has someone to talk to.
	var sigit_at := _spot("Spot_NPC_PakSigit_Counter")
	var sigit := _visible("pak_sigit", "Pak Sigit", sigit_at, _yaw_to(sigit_at, _spot("Spot_PostCounter")), "face_adult_kind.png", [Chapter3Dialogue.line("pak_sigit_after")])
	_quest("Submit the chemical report to Pak Sigit at the counter.", "Talk to Pak Sigit", _spot("Spot_PostCounter"), "Post counter")
	await _reach(_spot("Spot_PostCounter"), 2.4)
	await _interact("Submit the report to Pak Sigit", _spot("Spot_PostCounter") + Vector3(0.0, 0.9, 0.3), "")
	CutsceneDirector.begin()
	_set_face(sigit, "face_adult_kind.png")
	var shot: Dictionary = VillageLayout.CAMS["CamShot_PostCounter"]
	if SceneFlow.player:
		SceneFlow.player.visible = false
	CutsceneDirector.frame(shot["pos"], shot["look"], float(shot["fov"]))
	await _say("pak_sigit_hello")
	await _say("headline")
	await _say("ticket_ad")
	CutsceneDirector.end()
	if SceneFlow.player:
		SceneFlow.player.visible = true
	GameState.set_flag("ch3_report_submitted", true)
	GameState.add_item("newspaper_ad", "Recycling centre newspaper", "icon_newspaper.png")
	_quest("Solve the quadratic ticket to unlock the free laptop tour.", "Study the ticket code", _spot("Spot_SortingTub"), "Sorting tub")
	await _reach(_spot("Spot_SortingTub"), 2.4)
	var result: int = await _minigame(Ch3QuadraticPuzzle.new())
	print("CH3 TICKET RESULT %d" % result)
	GameState.set_flag("ch3_ticket_solved", result > 0)
	GameState.add_item("ticket", "Entrance ticket 5243", "icon_laptop_old.png")
	await _say("quad_correct")

func _beat_3_5() -> void:
	_stage_bike(POST_OFFICE_GATE, 90.0)
	_quest("Ride home and pack the old laptop and the battery box for the recycling centre.", "Ride home to pack", HOME_GATE, "Home")
	await _ride("Post Office to home", POST_OFFICE_GATE, HOME_GATE, 20.0)
	await _say("ride_home_pack")
	# The sun drops behind the roofs while she packs.
	SceneFlow.set_sky("ch3_smoke_evening", 10.0)
	_quest("You are home. Go inside and pack the laptop and battery box.", "Enter your house", HOME_DOOR, "Front door")
	await _reach(HOME_DOOR, 3.0)
	await _goto_room("indah_home", "Spawn_IndahHome_1")
	_quest("Pack the old laptop and the boxed battery at your desk.", "Pack up at your desk", _spot("Spot_Laptop"), "Study desk")
	await _reach(_spot("Spot_Laptop"), 2.3)
	await _interact("Pack the old laptop and the battery box", _spot("Spot_Laptop") + Vector3(0.0, -0.35, 0.4), "indah_home")
	await _say("pack_laptop")
	GameState.add_item("laptop_old", "Old laptop", "icon_laptop_old.png")
	var packed_laptop := _prop_node("Prop_Laptop")
	if packed_laptop:
		packed_laptop.visible = false
	await _say("ride_recycling")
	_quest("Ride down the Jalan Daur Ulang spur to the recycling centre.", "Ride to the recycling yard", RECYCLING_END, "Recycling yard")
	await _goto_village("Spawn_IndahHome_2")
	_stage_bike(HOME_GATE, 90.0)
	await _ride("Home to recycling yard", HOME_GATE, RECYCLING_END, 20.0)
	await SceneFlow.teleport_village("Spawn_EWasteShed_2")
	await _say("pak_joko_hello")
	_quest("Enter the e-waste shed and meet Pak Joko.", "Enter the e-waste shed", SHED_DOOR, "E-waste shed")
	await _reach(SHED_DOOR, 3.4)
	await _goto_room("ewaste_shed", "Spawn_EWasteShed_1")

func _beat_3_6() -> void:
	AudioManager.play_ambience("amb_shed.wav")
	# The whole workshop runs inside the shed. A Chapter Select jump used to
	# start this beat in the yard, so the camera pointed at Pak Joko standing
	# outside and the conveyor, the microscope and the rebuilt case were all
	# staged metres away on the recycling path.
	await _goto_room("ewaste_shed", "Spawn_EWasteShed_1")
	AudioManager.play_music("music_hope.wav", 1.0)
	var joko_at := Vector3(-0.4, 0.0, -2.3)
	var indah_at := player.global_position if player else _spot("Spot_Conveyor")
	var joko := _visible("pak_joko", "Pak Joko", joko_at, _yaw_to(joko_at, indah_at), "face_adult_kind.png", [])
	# Pak Joko is in the shed for the whole workshop, so his body follows Indah
	# around the room instead of freezing on the facing he spawned with.
	if joko:
		var look := NPCIdleLook.new()
		look.notice_radius = 12.0
		look.amplitude_degrees = 12.0
		look.turn_speed = 2.2
		joko.add_child(look)
	_quest("Meet Pak Joko inside the e-waste shed.", "Talk with Pak Joko", joko_at, "Pak Joko")
	CutsceneDirector.begin()
	var shot: Dictionary = VillageLayout.CAMS["CamShot_EWasteShed"]
	CutsceneDirector.frame(shot["pos"], shot["look"], float(shot["fov"]))
	await _say("pak_joko_hello")
	await _say("hazard_gear")
	GameState.set_flag("ch3_hazard_gear", true)
	GameState.add_item("hazard_gloves", "Hazard gloves", "icon_glove.png")
	CutsceneDirector.end()
	_quest("Sort twenty items on the conveyor into the hazard and safe bins.", "Work the conveyor belt", _spot("Spot_Conveyor"), "Conveyor")
	await _reach(_spot("Spot_Conveyor"), 2.5)
	await _interact("Start the conveyor belt", _spot("Spot_Conveyor") + Vector3(0.0, 0.5, 0.6), "ewaste_shed")
	await _say("conveyor_intro")
	var hooks := _spawn_hooks()
	AudioManager.play_ambience("sfx_conveyor_loop.wav", 0.5)
	var sorter := Ch3ConveyorSorting.new()
	var bins := _prop_node("Prop_SortingBins")
	if bins:
		sorter.attach_bins(bins)
	var sort_result: int = await _minigame(sorter)
	AudioManager.play_ambience("amb_shed.wav", 0.6)
	print("CH3 CONVEYOR RESULT %d" % sort_result)
	GameState.set_flag("ch3_conveyor_done", sort_result > 0)
	if hooks:
		hooks.queue_free()
	await _say("conveyor_done")
	_quest("Compare the mould slides at the microscope.", "Use the microscope", _spot("Spot_Microscope"), "Microscope")
	await _reach(_spot("Spot_Microscope"), 2.3)
	await _say("fungus_intro")
	_spawn_prop("res://scenes/props/prop_slides.tscn", Vector3(3.4, 0.86, 0.16), "Prop_Slides")
	_spawn_prop("res://scenes/props/prop_fungus_aspergillus.tscn", Vector3(2.6, 0.84, 0.1), "Prop_FungusAspergillus")
	var clock := _spawn_prop("res://scenes/props/prop_wall_clock.tscn", Vector3(-1.6, 2.32, -3.4), "Prop_WallClock")
	var case_node := _spawn_prop("res://scenes/props/prop_rebuilt_case.tscn", Vector3(-4.2, 0.94, 1.2), "Prop_RebuiltCase")
	CutsceneDirector.begin()
	CutsceneDirector.frame(Vector3(2.0, 1.8, 1.9), Vector3(3.4, 0.9, 0.0), 34.0)
	var fungi := Ch3FungiAssembly.new()
	if clock and case_node:
		fungi.attach_rig(clock, case_node)
	var fungi_result: int = await _minigame(fungi)
	CutsceneDirector.end()
	print("CH3 FUNGI RESULT %d" % fungi_result)
	GameState.set_flag("ch3_fungi_done", fungi_result > 0)
	GameState.add_item("copper_wire", "Recovered copper wire", "icon_copper_wire.png")
	await _say("bioleach_note")
	await _say("rebuild_done")
	await _say("pak_joko_reward")
	GameState.add_item("laptop_refurb", "Refurbished laptop", "icon_laptop_good.png")
	GameState.remove_item("laptop_old")
	GameState.remove_item("battery_swollen")
	GameState.remove_item("ticket")
	if joko and is_instance_valid(joko):
		_set_face(joko, "face_adult_kind.png")
	SceneFlow.set_sky("ch3_smoke_sunset", 2.4)
	await _say("ride_home_dusk")
	_quest("Ride home as the workshop closes for the night.", "Ride home at dusk", HOME_GATE, "Home")
	await _goto_village("Spawn_EWasteShed_2")
	_stage_bike(RECYCLING_END, 90.0)
	await _ride("Recycling yard to home", RECYCLING_END, HOME_GATE, 20.0)
	_quest("You are home at dusk. Go inside and check the refurbished laptop.", "Enter your house", HOME_DOOR, "Front door")
	await _reach(HOME_DOOR, 3.0)

func _beat_3_7() -> void:
	# At dusk, after the ride home; a Chapter Select jump opens the step that
	# leads through the front door before the house exists.
	_quest("Get inside and open the refurbished laptop.", "Enter your house", HOME_DOOR, "Front door")
	await _goto_room("indah_home", "Spawn_IndahHome_1")
	_spawn_prop("res://scenes/props/prop_laptop_refurb.tscn", Vector3(3.9, 0.79, -2.4), "Prop_LaptopRefurb")
	_spawn_prop("res://scenes/props/prop_notebook_open.tscn", Vector3(1.75, 0.79, 2.3), "Prop_Notebook_Open")
	_quest("Open the refurbished laptop on your desk.", "Press the power button", _spot("Spot_Laptop"), "Study desk")
	await _reach(_spot("Spot_Laptop"), 2.3)
	# Stand east of the desk, out of the 34-degree frame, so her head no longer
	# sits between the camera and the laptop screen.
	await _interact("Open the refurbished laptop", _spot("Spot_Laptop") + Vector3(1.05, -0.30, 0.75), "indah_home")
	AudioManager.play_sfx("sfx_laptop_open.wav", -4.0)
	AudioManager.play_music("music_hope.wav", 1.0)
	CutsceneDirector.begin()
	CutsceneDirector.frame(Vector3(2.6, 1.7, -0.9), Vector3(3.9, 0.85, -2.4), 34.0)
	await _say("refurb_home")
	await _say("bsod")
	await _say("recovery_intro")
	var notebook := _prop_node("Prop_Notebook_Open")
	var recovery := Ch3InformaticsRecovery.new()
	if notebook:
		recovery.attach_notebook(notebook)
	var result: int = await _minigame(recovery)
	CutsceneDirector.end()
	print("CH3 RECOVERY RESULT %d" % result)
	GameState.set_flag("ch3_recovery_done", result > 0)
	await _say("recovery_done")
	await _say("password_note")
	await _say("desktop")
	GameState.add_item("notebook_log", "Recovery notebook log", "icon_notebook.png")
	await _say("sleep")
	SceneFlow.set_sky("ch3_night", 2.0)
	await _wait(1.4)
	SceneFlow.set_sky("ch3_clean_morning", 2.0)
	await _wait(0.6)
	# Morning comes in wherever the night ran: back outside the front door for
	# a full run (as before), or right where a Chapter Select jump left her.
	if SceneFlow.current_room == "indah_home":
		_quest("Morning. Step outside and take the refurbished laptop to school.", "Go outside", HOME_DOOR, "Front door")
		await _reach(HOME_DOOR, 3.0)
		await _goto_village("Spawn_IndahHome_2")
	await SceneFlow.show_title_card("Monday Morning", "Back to school", 1.8)
	_quest("Monday morning. Take the refurbished laptop to school.", "Go to school", SCHOOL_GATE, "School")

func _beat_3_8() -> void:
	# A clean Monday: the sky is washed blue again, the smoke is gone.
	SceneFlow.set_sky("ch3_clear_morning", 0.0)
	AudioManager.play_music("music_school.wav", 1.0)
	AudioManager.play_ambience("amb_classroom.wav")
	# Monday morning begins at home. Walk to the school, then the quest changes
	# explicitly to entering Classroom X-4 before the scene transition. The
	# step is set first: a Chapter Select jump starts this beat on the village
	# path and the tracker used to stay blank until the gate was reached.
	_quest("Walk to school with the refurbished laptop.", "Go to school", SCHOOL_GATE, "School")
	await _reach(SCHOOL_GATE, 7.0)
	_quest("You made it to school. Walk inside to Classroom X-4.", "Enter Classroom X-4", CLASSROOM_DOOR, "Classroom X-4")
	await _reach(CLASSROOM_DOOR, 3.0)
	await _goto_room("classroom_x4", "Spawn_ClassroomX4_1")
	_quest("Monday morning. Bring the refurbished laptop back to your classroom.", "Sit at your desk", _spot("Spot_SeatIndah"), "Classroom")
	await _reach(_spot("Spot_SeatIndah"), 2.2)
	CutsceneDirector.begin()
	var class_shot: Dictionary = VillageLayout.CAMS["CamShot_ClassroomBack"]
	CutsceneDirector.frame(class_shot["pos"], class_shot["look"], float(class_shot["fov"]))
	await _say("monday")
	await _say("help_dimas")
	CutsceneDirector.end()
	GameState.set_flag("ch3_help_dimas", true)
	print("CH3 HELP DIMAS 1")
	_quest("Take the class to the school warehouse for the workshop.", "Enter the school warehouse", Vector3(56.0, 0.0, -38.45), "Warehouse")
	await _goto_village("Spawn_Warehouse_2")
	await _goto_room("school_warehouse", "Spawn_Warehouse_1")
	AudioManager.play_music("music_ending.wav", 1.2)
	AudioManager.play_ambience("amb_warehouse.wav")
	_quest("Join the workshop circle in the school warehouse.", "Stand on the workshop mat", Vector3(0.4, 0.0, 1.2), "Workshop mat")
	# The mat is the trigger, not the whole back of the shed: from the spawn
	# door it is two metres in, so a wide radius fired the scene at the door.
	await _reach(_spot("Spot_WarehouseShelves"), 1.6)
	CutsceneDirector.begin()
	var shot: Dictionary = VillageLayout.CAMS["CamShot_Warehouse"]
	CutsceneDirector.frame(shot["pos"], shot["look"], float(shot["fov"]))
	await _say("workshop")
	# The four who joined the workshop keep their lines, so they stay talkable
	# after the cutscene instead of offering a dead prompt.
	var indah_at := player.global_position if player else Vector3(0.0, 0.0, 3.0)
	var ayu_at := Vector3(1.4, 0.0, -1.4)
	var dimas_at := Vector3(2.2, 0.0, -0.9)
	var rizki_at := Vector3(-1.6, 0.0, -1.1)
	var sinta_at := Vector3(-2.3, 0.0, -0.6)
	var ayu := _visible("ayu", "Ayu", ayu_at, _yaw_to(ayu_at, indah_at), "face_happy.png", [Chapter3Dialogue.line("ayu_join")])
	var dimas := _visible("dimas", "Dimas", dimas_at, _yaw_to(dimas_at, indah_at), "face_teen_sorry.png", [Chapter3Dialogue.line("dimas_join")])
	var rizki := _visible("rizki", "Rizki", rizki_at, _yaw_to(rizki_at, indah_at), "face_teen_neutral.png", [Chapter3Dialogue.line("rizki_join")])
	var sinta := _visible("sinta", "Sinta", sinta_at, _yaw_to(sinta_at, indah_at), "face_happy.png", [Chapter3Dialogue.line("sinta_join")])
	# The four stay in the shed after the scene. Without this they held the pose
	# the camera left them in and looked like props while Indah walked out.
	for friend in [ayu, dimas, rizki, sinta]:
		if friend == null or not is_instance_valid(friend):
			continue
		var look := NPCIdleLook.new()
		look.amplitude_degrees = 0.0
		look.notice_radius = 6.5
		look.turn_speed = 2.2
		look.linger_seconds = 3.5
		friend.add_child(look)
	await _say("ayu_join")
	await _say("dimas_join")
	await _say("rizki_join")
	await _say("sinta_join")
	if dimas:
		_set_face(dimas, "face_teen_sorry.png")
	CutsceneDirector.end()
	GameState.set_flag("ch3_workshop", true)
	_quest("Take the class to the R4 scrap pile and finish the morning workshop.", "Meet the class at the scrap yard", Vector3(56.0, 0.0, -32.0), "Scrap yard")
	await _goto_village("Spawn_Warehouse_2")
	await _reach(Vector3(56.0, 0.0, -32.0), 3.0)
	CutsceneDirector.begin()
	var wide: Dictionary = VillageLayout.CAMS["CamShot_SchoolExterior"]
	CutsceneDirector.frame(wide["pos"], wide["look"], float(wide["fov"]))
	await _say("final_line")
	CutsceneDirector.glide(Vector3(30.0, 15.0, 22.0), Vector3(30.0, 1.5, -4.0), 4.0, 40.0)
	await SceneFlow.fade_out(1.4)
	CutsceneDirector.end()
	GameState.set_flag("ch3_finale", true)

func _beat_3_9() -> void:
	await SceneFlow.fade_in(0.6)
	_quest("Close the chapter on the school scrap pile.", "Watch the morning workshop end", Vector3(56.0, 0.0, -32.0), "Scrap yard")
	await SceneFlow.show_title_card("FIN - CHAPTER 3", "What We Throw Away", 2.4)
	await _say("moral")
	AudioManager.play_music("music_ending.wav", 1.4)
	var card := MoralCard.new()
	card.heading = "Moral Value"
	card.quote = String(Chapter3Dialogue.line("moral")[1])
	await _minigame(card)
	GameState.set_flag("game_completed", true)
	SaveManager.mark_completed()
	SaveManager.save_game()
	print("CH3 COMPLETE game_completed=true unlock=%s" % str(SaveManager.has_completed_game()))
	QuestManager.clear_objective()

# --- helpers -------------------------------------------------------------

func _ride(route_name: String, start: Vector3, end: Vector3, s0_max: float, ride_home := false) -> int:
	var sim := Ch3GlbbBikeSim.new()
	sim.setup(route_name, start, end, s0_max)
	var bike := _prop_node("Prop_Bicycle")
	if bike:
		sim.attach_bike(bike)
	CutsceneDirector.begin()
	var result: int = await _minigame(sim)
	# The sim drives the camera while it runs. A Chapter Select jump that
	# starts a later beat still has to hand the view back, or the ride's
	# frame sticks over the interior that follows.
	CutsceneDirector.end()
	print("CH3 RIDE %s RESULT %d" % [route_name, result])
	if ride_home:
		# 3.1 closes the teaching window by putting the player on the bicycle at
		# the school gate instead of beside it at home. The ride itself is real.
		await _ride_home_leg(bike, start, end)
		return result
	if bike:
		bike.global_position = end
	if player == null or not is_instance_valid(player):
		player = SceneFlow.player
	if player:
		# Dismount beside the bike that just arrived, not on top of it.
		player.global_position = end + Vector3(0.85, 0.07, 0.0)
		player.velocity = Vector3.ZERO
	return result

## Mounts the bicycle under Indah's visual, starts the throttle-driven ride and
## parks the bicycle again once she reaches the gate. Every route later in the
## chapter still uses the GLBB teaching window and its instant arrival.
func _ride_home_leg(bike: Node3D, start: Vector3, end: Vector3) -> void:
	if player == null or not is_instance_valid(player):
		player = SceneFlow.player
	if player == null:
		if bike:
			bike.global_position = end
		return
	if GameState.test_mode:
		if bike:
			bike.global_position = end
		player.global_position = end + Vector3(0.85, 0.07, 0.0)
		player.velocity = Vector3.ZERO
		return
	player.global_position = start + Vector3(0.0, 0.07, 0.0)
	var delta := end - start
	player.rotation.y = atan2(-delta.x, -delta.z)
	player.velocity = Vector3.ZERO
	_mount_bike(bike)
	var rig := player.get_node_or_null("CameraPivot")
	if rig:
		rig.set("auto_yaw", true)
		rig.call("reset")
	player.call("start_ride", end, 4.0)
	_quest("Ride the bicycle home along the road.", "Ride home", end, "Home")
	AudioManager.play_sfx("sfx_bike_freewheel.wav", -10.0)
	var ui := get_tree().get_first_node_in_group("ui")
	if ui and ui.has_method("toast"):
		ui.call("toast", "W pedal  ·  A/D steer  ·  S brake", 6.0)
	while is_instance_valid(player) and not bool(player.get("ride_arrived")):
		await get_tree().process_frame
	_dismount_bike(bike)
	if rig:
		rig.set("auto_yaw", false)
	if ui and ui.has_method("toast"):
		ui.call("toast", "Home. Park the bike and head inside.", 4.0)

func _mount_bike(bike: Node3D) -> void:
	if bike == null or player == null:
		return
	var visual := player.get_node_or_null("Visual") as Node3D
	if visual == null:
		return
	var collider := bike.get_node_or_null("Collider") as CollisionObject3D
	if collider:
		bike.set_meta("ride_collision_layer", collider.collision_layer)
		collider.collision_layer = 0
	var shadow := bike.get_node_or_null("BlobShadow") as Node3D
	if shadow:
		bike.set_meta("ride_shadow_visible", shadow.visible)
		shadow.visible = false
	bike.reparent(visual, false)
	bike.position = Vector3.ZERO
	bike.rotation = Vector3(0.0, PI, 0.0)
	if visual.has_method("set_riding"):
		visual.call("set_riding", true)

func _dismount_bike(bike: Node3D) -> void:
	var visual := player.get_node_or_null("Visual") if player else null
	if bike != null and is_instance_valid(bike):
		var spot := player.global_position + player.global_transform.basis.x * 0.9
		if bike.get_parent() == visual:
			bike.reparent(_holder(), true)
		bike.global_position = Vector3(spot.x, player.global_position.y, spot.z)
		bike.rotation = Vector3(0.0, player.rotation.y + PI, 0.0)
		var collider := bike.get_node_or_null("Collider") as CollisionObject3D
		if collider and bike.has_meta("ride_collision_layer"):
			collider.collision_layer = int(bike.get_meta("ride_collision_layer"))
		var shadow := bike.get_node_or_null("BlobShadow") as Node3D
		if shadow:
			shadow.visible = bool(bike.get_meta("ride_shadow_visible", true))
		bike.remove_meta("ride_collision_layer")
		bike.remove_meta("ride_shadow_visible")
	if visual and visual.has_method("set_riding"):
		visual.call("set_riding", false)
	if player:
		player.call("stop_ride")

func _say(key: String) -> void:
	var entry := Chapter3Dialogue.line(key)
	if String(entry[1]) == "":
		return
	await DialogueManager.say(String(entry[0]), String(entry[1]), String(entry[2]))

func _quest(title: String, step: String, at: Vector3, label: String) -> void:
	QuestManager.set_objective(title, step, at, label)

func _wait(seconds: float) -> void:
	if GameState.test_mode:
		await get_tree().process_frame
		return
	await get_tree().create_timer(seconds).timeout

func _spot(spot_name: String) -> Vector3:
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

func _bike_node() -> Node3D:
	if root == null:
		return null
	var world := root.get_node_or_null("World")
	if world == null:
		return null
	return world.find_child("Prop_Bicycle", true, false) as Node3D

func _stage_bike(at: Vector3, yaw: float) -> void:
	var bike := _bike_node()
	if bike == null:
		return
	bike.global_position = at
	bike.rotation_degrees = Vector3(0.0, yaw, 0.0)

func _prop_node(prop_name: String) -> Node3D:
	var holder := _holder()
	if holder == null:
		return null
	return holder.find_child(prop_name, true, false) as Node3D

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

## Frees a staged node the moment the story is done with it instead of at the
## chapter cleanup, so a prop the player already collected cannot be left
## standing in the world.
func _despawn(node: Node) -> void:
	if node == null or not is_instance_valid(node):
		return
	_extras.erase(node)
	node.queue_free()

func _spawn_hooks() -> Node3D:
	var holder := _holder()
	if holder == null:
		return null
	var belt := _prop_node("Prop_Conveyor")
	var hooks := Ch3WorldHooks.new()
	hooks.name = "Ch3WorldHooks"
	holder.add_child(hooks)
	if belt:
		hooks.attach_conveyor(belt)
	_extras.append(hooks)
	return hooks

func _reach(target: Vector3, radius: float) -> void:
	if player == null or not is_instance_valid(player):
		player = SceneFlow.player
	if GameState.test_mode:
		if player:
			player.global_position = target + Vector3(0.0, 0.07, 0.0)
		await get_tree().process_frame
		return
	# The wait can span a room change, so read the live player every frame
	# instead of trusting the reference captured when the chapter began.
	if player == null or not is_instance_valid(player):
		player = SceneFlow.player
	var waited := 0.0
	while player != null and player.global_position.distance_to(target) > radius:
		await get_tree().process_frame
		waited += get_process_delta_time()
		if waited > 600.0:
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

func _porch_pickup() -> bool:
	var holder := _holder()
	if holder == null:
		return false
	var used := [false]
	_beacon_at("", PORCH_SPOT)
	var marker := InteractableProp.new()
	marker.position = PORCH_SPOT
	marker.prompt = "Pick up the newspaper and guidebook"
	marker.on_use = func(_node: Node) -> void: used[0] = true
	holder.add_child(marker)
	if GameState.test_mode:
		marker.interact(player)
		marker.queue_free()
		return true
	var elapsed := 0.0
	var warned := false
	while not used[0]:
		await get_tree().process_frame
		elapsed += get_process_delta_time()
		if not warned and player != null and player.global_position.distance_to(PORCH_SPOT) > 26.0:
			warned = true
			await _say("wander_block")
		if elapsed >= PORCH_TIMER:
			if is_instance_valid(marker):
				marker.queue_free()
			return false
	if is_instance_valid(marker):
		marker.queue_free()
	return true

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
	# The spawn is re-applied even when the beat already stands in the room:
	# otherwise a beat staged in the yard kept the player at the old village
	# spawn while the camera framed the right interior.
	if SceneFlow.current_room == room_id:
		if room_id == "":
			SceneFlow.teleport_village(spawn)
		else:
			SceneFlow.teleport_room(room_id, spawn)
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
		if waited > 600.0:
			break
	# The door fades in and only then hands the controls back. A camera taken
	# before that is overridden on the next frame, so wait it out first.
	while SceneFlow.is_transitioning():
		await get_tree().process_frame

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

