# REPORT — TASK 2: Boot Flow, Core Systems & Chapter 1

Phase 2 of RUANG 10, per `[ReadTheseFirst]/02_PHASE2_SYSTEMS_AND_CHAPTER1_FULL.md`.
Scope: replace the standalone map with a real game flow (boot card, menu, settings,
pause, save slot, HUD), add the seven autoload systems and the dialogue, quest, audio,
cutscene and camera plumbing the chapters need, then build Chapter 1 beats 1.1-1.8 on
top of them. Every requirement in the phase document was implemented; one sub-item was
implemented differently on purpose (section 9.1) and one was added because the phase
document asked for it but Phase 1 had not shipped it (the minimap).

---

## 1. Starting point

After Task 1 the repository held a complete village and nothing else. `project.godot` had
no `[autoload]` section at all, the main scene was `scenes/main.tscn`, and that scene
carried its own `HUD` child built by `village_builder.gd`. There was no way to start a
game, no way to talk to anyone, no chapter code, no save file and no second scene to
load. Phase 1's passthrough contract (`--layout-check`, `--view=`, `--shot=`,
`--menu-test`) had to keep working byte for byte, because the staging renderer and the
layout validator still drive the project through it.

---

## 2. Bugs found and fixed

### 2.1 The origin physics trap

**Symptom.** Walking into any interior felt like hitting an invisible wall a step inside
the doorway, and the player could be pushed upward and stuck.

**Cause.** `village_builder.gd` staged interiors by adding the room at the world origin and
hiding the village with `_world.visible = false`. Hiding a node does not remove its
colliders, so the school yard, the warehouse, the recycling yard and every house kept
their layer-1 static bodies at `(0, 0, 0)` while the room sat on top of them.

**Fix.** The village is parked at `Vector3(0, -600, 0)` while a room is staged and moved
back on exit, and every inactive interior is parked the same way, so exactly one subtree
occupies the origin at any moment. `village_builder.gd` gained `PARKED_STAGE_OFFSET`,
`_stage_interior()`, `_restore_exterior()` and guards around every room handle.

### 2.2 The same fix, second attempt: detaching leaked 3009 instances

**Symptom.** `-- --ch1-test` printed 3009 `Leaked instance dependency` lines,
`8639 ObjectDB instances leaked` and a pile of RID warnings on exit.

**Cause.** My first version of the fix called `remove_child()` on the village and on every
inactive room. A detached subtree is not owned by the tree any more, so when the scene was
unloaded on the way back to the menu nothing freed it.

**Fix.** Parking replaced detaching: subtrees stay in the tree, off stage at `y = -600`.
Stderr for the same run went from 6031 lines to 0.

### 2.3 Five `previously freed` errors per room switch

**Symptom.** Every door transition printed
`SCRIPT ERROR: Invalid assignment of property or key 'visible' ... previously freed`
at `village_builder.gd:1040`.

**Cause.** `SceneFlow.register_root()` frees the legacy `HUD` that `main.tscn` still ships,
but `village_builder.gd` kept a `_hud` pointer and wrote `_hud.visible` in four places.

**Fix.** All four writes go through `_set_hud_visible(value)`, which checks
`is_instance_valid(_hud)` first.

### 2.4 String formatting crash in the laptop inspector

**Symptom.** `ERROR: String formatting error: unsupported format character` whenever the
power-saving step was applied.

**Cause.** `_apply_mode()` built `"55% performance" % minutes`; the literal `%` was read as
a format specifier.

**Fix.** The panel now says `"55 percent performance"`; the percentage row uses `%d%%`.

### 2.5 The chemistry flag never latched under automation

**Symptom.** `-- --ch1-test` reached beat 1.6 but stopped before beat 1.7, waiting for
`ch1_cell_understood` forever.

**Cause.** The flag was set by the voltaic-cell panel's Continue button. In test mode the
panel self-drives and closes without a press, so the flag never existed.

**Fix.** `chapter1_director.gd` sets `ch1_cell_understood` after the mini-game returns, which
is also the correct behaviour for a human player who can only leave the panel that way.

### 2.6 The "silent crash": my own harness quit on frame one

