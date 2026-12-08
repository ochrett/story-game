extends Node

## End-to-end run with SceneFlow.auto_chain left on: New Game, Chapter 1,
## Chapter 2, Chapter 3, the credits card and the return to the menu.
## Run with `--headless --path . -- --full-chain`.

var _elapsed := 0.0
var _chapters: Array[int] = []
var _verifying := false
var _done := false

func _ready() -> void:
	GameState.test_mode = true
	SceneFlow.auto_chain = true
	DialogueManager.auto_advance = true
	DialogueManager.auto_choice = 0
	AudioManager.set_bus_linear("Master", 0.0)
	SceneFlow.chapter_finished.connect(_on_chapter_finished)
	print("FULLTEST START")
	await SceneFlow.start_new_game()
	print("FULLTEST PLAYING chapter=%d beat=%s" % [GameState.chapter, GameState.beat])

func _process(delta: float) -> void:
	if _done:
		return
	_elapsed += delta
	if _elapsed > 420.0:
		print("FULLTEST TIMEOUT at %.1f s scenes=%s" % [_elapsed, str(_chapters)])
		_finish(1)

func _on_chapter_finished(chapter: int) -> void:
	if _chapters.has(chapter):
		return
	_chapters.append(chapter)
	print("FULLTEST CHAPTER %d at %.1f s" % [chapter, _elapsed])
	if chapter == 3 and not _verifying:
		_verifying = true
		await get_tree().create_timer(4.0).timeout
		await _verify()

func _verify() -> void:
	if _done:
		return
	var completed: bool = bool(GameState.flag("game_completed", false)) and SaveManager.has_completed_game()
	print("FULLTEST GAME_COMPLETED %s" % str(bool(GameState.flag("game_completed", false))))
	print("FULLTEST UNLOCK %s" % str(SaveManager.has_completed_game()))
	await SceneFlow.return_to_menu()
	await get_tree().create_timer(1.0).timeout
	var scene := get_tree().current_scene
	var scene_name := String(scene.name) if scene != null else "<none>"
	print("FULLTEST SCENE %s" % scene_name)
	print("FULLTEST CHAIN %s" % str(_chapters))
	var ok: bool = completed and _chapters.size() == 3 and scene_name.begins_with("MainMenu")
	print("FULLTEST PASS" if ok else "FULLTEST FAIL")
	_finish(0 if ok else 1)

func _finish(code: int) -> void:
	_done = true
	get_tree().quit(code)
