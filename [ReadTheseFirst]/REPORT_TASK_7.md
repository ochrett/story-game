# REPORT - TASK 7

## Chapter 3 playtest fixes

Scope: the Chapter 3 playtest report, with Chapter 1 and Chapter 2 regression checks. Every
command and number below came from this workspace on Godot 4.7.2.stable.official.ed1daf0bf.
The existing uncommitted Chapter 1/2 work was not committed or reverted.

---

## 1. What was wrong

| Reported symptom | Root cause found |
| --- | --- |
| The bicycle model was absent at the school rack | Beat 3.1 only loaded the rack. No `Prop_Bicycle` was placed or staged until the ride overlay was created. |
| The bicycle quiz was confusing for a casual player | `ch3_glbb_bike_sim.gd` exposed four sliders, a brake lock tied to a 50 m window, three graphs, and a data table. It read as a physics worksheet rather than a story moment. |
| Pak Darto showed a talk prompt but did nothing | His `NPCActor` was created with an empty dialogue array. `NPCActor.interact()` returns immediately when there are no lines. |
| The laptop box stayed after it was opened | `interior_room.gd` unconditionally placed the box whenever `Spot_BoxUnmarked` existed. Chapter 1 removed the prop but left no persistent state for the next room load. |
| The kinematics ride also felt like a quiz | It was the same four-slider GLBB overlay, and only a successful stop moved the player. A miss left them to walk. |
| The Pak Sigit cutscene showed the building from too far away and the sign was unreadable | The beat used a remote exterior camera instead of a counter shot. The Post Office also had a solid facade with a decorative closed door, so an interior counter could never be seen. |
| School-zone and neighbour NPCs stared in one direction | Every static character was placed at yaw 0 and never changed it. |
| The player walked home during "Ride home to pack" | The ride overlay did not guarantee a player teleport on a missed stop, and the old staging put the bicycle at the destination. |
| The bicycle was already in front of Indah's house during the home ride | Bike staging ran while the village was parked at `y = -600`; after the world was restored, the prop could sit at the wrong place. The route also pointed at a bike that had been staged at the destination. |
| A successful ride teleported but a failed ride did not | `_ride()` only wrote the player position on the success branch. |
| The conveyor floated above the shed floor | `Spot_Conveyor` was at `y = 0.9` instead of floor height. |
| The Manual Recovery quiz had sixteen questions | `PROMPTS` was 16, which is too long for one sitting. |
| After the Monday Morning card the objective was still "Press the power button" | Beat 3.7 played the card but never replaced the study-desk objective. Only the classroom beat reset it. |
| The warehouse exit was hidden behind bookcase-like furniture | Three shelving bays filled the back wall, including the centre bay in front of the door. The door and sign had no contrast. |
| Chapter Select could not be used until the game was completed | The main menu only added the button when `SaveManager.has_completed_game()` was true. |

---

## 2. What changed

### Bicycle, rides and staging

- `scripts/chapters/chapter3_director.gd` stages `Prop_Bicycle` at
  `SCHOOL_RACK + Vector3(0, 0, 1.35)` with yaw 90 during beat 3.1, before the
  "Take the bicycle" interaction. The model is visible while the player approaches.
- All other bike placements now happen after `await _goto_village(...)` returns. This avoids
  staging the prop while the outdoor world is parked at `y = -600` and then restoring the
  world on top of it.
- `scripts/minigames/ch3_glbb_bike_sim.gd` was rewritten as a one-button timing demo:
  cruise at 10 m/s, a 20 m stopping distance, brake unlock at 28 m, a visible progress bar and
  distance readout. It always closes with result `1`; a missed stop shows a neutral message and
  the `Finish` button, never a fail state. `Skip demo` remains available.
- `_ride()` now always writes the route end into the player position (with a 0.07 m ground
  offset) after closing the demo, so success and a missed stop both continue at the
  destination.

### Characters, dialogue and the Post Office

- Pak Darto has two lines: `pak_darto_sleep` and `pak_darto_wake`. The actor is still created
  at the home counter with `face_adult_kind.png`, so the prompt now opens a conversation.
- The Post Office counter and Pak Sigit were moved out of the solid facade to an outdoor
  service counter on the porch at `x = 81.4`.
  - Counter top: `(81.4, 1.02, -2.42)`.
  - Counter front: `(81.4, 0.52, -2.08)`.
  - Pak Sigit: `(81.4, 0, -2.72)`, yaw 180 so he faces the player.
  - Player anchor: `Spot_PostCounter` at `(81.4, 0, -1.35)`.
- `CamShot_PostCounter` is now a medium shot at `(84.6, 2.1, 2.8)` looking at
  `(80.8, 1.25, -3.0)`, fov 42. The `POST OFFICE` sign, the counter and Pak Sigit's face are
  all in frame. Indah is hidden only for this cutscene and restored afterwards.
- The static `Spot_NPC_PakSigit_Counter` entry was removed from `village_builder.NPC_CHARS`,
  so the director's interactive actor is the only Pak Sigit at that counter. He also has an
  after-cutscene line, `pak_sigit_after`, instead of a dead prompt.