**Symptom.** `-- --ch1-test` shut down with exit code 1 immediately after `LAYOUT OK` and
printed nothing else. It looked like an engine crash caused by changing scenes from an
autoload.

**Cause.** In `ch1_playthrough.gd` the timeout branch read

```gdscript
if _elapsed > 300.0:
	_finish(1)
```

and the generator had emitted `_finish(1)` at the `if` indentation, so it ran on the first
`_process` frame. Exit code 1 with a clean engine shutdown was exactly what that does.

**Fix.** Re-indented the call. Everything else blamed before that (deferred scene changes,
tweens, `queue_free` ordering) was a red herring: `change_scene_to_file` from `SceneFlow`
was always fine.

### 2.7 The menu harness left two objects and one resource behind

**Symptom.** `-- --menu-flow` ended with `2 ObjectDB instances were leaked` and
`1 resources still in use at exit`.

**Cause.** The harness quit while `SceneFlow.runner` and `SceneFlow.hud` were still alive.
After the looping cues were fixed the music player also held a stream reference at quit,
because a looping stream never ends on its own.

**Fix.** The harness frees the runner, the HUD and the current scene, calls
`AudioManager.stop_all()` and waits three frames before `quit`. Both harnesses now exit
with empty stderr.

### 2.8 Every looping cue shipped with `loop_mode = 0`

**Symptom.** Village music and ambience played once and stopped.

**Cause.** All 38 `.wav` cues shipped with `edit/loop_mode=0`. The import
metadata is what a fresh `load()` of the resource carries, so any code path that loaded a
cue without going through `AudioManager.stream()` got a one-shot.

**Fix.** The 13 cues in `AudioManager.LOOPING` now carry `edit/loop_mode=1`
(`music_village`, `music_school`, `music_hope`, `music_worry`, `music_ending`,
`amb_village_day`, `amb_school_yard`, `amb_classroom`, `amb_corridor`, `amb_shed`,
`amb_warehouse`, `sfx_conveyor_loop`, `sfx_typing_loop`). `AudioManager.stream()` still
forces `LOOP_FORWARD` plus a real `loop_end` at runtime as a second line of defence, and
`scenes/debug/audio_loop_check.tscn` prints the mode and sample range of all 13 cues.

### 2.9 The developer jump was unreachable

**Symptom.** `pause_menu.gd` built its chapter buttons behind `if GameState.dev_mode`, and
nothing in the project ever set `dev_mode`. The feature could not be used.

**Fix.** `GameState._ready()` reads the user arguments and sets `dev_mode` for `-- --dev`.
The pause card now shows a chapter picker, a beat picker filled from
`GameState.BEAT_LABELS` and a Jump button, so a tester can drop on any of the eight
Chapter 1 beats (or any beat later chapters register). Without `--dev` the row does not
exist, which `-- --menu-flow` proves by reporting `MENUTEST DEV_BEATS 0`.

### 2.10 Duplicate scene UID

**Symptom.** `--import` warned
`UID duplicate detected between res://scenes/player.tscn and res://scenes/legacy/player_wizard.tscn`.

**Cause.** The legacy wizard scene restored in Task 1 was a copy of `player.tscn` and kept
its `uid://bqk3player01` header.

**Fix.** The legacy scene now carries `uid://bqk3witcher01`. Import is silent again.

### 2.11 Two missing face textures

**Symptom.** `GameState`-driven dialogue requested `face_indah_hopeful.png` and
`face_teen_smile.png`, which the asset set never generated.

**Fix.** The Chapter 1 table uses `face_indah_determined.png` and `face_happy.png`, both of
which exist and read correctly at portrait size.

---

## 3. Systems delivered

### 3.1 Autoloads (`project.godot`)

