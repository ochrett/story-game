# RUANG 10 — Execution Plan & Living Checklist

Lead Godot 4.7 Full-Stack Developer working inside the `story-game` workspace.
This file is the single source of truth for what is done, what is in flight, and what
remains. Checkboxes flip from `[ ]` to `[x]` only after that item's verification gate
prints a clean result.

---

## 0. Ground Rules (apply to every task)

- **Strict sequence.** Task 1 -> verify -> report, then Task 2, 3, 4. A task is never
  started while the previous one has a failing gate.
- **English only.** All game text, UI, narration, dialogue, signs, code comments and
  reports are English. The only Indonesian strings allowed are these proper nouns and
  honorifics: `RUANG 10`, `Indah Pradipta`, `SMAN 1 Suka Maju`, `Desa Suka Maju`,
  `Jalan Melati`, `Jalan Daur Ulang`, `Warung Bu Tini`, `Ibu Sri`, `Pak Darto`,
  `Bu Ratna`, `Bu Sari`, `Pak Hendra`, `Pak Joko`, `Pak Sigit`, `Pak Umar`, `Dimas`,
  `Ayu`, `Rizki`, `Sinta`, `Ibu`, `Bu`, `Pak`, plus `SUKA MAJU CHURCH`.
- **Style lock.** Soft plush diorama: rounded low-poly forms, hand-painted textures,
  `1440x810` viewport with `2x MSAA` + FXAA, camera `40 deg FOV / -12 deg pitch / 6.1 m`,
  follow height `1.35 m`, blob shadows at `y >= 0.085`, `curve_strength` `0.0007` outdoors
  and `0.0` indoors or in overview, no directional shadows, no pure black, no neon, no
  pixelation, Cream UI (`#FBF4E4` / `#FFFDF3` / `#5B4636` / `#E7D9BE`). Menus use the
  system pointer; no custom cursor texture is drawn.
- **Docs stay live.** `README.md` is updated after every task; this file is updated as
  work lands; `docs/MAP_MANIFEST.md` and `docs/ASSET_MANIFEST.md` are the contracts later
  tasks read.
- **No invented content.** Anything not in `[ReadTheseFirst]/01..04` comes from the team
  additions listed in the master prompt (village church) only.

---

## 1. Architecture Contracts

### 1.1 Single source of truth
`scripts/village_layout.gd` (`class_name VillageLayout`) owns every world coordinate:
zone rectangles `ZONES`, building footprints `BUILDINGS`, room boxes `ROOMS`, door pairs
`DOORS`, anchor positions `SPOTS`, staging cameras `CAMS`, and the desk grid
(`DESK_COLUMNS`, `DESK_ROWS`, `DESK_TOP_Y`). Nothing else may hard-code a position that
exists in that file. Chapters derive their puzzle geometry from it at runtime.

### 1.2 Validator contract
`VillageLayout.validate_all()` returns a list of problems; `village_builder.gd` prints
`LAYOUT OK` or `LAYOUT FAILED (n)` under `--layout-check`. It enforces:

1. No two zone rectangles overlap.
2. Every `Building_*` footprint sits wholly inside exactly one zone.
3. Every `Spot_*` / `Anchor_*` / `Door_*` / `Spawn_*` is inside a zone, or inside an
   interior root, and never outside `+-96 / +-55`.
4. Every `Door_*` carries a `target_scene` that resolves plus a non-empty `target_spawn`.
5. Every building yaw is a multiple of 90 degrees.
6. Every `Prop_*` sits inside a zone, or inside its room box when it belongs to an
   interior. The street band is reserved for utility poles, footbridges, benches, signs
   and post boxes.

### 1.3 Collision layers
Layer 1 = solid world and props. Layer 2 = the open south wall of every cutaway
interior, which only stops the player so the camera boom passes through.

### 1.4 Autoload order (added in Task 2)
`AudioManager`, `GameState`, `SceneFlow`, `DialogueManager`, `QuestManager`,
`CutsceneDirector`, then the UI layer. Each autoload exposes a small documented API and
never reaches into another autoload's private state.

### 1.5 Performance budget
60 fps at `1440x810`, <= 350 draw calls and <= 250 k triangles per zone. Repeated
geometry (rice tufts, fences, desks, e-waste fragments) uses instancing.

---

## 2. File Ownership Map

| Area | Files |
| --- | --- |
| World layout data | `scripts/village_layout.gd` |
| World assembly | `scripts/village_builder.gd`, `scenes/main.tscn` |
| Kit / materials | `scripts/style.gd`, `scripts/village_kit.gd`, `scripts/props.gd` |
| Interiors | `scripts/interior_room.gd`, `scenes/world/interiors/*.tscn` |
| Props | `scenes/props/*.tscn`, `scripts/prop_extra.gd` |
| Characters | `scenes/characters/*.tscn`, `scripts/indah_visual.gd`, `scripts/villager.gd` |
| Player & camera | `scripts/player.gd`, `scripts/camera_rig.gd`, `scenes/player.tscn` |
| Systems | `scripts/autoload/*.gd` |
| UI | `scripts/ui/cream_ui.gd`, `scenes/ui/*.tscn` |
| Chapters | `scripts/chapters/*.gd`, `scripts/systems/npc_actor.gd` |
| Debug | `scenes/debug/prop_gallery.tscn`, `scripts/debug/prop_gallery.gd` |
| Docs | `README.md`, `docs/MAP_MANIFEST.md`, `docs/ASSET_MANIFEST.md`, this file |

