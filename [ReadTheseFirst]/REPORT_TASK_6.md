# REPORT - TASK 6

## Chapter 2 playtest fixes

Scope: the four Chapter 2 playtest problems in the report, plus the shared title-card input
path that caused the church quiz softlock. Chapter 1 was kept playable and re-tested. Every
command, transcript line and number below came from this workspace on Godot
4.7.2.stable.official.ed1daf0bf. The existing Chapter 1 work was not committed or reverted.

---

## 1. What was wrong

| Reported symptom | Root cause found |
| --- | --- |
| Chapter 2 began outside Indah's house with no quest, and the opening cutscene only ran after manually entering class | `_beat_2_1()` showed the chapter card and then called the normal door helper. That helper waited for the player to enter Classroom X-4, but no objective or marker told them to do it. The beat had already started, so the only visible instruction had expired. |
| Two students stood inside desks and one stood inside the corner wardrobe | The staged positions were in furniture colliders. Sinta's anchor was at `(3.9, 0, -2.4)`, inside a front desk; Dimas was at `(2.2, 0, 1.3)`, inside the desk grid; Classmate was at `(5.0, 0, 1.9)`, inside the cupboard footprint (`x 4.89-5.41`, `z 1.00-2.60`). Rizki at `(0.7, 0, 2.1)` was the one already clear. |
| At the corridor's east end the cutscene camera sat near the west end, pointed east and clipped a wall; Ayu was at the east end | `CamShot_CorridorLength` was at `(-15.0, 2.3, 1.5)`: 0.1 m from the south cutaway wall and 0.6 m behind the column at `x -14.4, z 1.4`. The column filled the frame. The `glide()` call was also not awaited, so dialogue could start before the pan finished. Ayu was offset `(-0.8, 0, 1.1)` from the centreline. |
| The church quiz's first option was hard to select, its highlight did not match its box, and Question 2's correct first option could not be clicked | `SceneFlow._build_card()` left the full-screen title card `visible` with `modulate.a = 0`. A transparent `Control` still owns its hit rectangle, so the card's centre column sat over the quiz buttons. The quiz's answers and order were correct; only GUI input was blocked. |

---

## 2. What changed

### Chapter 2 opening

`scripts/chapters/chapter2_director.gd` now opens the chapter in the classroom:

- `SceneFlow.teleport_room("classroom_x4", "Spawn_ClassroomX4_1")` runs before the
  chapter card, followed by one processed frame.
- The chapter card, classroom ambience, cutscene frame and Indah's seat placement run
  immediately after. The player no longer has to discover the classroom door without a quest.
- The first objective, "Step out into the school corridor and the yard.", is issued at the
  end of the opening cutscene, when the player can act on it.

I chose the immediate classroom start rather than adding a staged house -> gate -> class
quest chain. It removes the dead start and keeps the existing beat structure.

### Classroom staging

`scripts/chapters/chapter2_director.gd` final positions:

| Character | Position | Open space used |
| --- | --- | --- |
| Dimas | `(-4.65, 0, 0.65)` | west aisle |
| Rizki | `(0, 0, 2.15)` | centre aisle |
| Classmate | `(4.7, 0, 3.45)` | east back aisle |
| Sinta | `(4.7, 0, -0.55)` (anchor) | east front aisle |

`scripts/village_layout.gd` moved `Spot_NPC_Sinta_Class` from `(3.9, 0, -2.4)` to
`(4.7, 0, -0.55)`. `docs/MAP_MANIFEST.md` records the new anchor and its purpose.

The classroom is still the existing 12 x 8 room. I used its aisles instead of expanding the
room, so no desk geometry, collision, door or camera framing changed. The four character
scenes have a 0.6 x 0.43 m footprint; each new centreline or aisle position leaves the desk
grid and cupboard footprint clear.

Chapter 1's shared classroom flavour NPCs were also moved out of the desk grid:
Dimas is at `(0, 0, -0.55)` and Ayu at `(4.7, 0, 3.5)` in
`scripts/chapters/chapter1_director.gd`. This keeps the older classroom scene from
reintroducing the same overlap.

### Corridor shot and Ayu

`scripts/village_layout.gd` now has:

```gdscript
"CamShot_CorridorLength": {"room": "school_corridor",
    "pos": Vector3(-17.0, 2.2, -0.55),
    "look": Vector3(14.0, 1.1, 0.0),
    "fov": 46.0},
```

