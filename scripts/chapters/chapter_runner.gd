extends Node

## Runs the active chapter director and owns the autosave when a chapter ends.
var director: Node
var chapter := 0

func start(chapter_id: int, beat: String) -> void:
	chapter = chapter_id
	var path := String(GameState.CHAPTER_SCRIPTS.get(chapter_id, ""))
	if path == "" or not ResourceLoader.exists(path):
		push_warning("ChapterRunner: no script for chapter %d" % chapter_id)
		return
	var script := load(path) as Script
	director = script.new() as Node
	if director == null:
		push_warning("ChapterRunner: could not instantiate " + path)
		return
	director.name = "Chapter%dDirector" % chapter_id
	add_child(director)
	if director.has_signal("finished"):
		director.connect("finished", _on_finished)
	if director.has_method("begin"):
		director.call("begin", beat)

func _on_finished(chapter_id: int) -> void:
	GameState.set_flag("chapter_complete_%d" % chapter_id)
	SaveManager.save_game()
	SceneFlow.chapter_finished.emit(chapter_id)

func stop() -> void:
	if director != null and is_instance_valid(director):
		director.queue_free()
	director = null
