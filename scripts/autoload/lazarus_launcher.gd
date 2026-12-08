extends Node

## Launches the standalone Lazarus companion (`LazarusProgram/RUANG10Guide.exe`)
## once per session at boot, and closes it again when the game exits. The two
## programs share no data; only the process lifetime is managed here.

const EXE_DIR := "LazarusProgram"
const EXE_NAME := "RUANG10Guide.exe"

## Runs that only verify the build must never open a companion window.
const CLI_ONLY_PREFIXES := [
	"--layout-check",
	"--view=",
	"--shot=",
	"--validate",
	"--qa-",
	"--menu-flow",
	"--continue-test",
	"--full-chain",
	"--ch1-test",
	"--ch2-test",
	"--ch3-test",
]

var _lazarus_pid: int = -1

func _ready() -> void:
	if _is_cli_run():
		return
	_launch_once()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_stop_companion()

func _exit_tree() -> void:
	_stop_companion()

## Headless runs, screenshot captures and the layout gate skip the companion.
func _is_cli_run() -> bool:
	if DisplayServer.get_name() == "headless":
		return true
	if OS.get_cmdline_args().has("--headless"):
		return true
	for arg in OS.get_cmdline_user_args():
		for prefix in CLI_ONLY_PREFIXES:
			if String(arg).begins_with(String(prefix)):
				return true
	return false

## The editor runs the project folder; an exported build keeps the companion
## next to the game executable. First path that exists wins.
func exe_path() -> String:
	var project_path := ProjectSettings.globalize_path("res://%s/%s" % [EXE_DIR, EXE_NAME])
	if FileAccess.file_exists(project_path):
		return project_path
	var exported_path := OS.get_executable_path().get_base_dir().path_join(EXE_DIR).path_join(EXE_NAME)
	if FileAccess.file_exists(exported_path):
		return exported_path
	return ""

func _launch_once() -> void:
	if _lazarus_pid > 0 and OS.is_process_running(_lazarus_pid):
		return
	var path := exe_path()
	if path == "":
		print("LAZARUS companion not found at %s/%s" % [EXE_DIR, EXE_NAME])
		return
	var pid := OS.create_process(path, PackedStringArray())
	if pid <= 0:
		print("LAZARUS companion failed to start")
		return
	_lazarus_pid = pid
	print("LAZARUS companion started pid=%d" % pid)

## A companion the player closed early is simply no longer running.
func _stop_companion() -> void:
	if _lazarus_pid <= 0:
		return
	var pid := _lazarus_pid
	_lazarus_pid = -1
	if not OS.is_process_running(pid):
		return
	OS.kill(pid)
	print("LAZARUS companion stopped pid=%d" % pid)
