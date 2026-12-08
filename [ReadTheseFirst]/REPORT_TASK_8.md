# REPORT - TASK 8

## Final Combined Playtest & Polish Report, Chapters 1-3

Scope: the combined Chapters 1-3 playtest report. This pass fixes every item in that report
without reverting the earlier Chapter 1, 2 or 3 work. All commands and numbers below came
from this workspace on Godot 4.7.2.stable.official.ed1daf0bf. Source changes remain
uncommitted; no commit or revert was made.

Result: all automated gates pass, and the classroom/school staging captures were inspected
after the final placement changes.

---

## 1. Root causes and repairs

### Chapter 1

| Reported symptom | Cause and repair |
| --- | --- |
| The house fence could be walked through | Fence segments were visual boxes with no body. `_build_fence_segment()` now adds a layer-1 static body and a collision box that matches the rails, so every fence segment blocks the player. |
| World NPCs did not act independently, all looked one way and never noticed Indah | Ambient actors had a base yaw but no idle behaviour. `NPCIdleLook` now gives each one a random initial glance, periodic looks at 2.4-5.8 s, a 5 m notice radius, and a turn-toward-player behaviour that rotates the visual without moving the actor. Cutscenes pause the scan. Chapter 1's neighbourhood, gate, yard and classroom placements use different base yaws. |
| The white school front wall stopped too early | The low wall had one short segment. It now runs from `x = 6` to `x = 27.9` and from `x = 32.1` to `x = 54`, leaving the gate opening at the centre and reaching both ends of the facade. |
| The classroom was open to the yard and the corridor door had a gap | The corridor had no front wall. A 1.05 m white balustrade with a cap now fills the colonnade between `x = 10..28.7` and `x = 31.3..42`, leaving the central gate and the west/east links open. Every interior door gap also has an invisible layer-1 blocker (`WestDoorGap`, `NorthDoorGap`), and the exterior corridor doorway has `CorridorWestDoorBlocker`, so neither the classroom nor the corridor can be left through a visual gap. |
| Ayu and Dimas were invisible and could not be talked to | `_npc()` used to create only an `NPCActor` interaction point. It now resolves the character scene (`ayu`, `dimas`), calls `VillageKit.place_character()` with an `NPCIdleLook` child, and passes the visual into `NPCActor.setup()`. Their lines are therefore attached to a visible, interactive model. |
| The blackboard was not on the wall | `Spot_Blackboard` moved to `(0, 1.02, -3.9)`; the board prop is wall-mounted above the teacher platform instead of floating at floor height. |
| The wall clock overlapped a window | The clock moved to the north wall at `(4.25, 2.35, -3.88)`. The classroom windows now sit on the east wall at `z = -2.35, 0.0, 2.35`; the clock and windows no longer share wall space. |
| Bu Ratna had too little space and clipped furniture | Classroom X-4 is now 12 x 8 m. The teacher platform is at `z = -3.10`, the teacher chair and desk sit behind it, and Bu Ratna stands at `(0, 0, -2.45)` in front of the board. The desk grid moved forward to `DESK_ROWS = [-1.75, -0.50, 0.75, 2.00, 3.25]`, leaving a clear teaching aisle. |
| Classroom cutscenes pointed at Indah's empty seat, not Bu Ratna | `CamShot_ClassroomBack` moved to `(0, 2.35, 7.1)` looking at `(0, 1.20, -2.60)` with fov 42. Both the exam-announcement and exam-results scenes now frame the teacher and the board. |
| Pak Darto and Ibu Sri were absent in the parents cutscene and the house | The home room places both characters as visible, idle actors: Pak Darto at `(-1.90, 0, -2.15)` yaw 170 and Ibu Sri at `(0.75, 0, -2.25)` yaw 190. They are present for the parents scene and remain in the house. |
| The laptop was already in the bedroom before the gift | `interior_room.gd` now places the laptop only when `GameState.chapter > 1` or `ch1_laptop_gifted` is set. Beat 1.5 sets `ch1_box_opened` and `ch1_laptop_gifted`, frees the box on camera, moves the laptop into its place for the reveal, then moves it to `Spot_Laptop` after the scene. |
| Indah's bedroom had missing walls | The bedroom now has a full-height west partition, a door stub, a lintel and a south wall: `BedroomWestWall` at `(1.5, height/2, -2.625)`, `BedroomWestStub`, `BedroomDoorLintel`, and `BedroomSouthWall` at `(3.5, height/2, 0)`. |
| The battery visualization was over the bed | The battery prop now sits on the study desk at `(4.58, 0.79, -2.22)`, not on the bed. |
| The notebook, pencil and laptop stayed visible after packing | `_pack_items()` hides the notebook after the first pack step, the laptop after the third, and the bag after the fourth. `Prop_ClassLaptop` and `Prop_ClassBag` are hidden when the classroom version is packed. |
| The bag clipped furniture | The home bag moved to floor level at `(3.0, 0, -1.25)` at the foot of the bed. The classroom bag moved to `(4.85, 0, 3.55)`, clear of the desk edge and the cupboard. |
| The wardrobe covered the bedroom door | The wardrobe moved from the door side to the north wall at `(4.55, 1.0, -3.65)`, with its collider following it. The door and its new partition are clear. |
| "Walk to Classroom X-4" and "Pack the laptop" pointed at the wrong places | The walk beat targets the classroom door, then Indah's seat. The pack beat targets `Spot_Laptop` at the desk instead of the shoe rack. |

