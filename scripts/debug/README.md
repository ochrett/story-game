# RUANG 10 debug overlay

A self-contained, Minecraft-F3-style debug layer. It adds a top-right performance
panel, a bottom-right command console, freecam, player fly and an orbit camera.
It never edits the player, camera rig or HUD; everything is driven through the
`"player"` group and the existing `CameraPivot/Camera3D` nodes.

## Controls

| Input | Action |
| --- | --- |
| **F1 + F2 + F3** | Toggle the overlay. Press all three, in any order, within 1 s. Press again to close. |
| **F4** | Minimize/expand the performance panel. The `−` / `+` button in its header does the same. |
| **/** | Open the command console while the overlay is visible. |
| **Esc** | Close the console. |
| **Up / Down** | Command history. |
| **Tab** | Complete a command name or `true` / `false`. |
| **Right mouse drag** | Look in freecam, orbit the camera when `camera_unlock` is on. |
| **Mouse wheel** | Freecam/fly speed, or zoom while `camera_unlock` is on. |

When the overlay closes, every movement mode is returned to normal so the game
cannot be left in a hijacked camera state. A scene change does the same.

## Commands

```
/freecam <true|false>        ghost camera; Indah stays behind
/fly <true|false>            Indah flies and keeps collision
/noclip <true|false>         Indah flies through walls, floors and props
/camera_unlock <true|false>  replace the fixed shot with RMB orbit + wheel zoom
/speed <m/s>                 freecam and fly/noclip speed (1-200)
/help [command]
/clear
```

`true|false` also accepts `on|off`, `yes|no` and `1|0`.

- **freecam** detaches the camera, freezes the player and ignores world collision.
  WASD moves, Space/Shift rise and sink, RMB looks, the wheel changes speed.
- **fly** keeps the player body and its collision but ignores gravity. WASD moves
  relative to the camera, Space/Shift rise and sink, the wheel changes speed.
  It works with `camera_unlock` so you can steer while flying. When both are on,
  the wheel zooms the orbit instead; use `/speed <m/s>` for flight speed.
- **noclip** keeps the player and camera together but ignores collision and
  gravity, so walls, floors and props no longer stop Indah. WASD/space/shift and
  the wheel behave exactly like fly, and it also works with `camera_unlock`.
  Turning it off restores normal physics; if you are inside geometry, move into
  open space first or the player can be stuck.
- **camera_unlock** orbits around the player, with a physics ray that shortens the
  boom when a wall is in the way. The original rig is restored exactly.

Freecam, fly and noclip are mutually exclusive movement modes. `camera_unlock` is
camera-only, so it can be used together with fly or noclip.

## Files

| File | Purpose |
| --- | --- |
| `debug_overlay.gd` | Autoload: chord, panel, modes, command dispatch. |
| `debug_console.gd` | Bottom-right console, history, completion, output. |
| `debug_fps_graph.gd` | FPS sparkline control. |
| `debug_selftest.gd` | Headless check used to prove a port still works. |

## Porting to v7 (or any branch)

1. Copy the whole `scripts/debug/` folder.
2. Add one line to the `[autoload]` block of `project.godot`:
   ```ini
   DebugOverlay="*res://scripts/debug/debug_overlay.gd"
   ```
3. Run the self-test against the new project:
   ```powershell
   godot --headless --path . scenes/debug/debug_overlay_selftest.tscn
   ```
   A correct port prints `DEBUGTEST PASS`.

That is the entire integration. No gameplay script is patched, so a chapter,
camera-rig or HUD change in v7 cannot conflict with the debug code unless the
node names below change.

If v7 renames the player group or the rig nodes, update the constants at the top
of `debug_overlay.gd`:

```gdscript
const PLAYER_GROUP := "player"
const CAMERA_RIG_NAME := "CameraPivot"
const CAMERA_NAME := "Camera3D"
```

Other constants worth knowing: `COMBO_WINDOW_MS`, `LOOK_SENSITIVITY`,
`PANEL_MARGIN`, `GOOD_FPS`, `WARN_FPS`, and `DRAW_CALL_BUDGET`.

## What the panel shows

FPS (current, average, 1% low, min/max) and a 16-second graph; frame, process and
physics cost; draw calls against the 350 budget; objects and primitives; static,
video and texture memory; node, orphan and resource counts; 3D physics activity;
window/viewport size and FPS cap; engine, renderer, GPU and API; CPU, OS; current
scene, chapter, beat, flag count; room, pause/time scale/tick rate; quest;
mouse position and mode; player, velocity, camera and FOV; debug modes, speed and
zoom; uptime, process frames and physics frames.

The panel is mouse-transparent except for the small `−`/`+` minimize button, so it
never eats clicks meant for the game. The console is interactive and freezes the
player while it has focus.
