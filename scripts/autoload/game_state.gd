extends Node

## Chapter progress, story flags and the backpack. One source of truth that
## SaveManager serialises and every director reads.

signal beat_changed(chapter: int, beat: String)
signal flag_changed(flag_name: String, value: Variant)
signal inventory_changed()

const CHAPTER_TITLES := {
	1: "Chapter 1 — The Technological Divide",
	2: "Chapter 2 — Words That Spread",
	3: "Chapter 3 — What We Throw Away",
}

const CHAPTER_SCRIPTS := {
	1: "res://scripts/chapters/chapter1_director.gd",
	2: "res://scripts/chapters/chapter2_director.gd",
	3: "res://scripts/chapters/chapter3_director.gd",
}

## Beat ids per chapter, in the order the dev jump menu lists them.
const BEAT_LABELS := {
	1: [
		["1.1", "Home cutscene"],
		["1.2", "Walk to school"],
		["1.3", "Geography and announcement"],
		["1.4", "Tell the parents"],
		["1.5", "The unmarked box"],
		["1.6", "Laptop inspection"],
		["1.7", "Exam day"],
		["1.8", "Results and finale"],
	],
	2: [
		["2.1", "Opening conflict"],
		["2.2", "Whispers and group chat"],
		["2.3", "Body under stress"],
		["2.4", "Quiet church and dusk"],
		["2.5", "Fastest route puzzle"],
		["2.6", "Pascal worksheet"],
		["2.7", "Evidence and lab check"],
		["2.8", "Counselling room"],
		["2.9", "Mediation"],
		["2.10", "Chapter finale"],
	],
	3: [
		["3.1", "Bicycle ride home"],
		["3.2", "Swollen battery and TV report"],
		["3.3", "Porch timer and desk analysis"],
		["3.4", "Post Office ticket"],
		["3.5", "Ride to the recycling centre"],
		["3.6", "Conveyor, fungi and rebuild"],
		["3.7", "Laptop recovery"],
		["3.8", "Monday workshop"],
		["3.9", "Moral value and credits"],
	],
}

## Chapter Select can start in the middle of a chapter. The interiors are
## built with the story flags already applied, so the props a skipped beat
## would have left behind have to exist before the scene is built.
const BEAT_PRECONDITIONS := {
	"1.6": {"ch1_box_opened": true, "ch1_laptop_gifted": true},
	"1.7": {"ch1_box_opened": true, "ch1_laptop_gifted": true},
	"1.8": {"ch1_box_opened": true, "ch1_laptop_gifted": true},
}

var chapter := 0
var beat := ""
var flags: Dictionary = {}
var inventory: Array = []
var dev_mode := false
## Set by the automated chapter playthrough so minigames can drive themselves.
var test_mode := false
var playing := false

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if String(arg) == "--dev":
			dev_mode = true

func reset_progress() -> void:
	chapter = 0
	beat = ""
	flags.clear()
	inventory.clear()
	inventory_changed.emit()
	beat_changed.emit(chapter, beat)

func apply_beat_preconditions(new_beat: String) -> void:
	var required: Dictionary = BEAT_PRECONDITIONS.get(new_beat, {})
	for key in required:
		set_flag(String(key), required[key])

func set_beat(new_chapter: int, new_beat: String) -> void:
	chapter = new_chapter
	beat = new_beat
	beat_changed.emit(chapter, beat)

func chapter_title(id: int = -1) -> String:
	var key := chapter if id < 0 else id
	return String(CHAPTER_TITLES.get(key, "Chapter %d" % key))

func chapter_script_exists(id: int) -> bool:
	var path := String(CHAPTER_SCRIPTS.get(id, ""))
	return path != "" and ResourceLoader.exists(path)

func set_flag(flag_name: String, value: Variant = true) -> void:
	flags[flag_name] = value
	flag_changed.emit(flag_name, value)

func flag(flag_name: String, fallback: Variant = false) -> Variant:
	return flags.get(flag_name, fallback)

func has_flag(flag_name: String) -> bool:
	return bool(flags.get(flag_name, false))

func add_item(item_id: String, display_name: String, icon_name: String) -> void:
	for entry in inventory:
		if String(entry["id"]) == item_id:
			return
	inventory.append({"id": item_id, "name": display_name, "icon": icon_name})
	inventory_changed.emit()

func has_item(item_id: String) -> bool:
	for entry in inventory:
		if String(entry["id"]) == item_id:
			return true
	return false

func remove_item(item_id: String) -> void:
	var kept: Array = []
	for entry in inventory:
		if String(entry["id"]) != item_id:
			kept.append(entry)
	if kept.size() != inventory.size():
		inventory = kept
		inventory_changed.emit()

func clear_inventory() -> void:
	inventory.clear()
	inventory_changed.emit()

func to_dict() -> Dictionary:
	return {"chapter": chapter, "beat": beat, "flags": flags.duplicate(true), "inventory": inventory.duplicate(true)}

func from_dict(data: Dictionary) -> void:
	chapter = int(data.get("chapter", 0))
	beat = String(data.get("beat", ""))
	flags = (data.get("flags", {}) as Dictionary).duplicate(true)
	inventory = (data.get("inventory", []) as Array).duplicate(true)
	inventory_changed.emit()
	beat_changed.emit(chapter, beat)
