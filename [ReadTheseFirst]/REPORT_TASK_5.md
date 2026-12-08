# REPORT - TASK 5

## Chapter 1 playtest fixes

Scope: the Chapter 1 playtest report only, plus the shared camera, cursor and quest systems
that caused those symptoms. Chapter 2 and Chapter 3 content was not changed. Every command,
transcript line and number below came from a run in this workspace on Godot
4.7.2.stable.official.ed1daf0bf.

---

## 1. What was wrong

| Reported symptom | Root cause found |
| --- | --- |
| Custom cursor offset from the real pointer, buttons hard to click | Two gloves were drawn: `CreamUI.set_cursor()` installed an OS custom cursor at hotspot (6, 4), while `hud.gd` drew a second 64x64 glove at `mouse_position - (6, 4)`. The visible sprite and the hit-testing pointer did not agree. |
| Default camera barely reached the feet | `CameraRig.follow_height` was 1.78 m, putting the pivot at head height. With the 6.1 m / -12 degree boom, the lower body fell off-screen, especially when the collision ray shortened the boom. |
| Tab overview + cutscene left the camera overhead/offset | `CutsceneDirector.begin()` never cancelled `overview`; `CameraRig.reset()` restored the overview blend, so the shot ended at the 25 m / -53 degree overview pose. |
| Classroom and laptop cutscenes tilted the camera, Exam Day lost the player | `glide()` and `debug_frame()` call `Camera3D.look_at()`. `reset()` reset the pivot but never cleared the camera child's local rotation, so every cutscene accumulated a tilt. Several Chapter 1 `glide()` calls were also not awaited, so a coroutine could keep moving the camera after `end()`. |
| Floating blue circles at the box, school gate and Class 4 door | `QuestManager` drew a floating emissive sphere at `waypoint + 1.35 m`. Interior waypoints were parented to the outdoor root, so indoor coordinates appeared outdoors near doors. It also ignored cutscenes and proximity. |
| Quest text disagreed with minimap/compass | The minimap and compass treated interior coordinates as village coordinates. The sleep objective pointed at the laptop while labelled "Bedroom"; the final Chapter 1 objective pointed at the classroom door while labelled "School gate"; beats 1.7 and 1.8 pointed at the interior seat while the player was still at home; the box objective had no interaction wait. |
| Physics visualisation was a written report/quiz | `Ch1HddPhysicsDemo` was three `STEPS` pages with "Step 1/2/3", "Test the damaged drive" and a gated Continue. |

---

## 2. What changed

### Shared UI and camera

- `scripts/ui/cream_ui.gd`: `set_cursor()` no longer installs a custom texture. It sets the
  OS pointer visible in menus and hidden in free roam.
- `scripts/hud.gd`: removed the second 64x64 glove node, its variable and its per-frame
  mouse-follow block.
- `scripts/camera_rig.gd`: follow height is now **1.35 m**. `reset()` and `_apply_camera()`
  force the camera child to local position `(0, 0, distance)`, zero rotation and the style
  FOV. New `cutscene_begin()` / `cutscene_end()` force overview off, clear the blend, return
  the camera current and reset the complete third-person rig.
- `scripts/autoload/cutscene_director.gd`: `begin()` calls `cutscene_begin()`, `end()` calls
  `cutscene_end()`, and a shot-generation counter invalidates any still-running `glide()`
  coroutine. This also protects Chapter 2 and 3 shots without editing their content.
- `scripts/ui/minimap.gd`: indoors, no village waypoint or player triangle is drawn; the panel
  prints "Indoor".
- `scripts/ui/game_hud.gd`: indoors, the compass prints "Indoor task" instead of a village
  bearing and distance.
- `scripts/autoload/quest_manager.gd`: the floating sphere and blob shadow were replaced by a
  flat, low-emission `TorusMesh` ground ring. It hides indoors, while `CutsceneDirector` is
  active, and within 5 m of the player. No bob and no vertical float.

### Chapter 1

- `scripts/chapters/chapter1_director.gd`: awaited all `glide()` calls and `_frame_prop()`;
  moved classroom NPC spawning into beat 1.3; made the box objective wait for an interaction;
  made the sleep objective wait at the bed; updates the pack objective for each item and ends
  at the bag; split the final errand into "Pack the laptop" at the bag, "Use the classroom
  door" at the interior exit, then "Walk out of the school gate" at the gate. The school
  approach in beats 1.7 and 1.8 is now gate -> classroom door -> seat, so the objective never
  points at an interior seat while the player is at home.