| Order | Autoload | File | Lines | Owns |
| --- | --- | --- | --- | --- |
| 1 | `GameState` | `scripts/autoload/game_state.gd` | 116 | chapter, beat, flags, backpack, `dev_mode`, `test_mode`, `playing` |
| 2 | `AudioManager` | `scripts/autoload/audio_manager.gd` | 122 | Master/Music/Ambience/SFX buses, music and ambience players, 8-voice SFX pool, forced loops |
| 3 | `SaveManager` | `scripts/autoload/save_manager.gd` | 107 | settings (four volumes, text speed, window mode) and the single autosave slot in `user://` |
| 4 | `DialogueManager` | `scripts/autoload/dialogue_manager.gd` | 294 | speaker, text, face card, typewriter, choices, `is_blocking()`, autoplay for tests |
| 5 | `QuestManager` | `scripts/autoload/quest_manager.gd` | 76 | one objective (title, step, waypoint, label) plus the floating beacon |
| 6 | `SceneFlow` | `scripts/autoload/scene_flow.gd` | 400 | boot, menu, save, pause, fades, title cards, door transitions, chapter launch |
| 7 | `CutsceneDirector` | `scripts/autoload/cutscene_director.gd` | 117 | camera glide, freeze, `controls_enabled`, letterbox |

### 3.2 Chapter seam

`scripts/chapters/chapter_runner.gd` (33 lines) is the only place that knows how a
director is started: it looks the script up in `GameState.CHAPTER_SCRIPTS`, adds it to
`SceneFlow` and calls `start(chapter, beat)`. Directors live on `SceneFlow`, not on the
scene, so a village-to-interior swap never restarts a beat. Chapter 3 and 4 therefore need
no change to any core file.

### 3.3 Boot flow

`scenes/boot/boot_intro.tscn` -> `scripts/boot/boot_intro.gd` (93 lines):

| Condition | Behaviour |
| --- | --- |
| `--ch1-test` (any suffix) | spawns `scripts/tests/ch1_playthrough.gd` on `SceneFlow` and starts the test |
| `--menu-flow` or `--continue-test` | spawns `scripts/tests/menu_playthrough.gd` and opens the real menu |
| headless, `--quit`, or any Phase 1 passthrough prefix | changes straight to `res://scenes/main.tscn` (contract unchanged) |
| anything else | plays the cream `RUANG 10` / `presents` card for 2.6 s, then `main_menu.tscn` |

`scenes/boot/main_menu.tscn` -> `scripts/boot/main_menu.gd` (87 lines): a live village
backdrop with the card at `(64, 96)`, `Continue` (disabled when no save exists, tooltip
shows the save summary), `New Game`, `Settings`, `Quit`; the first usable button takes
focus so the keyboard and the gamepad both work without a mouse.

### 3.4 UI

| Scene | Script | Contents |
| --- | --- | --- |
| `scenes/ui/game_hud.tscn` | `scripts/ui/game_hud.gd` (216) | chapter pill, objective tracker with compass, backpack chips, prompt pill, toast, minimap, Esc hint |
| `scenes/ui/pause_menu.tscn` | `scripts/ui/pause_menu.gd` (106) | Resume, Settings, Back to Main Menu, Quit Game, `--dev` chapter and beat jump |
| `scenes/ui/settings_menu.tscn` | `scripts/ui/settings_menu.gd` (83) | Master/Music/Ambience/SFX sliders applied live, text speed cycle, window mode cycle, Back |

`scripts/ui/cream_ui.gd` (151 lines) is the single palette source:
`#FBF4E4` / `#FFFDF3` cards, `#5B4636` ink, `#E7D9BE` borders, `cursor_glove.png`, one
button, card, label, slider row, icon and backdrop helper each.

`scripts/ui/minimap.gd` (73 lines) draws the six village zones straight out of
`VillageLayout.ZONES` into a 176 px cream plate, with the player's heading as a brown
triangle, the active quest waypoint as a green ring and the zone name under the map.

---

## 4. Chapter 1 content