### Chapter 2

| Reported symptom | Cause and repair |
| --- | --- |
| Players could fall out through classroom, corridor or science-lab door gaps | All interiors now close their visual door gaps with layer-1 static blockers from `interior_room.gd`; the corridor exterior doorway has its own blocker in the village builder. The player cannot walk through an open frame into empty space. |
| Corridor classmates were identical | The whisper cast now has distinct display names, face textures and yaws: Nia 180, Bima 0, Citra 165, Rizki 200, Sinta 340. The invalid `face_teen_happy` and `face_teen_worried` names were replaced with existing textures. |
| "Reach the east end of the corridor" showed the wrong end | `CamShot_CorridorLength` moved to the east end at `(17.6, 2.05, 0.35)` looking west at `(8.5, 1.10, 0)`, so the camera starts where the objective is and looks back along the route. |
| The Church Math Quiz always had the correct answer first | `ch2_trig_map_puzzle.gd` shuffles the options and records `_correct_index`; `_pick()` compares the selected index with that stored value, and autoplay selects the stored index. The correct option can now be in any position. |
| After the time skip the player was still outside the classroom at dusk | `_beat_2_7()` sets a day sky, teleports to `Spawn_ScienceLab_2` in front of the science lab, sets the objective to enter the lab, waits for the door, then enters. The old classroom/dusk staging is gone. |
| Pak Hendra was missing from the Science Lab | The science-lab room places Pak Hendra at `(-1.35, 0, -2.15)` yaw 180 as a visible idle actor. |
| After Bu Sari's "Next Day" line the player stayed in the counselling room | `_beat_2_9()` now sets the day sky and teleports to `Spawn_SchoolGate_1` at `(30, 0, 2.0)`, inside the school gate, before the staff-room objective continues. |
| Mediation NPCs all faced one direction | `_yaw_to(from, target)` computes each actor's yaw toward the table centre. Bu Ratna, Bu Sari, Dimas and Rizki now face the table rather than sharing a single yaw. |

### Chapter 3

