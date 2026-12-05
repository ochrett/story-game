extends Node

## Settings and the single save slot. Volumes live on the AudioServer buses,
## progress lives in GameState, and both are written under `user://`.

signal settings_applied()

const SETTINGS_PATH := "user://settings.cfg"
const SAVE_PATH := "user://save_game.cfg"

const DEFAULTS := {
	"master": 0.85,
	"music": 0.55,
	"ambience": 0.60,
	"sfx": 0.80,
	"window_mode": "windowed",
	"text_speed": "normal",
}

var settings: Dictionary = DEFAULTS.duplicate(true)

func _ready() -> void:
	load_settings()

func load_settings() -> void:
	settings = DEFAULTS.duplicate(true)
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		for key in DEFAULTS.keys():
			settings[key] = cfg.get_value("settings", key, DEFAULTS[key])
	apply_settings()

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	for key in settings.keys():
		cfg.set_value("settings", key, settings[key])
	cfg.save(SETTINGS_PATH)
	apply_settings()

func set_value(key: String, value: Variant) -> void:
	settings[key] = value
	apply_settings()

func apply_settings() -> void:
	AudioManager.set_bus_linear("Master", float(settings["master"]))
	AudioManager.set_bus_linear("Music", float(settings["music"]))
	AudioManager.set_bus_linear("Ambience", float(settings["ambience"]))
	AudioManager.set_bus_linear("SFX", float(settings["sfx"]))
	if DisplayServer.get_name() != "headless":
		var want_full := String(settings["window_mode"]) == "fullscreen"
		var mode := DisplayServer.window_get_mode()
		if want_full and mode != DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		elif not want_full and mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	settings_applied.emit()

## Characters per second for the typewriter. Instant returns a huge number so
## the caller does not need a special case.
func text_speed() -> float:
	match String(settings["text_speed"]):
		"fast":
			return 140.0
		"instant":
			return 100000.0
		_:
			return 62.0

func has_save() -> bool:
	var cfg := ConfigFile.new()
	return cfg.load(SAVE_PATH) == OK and cfg.has_section("progress")

func save_game() -> bool:
	var cfg := ConfigFile.new()
	# Keep the completion unlock alive across New Game: it lives in its own
	# section, not in the progress block that a fresh run overwrites.
	cfg.load(SAVE_PATH)
	cfg.set_value("progress", "chapter", GameState.chapter)
	cfg.set_value("progress", "beat", GameState.beat)
	cfg.set_value("progress", "flags", GameState.flags)
	cfg.set_value("progress", "inventory", GameState.inventory)
	cfg.set_value("progress", "saved_at", Time.get_datetime_string_from_system())
	return cfg.save(SAVE_PATH) == OK

func load_game() -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return false
	if not cfg.has_section("progress"):
		return false
	GameState.from_dict({
		"chapter": cfg.get_value("progress", "chapter", 1),
		"beat": cfg.get_value("progress", "beat", "1.1"),
		"flags": cfg.get_value("progress", "flags", {}),
		"inventory": cfg.get_value("progress", "inventory", []),
	})
	return true

func delete_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	if cfg.has_section("progress"):
		cfg.erase_section("progress")
		cfg.save(SAVE_PATH)

## Ending unlock ---------------------------------------------------------

func mark_completed() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value("unlocks", "completed", true)
	cfg.save(SAVE_PATH)

func has_completed_game() -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return false
	return bool(cfg.get_value("unlocks", "completed", false))

func save_summary() -> String:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return ""
	var chapter_id := int(cfg.get_value("progress", "chapter", 1))
	var beat_id := String(cfg.get_value("progress", "beat", "1.1"))
	return "%s — beat %s" % [GameState.chapter_title(chapter_id), beat_id]