| Beat | Scene | What the player does | Flag or item |
| --- | --- | --- | --- |
| 1.1 | Indah's home interior | Two opening narration cards | - |
| 1.2 | Jalan Melati | Walk to school; neighbour and Pak Umar greet her | - |
| 1.3 | Classroom X-4 | Read `Prop_WallMap` (Geography), Bu Ratna announces the digital exam, Dimas taunts | `ch1_spatial_note` |
| 1.4 | Indah's home interior | Ask Ibu Sri and Pak Darto; they promise to find a laptop | `notebook`, `pencil_case` |
| 1.5 | Home terrace | The unmarked box arrives and is opened | `laptop`, `bag` |
| 1.6 | Home interior | Laptop inspection: SSD vs HDD, storage maths, battery derivative, `Prop_HDD_Exploded` cutscene, lithium-ion voltaic cell | `ch1_power_mode`, `ch1_hdd_understood`, `ch1_cell_understood` |
| 1.7 | Classroom X-4 | Exam day; Wi-Fi drop events interrupt three questions, the small laptop keeps going | - |
| 1.8 | Classroom X-4 | Results: highest score in X-4, `FIN - CHAPTER 1`, moral card, return to menu | `chapter_1_complete` |

Mini-games (`scripts/minigames/`): `ch1_geography_map.gd` (122, label five regions of a
wall map), `ch1_laptop_inspector.gd` (160, three-step inspection with a storage table and a
derivative for battery drain), `ch1_hdd_physics_demo.gd` (135, spinning platter vs solid
state, ending in the exploded-HDD cutscene), `ch1_battery_chem_demo.gd` (51, lithium-ion
voltaic cell), `ch1_exam.gd` (114, ten questions with Wi-Fi interruptions),
`moral_card.gd` (18). All derive from `minigame_base.gd` (77), which owns the cream panel,
the keyboard map and the `test_mode` self-drive that the automated playthrough uses.

---

## 5. Files

### 5.1 Created

| File | Lines | Purpose |
| --- | --- | --- |
| `scripts/autoload/game_state.gd` | 116 | progress, flags, inventory |
| `scripts/autoload/audio_manager.gd` | 122 | buses, music, ambience, SFX, forced loops |
| `scripts/autoload/save_manager.gd` | 107 | settings and the save slot |
| `scripts/autoload/dialogue_manager.gd` | 294 | dialogue panel and choices |
| `scripts/autoload/quest_manager.gd` | 76 | objective tracker data and beacon |
| `scripts/autoload/scene_flow.gd` | 400 | flow, fades, doors, pause, chapter launch |
| `scripts/autoload/cutscene_director.gd` | 117 | camera glides and freezes |
| `scripts/ui/cream_ui.gd` | 151 | palette and widget helpers |
| `scripts/ui/game_hud.gd` | 216 | heads-up display |
| `scripts/ui/minimap.gd` | 73 | corner village map |
| `scripts/ui/pause_menu.gd` | 106 | pause card and dev jump |
| `scripts/ui/settings_menu.gd` | 83 | shared settings card |
| `scripts/boot/boot_intro.gd` | 93 | intro card and test routing |
| `scripts/boot/main_menu.gd` | 87 | main menu |
| `scripts/chapters/chapter_runner.gd` | 33 | director seam |
| `scripts/chapters/chapter1_director.gd` | 348 | beats 1.1-1.8 |
| `scripts/dialogue/chapter1_dialogue.gd` | 41 | every Chapter 1 line |
| `scripts/systems/interactable_door.gd` | 15 | door prompt and travel |
| `scripts/systems/interactable_prop.gd` | 28 | prop prompt and callback |
| `scripts/systems/npc_actor.gd` | 34 | character prompt and dialogue |
| `scripts/minigames/minigame_base.gd` | 88 | shared panel base |
| `scripts/minigames/ch1_geography_map.gd` | 132 | beat 1.3 puzzle |
| `scripts/minigames/ch1_laptop_inspector.gd` | 174 | beat 1.6 inspection |
| `scripts/minigames/ch1_hdd_physics_demo.gd` | 145 | beat 1.6 physics |
| `scripts/minigames/ch1_battery_chem_demo.gd` | 55 | beat 1.6 chemistry |
| `scripts/minigames/ch1_exam.gd` | 123 | beat 1.7 exam |
| `scripts/minigames/moral_card.gd` | 20 | end-of-chapter card |
| `scripts/tests/ch1_playthrough.gd` | 81 | automated Chapter 1 run |
| `scripts/tests/menu_playthrough.gd` | 125 | automated menu, pause and settings run |
| `scripts/debug/audio_loop_check.gd` | 23 | loop-mode proof |
| `scenes/boot/boot_intro.tscn` | 10 | intro scene |
| `scenes/boot/main_menu.tscn` | 6 | menu scene |
| `scenes/ui/game_hud.tscn` | 7 | HUD scene |
| `scenes/ui/pause_menu.tscn` | 8 | pause scene |
| `scenes/ui/settings_menu.tscn` | 10 | settings scene |
| `scenes/debug/audio_loop_check.tscn` | 6 | loop check scene |