---

## 3. Task 1 — World Map & Assets (debug + complete)

- [x] Read `01_WORLD_MAP_AND_ASSETS_UPDATED.md` end to end and audit the merge.
- [x] Generate `.godot/` with `--import` so `class_name` globals resolve (this was the
      cause of the `Identifier "Style" not declared` parse errors).
- [x] Fix `VillageLayout._scan()`: interior props are room-local, so they are now checked
      against `room_contains()` instead of the world zone table. 55 false failures gone.
- [x] Add the six prop scenes the builder requests but the repo never shipped:
      `prop_papaya_tree`, `prop_plastic_chair`, `prop_bicycle_rack`, `prop_bench`,
      `prop_potted_plant`, `prop_sign` (`scripts/prop_extra.gd` + one tiny `.tscn` each).
- [x] Fix `VillageKit.build_door_frame()`: the door panel sat 0.055 m *behind* the facade,
      so every village door was a hole. It now sits proud of the wall.
- [x] Teach `prop_gallery.gd` to validate procedural props on a live instance.
- [x] Add `Building_Church` (`SUKA MAJU CHURCH`) in zone `R7`, cream plaster, terracotta
      roof, cross-and-bell steeple, gravel approach, plus `scenes/world/interiors/church.tscn`
      with pews, altar, lectern, stained glass and the `Spot_ChurchPew` marker.
- [x] Wire `Door_Village_to_Church` / `Door_Church_to_Village` and `Spawn_Church_1` /
      `Spawn_Church_2` in `VillageLayout.DOORS` / `SPOTS`.
- [x] `--quit`: zero script errors, zero missing resources.
- [x] `--layout-check`: `LAYOUT OK`.
- [x] `prop_gallery.tscn -- --validate`: `GALLERY OK`.
- [x] Fix the last two non-English / off-palette offenders: `RUMAH INDAH` now reads
      `INDAH'S HOUSE`, window shutters use a pale wood grain instead of a near-black one, and the
      home roof tint was softened.
- [x] Polish the church interior after review: soft oak pews instead of noisy bark, calmer ceiling
      beams, and sconces rebuilt as plate, arm, cup, candle and flame.
- [x] Re-shoot the 19 staging views plus the two church views (21 files, none failed).
- [x] Update `docs/MAP_MANIFEST.md` and `docs/ASSET_MANIFEST.md` with the church.
- [x] Restore the missing legacy preview scene `scenes/legacy/island_preview.tscn`.
- [x] Update `README.md` and write `[ReadTheseFirst]/REPORT_TASK_1.md`.

### Task 1 gate

```powershell
godot --headless --path . --quit
godot --headless --path . --quit-after 120 -- --layout-check   # LAYOUT OK
godot --headless --path . scenes/debug/prop_gallery.tscn -- --validate   # GALLERY OK
```

---

## 4. Task 2 — Boot Flow, Core Systems & Chapter 1

Per `02_PHASE2_SYSTEMS_AND_CHAPTER1_FULL.md`.

- [x] Fix the hidden-interior physics trap. The staged room is the only subtree at the
      origin; the village and every other interior are parked at `y = -600` (detaching them
      leaked 3009 instances at scene unload, so parking replaced the removal the phase doc
      suggested). Same guarantee: no layer-1 collider is left at `(0, 0, 0)`.
- [x] Force `LOOP_FORWARD` on every looping `.wav` cue: 13 `.wav.import` files now carry
      `edit/loop_mode=1`, and `AudioManager.stream()` still forces a forward loop with a
      real `loop_end` at runtime. `scenes/debug/audio_loop_check.tscn` proves it.
- [x] `project.godot` autoloads: `GameState`, `AudioManager`, `SaveManager`,
      `DialogueManager`, `QuestManager`, `SceneFlow`, `CutsceneDirector`.
- [x] Boot intro card (`RUANG 10` / `presents`), main menu (Continue / New Game /
      Settings / Quit), settings card (four mixers, text speed, window mode), one
      autosave slot with a titled summary, pause menu, `--dev` chapter and beat jump,
      `CreamUI` (135 lines) and the shared `scenes/ui/game_hud.tscn`: chapter pill,
      objective tracker with compass, backpack chips, prompt pill, toasts, plus the
      `scripts/ui/minimap.gd` village map drawn from `VillageLayout.ZONES`.
