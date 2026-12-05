extends Node

## Windowed QA spot check: drop one mini-game or the credits card over the live
## village, save a 1440x810 screenshot and print the frame cost. Run with
## `--resolution 1440x810 -- --qa-shot=<name>`.

const SHOTS := {
	"glbb": "res://scenes/minigames/ch3_glbb_bike_sim.tscn",
	"chem": "res://scenes/minigames/ch3_chemistry_bonding.tscn",
	"quad": "res://scenes/minigames/ch3_quadratic_code_puzzle.tscn",
	"conveyor": "res://scenes/minigames/ch3_conveyor_glb_glbb.tscn",
	"fungi": "res://scenes/minigames/ch3_fungi_microscope_and_assembly.tscn",
	"informatics": "res://scenes/minigames/ch3_informatics_recovery.tscn",
	"credits": "res://scenes/ui/ending_credits.tscn",
	"hdd": "",
	"classroom": "",
	"world": "",
}

func _ready() -> void:
	var name := "glbb"
	for arg in OS.get_cmdline_user_args():
		var text := String(arg)
		if text.begins_with("--qa-shot="):
			name = text.substr(10)
	if not SHOTS.has(name):
		print("QASHOT UNKNOWN %s" % name)
		get_tree().quit(2)
		return
	GameState.test_mode = false
	DisplayServer.window_set_size(Vector2i(1440, 810))
	get_window().size = Vector2i(1440, 810)
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	for i in range(8):
		await get_tree().process_frame
	var path := String(SHOTS[name])
	var overlay: Node = null
	if name == "hdd":
		overlay = Ch1HddPhysicsDemo.new()
		SceneFlow.add_child(overlay)
	elif name == "classroom":
		var world := get_tree().current_scene
		if world == null or not world.has_method("enter_room"):
			print("QASHOT NO ROOT")
			get_tree().quit(2)
			return
		world.call("enter_room", "classroom_x4")
		world.call("place_player_at_spot", "Spot_SeatIndah", "classroom_x4")
		SceneFlow.current_room = "classroom_x4"
	elif path != "":
		var packed := load(path) as PackedScene
		if packed == null:
			print("QASHOT LOAD FAIL %s" % path)
			get_tree().quit(2)
			return
		overlay = packed.instantiate()
		if overlay is Ch3GlbbBikeSim:
			(overlay as Ch3GlbbBikeSim).setup("School gate to home", Vector3(-79.0, 0.0, 6.5), Vector3(30.0, 0.0, 6.5), 0.0)
		SceneFlow.add_child(overlay)
	for i in range(90):
		await get_tree().process_frame
	var dir := DirAccess.open("res://screenshots")
	if dir and not dir.dir_exists("qa"):
		dir.make_dir("qa")
	var file := "res://screenshots/qa/%s.png" % name
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var saved := image.save_png(file)
	var size: Vector2i = image.get_size()
	var draws := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var objects := int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
	var primitives := int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	await get_tree().create_timer(1.2).timeout
	CreamUI.set_cursor(false)
	print("QASHOT %s %dx%d saved=%s draws=%d objects=%d primitives=%d fps=%d adapter=%s" % [name, size.x, size.y, str(saved), draws, objects, primitives, int(Engine.get_frames_per_second()), RenderingServer.get_video_adapter_name()])
	## The engine exits through `--quit-after`, which tears the renderer down
	## in order; quitting from here leaks the captured viewport texture.