### 5.2 Modified

| File | Change |
| --- | --- |
| `project.godot` | `run/main_scene` is now `res://scenes/boot/boot_intro.tscn`; seven autoloads registered |
| `scripts/village_builder.gd` | interior parking, exterior restore, guarded HUD visibility, door wiring, gameplay handshake |
| `scripts/interior_room.gd`, `scripts/village_kit.gd`, `scripts/village_layout.gd` | interaction anchors and spawn lookups used by `SceneFlow` |
| `scripts/player.gd`, `scenes/player.tscn` | `controls_enabled`, `dialogue_open` and `debug_freeze` gates |
| `scripts/debug/prop_gallery.gd` | unchanged contract, still `GALLERY OK` |
| `audio/*.wav.import` (13 files) | `edit/loop_mode=1` on every looping cue |
| `scenes/legacy/player_wizard.tscn` | own UID so it no longer collides with `player.tscn` |

---

## 6. Verification

Every command below was run from the project root with the console build of Godot
4.7.2. `err=` is the number of stderr lines the run produced.

```text
& $G --headless --path . --import
  IMPORT exit=0 err=0

& $G --headless --path . --quit
  gate1 exit=0 err=0 line=LAYOUT OK

& $G --headless --path . --quit-after 120 -- --layout-check
  gate2 exit=0 err=0 line=LAYOUT OK

& $G --headless --path . scenes/debug/prop_gallery.tscn -- --validate
  gate3 exit=0 err=0 line=GALLERY OK  (82 entries, 0 failures)

& $G --headless --path . scenes/debug/audio_loop_check.tscn
  AUDIO exit=0 err=0
  AUDIO music_village loop_mode=1 loop_begin=0 loop_end=534880
  AUDIO music_school loop_mode=1 loop_begin=0 loop_end=490264
  AUDIO music_hope loop_mode=1 loop_begin=0 loop_end=490264
  AUDIO music_worry loop_mode=1 loop_begin=0 loop_end=445648
  AUDIO music_ending loop_mode=1 loop_begin=0 loop_end=579496
  AUDIO amb_village_day loop_mode=1 loop_begin=0 loop_end=489988
  AUDIO amb_school_yard loop_mode=1 loop_begin=0 loop_end=445372
  AUDIO amb_classroom loop_mode=1 loop_begin=0 loop_end=400756
  AUDIO amb_corridor loop_mode=1 loop_begin=0 loop_end=445372
  AUDIO amb_shed loop_mode=1 loop_begin=0 loop_end=489988
  AUDIO amb_warehouse loop_mode=1 loop_begin=0 loop_end=400756
  AUDIO sfx_conveyor_loop loop_mode=1 loop_begin=0 loop_end=44092
  AUDIO sfx_typing_loop loop_mode=1 loop_begin=0 loop_end=17496
  AUDIO LOOP OK

& $G --headless --path . -- --ch1-test
  gate4 exit=0 err=0 line=CH1TEST PASS

& $G --headless --path . -- --menu-flow
  gate5 exit=0 err=0 line=MENUTEST PASS
```

### 6.1 Chapter 1 playthrough transcript