- [x] `SceneFlow` door transitions for all 18 `Door_*` ids (nine pairs, classroom X-4 and church included),
      with a fade, a room sweep and a spawn lookup through `VillageLayout.SPOTS`.
- [x] `CutsceneDirector` + `NPCActor` + player integration: `controls_enabled`,
      `dialogue_open` and `debug_freeze` are restored on every exit path, including the
      `FIN - CHAPTER 1` card and the return to the menu.
- [x] `ChapterRunner` seam: `scripts/chapters/chapter_runner.gd` resolves the director
      from `GameState.CHAPTER_SCRIPTS`, so Phase 3 and 4 only add a file and a beat table.
- [x] Chapter 1 beats 1.1-1.8: opening narration, walk to school, Geography wall map and
      the laptop announcement, the parents promise, the unmarked box, laptop inspection
      (SSD vs HDD, storage maths, battery derivative), `Prop_HDD_Exploded` cutscene,
      lithium-ion voltaic cell, exam day with Wi-Fi drops, top-score reveal,
      `FIN - CHAPTER 1` and the moral card.
- [x] Automated runs: `-- --ch1-test` (boot, menu, all eight beats, back to the menu),
      `-- --menu-flow` (menu, New Game, pause, settings, resume), `-- --continue-test`
      (Continue restores the chapter, beat and flag count stored in the save slot) and
      `-- --dev --menu-flow`.
- [x] Update `README.md`, this file, and write `REPORT_TASK_2.md`.

### Task 2 gate

```powershell
$G = 'C:\Users\Matthew\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'

& $G --headless --path . --import                              # class cache refresh
& $G --headless --path . --quit                                # LAYOUT OK
& $G --headless --path . --quit-after 120 -- --layout-check    # LAYOUT OK
& $G --headless --path . scenes/debug/prop_gallery.tscn -- --validate  # GALLERY OK
& $G --headless --path . scenes/debug/audio_loop_check.tscn    # AUDIO LOOP OK
& $G --headless --path . -- --ch1-test                         # CH1TEST PASS
& $G --headless --path . -- --menu-flow                        # MENUTEST PASS
& $G --headless --path . -- --dev --menu-flow                  # MENUTEST PASS, 8 beats
& $G --headless --path . -- --continue-test                    # MENUTEST RESTORED true
```

---

## 5. Task 3 — Chapter 2 ("Words That Spread")

Per `03_PHASE3_CHAPTER2_FULL.md`, **with the master prompt's church override**: beat 2.4
uses `Building_Church` / `church.tscn` / `Spot_ChurchPew` instead of the documented
"no church" fallback.

- [x] Beat 2.1 opening conflict cutscene in classroom X-4.
- [x] Beat 2.2 whispering corridor + class group-chat bullying UI.
- [x] Beat 2.3 `ch2_biology_coordination_viz.gd` stress-response visualisation.
- [x] Beat 2.4 church retreat -> `2 Hours Later...` -> `SKY_DUSK` -> Pak Hendra's
      notification, launching the trigonometry puzzle with real `VillageLayout`
      coordinates from `Building_Church` to `Building_IndahHome`.
- [x] Beat 2.5 `ch2_trig_map_puzzle.gd` (Law of Cosines / Sines, live coordinates).
- [x] Beat 2.6 Pascal's law simulation (`ch2_pascal_fluid_lab.gd`) computed from the
      real cylinder diameters, then the same panel re-run at the science lab on
      `Prop_FluidApparatus` (`PlungerA`, `PlungerB`, `Gauge/Needle`, `Float`).
- [x] Beat 2.7 harassment message + evidence screenshot saved as `icon_evidence.png`.
- [x] Beat 2.8 BK room report to Bu Sari.
- [x] Beat 2.9 staff-room mediation, English narrative text
      (`ch2_narrative_card.gd`: Orientation / Complication / Resolution), Dimas
      `face_teen_smug` -> `face_teen_sorry`.
- [x] Beat 2.10 `FIN - CHAPTER 2`, then the moral card.
- [x] Verify standalone Chapter 2 and the Chapter 1 -> 2 transition.
- [x] Update `README.md`, this file, and write `REPORT_TASK_3.md`.

### Task 3 gate

```powershell
$G = 'C:\Users\Matthew\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'

& $G --headless --path . --import                              # class cache refresh
& $G --headless --path . --quit-after 120 -- --layout-check    # LAYOUT OK
& $G --headless --path . scenes/debug/prop_gallery.tscn -- --validate  # GALLERY OK
& $G --headless --path . scenes/debug/audio_loop_check.tscn    # AUDIO LOOP OK
& $G --headless --path . -- --ch1-test                         # CH1TEST PASS, 5 flags + 4 items
& $G --headless --path . -- --ch2-test                         # CH2TEST PASS, 10 flags
& $G --headless --path . -- --menu-flow                        # MENUTEST PASS
& $G --headless --path . -- --continue-test                    # MENUTEST RESTORED true
& $G --headless --path . -- --dev --menu-flow                  # MENUTEST PASS, 8 + 10 beats
```