- `scripts/systems/npc_idle_look.gd` (`NPCIdleLook`) adds a small random initial yaw offset
  and random glances every 2.4-5.8 s at 10 degrees/second. It pauses while
  `CutsceneDirector.is_active()` is true. It is attached only to ambient villagers:
  `village_builder._build_npcs()` and the classroom flavour placements pass `idle = true` to
  `VillageKit.place_character()`; Chapter 1/2/3 story actors keep their authored yaw.
- `village_layout.gd` gives the village NPC spots different base yaws (teachers face the yard,
  the gate guard faces the street, corridor students face along the corridor, neighbours face
  the lane). Together with the idle offsets, they no longer share one stare.

### Rooms and interaction props

- Chapter 1 sets `ch1_box_opened` after the gift reveal and frees the box immediately.
  `interior_room.gd` only respawns `Prop_BoxUnmarked` when that flag is false.
- `Spot_Conveyor` moved from `y = 0.9` to `y = 0.0`; the conveyor legs now meet the e-waste
  shed floor.
- The warehouse now has two side shelving bays instead of three. The centre aisle to the door
  is clear, crate C moved to `(2.25, 0, -2.40)`, and a 1.85 x 0.46 m green `EXIT` sign sits
  above the door at `(0, 2.58, -3.37)`, with a small green ceiling light.
- The exit sign's `Label3D` faces into the room; the earlier north-wall orientation had the
  text facing the wall, which is why the plate looked blank.

### Quizzes, quests and menus

- `ch3_informatics_recovery.gd` now has six challenges. The notebook log, retry/step-back
  path and IPO/boot sequence are unchanged. The QA probe reports six prompts.
- `chapter3_director._beat_3_7()` sets a new objective immediately after the Monday Morning
  card: "Go to school", target `SCHOOL_GATE`, label "School". The stale "Press the power
  button" objective is gone.
- `main_menu.gd` adds Chapter Select unconditionally. Its tooltip and intro copy say it is
  available from the first launch. `has_completed_game()` now only controls the completion
  seal, not access to replay.

---

## 3. Verification

```powershell
$G = 'C:\Users\Matthew\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'

& $G --headless --path . -- --ch3-test
& $G --headless --path . -- --ch1-test
& $G --headless --path . -- --ch2-test
& $G --headless --path . -- --qa-check
& $G --headless --path . -- --full-chain
& $G --headless --path . --quit-after 120 -- --layout-check
& $G --headless --path . --quit
```

Observed results:

- `CH3TEST PASS`: 7.3 s, 12 flags, 7 inventory items, last beat 3.9. Five ride demos all
  reported `RESULT 1`: 109.0 m, 159.0 m, 159.0 m, 159.3 m and 159.3 m.
- `CH3 INFO 6/6` in the playthrough, `QA OK INFO 6 challenges 6` in QA, and
  `CH3 RECOVERY RESULT 1`.
- `CH1TEST PASS`: 13.8 s, 5 flags, 4 items, last beat 1.8.
- `CH2TEST PASS`: 10.7 s, 10 flags, 1 item, last beat 2.10.
- `QA CHECKS 30`, `QA PASS`. Includes `QA OK GLBB distance 109 m 109.00`,
  `QA OK GLBB brake window unlock=28.0 m`, `QA OK INFO 6 challenges 6` and
  `QA OK UNLOCK completion seal after delete_save=true`.
- `FULLTEST PASS`: chapters at 13.9 s, 24.4 s and 31.5 s; credits shown and closed;
  returned to `MainMenu`; `FULLTEST UNLOCK true`.
- `--layout-check` and plain `--quit` both exited 0 with `LAYOUT OK`.

### Visual checks

- `screenshots/qa/glbb.png` was re-rendered and shows the simplified ride demo.
- A temporary probe confirmed the Post Office medium shot: the sign is readable, Pak Sigit
  faces the camera, and the counter reads as an outdoor service window.
- A temporary probe confirmed the e-waste conveyor legs touch the floor.
- A temporary probe confirmed the warehouse centre aisle is clear and the lit green `EXIT`
  sign is readable above the door.
- The temporary probe modes and their four untracked screenshots were removed after
  inspection. No test-only code remains in `scripts/tests/shot_probe.gd`.

---

## 4. Notes

- The Post Office facade has no real doorway because `VillageKit.build_building()` uses a solid
  wall box for this building. Moving the counter and Pak Sigit to the porch is a deliberate
  exterior service-counter solution; it avoids cutting a doorway into the shared facade code
  and keeps the sign framing simple.
- `_start_replay()` still resets progress and deletes the save slot when a beat is chosen.
  Chapter Select is always reachable, but starting a replay is intentionally a fresh branch.
- No Chapter 1 or Chapter 2 story logic was changed. Their automated playthroughs and the full
  chain still pass.

---

## 5. Files touched

`scripts/chapters/chapter3_director.gd`, `scripts/dialogue/chapter3_dialogue.gd`,
`scripts/minigames/ch3_glbb_bike_sim.gd`, `scripts/minigames/ch3_informatics_recovery.gd`,
`scripts/chapters/chapter1_director.gd`, `scripts/interior_room.gd`, `scripts/village_kit.gd`,
`scripts/village_builder.gd`, `scripts/village_layout.gd`, `scripts/boot/main_menu.gd`,
`scripts/systems/npc_idle_look.gd`, `scripts/tests/qa_checks.gd`,
`screenshots/qa/glbb.png`, `[ReadTheseFirst]/PLAN.md`, `README.md`,
`docs/MAP_MANIFEST.md`.