```text
CH1TEST START
LAYOUT OK
CH1 BEAT 1.1
CH1TEST PLAYING beat=1.1
CH1 BEAT 1.2
CH1 BEAT 1.3
CH1 BEAT 1.4
CH1 BEAT 1.5
CH1 BEAT 1.6
CH1 BEAT 1.7
CH1 EXAM CORRECT 3
CH1 BEAT 1.8
CH1 DONE
SCENEFLOW CHAPTER FINISHED 1
CH1TEST CHAPTER FINISHED 1 at 12.2 s
LAYOUT OK
CH1TEST SCENE MainMenu
CH1TEST FLAG ch1_spatial_note = true
CH1TEST FLAG ch1_power_mode = true
CH1TEST FLAG ch1_hdd_understood = true
CH1TEST FLAG ch1_cell_understood = true
CH1TEST FLAG chapter_1_complete = true
CH1TEST ITEM notebook = true
CH1TEST ITEM pencil_case = true
CH1TEST ITEM laptop = true
CH1TEST ITEM bag = true
CH1TEST INVENTORY 4
CH1TEST LAST_BEAT 1.8
CH1TEST PASS
```

The run starts at the boot scene, presses New Game on the real menu, plays all eight
beats, watches `SceneFlow` write the save, return to the main menu, reload the scene list
and only then asserts: 12.2 s of game time, five flags, four backpack items, beat 1.8,
scene `MainMenu`. A later identical run reported 12.3 s; the number moves by a few tenths
between runs and machines.

### 6.2 Menu, pause and settings transcript

```text
MENUTEST FOUND New Game
LAYOUT OK
MENUTEST STARTED chapter=1 beat=1.1
CH1 BEAT 1.1
MENUTEST PAUSED true
MENUTEST DEV_BEATS 0
MENUTEST SETTINGS normal -> fast
MENUTEST SETTINGS_CLOSED true
MENUTEST MINIMAP true
MENUTEST RESUMED true
MENUTEST HUD true
MENUTEST PLAYER true
MENUTEST PASS
```

The settings line is a real round trip: the harness presses Settings, reads the text-speed
button, presses it, sees `SaveManager.settings["text_speed"]` change from `normal` to
`fast`, restores the old value so repeated runs stay deterministic, presses Back and
confirms the card is gone. With `-- --dev --menu-flow` the same run reports
`MENUTEST DEV_BEATS 8` instead of `0`, which proves the developer jump builds, lists every
Chapter 1 beat and stays hidden in a normal build.

### 6.3 Save and continue

```text
& $G --headless --path . -- --ch1-test      # writes the save, then
& $G --headless --path . -- --continue-test
  MENUTEST FOUND Continue
  MENUTEST STARTED chapter=1 beat=1.8
  MENUTEST RESTORED true
  MENUTEST PAUSED true ... MENUTEST PASS
  exit=0 err=0
```

### 6.4 Parse check

Every Task 2 script was compiled on its own with `--check-only --script`. The only output
is the known false positive (`Identifier not found: GameState` and friends: the autoloads
do not exist in a single-script check), and there are no parse errors:

```text
parse_errors scripts/tests/ch1_playthrough.gd = 0
parse_errors scripts/tests/menu_playthrough.gd = 0
parse_errors scripts/boot/boot_intro.gd = 0
parse_errors scripts/autoload/game_state.gd = 0
parse_errors scripts/autoload/scene_flow.gd = 0
parse_errors scripts/chapters/chapter1_director.gd = 0
parse_errors scripts/ui/pause_menu.gd = 0
parse_errors scripts/village_builder.gd = 0
parse_errors scripts/minigames/ch1_laptop_inspector.gd = 0
parse_errors scripts/minigames/ch1_battery_chem_demo.gd = 0
parse_errors scripts/minigames/ch1_hdd_physics_demo.gd = 0
parse_errors scripts/minigames/ch1_exam.gd = 0
parse_errors scripts/minigames/ch1_geography_map.gd = 0
parse_errors scripts/minigames/moral_card.gd = 0
parse_errors scripts/minigames/minigame_base.gd = 0
parse_errors scripts/dialogue/chapter1_dialogue.gd = 0
```

### 6.5 Staging views

`tools/render_staging_views.ps1` re-rendered all 21 views into `screenshots/` after the
parking change, with `RENDER DONE failures=0`. The staging views run without the HUD
(`SceneFlow.wants_gameplay` stays false for every `--view=` run), so the map screenshots
are unchanged by the interface work.

---

## 7. Requirement confirmation