The single-chapter harnesses set `SceneFlow.auto_chain = false`, so each one can assert
its own final state without starting the next chapter. The chapter hand-off itself is
proved by `--full-chain`: one New Game run prints `FULLTEST CHAPTER 1`, `2` and `3`,
`CH3 CREDITS SHOWN`, `SCENEFLOW ENDING DONE` and `FULLTEST SCENE MainMenu`.

---

## 6. Task 4 — Chapter 3 ("What We Throw Away") & Full-Game QA

Per `04_PHASE4_CHAPTER3_AND_POLISH_FULL.md`.

- [x] Beat 3.1 `ch3_glbb_bike_sim.gd`: a one-button ride timing demo. Cruise at 10 m/s,
      brake after 28 m, stopping distance 20 m, no fail state; Skip demo and Finish stay available.
- [x] Beat 3.2 swollen battery + TV forest-fire alert.
- [x] Beat 3.3 porch pickup with a 10-minute timer and `ch3_chemistry_bonding.gd`
      (three-question Household Chemistry multiple-choice quiz; Task 8 simplified the earlier
      periodic-table/valence/Lewis desk game).
- [x] Beat 3.4 second cycling run plus the post-office quadratic 4-digit puzzle on the
      10 m2 `Prop_SortingTub`.
- [x] Beat 3.5 collect the old laptop, third cycling run to the recycling centre.
- [x] Beat 3.6 conveyor GLB/GLBB sorting of 20 items into `BinHazard` / `BinSafe`, fungi
      bioleaching (*Rhizopus* vs *Aspergillus niger*, `Prop_WallClock` time-lapse) and
      `Prop_RebuiltCase` assembly.
- [x] Beat 3.7 `ch3_informatics_recovery.gd`: POST/UEFI, BSOD, six number-system
      challenges, binary arithmetic, IPO drag-and-drop auto-logged on `Prop_Notebook_Open`,
      reboot and sticky-note password.
- [x] Beat 3.8 Monday return, warehouse/scrap-yard rescue, school zoom-out finale.
- [x] Beat 3.9 moral quote, `CREDITS.md`-driven credits, return to the main menu.
- [x] Chapter Select is available from the first launch; the completion seal is still recorded.
- [x] Full QA: Boot -> Ch1 -> Ch2 -> Ch3 -> Credits -> Menu, save/load, dev jump, zero
      errors, zero missing resources, zero softlocks, `LAYOUT OK`, `GALLERY OK`, 100% English.
- [x] Update `README.md`, this file, write `REPORT_TASK_4.md`, and summarise the build.

### Task 4 gate

```powershell
& $G --headless --path . -- --ch3-test        # CH3TEST PASS, 12 flags, unlock true at 7.3 s
& $G --headless --path . -- --full-chain      # FULLTEST PASS, 1 -> 2 -> 3 -> credits -> menu
& $G --headless --path . -- --qa-check        # QA CHECKS 30, QA PASS
```

Screen spot check (windowed, one shot per run; `saved=0` is `Error.OK`):

```powershell
& $G --resolution 1440x810 --audio-driver Dummy --path . --quit-after 230 \
    -- --qa-shot=glbb
```

Shots: `glbb`, `chem`, `quad`, `conveyor`, `fungi`, `informatics`, `credits`, `world`,
written to `screenshots/qa/<name>.png`. Highest draw count 343 against the 350 budget;
11-16 fps on the QA machine's AMD Radeon R3 APU.

---

## 6.1 Chapter 1 playtest pass

- [x] Removed both custom glove cursors; menus show the system pointer and free roam hides it.
- [x] Camera follow height **1.35 m**; default view keeps the player's feet visible.
- [x] Cutscene hand-off zeroes the `Camera3D` local rotation and position, and cancels Tab
      overview. Stale `glide()` coroutines are generation-guarded so they cannot move the
      camera after `CutsceneDirector.end()`.
- [x] Chapter 1 awaited every camera glide, added `Spot_Bed`, and split the final errand into
      pack -> classroom door -> school gate so the objective text matches the waypoint.
- [x] The return to school is staged as gate -> classroom door -> seat, and classroom exits
      use `Door_ClassroomX4_to_Village`, not an outdoor coordinate.
- [x] Quest marker is a flat ground ring, hidden indoors, in cutscenes and within 5 m of the
      player; minimap and compass show an indoor task instead of village-distance arrows.
- [x] `Ch1HddPhysicsDemo` is four auto-advancing animated scenes (platter, write head,
      induced pulses, stalled arm + SSD), with no step buttons, test drive or quiz gate.

Playtest gate: `--layout-check` `LAYOUT OK`; gallery `GALLERY OK (82 entries, 0 failures)`;
`--qa-check` `QA CHECKS 28` / `QA PASS`; `--ch1-test` `PASS` (5 flags, 4 items);
`--ch2-test` / `--ch3-test` `PASS`; `--full-chain` `FULLTEST PASS`.

---

