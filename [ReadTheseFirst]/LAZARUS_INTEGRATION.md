# Lazarus Companion Integration Checklist

## Goal
Automatically launch the standalone Lazarus companion program (`./LazarusProgram/`) when **RUANG 10** starts, and automatically close it when the Godot game closes—with no data communication required between the two apps.

## Tasks
- [x] **Inspect `LazarusProgram/`:** Check `C:\Users\Matthew\Downloads\Godot Games\story-game\LazarusProgram` to locate the compiled `.exe` file (and confirm its working directory/companion files). If no `.exe` is compiled yet and `lazbuild` / Lazarus is available, compile it; otherwise note it clearly.
- [x] **Resolve the `.exe` path safely:** Resolve the executable path dynamically so it works both when running from the Godot Editor (`ProjectSettings.globalize_path("res://LazarusProgram/<exe_name>")`) and from an exported build (`OS.get_executable_path().get_base_dir().path_join("LazarusProgram/<exe_name>")`).
- [x] **Trigger 1 — Launch on Game Start:** In an autoload (e.g., `GameState` or a lightweight helper called on boot in `boot_intro.gd` / `GameState._ready()`), launch the Lazarus `.exe` once using `OS.create_process(exe_path, [])` and store the returned process ID (`_lazarus_pid: int = -1`).
  - **Guard:** Do **NOT** launch Lazarus when running headless or CLI verification modes (`DisplayServer.get_name() == "headless"`, or `--layout-check`, `--view=`, `--shot=`, `--validate` in `OS.get_cmdline_user_args()`).
  - **Duplicate Guard:** Ensure returning to the Main Menu or restarting/jumping chapters never spawns a second copy of the Lazarus app if it was already launched for this session.
- [x] **Trigger 2 — Close on Game Exit:** When the Godot game exits—whether via the window `X` button (`NOTIFICATION_WM_CLOSE_REQUEST`), `_exit_tree()` on the autoload, or clicking `Quit` in the Main Menu / Pause Menu—check if `_lazarus_pid > 0` and `OS.is_process_running(_lazarus_pid)`, and terminate it cleanly via `OS.kill(_lazarus_pid)`.
  - **Safe Mid-Game Close:** If the user manually closed the Lazarus window mid-game, `OS.is_process_running(_lazarus_pid)` will be `false`—handle this silently with zero errors or crashes.
- [x] **Verify Build & Process Lifecycle:**
  - Confirm `godot --headless --path . --quit` exits `0` without launching Lazarus.
  - Confirm `godot --headless --path . --quit-after 120 -- --layout-check` prints `LAYOUT OK` without launching Lazarus.
  - Verify `_lazarus_pid` launch & clean termination logic works cleanly without errors when the user closes Lazarus early or exits Godot normally.