- `scripts/village_layout.gd`: added `Spot_Bed` at `(2.75, 0.55, -2.25)` in `indah_home`.
- `scripts/minigames/ch1_hdd_physics_demo.gd`: replaced the written report with a four-scene
  animated cutaway that advances every 7 seconds: spinning platter and domains, write-head
  field flip, induced-voltage waveform and decoded bits, then a jammed arm/clicking drive
  beside an SSD. Captions only; no step buttons, no test drive, no quiz gate; Continue is
  always available and "Watch again" replays the animation. `_autoplay()` still sets
  `ch1_hdd_understood` for the Chapter 1 test.

### Test hooks

- `scripts/tests/qa_checks.gd`: four checks added: camera reset clears cutscene tilt, follow
  height keeps feet in frame, overview exits on cutscene, and the quest beacon ring is hidden
  indoors. Total is now 28 checks.
- `scripts/tests/shot_probe.gd`: added `hdd` and `classroom` screenshot probes.

---

## 3. Verification

### Headless gates

| Command | Result |
| --- | --- |
| `--headless --path . --quit` | exit 0, `LAYOUT OK` |
| `--headless --path . --quit-after 120 -- --layout-check` | exit 0, `LAYOUT OK` |
| `--headless --path . scenes/debug/prop_gallery.tscn -- --validate` | exit 0, `GALLERY OK (82 entries, 0 failures)` |
| `--headless --path . -- --qa-check` | exit 0, `QA CHECKS 28`, `QA PASS` |
| `--headless --path . -- --ch1-test` | exit 0, `CH1TEST PASS` at 13.8 s; 5 flags, 4 items |
| `--headless --path . -- --ch2-test` | exit 0, `CH2TEST PASS` at 11.2 s; 10 flags |
| `--headless --path . -- --ch3-test` | exit 0, `CH3TEST PASS` at 10.0 s; 12 flags |
| `--headless --path . -- --full-chain` | exit 0, `FULLTEST PASS`; chapters 1/2/3 at 14.8 / 25.0 / 33.0 s |

Chapter 1 transcript lines after the fix:

    CH1 BEAT 1.3
    CH1 BEAT 1.4
    CH1 BEAT 1.5
    CH1 BEAT 1.6
    CH1 HDD CUTSCENE
    CH1 BEAT 1.7
    CH1 EXAM CORRECT 3
    CH1 BEAT 1.8
    CH1 DONE
    CH1TEST CHAPTER FINISHED 1 at 13.8 s
    CH1TEST FLAG ch1_spatial_note = true
    CH1TEST FLAG ch1_power_mode = true
    CH1TEST FLAG ch1_hdd_understood = true
    CH1TEST FLAG ch1_cell_understood = true
    CH1TEST FLAG chapter_1_complete = true
    CH1TEST INVENTORY 4
    CH1TEST PASS

QA camera and marker lines:

    QA OK CAMERA reset clears cutscene tilt rot=(0.0, 0.0, 0.0) z=6.10
    QA OK CAMERA keeps feet in frame follow_height=1.35
    QA OK CAMERA overview exits on cutscene overview=false
    QA OK QUEST beacon hidden indoors ring=true

### Visual checks

Windowed 1440x810 renders, saved in `screenshots/qa/`:

| Shot | Result |
| --- | --- |
| `world` | full player visible head to feet; 265 draw calls |
| `classroom` | full player visible at the back-row desk; 287 draw calls |
| `hdd` | four-part HDD cutaway card, first scene readable; 371 draw calls on the QA APU |

The HDD screenshot was checked after the legend fix; the title, legend, platter, arm and
caption no longer overlap.

---

## 4. Caveats and untouched content

- Chapter 2 and Chapter 3 scripts and dialogue were not edited. Their playthrough tests pass.
  The shared camera generation guard also prevents a stale Chapter 2/3 `glide()` from moving
  the camera after its cutscene ends.
- `--full-chain` exits 0 and prints `FULLTEST PASS`. One run then printed
  `WARNING: 2 ObjectDB instances were leaked at exit` and
  `ERROR: 1 resources still in use at exit`; a verbose rerun printed neither. The warning
  appears after the PASS line, is intermittent engine shutdown noise and does not change
  the exit code.
- `--import` exits 0 and registers all global classes; its editor shutdown prints one
  `Condition "!thread.is_started()"` message from the GDScript language server. No project
  script parse error appears.
- The QA HDD overlay draws 371 calls against the 350 style budget, but the accepted limit is
  not enforced by a test. Gameplay screenshots stay below it (world 265, classroom 287).