## 6.2 Chapter 2 playtest pass

- [x] Chapter 2 opens inside Classroom X-4 at `Spawn_ClassroomX4_1`; the title card and
      classroom cutscene follow immediately, so the opening no longer depends on walking
      from the house to the school gate without a quest marker.
- [x] Sinta's classroom anchor moved to the east aisle at `(4.7, 0, -0.55)`. The four
      opening classmates now stand in open floor: Dimas west aisle `(-4.65, 0, 0.65)`,
      Rizki centre aisle `(0, 0, 2.15)`, and the classmate east back aisle
      `(4.7, 0, 3.45)`. None overlaps the desk grid or the corner wardrobe.
- [x] `CamShot_CorridorLength` moved to the east end at `(17.6, 2.05, 0.35)` looking
      west to `(8.5, 1.10, 0)`; Chapter 2 now awaits that glide. The shot starts at the
      east end of the corridor and looks back along it, instead of looking east from the
      west end.
- [x] `SceneFlow` hides the chapter title card after its fade. The invisible-but-visible
      card had retained GUI input over the first church quiz option, which made option 1
      hard to select and softlocked question 2. Quiz answers and answer order are unchanged.
- [x] Added two QA checks: the card is hidden before a title card and hidden again after
      it fades (30 checks total).

Playtest gate: `--layout-check` `LAYOUT OK`; `--quit` clean; `--qa-check` `QA CHECKS 30` /
`QA PASS`; `--ch1-test` `PASS` (5 flags, 4 items); `--ch2-test` `PASS` (10 flags, 1 item);
`--full-chain` `FULLTEST PASS` (chapters at 14.0 / 25.2 / 33.4 s).

## 6.3 Chapter 3 playtest pass

- [x] Beat 3.1 now stages `Prop_Bicycle` at the school rack after the village is active. The
      bicycle is visible before the player accepts "Take the bicycle"; it was previously only
      the rack.
- [x] `ch3_glbb_bike_sim.gd` is now a one-button timing demo instead of a four-slider physics
      worksheet. The bike cruises at 10 m/s, the brake unlocks at 28 m, stopping distance is
      20 m, the result is always `1`, and `Skip demo` / `Finish` cannot trap the player.
- [x] Pak Darto now has two dialogue lines, so the post-quiz prompt opens a conversation.
- [x] The unmarked home box is removed after it is opened; `ch1_box_opened` also stops
      `interior_room.gd` from respawning it on the next visit.
- [x] The Post Office counter and Pak Sigit moved out of the solid facade to an outdoor
      service counter under the right window at `x = 82.6`; the counter top is at `z = -2.20`
      and Pak Sigit stands at `(82.6, 0, -2.75)`. The doorway at `x = 79.3..80.7` stays clear,
      the duplicate static Pak Sigit was removed, the cutscene hides Indah, frames the readable
      sign and Pak Sigit's face, and Pak Sigit keeps an after-cutscene line.
- [x] Village NPCs have per-spot base yaws plus `NPCIdleLook`: a small random initial offset
      and glances every 2.4-5.8 s, paused while `CutsceneDirector` is active.
- [x] `_ride()` always teleports the player to the route end, even after a missed stop. Bikes
      are staged after `_goto_village()` returns, which avoids the parked-world `y = -600`
      offset.
- [x] `Spot_Conveyor` is at floor height `y = 0`, so the conveyor legs meet the shed floor.
- [x] The Manual Recovery quiz is six challenges (was sixteen); the notebook log still
      records each attempt and the IPO/boot sequence.
- [x] The Monday Morning title card now immediately sets "Go to school" with the school gate
      as its target, instead of leaving the old "Press the power button" objective.
- [x] The warehouse centre shelf is gone, the exit is centred, and a lit green `EXIT` sign
      sits above the door.
- [x] Chapter Select is built on every launch, not only after `has_completed_game()`.
      Task 8 adds a `Start Chapter N` button per chapter that calls
      `SceneFlow.begin_chapter(chapter, "")`, so a replay opens that chapter's first beat
      and its own opening location instead of dropping every chapter at the house.

Playtest gate: `--ch3-test` `CH3TEST PASS` (12 flags, 7 inventory items, last beat 3.9,
7.3 s); `--ch1-test` `PASS` (5 flags, 4 items); `--ch2-test` `PASS` (10 flags, 1 item);
`--qa-check` `QA CHECKS 30` / `QA PASS`; `--full-chain` `FULLTEST PASS` (chapters at
13.9 / 24.4 / 31.5 s); `--layout-check` and `--quit` `LAYOUT OK`.

---

## 6.4 Final combined playtest pass (Chapters 1-3)

Scope: the Final Combined Playtest & Polish Report. These fixes extend the existing
Task 5-7 work; no earlier chapter fix was reverted.

### Chapter 1

- [x] Every fence segment now owns a layer-1 static box collider matching its rails. The
      house fence and the school front fence stop the player instead of being decoration.