The camera is on the corridor centreline, 6.4 m west of the old position's wall side, and
points east down the aisle. The Chapter 2 beat now does
`await CutsceneDirector.glide(...)` before Ayu's dialogue.

Ayu is placed at `CORRIDOR_EAST + Vector3(-1.0, 0.0, 0.0)`, yaw 90 degrees, so she stands
on the centreline at the east end rather than against the south wall.

### Quiz input

`scripts/autoload/scene_flow.gd`:

- `_build_card()` sets `_card.visible = false` after setting alpha to 0.
- `show_title_card()` sets `_card.visible = true` before the fade-in and
  `_card.visible = false` after the fade-out completes.

No quiz answer, answer index or scoring rule changed. The correct answer to Question 2 is
still option index 0; it is now clickable.

### Regression guard

`scripts/tests/qa_checks.gd` adds two checks:

- `TITLE hidden before card`: the built card must be hidden at rest.
- `TITLE hidden after card`: after a short title card fades out, the card must be hidden
  again.

That raises `--qa-check` from 28 to 30 checks.

---

## 3. Verification

Final commands, all exit 0:

```powershell
& $G --headless --path . -- --ch2-test
& $G --headless --path . -- --ch1-test
& $G --headless --path . -- --qa-check
& $G --headless --path . -- --full-chain
& $G --headless --path . --quit-after 120 -- --layout-check
& $G --headless --path . --quit
```

Observed results:

- `CH2TEST PASS`: chapter finished at 12.7 s, 10 flags true, inventory 1, last beat
  2.10. It printed `CH2 BEAT 2.1` then `CH2TEST PLAYING beat=2.1`, so the direct
  classroom start is live in the test path.
- `CH1TEST PASS`: chapter finished at 13.8 s, five flags true, all four backpack items
  true, last beat 1.8.
- `QA PASS`: `QA CHECKS 30`, including both `TITLE` checks.
- `FULLTEST PASS`: chapters finished at 14.0 / 25.2 / 33.4 s, `GAME_COMPLETED true`,
  `UNLOCK true`, `SCENE MainMenu`.
- `LAYOUT OK` on the layout check and on the plain `--quit` boot smoke.

Visual checks during the fix:

- A temporary windowed probe opened Chapter 2's trigonometry/quiz window, selected Q1, and
  pushed a real mouse motion and click into Q2's first option. It printed
  `QASHOT MATH hovered=@Button@974` and `QASHOT MATH click step=2 done=false`. That
  proved the option was hoverable and the click advanced the question instead of being
  swallowed by the title card. The probe and its logs were removed after the check.
- The regenerated corridor frame was inspected at 1440 x 810 after moving the camera; the
  near column and south wall no longer fill the frame.
- The four final coordinates were checked against the desk grid and cupboard footprint;
  each sits in an open aisle. An earlier staged classroom frame confirmed the room openings
  and clear sight lines. The final classroom camera is the original framing (no widened
  FOV), so Chapter 1's classroom shot is unchanged.

The final `classroom.png` screenshot in `screenshots/qa/` was regenerated from the normal
classroom probe after cleanup. Diagnostic `corridor.png`, `math.png`, temporary probe
scripts and all `.tmp_*` logs were deleted.

---

## 4. Files touched by this task

- `scripts/chapters/chapter2_director.gd`
- `scripts/chapters/chapter1_director.gd` (shared classroom NPC placements)
- `scripts/village_layout.gd` (Sinta anchor, corridor camera)
- `scripts/autoload/scene_flow.gd` (title-card visibility)
- `scripts/tests/qa_checks.gd` (two title-card guards)
- `scripts/tests/shot_probe.gd` (restored to its pre-diagnostic branches)
- `docs/MAP_MANIFEST.md`
- `README.md`, `[ReadTheseFirst]/PLAN.md`, this report

The Chapter 1 edits that were already uncommitted in the working tree are still present.
Nothing was committed or reverted.

---

## 5. Notes and limits

- The immediate classroom start is the chosen behaviour, not a new house-to-gate quest.
- The classroom was not enlarged. The fix uses the existing aisles so the room's collision
  and camera contract stay unchanged.
- The Chapter 2 test auto-advances the teaching puzzles; the separate temporary click probe
  covered the input path that the logic-only test cannot observe.
- The corridor visual check used the shot without staging Ayu, because the reported defect
  was the camera placement. Ayu's final coordinate and yaw are in the code and the Chapter 2
  dialogue beat consumes them.
- `FULLTEST` still prints the existing Chapter 3 solver log lines, but the run ends with
  `FULLTEST PASS` and exit 0.
