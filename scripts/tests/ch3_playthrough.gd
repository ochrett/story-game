extends Node

## Headless Chapter 3 playthrough. Starts the final chapter directly, lets the
## real director drive all nine beats with auto-advancing dialogue and
## self-driving teaching windows, then verifies the story state and the
## ending unlock.

const EXPECTED_FLAGS := [
	"ch3_battery_found",
	"ch3_chem_report",
	"ch3_report_submitted",
	"ch3_ticket_solved",
	"ch3_hazard_gear",
	"ch3_conveyor_done",
	"ch3_fungi_done",
	"ch3_recovery_done",
	"ch3_workshop",
	"ch3_finale",
	"chapter_3_complete",
	"game_completed",
]

var _elapsed := 0.0
var _done := false
var _chapter_done := false
var _failures := 0

func _ready() -> void:
	GameState.test_mode = true
	SceneFlow.auto_chain = false
	DialogueManager.auto_advance = true
	DialogueManager.auto_choice = 0
	AudioManager.set_bus_linear("Master", 0.0)
	SceneFlow.chapter_finished.connect(_on_chapter_finished)
	print("CH3TEST START")
	await SceneFlow.begin_chapter(3, "3.1")
	print("CH3TEST PLAYING beat=%s" % GameState.beat)

func _process(delta: float) -> void:
	if _done:
		return
	_elapsed += delta
	if _elapsed > 500.0:
		print("CH3TEST TIMEOUT at %.1f s" % _elapsed)
		_finish(1)

func _on_chapter_finished(chapter: int) -> void:
	if _chapter_done or chapter != 3:
		return
	_chapter_done = true
	print("CH3TEST CHAPTER FINISHED %d at %.1f s" % [chapter, _elapsed])
	_verify()
	await get_tree().create_timer(1.0).timeout
	_finish(0 if _failures == 0 else 1)

func _verify() -> void:
	for flag_name in EXPECTED_FLAGS:
		var ok := bool(GameState.flag(String(flag_name), false))
		if not ok:
			_failures += 1
		print("CH3TEST FLAG %s = %s" % [String(flag_name), str(ok)])
	var unlock := SaveManager.has_completed_game()
	if not unlock:
		_failures += 1
	print("CH3TEST SAVE_UNLOCK %s" % str(unlock))
	print("CH3TEST INVENTORY %d" % GameState.inventory.size())
	print("CH3TEST LAST_BEAT %s" % GameState.beat)
	if _failures == 0:
		print("CH3TEST PASS")
	else:
		print("CH3TEST FAIL %d checks" % _failures)

func _finish(code: int) -> void:
	if _done:
		return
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