| Requirement (phase document) | Status | Evidence |
| --- | --- | --- |
| Fix the hidden-interior physics trap at the origin | done | parking at `y = -600`, `--layout-check` and every door transition in `--ch1-test` |
| Force `LOOP_FORWARD` on looping cues | done | 13 import files at `loop_mode=1`, `AUDIO LOOP OK` |
| Autoloads `AudioManager`, `GameState`, `SceneFlow`, `DialogueManager`, `QuestManager`, `CutsceneDirector` | done, plus `SaveManager` | `project.godot` lines 20-26 |
| Boot intro card | done | `boot_intro.gd`, cream `RUANG 10` / `presents` |
| Main menu | done | `main_menu.gd`, `MENUTEST FOUND New Game` |
| Settings | done | four mixers, text speed, window mode; `MENUTEST SETTINGS normal -> fast` |
| Save and load | done | `MENUTEST RESTORED true` at beat 1.8 |
| Pause menu | done | `MENUTEST PAUSED true` / `MENUTEST RESUMED true` |
| Developer chapter and beat jump | done | `-- --dev` shows 8 beats; hidden without it |
| `CreamUI` | done | `scripts/ui/cream_ui.gd`, every panel uses it |
| Shared HUD (dialogue panel, prompt pill, minimap, backpack chip) | done | `game_hud.gd`; `MENUTEST HUD true`, `MENUTEST MINIMAP true` |
| `SceneFlow` doors for every `Door_*` including the church pair | done | `_enter_village_doors()` binds all 18 ids in `VillageLayout.DOORS` (nine pairs) |
| `CutsceneDirector` + `NPCActor` + player integration | done | `controls_enabled`, `dialogue_open`, `debug_freeze` restored on every exit |
| `ChapterRunner` seam | done | `chapter_runner.gd` reads `GameState.CHAPTER_SCRIPTS` |
| Chapter 1 beats 1.1-1.8 with the listed mini-games | done | transcript in 6.1 |
| Diorama style, `1440x810`, cream palette, no neon or pixelation | held | palette from `CreamUI`, no new shaders, all text English |
| English only | done | `chapter1_dialogue.gd` is pure ASCII and English; the only Indonesian strings are the allowed proper nouns |

---

## 8. Notes for Task 3

1. Add `scripts/chapters/chapter2_director.gd` to `GameState.CHAPTER_SCRIPTS` and its beats
   to `GameState.BEAT_LABELS`; the pause card and the dev jump pick them up with no code
   change, and `SceneFlow._launch_director` will start Chapter 2 the moment
   `chapter_1_complete` finishes the chapter.
2. `GameState.test_mode` is the switch that makes dialogue and mini-games drive
   themselves. Copy `scripts/tests/ch1_playthrough.gd` into `ch2_playthrough.gd` and change
   the expected flags, items and last beat; the boot script already forwards any
   `--ch2-test` style argument if you add the branch next to the Chapter 1 one.
3. Interiors are built once at load and parked. Any Chapter 2 prop must be added either to
   its room scene or through `PropKit` inside the room builder; do not add world props at
   the origin from chapter code.
4. The church from Task 1 is fully usable: `Door_Village_to_Church`, `Spawn_Church_1` and
   `Spot_ChurchPew` are already in `VillageLayout`, so beat 2.4 can send Indah there without
   touching the map.

---

## 9. Deviations

### 9.1 Parking instead of removing the village

The phase document suggested removing `_world` from the tree while an interior is staged.
That does clear the origin, but it also orphans the subtree: the run leaked 3009 instances
and 8639 objects at exit (bug 2.2). Parking the subtree at `y = -600` gives the identical
gameplay guarantee with no leak, so the shipped implementation parks. The documented
outcome (no collider at the origin, village restored on exit) is met either way.

### 9.2 Dialogue panel lives in `DialogueManager`

The dialogue panel is owned by `DialogueManager` rather than being a child of the HUD
scene, so a cutscene can talk while the HUD is hidden and a test can drive dialogue without
a HUD existing. It uses the same `CreamUI` palette, the same layer stack and the same
typewriter timing as the HUD, and `GameHUD` reads `DialogueManager.is_blocking()` to hide
the prompt pill while a line is open.