- [x] Ambient actors are no longer empty `NPCActor` prompts. `_npc()` gives each one its
      character scene, face texture and an `NPCIdleLook` child; Chapter 1's Ayu and Dimas are
      visible, talkable and separated from the desk grid and cupboard.
- [x] `NPCIdleLook` gives world NPCs different base yaws, a random initial glance and a
      paused-while-cutscene idle scan. When the player comes within 5 m, the visual turns its
      head and body toward the player without translating the actor.
- [x] The school front low wall now runs from `x = 6` to `x = 27.9` and from `x = 32.1` to
      `x = 54`, leaving only the gate opening. The corridor front has a matching low
      balustrade with a central gate gap and open west/east links, so the classroom no longer
      opens straight onto the yard and the corridor door no longer leads into empty space.
- [x] Every interior door gap has an invisible layer-1 blocker (`WestDoorGap`,
      `NorthDoorGap`), and the exterior corridor doorway has `CorridorWestDoorBlocker`. This
      closes the classroom, home bedroom, science lab and e-waste shed fall-through routes.
- [x] Classroom X-4 uses a 12 x 8 m room. The teacher platform and desk sit back from the
      front row, Bu Ratna stands at `(0, 0, -2.45)`, the board is wall-mounted at
      `Spot_Blackboard` (`y = 1.02`), and the clock moved to the north wall away from the
      windows. The new desk grid is `DESK_ROWS = [-1.75, -0.50, 0.75, 2.00, 3.25]`.
- [x] The home bedroom is enclosed by full-height `BedroomWestWall`, `BedroomWestStub`,
      `BedroomDoorLintel` and `BedroomSouthWall` pieces. The wardrobe moved to the north wall
      at `(4.55, 1.0, -3.65)`, clear of the door; the bag rests on the floor at
      `(3.0, 0, -1.25)` beside the bed instead of clipping furniture.
- [x] The laptop is not in Indah's room at Chapter 1 start. `ch1_box_opened` and
      `ch1_laptop_gifted` persist the reveal: the box is freed on camera, the laptop appears in
      its place, then moves to `Spot_Laptop` after the cutscene. The notebook and laptop props
      hide as each is packed; the battery appears on the study desk, not over the bed.
- [x] Cutscene cameras now face the subject: `CamShot_ClassroomBack` centres Bu Ratna and the
      board for both the exam-announcement and exam-results scenes, while the pack-laptop quest
      targets `Spot_Laptop` at the desk rather than the shoe rack.

### Chapter 2

- [x] `CamShot_CorridorLength` starts at the east end `(17.6, 2.05, 0.35)` and looks west to
      `(8.5, 1.10, 0)`, fixing the reversed east-end shot.
- [x] The corridor whisper cast has distinct names, faces and yaws: Nia 180, Bima 0, Citra 165,
      Rizki 200 and Sinta 340. Valid face textures replaced the missing `face_teen_happy` and
      `face_teen_worried` names.
- [x] `ch2_trig_map_puzzle.gd` remembers the position of the correct option after shuffling, so
      a correct answer is no longer always first. `_autoplay` selects the stored correct index.
- [x] The post-time-skip school beat teleports to `Spawn_ScienceLab_2`, sets the sky to day,
      points at the science-lab door, then enters the lab; Pak Hendra is present in the lab at
      `(-1.35, 0, -2.15)`.
- [x] After Bu Sari's `Next Day` line the chapter teleports to `Spawn_SchoolGate_1` at the
      school gate, not back into the counselling room.
- [x] Mediation actors Bu Ratna, Bu Sari, Dimas and Rizki now use `_yaw_to()` so they face the
      table centre instead of sharing one direction.

### Chapter 3

- [x] `prop_bicycle.tscn` wheels are rotated to a horizontal axle (parent Y90 transforms), the
      stem, handlebar and grips moved forward toward the basket, and a padded seat was added.
- [x] `ch3_chemistry_bonding.gd` is a three-question multiple-choice Household Chemistry quiz
      with immediate feedback and a Close report button that unlocks only after all three
      answers and closes with a successful result.
- [x] Pak Sigit stands at `(82.6, 0, -2.75)` behind the offset counter at `(82.6, 1.02, -2.20)`.
      The counter moved under the right window, leaving the post-office doorway clear; the
      cutscene still frames the sign and his face.
- [x] After `Ride home to pack` the quest becomes "You are home. Go inside and pack the laptop
      and battery box", targets `HOME_DOOR`, and waits for the player to reach it before
      entering the house. The dusk return has the same explicit enter-house step.
- [x] The e-waste shed's north door gap has a layer-1 blocker, so its open door cannot be
      walked through into the void.
- [x] `ch3_fungi_microscope_and_assembly.gd` now shows a concrete hint after a wrong answer,
      keeps the slide available for another attempt, and enables `Close report` after the final
      step. The button closes with a successful result instead of returning a skip. The old
      "Read the second slide again" loop is gone.