| Reported symptom | Cause and repair |
| --- | --- |
| Bicycle wheels stood vertically, the handlebar did not reach the basket, and there was no seat | `prop_bicycle.tscn` wheels now use a Y90 parent transform so their cylinder axles are horizontal. The stem, handlebar and grips moved forward to `z = 0.24`. A new `Seat` box at `(0, 0.89, -0.04)` gives the frame a saddle. |
| Household Chemistry was too complex | `ch3_chemistry_bonding.gd` is now a three-question multiple-choice quiz with one prompt at a time, immediate correct/wrong feedback, and a Close report button disabled until all three answers are correct; that button finishes the quiz with a successful result. |
| Pak Sigit stood inside the Post Office wall and the desk clipped him | Pak Sigit moved to `(82.6, 0, -2.75)`, behind the counter. The counter top moved to `(82.6, 1.02, -2.20)` and its front to `(82.6, 0.52, -1.89)`, under the right window. The main doorway at `x = 79.3..80.7` is clear, and the player anchor is `Spot_PostCounter (82.6, 0, -1.30)`. |
| After "Ride home to pack" the quest did not direct the player into the house | `_beat_3_5()` replaces the ride objective with "You are home. Go inside and pack the laptop and battery box", targets `HOME_DOOR`, waits for the player within 3 m, then enters the house and starts the pack sequence. |
| The E-Waste Recycling shed doors had no collision | The north interior door gap now has a layer-1 blocker via `_add_door_gap_blocker("NorthDoorGap", ...)`, so the open shed door cannot be walked through. |
| The damp-boards/dead-machines quiz repeated "Not that one. Read the second slide again" forever | `ch3_fungi_microscope_and_assembly.gd` now keeps the slide available after a wrong answer, replaces the dead-end status with a concrete hint naming Aspergillus niger, and enables `Close report` after the final step. The button closes with a successful result, so finishing the quiz sets `ch3_fungi_done`. The wrong answer no longer loops the same message permanently. |
| After "Monday Morning" and the school gate the player was not told to enter Classroom X-4 | `_beat_3_8()` sets "Walk inside to Classroom X-4", targets `CLASSROOM_DOOR` at `(11.5, 0, -17.95)`, waits for the player to reach it, then enters the classroom and continues the finale. |
| After the dusk ride the quest still pointed at the road | `_beat_3_6()` uses the same explicit enter-house objective and `HOME_DOOR` reach as the first return, so both returns end at the front door rather than leaving a ride objective active. |

### Chapter Select

| Reported symptom | Cause and repair |
| --- | --- |
| Chapter Select always spawned in front of Indah's house | `main_menu.gd` now adds a `Start Chapter N` button for each chapter. It calls `_start_replay(chapter_id, "")`, which resets progress and calls `SceneFlow.begin_chapter(chapter, "")`. The chapter's first beat then opens its own location: home for Chapter 1, Classroom X-4 for Chapter 2, and the school grounds outside Classroom X-4 for Chapter 3. The individual beat buttons remain available below each chapter heading. |

---

## 2. Files changed

- `scripts/interior_room.gd`: interior door-gap blockers, classroom windows/clock/board/platform, bedroom partitions, wardrobe, home desk laptop/battery staging, classroom and home bag floor placement, science-lab Pak Hendra.
- `scripts/village_layout.gd`: 12 x 8 classroom desk grid, seat/laptop/notebook/bag/teacher/board anchors, school-gate spawn, post-office Pak Sigit/counter anchors, classroom/home/corridor/lab/staff-room camera shots.
- `scripts/village_builder.gd`: fence colliders, extended school front wall, corridor front balustrade and colliders, corridor west door blocker, post-office counter offset.
- `scripts/chapters/chapter1_director.gd`: visible Ayu/Dimas and ambient NPC visuals, gift-reveal laptop state, pack hiding, classroom camera target.
- `scripts/chapters/chapter2_director.gd`: varied whisper cast, `_yaw_to()` mediation facing, morning science-lab hand-off, school-gate hand-off after "Next Day".
- `scripts/chapters/chapter3_director.gd`: explicit enter-house steps after both rides, explicit classroom direction after the school gate.
- `scripts/systems/npc_idle_look.gd`: independent idle glances and turn-toward-player within 5 m without translation.
- `scripts/minigames/ch2_trig_map_puzzle.gd`: shuffled answer order with a stored correct index.
- `scripts/minigames/ch3_chemistry_bonding.gd`: simplified three-question Household Chemistry quiz.
- `scripts/minigames/ch3_fungi_microscope_and_assembly.gd`: recoverable wrong answers and an enabled Close button.
- `scripts/boot/main_menu.gd`: Start Chapter buttons and updated Chapter Select copy.
- `scenes/props/prop_bicycle.tscn`: horizontal wheels, forward handlebar and new seat.
- `docs/MAP_MANIFEST.md`: new Pak Sigit and post-counter coordinates.
- `[ReadTheseFirst]/PLAN.md` and `README.md`: living status and feature summaries.

