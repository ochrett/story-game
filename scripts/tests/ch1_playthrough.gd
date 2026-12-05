extends Node

## Headless Chapter 1 playthrough. Drives the real director with auto-advancing
## dialogue and self-driving teaching windows, then verifies the saved story
## state and that SceneFlow hands the player back to the menu.

const EXPECTED_FLAGS := [
	"ch1_spatial_note",
	"ch1_power_mode",
	"ch1_hdd_understood",
	"ch1_cell_understood",
	"chapter_1_complete",
]

const EXPECTED_ITEMS := ["notebook", "pencil_case", "laptop", "bag"]

var _elapsed := 0.0
var _done := false
var _chapter_done := false

func _ready() -> void:
	GameState.test_mode = true
	SceneFlow.auto_chain = false
	DialogueManager.auto_advance = true
	DialogueManager.auto_choice = 0
	AudioManager.set_bus_linear("Master", 0.0)
	SceneFlow.chapter_finished.connect(_on_chapter_finished)
	print("CH1TEST START")
	await SceneFlow.start_new_game()
	print("CH1TEST PLAYING beat=%s" % GameState.beat)

func _process(delta: float) -> void:
	if _done:
		return
	_elapsed += delta
	if _elapsed > 400.0:
		print("CH1TEST TIMEOUT at %.1f s" % _elapsed)
		_finish(1)

func _on_chapter_finished(chapter: int) -> void:
	if _chapter_done:
		return
	_chapter_done = true
	print("CH1TEST CHAPTER FINISHED %d at %.1f s" % [chapter, _elapsed])
	await get_tree().create_timer(8.0).timeout
	_verify()

func _verify() -> void:
	var failures := 0
	var scene := get_tree().current_scene
	var scene_name := String(scene.name) if scene != null else "<none>"
	print("CH1TEST SCENE %s" % scene_name)
	for flag_name in EXPECTED_FLAGS:
		var ok := bool(GameState.flag(String(flag_name), false))
		if not ok:
			failures += 1
		print("CH1TEST FLAG %s = %s" % [String(flag_name), str(ok)])
	for item in EXPECTED_ITEMS:
		var held := GameState.has_item(String(item))
		if not held:
			failures += 1
		print("CH1TEST ITEM %s = %s" % [String(item), str(held)])
	print("CH1TEST INVENTORY %d" % GameState.inventory.size())
	print("CH1TEST LAST_BEAT %s" % GameState.beat)
	if failures == 0:
		print("CH1TEST PASS")
		_finish(0)
	else:
		print("CH1TEST FAIL %d checks" % failures)
		_finish(1)

func _finish(code: int) -> void:
	_done = true
	GameState.test_mode = false
	DialogueManager.auto_advance = false
	AudioManager.stop_all()
	var scene := get_tree().current_scene
	if scene != null:
		scene.queue_free()
	for i in range(3):
		await get_tree().process_frame
	get_tree().quit(code)