- [x] After the Monday Morning card the player must reach `SCHOOL_GATE`, then the quest
      explicitly names Classroom X-4 and targets `CLASSROOM_DOOR` before entering the room.

### Chapter Select

- [x] `main_menu.gd` adds a `Start Chapter N` button for each chapter. It calls
      `_start_replay(chapter_id, "")` -> `SceneFlow.begin_chapter(chapter, "")`; Chapter 1 opens
      at home, Chapter 2 in Classroom X-4, and Chapter 3 on the school grounds outside
      Classroom X-4 before the walk to the bike rack. Individual beat replay buttons remain
      below each chapter.

### Verification

- `--ch1-test`: `CH1TEST PASS`, 13.9 s, 5 flags, 4 inventory items, last beat 1.8.
- `--ch2-test`: `CH2TEST PASS`, 10.5 s, 10 flags, 1 inventory item, last beat 2.10.
- `--ch3-test`: `CH3TEST PASS`, 7.1 s, 12 flags, 7 inventory items, last beat 3.9.
- `--qa-check`: `QA CHECKS 30`, `QA PASS`.
- `--layout-check`: `LAYOUT OK`.
- `--continue-test`: `MENUTEST PASS`; `MENUTEST RESTORED true`, chapter 3, beat 3.9.
  The restored flag count follows the save left by the previous gate (33/33 after the
  full chain, 15/15 after a chapter-only save).
- `--full-chain`: `FULLTEST PASS`, chapters at 13.9 / 24.5 / 31.6 s, credits closed, ending
  done, `FULLTEST SCENE MainMenu`, `FULLTEST CHAIN [1, 2, 3]`, `FULLTEST UNLOCK true`.
- `--qa-shot=classroom`: 1440x810 PNG written, 277 draw calls, 114142 primitives, exit 0.

---

## 7. Verification Cheat Sheet

The Godot binary is not on `PATH`; use the console build so stdout is captured.

```powershell
$G = 'C:\Users\Matthew\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'

& $G --headless --path . --import                                  # refresh class cache
& $G --headless --path . --quit                                    # load + boot clean
& $G --headless --path . --quit-after 120 -- --layout-check        # LAYOUT OK
& $G --headless --path . scenes/debug/prop_gallery.tscn -- --validate  # GALLERY OK
& $G --path . --resolution 1440x810 --audio-driver Dummy --quit-after 40 \
    -- --view=school_gate --shot=screenshots/map_school_gate.png
```

Staging views: `default`, `village_overview`, `home_ext`, `home_int`, `road`, `terrace`,
`post_office`, `recycling`, `school_gate`, `school_yard`, `corridor_view`, `classroom`,
`staff_room`, `bk_room`, `lab`, `warehouse`, `ewaste_shed`, `indah_closeup`, `topdown`,
plus the Task 1 addition `church` / `church_int`.

Gameplay gates added in Task 2 (headless, no window):

```powershell
& $G --headless --path . scenes/debug/audio_loop_check.tscn   # AUDIO LOOP OK
& $G --headless --path . -- --ch1-test                        # CH1TEST PASS, 5 flags + 4 items
& $G --headless --path . -- --ch2-test                        # CH2TEST PASS, 10 flags
& $G --headless --path . -- --ch3-test                        # CH3TEST PASS, 12 flags
& $G --headless --path . -- --full-chain                      # FULLTEST PASS, 1 -> 2 -> 3 -> menu
& $G --headless --path . -- --qa-check                        # QA CHECKS 30, QA PASS
& $G --headless --path . -- --menu-flow                       # MENUTEST PASS
& $G --headless --path . -- --continue-test                   # MENUTEST RESTORED true
& $G --headless --path . -- --dev --menu-flow                 # MENUTEST PASS, 8 + 10 beats
& $G --resolution 1440x810 --audio-driver Dummy --path . --quit-after 230 -- --qa-shot=glbb
```

---

## 8. Progress Log