---

## 3. Verification

All commands used the console build at
`C:\Users\Matthew\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`.

| Gate | Actual result |
| --- | --- |
| `--ch1-test` | `CH1TEST PASS`, exit 0, 13.9 s. Five flags (`ch1_spatial_note`, `ch1_power_mode`, `ch1_hdd_understood`, `ch1_cell_understood`, `chapter_1_complete`), four items, last beat 1.8, scene `Village`. |
| `--ch2-test` | `CH2TEST PASS`, exit 0, 10.5 s. Ten flags, one item, last beat 2.10, `CH2 EVIDENCE CAPTURED true`, day and dusk sky transitions. |
| `--ch3-test` | `CH3TEST PASS`, exit 0, 7.1 s. Twelve flags, seven items, last beat 3.9, `CH3TEST SAVE_UNLOCK true`. |
| `--qa-check` | `QA CHECKS 30`, `QA PASS`, exit 0. |
| `--layout-check` | `LAYOUT OK`, exit 0. |
| `--continue-test` | `MENUTEST PASS`; `MENUTEST RESTORED true chapter=3/3 beat=3.9/3.9`; pause, settings, minimap, HUD and player checks pass. The restored flag count follows the preceding gate's save: 33/33 after the full chain, 15/15 after a chapter-only save. |
| `--full-chain` | `FULLTEST PASS`, exit 0, chapters at 13.9 / 24.5 / 31.6 s. Chapters 1 -> 2 -> 3 completed, credits shown and closed, ending done, `FULLTEST GAME_COMPLETED true`, `FULLTEST UNLOCK true`, `FULLTEST SCENE MainMenu`, `FULLTEST CHAIN [1, 2, 3]`. |
| `--qa-shot=classroom` | 1440x810 PNG written, exit 0, 277 draw calls, 674 objects, 114142 primitives. |

---

## 4. Visual checks

- `screenshots/qa/classroom.png` was regenerated from the final room. It shows the board on
  the wall, the clock clear of the east-wall windows, Bu Ratna at the teaching platform, the
  student desks, and the bag resting on the floor clear of the cupboard.
- School-yard staging captures were inspected after the corridor front wall was added. The
  white wall spans the facade, the gate opening is preserved, and the corridor front is
  closed without blocking its west/east links.
- Home, science-lab, corridor, staff-room, post-office and e-waste-shed staging captures were
  inspected during the pass for camera direction, door clearance and prop placement. These
  temporary QA images were removed after review; the tracked classroom image was kept because
  it is the contract view for the finished room.
- The chapter-only Ayu and Dimas actors are spawned by
  `chapter1_director._spawn_classroom_flavour()`, not by the static classroom probe. The
  Chapter 1 playthrough creates their character scenes instead of empty interaction nodes;
  they use the same `NPCActor` interaction wiring as the other visible story actors.

---

## 5. Notes

- No commit, amend, revert or reset was performed. All source and documentation changes remain
  uncommitted.
- The Chapter Select buttons delete the old save by calling the existing `_start_replay()`
  reset. This is intentional for a replay: it starts a clean chapter run at the first beat.
- `--full-chain` reports two ObjectDB leaks and one resource still in use at engine exit; these
  are shutdown diagnostics after `FULLTEST PASS`, not a runtime failure. All functional gates
  exit 0.
- No known Chapter 1-3 blocker remains from the combined report.
