extends Node

## Headless Chapter 2 playthrough. Starts the chapter directly, lets the
## real director drive every beat with auto-advancing dialogue and
## self-driving teaching windows, then verifies the story state.

const EXPECTED_FLAGS := [
	"ch2_conflict",
	"ch2_chat_seen",
	"ch2_biology_understood",
	"ch2_dusk",
	"ch2_route_solved",
	"ch2_pascal_understood",
	"ch2_evidence_saved",
	"ch2_reported",
	"ch2_mediation_done",
	"chapter_2_complete",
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
	print("CH2TEST START")
	await SceneFlow.begin_chapter(2, "2.1")
	print("CH2TEST PLAYING beat=%s" % GameState.beat)

func _process(delta: float) -> void:
	if _done:
		return
	_elapsed += delta
	if _elapsed > 400.0:
		print("CH2TEST TIMEOUT at %.1f s" % _elapsed)
		_finish(1)

func _on_chapter_finished(chapter: int) -> void:
	if _chapter_done or chapter != 2:
		return
	_chapter_done = true
	print("CH2TEST CHAPTER FINISHED %d at %.1f s" % [chapter, _elapsed])
	_verify()
	await get_tree().create_timer(1.0).timeout
	_finish(0 if _failures == 0 else 1)

func _verify() -> void:
	for flag_name in EXPECTED_FLAGS:
		var ok := bool(GameState.flag(String(flag_name), false))
		if not ok:
			_failures += 1
		print("CH2TEST FLAG %s = %s" % [String(flag_name), str(ok)])
	print("CH2TEST INVENTORY %d" % GameState.inventory.size())
	print("CH2TEST LAST_BEAT %s" % GameState.beat)
	if _failures == 0:
		print("CH2TEST PASS")
	else:
		print("CH2TEST FAIL %d checks" % _failures)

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