| Date | Task | Note |
| --- | --- | --- |
| 2026-05-12 | 1 | `.godot` regenerated; parse errors gone. Validator false positive fixed. Six missing prop scenes added. Village doors made visible. Church added and wired. `LAYOUT OK`, `GALLERY OK`. |
| 2026-05-12 | 1 | Re-shot all 21 staging views after the sign, shutter, roof and church-interior fixes. Final gates: `--quit` `LAYOUT OK` exit 0, `--layout-check` `LAYOUT OK` exit 0, gallery `GALLERY OK (82 entries, 0 failures)` exit 0. Task 1 closed; Task 2 is next. |
| 2026-05-13 | 2 | Autoloads, boot intro, main menu, settings, pause, HUD with minimap, save slot, `CreamUI`, 18 door pairs wired. Interiors park at `y = -600` instead of detaching, which removed both the origin trap and 3009 leak lines. Looping cues forced to `LOOP_FORWARD`. Chapter 1 beats 1.1-1.8 playable end to end. |
| 2026-05-13 | 3 | Chapter 2 built end to end: director with beats 2.1-2.10, `ch2_biology_coordination_viz.gd`, `ch2_trig_map_puzzle.gd`, `ch2_pascal_fluid_lab.gd`, `ch2_narrative_card.gd`, `ChatOverlay` with `EvidenceCapture`, `set_sky` dusk presets, 49 dialogue keys. `CH2TEST PASS` at 10.0 s game time with all 10 flags. |
| 2026-05-13 | 3 | Final gates: `--import` clean, `LAYOUT OK`, `GALLERY OK (82 entries, 0 failures)`, `AUDIO LOOP OK`, `CH1TEST PASS` then `CH2 BEAT 2.7`, `CH2TEST PASS` (10 flags, 10.0 s), `MENUTEST PASS`, `MENUTEST RESTORED true`, `MENUTEST DEV_BEATS 8`, 21/21 staging views re-rendered, every run exit 0. Task 3 closed; Task 4 is next. |
| 2026-05-13 | 2 | Final gates: `--quit` `LAYOUT OK`, `--layout-check` `LAYOUT OK`, `GALLERY OK (82 entries, 0 failures)`, `AUDIO LOOP OK` (13 cues), `CH1TEST PASS`, `MENUTEST PASS`, `MENUTEST RESTORED true`, 21/21 staging views re-rendered, every run exit 0 with zero stderr lines. Task 2 closed; Task 3 is next. |
| 2026-05-13 | 4 | Chapter 3 built end to end: nine beats, five parameterised GLBB rides (109 m then 159 m), chemistry bonding, the quadratic ticket (5243), the conveyor (20 items), fungi bioleaching, the case rebuild, the informatics recovery (16/16, `RUANG10`) and the `CREDITS.md` card. `CH3TEST PASS` at 8.1 s with 12 flags and 7 inventory items. |
| 2026-05-13 | 6 | Chapter 2 playtest fixes: direct Classroom X-4 opening, clear aisle anchors for all four classmates, centre-aisle awaited corridor shot, and a title card that hides after fading so quiz options accept clicks. Added two title-card QA guards. `QA CHECKS 30`, `CH1TEST PASS`, `CH2TEST PASS`, `FULLTEST PASS`, `LAYOUT OK`. |
| 2026-05-13 | 5 | Chapter 1 playtest fixes: system pointer, 1.35 m follow height, cutscene camera hand-off and stale-glide guard, ground-ring quest marker with indoor suppression, bed/box/gate objective alignment, and an animated four-scene HDD explanation. `QA CHECKS 28`, `CH1TEST PASS` (5 flags, 4 items), `CH2TEST PASS` (10 flags), `CH3TEST PASS` (12 flags), `FULLTEST PASS`. |
| 2026-05-13 | 4 | Final gates: `--quit` and `--layout-check` `LAYOUT OK`, `GALLERY OK (82 entries, 0 failures)`, `QA CHECKS 24` `QA PASS`, `CH1TEST`/`CH2TEST`/`CH3TEST` `PASS`, `FULLTEST PASS` (chapters at 11.2 / 21.4 / 29.2 s, credits shown and closed, `FULLTEST SCENE MainMenu`), `MENUTEST PASS`, `MENUTEST RESTORED true`, 8/8 QA screenshots 1440x810 with 0 error lines, highest 343 draw calls. Task 4 closed; RUANG 10 is complete. |
| 2026-05-13 | 7 | Chapter 3 playtest fixes: bicycle model staged at the rack, one-button ride demo, Pak Darto dialogue, box removal, outdoor Post Office counter and readable Pak Sigit shot, NPC idle glances, ride teleports, grounded conveyor, six-challenge recovery, immediate Monday school objective, lit warehouse EXIT sign and always-available Chapter Select. `CH3TEST PASS` 7.3 s (12 flags), `CH1TEST PASS`, `CH2TEST PASS`, `QA CHECKS 30`, `FULLTEST PASS` (13.9 / 24.4 / 31.5 s), `LAYOUT OK`. |
| 2026-05-13 | 8 | Final Chapters 1-3 polish: fence and interior door collision, classroom front/corridor enclosure, visible Ayu/Dimas and varied world NPC facing, classroom board/clock/platform/camera, complete bedroom and wardrobe, laptop gift and pack staging, corridor east-end shot, shuffled Church quiz, science-lab and school-gate hand-offs, mediation facing, rebuilt bicycle seat/wheels/handlebar, simplified Household Chemistry, clear Post Office counter, explicit enter-house and classroom objectives, recoverable fungi quiz, and Start Chapter buttons. `CH1TEST PASS` 13.9 s, `CH2TEST PASS` 10.5 s, `CH3TEST PASS` 7.1 s, `QA CHECKS 30` `QA PASS`, `FULLTEST PASS` 13.9/24.5/31.6 s, `MENUTEST PASS`, `MENUTEST RESTORED true chapter=3/3 beat=3.9/3.9`, `LAYOUT OK`. Full evidence in `REPORT_TASK_8.md`. |
