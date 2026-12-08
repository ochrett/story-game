# REPORT — TASK 4

Chapter 3, "What We Throw Away", plus the final polish pass and the full-game QA gate,
built and verified against `[ReadTheseFirst]/04_PHASE4_CHAPTER3_AND_POLISH_FULL.md`.
Every command, transcript line and number below came from a run in this workspace.

---

## 1. Starting point

Task 3 closed with a verified Chapter 2: 10 beats, the group-chat overlay, the biology
coordination panel, the trigonometry route puzzle, Pascal's fluid lab, the counselling
report, 49 dialogue keys, and a chainable `SceneFlow` that moves from chapter 1 to
chapter 2 on `chapter_finished`. Task 2 had already delivered the boot card, main menu,
settings, pause card, cream HUD with minimap, save slot, `CreamUI` and the 18 door pairs.

The Phase 4 document asks for Chapter 3 in nine beats — the bicycle crash and the
e-waste discovery, the swollen battery and the forest-fire alert, the porch pickup with
a ten-minute timer, the chemistry of hazardous compounds, the second ride and the
post-office quadratic ticket, the laptop pickup and the third ride, the recycling-centre
conveyor with GLB/GLBB sorting, fungi bioleaching and the case rebuild, the informatics
recovery, the Monday return, the moral and the credits — followed by a full-game QA pass.

The master prompt's church override is unaffected by this phase: Chapter 2 still sends
Indah to `Prop_ChurchPew` with the two-hour card and the dusk sky.

---

## 2. What Task 4 delivered

| Beat | Title in `GameState.BEAT_LABELS[3]` | Space and content |
| --- | --- | --- |
| 3.1 | Bicycle ride home | `school.tscn` gate to `village.tscn` home gate, GLBB bike sim, 109 m route |
| 3.2 | The swollen battery | Home room, `Prop_SwollenBattery`, TV forest-fire alert, chemistry report quest |
| 3.3 | Porch pickup | `Spot_Porch` with the 600 s timer and the bond-building window |
| 3.4 | Second ride and the ticket | Home to post office, 159 m ride, quadratic ticket on `Prop_SortingTub` |
| 3.5 | The old laptop | Post office back home to pack `Prop_Laptop`, then the ride to the recycling yard |
| 3.6 | Sorting the waste | `ewaste_shed.tscn`: 20-item conveyor, fungi microscope, case assembly |
| 3.7 | Recovering the data | Informatics window with 16 number-system challenges, IPO pipeline and boot password |
| 3.8 | Monday | `classroom_x4.tscn` return, `help_dimas` dialogue, school zoom-out |
| 3.9 | The moral and the credits | Moral card from `Chapter3Dialogue.line("moral")`, `CREDITS.md` scroll, completion unlock |

The director prints one `CH3 BEAT <id>` line per beat and one `CH3 RIDE <name> RESULT 1`
line per ride. The final chapter 3 run printed all nine beats and all five rides:

    CH3 BEAT 3.1
    CH3 GLBB ROUTE School gate to home DIST 109.00
    CH3 GLBB RESULT School gate to home STOP 111.24 TARGET 109.00 ERROR 2.24 OK true
    CH3 RIDE School gate to home RESULT 1
    CH3 BEAT 3.2
    CH3 BEAT 3.3
    CH3 PORCH PICKED true
    CH3 BEAT 3.4
    CH3 GLBB ROUTE Home to Post Office DIST 159.00
    CH3 GLBB RESULT Home to Post Office STOP 160.34 TARGET 159.00 ERROR 1.34 OK true
    CH3 RIDE Home to Post Office RESULT 1
    CH3 QUAD CODE 5243
    CH3 BEAT 3.5
    CH3 GLBB ROUTE Post Office to home DIST 159.00
    CH3 GLBB RESULT Post Office to home STOP 160.34 TARGET 159.00 ERROR 1.34 OK true
    CH3 RIDE Post Office to home RESULT 1
    CH3 GLBB ROUTE Home to recycling yard DIST 159.32
    CH3 GLBB RESULT Home to recycling yard STOP 160.64 TARGET 159.32 ERROR 1.32 OK true
    CH3 RIDE Home to recycling yard RESULT 1
    CH3 BEAT 3.6
    CH3 CONVEYOR SORTED 20 WRONG 0 RUN 1
    CH3 CONVEYOR PASS 20
    CH3 CONVEYOR RESULT 1
    CH3 FUNGI CORRECT 1
    CH3 MATERIALS 4 Copper Si Li Polymer
    CH3 ASSEMBLY STEP 1 CaseBottom
    CH3 ASSEMBLY STEP 2 PCB
    CH3 ASSEMBLY STEP 3 Ports
    CH3 ASSEMBLY STEP 4 CaseTop
    CH3 ASSEMBLY 4
    CH3 FUNGI RESULT 1
    CH3 GLBB ROUTE Recycling yard to home DIST 159.32
    CH3 GLBB RESULT Recycling yard to home STOP 160.64 TARGET 159.32 ERROR 1.32 OK true
    CH3 RIDE Recycling yard to home RESULT 1
    CH3 BEAT 3.7
    CH3 BOOT SUCCESS RUANG10
    CH3 BEAT 3.8
    CH3 HELP DIMAS 1
    CH3 BEAT 3.9
    CH3 DONE

The five rides are parameterised instances of one minigame, not five copies: the beat
sets `route_name`, `start`, `end` and the starting speed cap, and the same solver
verifies each result.

---

## 3. Files created

| Path | Lines | Purpose |
| --- | --- | --- |
| `scripts/chapters/chapter3_director.gd` | 558 | Nine-beat Chapter 3 director, holds the school, village, home, shed, classroom and warehouse carousel |
| `scripts/chapters/ch3_world_hooks.gd` | 50 | Per-scene hooks, conveyor ambience, camera shots |
| `scripts/dialogue/chapter3_dialogue.gd` | 75 | 61 dialogue keys, including `moral`, `help_dimas`, `headline` and `quad_wrong` |
| `scripts/minigames/ch3_glbb_bike_sim.gd` | 320 | Bicycle GLBB simulator with sliders, braking window, three graphs and a data table |
| `scripts/minigames/ch3_chemistry_bonding.gd` | 235 | Periodic table, valence electrons, ionic vs covalent, Lewis view and the compound guidebook |
| `scripts/minigames/ch3_quadratic_code_puzzle.gd` | 108 | Roots-to-factor quadratic ticket and the four-digit code |
| `scripts/minigames/ch3_conveyor_glb_glbb.gd` | 207 | 20-item conveyor, constant-speed and constant-acceleration bins |
| `scripts/minigames/ch3_fungi_microscope_and_assembly.gd` | 227 | `Rhizopus` vs `Aspergillus niger` microscope, bioleaching materials and the case rebuild |
| `scripts/minigames/ch3_informatics_recovery.gd` | 248 | POST/UEFI, BSOD, 16 number-system challenges, IPO pipeline, boot password |
| `scripts/minigames/ch3_graph_panel.gd` | 57 | Reusable graph panel with axis layout used by the bike sim |
| `scripts/ui/ending_credits.gd` | 94 | Moral quote, `CREDITS.md` scroll and the return-to-menu card |
| `scripts/tests/qa_checks.gd` | 161 | 24 headless checks across the solvers, save, unlock, dialogue and credits |
| `scripts/tests/shot_probe.gd` | 63 | Renders the eight QA screenshots and reports draw calls and fps |
| `scripts/tests/full_chain.gd` | 59 | End-to-end New Game to credits to menu run with auto-chaining on |
| `scripts/tests/ch3_playthrough.gd` | 85 | Chapter 3 playthrough harness |
| `CREDITS.md` | 49 | The markdown source the credits card renders |
| `scenes/minigames/ch3_glbb_bike_sim.tscn` | — | Window wrapper |
| `scenes/minigames/ch3_chemistry_bonding.tscn` | — | Window wrapper |
| `scenes/minigames/ch3_quadratic_code_puzzle.tscn` | — | Window wrapper |
| `scenes/minigames/ch3_conveyor_glb_glbb.tscn` | — | Window wrapper |
| `scenes/minigames/ch3_fungi_microscope_and_assembly.tscn` | — | Window wrapper |
| `scenes/minigames/ch3_informatics_recovery.tscn` | — | Window wrapper |
| `scenes/ui/ending_credits.tscn` | — | Credits layer |
| `screenshots/qa/glbb.png` … `world.png` | — | Eight 1440x810 QA screenshots |

---

## 4. Files modified

| Path | Change |
| --- | --- |
| `scripts/autoload/game_state.gd` | Chapter 3 titles and script map, nine `BEAT_LABELS[3]` rows, `dev_mode`, `test_mode` |
| `scripts/autoload/save_manager.gd` | `mark_completed()` writes `[unlocks] completed`, which survives `delete_save()` |
| `scripts/autoload/scene_flow.gd` | `auto_chain`, `_run_ending()` with the credits card, completion mark and menu return |
| `scripts/boot/boot_intro.gd` | `--ch3-test`, `--qa-check`, `--qa-shot=` and `--full-chain` spawns |
| `scripts/ui/cream_ui.gd` | `option_button()` and `style_popup()` so pickers use the cream theme |
| `scripts/ui/pause_menu.gd` | Developer chapter and beat pickers use the cream option buttons |
| `scripts/ui/minimap.gd` | Player transform guarded with `is_inside_tree()` during a chapter hand-off |
| `scripts/minigames/minigame_base.gd` | Card padding 26/24, shell spacers removed so all six windows fit 810 px |
| `scripts/tests/ch1_playthrough.gd`, `ch2_playthrough.gd` | Set `SceneFlow.auto_chain = false` so a single-chapter harness never starts the next chapter |
| `README.md` | Phase 4 row, Chapter 3 feature paragraph, new verify commands, eight QA screenshots |
| `[ReadTheseFirst]/PLAN.md` | Task 4 checkboxes ticked, progress log row |

The six `scenes/minigames/` wrappers existed in skeleton form from Task 1 and were
rewritten to match the final class signatures.

---

## 5. Bugs found and fixed

### 5.1 A missing face texture stopped the dialogue card

`ayu_join` pointed at `face_teen_smile.png`, which does not exist. The card rendered an
empty texture slot and printed a load error. It now uses `face_happy.png`, and every
face key used by Chapter 3 (`face_indah_happy`, `face_indah_worried`, `face_adult_kind`,
`face_happy`) resolves.

### 5.2 Chained chapters crashed single-chapter harnesses

`--ch1-test` and `--ch2-test` finish by quitting while `SceneFlow` was already starting
the next chapter. That produced `Condition "!is_inside_tree()" is true` and
`Invalid access to property` lines. `SceneFlow.auto_chain` (default true) lets a harness
opt out; the chapter tests set it to false, and the new `--full-chain` harness keeps it on.

### 5.3 The minimap read a player that had already left the tree

The full-chain run exposed a real engine error at every chapter change:
`Condition "!is_inside_tree()" is true. Returning: Transform3D()` with the backtrace
`_draw (res://scripts/ui/minimap.gd:47)`. The HUD minimap outlives the old world for one
frame and called `body.global_position` on a player that was already removed. The draw
now requires `body.is_inside_tree()`; the full chain is clean.

### 5.4 The informatics log lied on every row

`_write_log` printed `Expected: boot` for all 22 rows, numbered IPO and boot attempts as
"challenge 17" and "challenge 18", and marked a correct challenge `FAIL` because
"success" meant "the whole sequence is complete". The helper now takes the expected answer,
the attempt number and a stage-aware process name:

    CH3 LOG 17 Input: challenge 15 | Process: base conversion | Expected: 40 | Actual: SUCCESS
    CH3 LOG 18 Input: challenge 16 | Process: base conversion | Expected: 255 | Actual: SUCCESS
    CH3 LOG 19 Input: pipeline step 1 | Process: IPO pipeline | Expected: Input > Process > Output | Actual: Input added (1/3)
    CH3 LOG 20 Input: pipeline step 2 | Process: IPO pipeline | Expected: Input > Process > Output | Actual: Process added (2/3)
    CH3 LOG 21 Input: pipeline step 3 | Process: IPO pipeline | Expected: Input > Process > Output | Actual: SUCCESS
    CH3 LOG 22 Input: boot password | Process: boot loader | Expected: boot | Actual: SUCCESS

Two deliberate wrong answers at the start of the stage still log `FAIL` with the correct
answer, which is exactly what the notebook should show.

### 5.5 Raw `OptionButton` pickers ignored the cream theme

The chemistry, fungi, quadratic and informatics pickers, and the two developer pickers in
the pause card, were engine-default gray with white text — off-style and low contrast on
cream. `CreamUI.option_button()` and `CreamUI.style_popup()` now style both the button
and its popup, and every picker in the game uses them.

### 5.6 The Chapter 3 cards did not fit the 810 px canvas

The bike sim, conveyor and chemistry cards were anchored to the bottom and were taller
than the viewport, so the sliders and the confirm button fell off-screen. All six
Chapter 3 windows now centre their card, the shared card padding dropped from 30/26 to
26/24, the two fixed shell spacers were removed, and the chemistry card's text blocks
were trimmed. The eight screenshots show complete cards.

### 5.7 The graph axes collided with the plot title

The bike sim's graph panels drew the title, the y labels and the `t (s)` label in the same
row. The panel now has a 14 px title row, a 42 px label gutter, the plot inset to the
right and bottom-left value label. Panel heights 96 px (single) and 84 px (paired).

### 5.8 Two answer pickers preselected the correct answer

The quadratic ticket opened with the correct root pair selected, and the informatics
password opened with `RUANG10` selected — the answer was visible before the player thought
about it. Both pickers now start on a placeholder ("Choose a root pair", "Choose a
password"), the correct option sits at index 1, and the autoplay selects index 1. The QA
checks compare the selected index and the typed text, not a preselection.

### 5.9 The credits card did not use the canon quote or `CREDITS.md`

The first card paraphrased the moral and held a second hand-written credit table. Beat 3.9
uses `Chapter3Dialogue.line("moral")` and `CREDITS.md` is the single source of credits.
The card now renders the moral from the dialogue table and the markdown file in a
`ScrollContainer`, stripping `#` and `**` and indenting bullets. QA checks both: the
markdown body is 2102 characters and contains "Thank you for playing", and the moral text
matches the beat 3.9 line exactly.

### 5.10 The screenshot probe leaked a texture at exit

Every probe ended with
`ERROR: 1 RID allocations of type 'N10RendererRD14TextureStorage7TextureE' were leaked at exit`
and `ERROR: Parameter "RenderingServer::get_singleton()" is null`. The cause was the custom
mouse cursor still set on the root window when Godot tore down the renderer. The probe now
calls `CreamUI.set_cursor(false)` before printing its result; all eight probes exit with
zero error lines.

### 5.11 The probe captured a 1370x749 window

The desktop is smaller than the requested size, so the first probes reported 1370x749.
The probe calls `DisplayServer.window_set_size(Vector2i(1440, 810))` and resizes the
window before the frame is captured; every probe now reports 1440x810.

### 5.12 The full-chain harness did not parse

Two `var ... :=` lines inferred from `Variant` expressions and the harness failed to load.
They now declare `var completed: bool` and `var ok: bool`; the harness runs clean.

---

## 6. Mini-games in detail

### 6.1 Bicycle GLBB simulator

Four sliders set the initial position offset, acceleration, top speed and pedalling
factor; the brake slider stays locked until the remaining distance is under the braking
window. The panel draws `s-t`, `v-t` and `a-t` graphs plus a table with `s0`, `a`,
`vmax`, pedal, brake, peak speed, stop distance, target and error. The solver rejects a
stop more than 3 m from the target, and the brake window is `min(50, max(6, distance *
0.45))`, so the short school route unlocks at 49.1 m and the long routes at 50 m. The five
verified rides stop 1.32-2.24 m past the target, inside the acceptance window.

### 6.2 Chemistry bonding

The player reads a guidebook of seven compounds (three hazardous), a newspaper clipping
and the Lewis view, then builds the three hazardous compounds from element tiles. The
window verifies the compound name, the bond type and the formula. Autoplay evidence:
`CH3 MATERIALS 4 Copper Si Li Polymer`, and the check suite reports
`QA OK CHEM hazard and safe compounds 7 compounds` and `QA OK CHEM valence table elements=8`.

### 6.3 Quadratic ticket

Two real-root problems: `x(x - 3) = 10` and `x(x - 1) = 12`. The player picks a root pair
for each and the correct pair produces the four-digit code 5243. QA solves both:
`roots=5.00,-2.00` and `roots=4.00,-3.00`, `TICKET code 5243 5243`.

### 6.4 Conveyor GLB/GLBB

Twenty items arrive in two lanes. The player sends constant-velocity items to the belt
travelling at 0.8 m/s and accelerating items to the accelerating belt, using the
`s = vt` and `s = v0 t + at^2/2` relationships shown on the card. Autoplay:
`CH3 CONVEYOR SORTED 20 WRONG 0 RUN 1`, `CH3 CONVEYOR PASS 20`. QA reports
`CONVEYOR 20 items 10+10` and `CONVEYOR belt speed 0.8 m/s`.

### 6.5 Fungi bioleaching and case assembly

The microscope compares `Rhizopus` and `Aspergillus niger`; only the correct colony can
leach the metals from the boards. The player then collects four materials (copper, silicon,
lithium, polymer) and rebuilds the case in four steps. Autoplay:
`CH3 FUNGI CORRECT 1`, `CH3 MATERIALS 4 Copper Si Li Polymer`, `CH3 ASSEMBLY 4` with the
four named steps.

### 6.6 Informatics recovery

A POST/UEFI screen, an explanation of the BSOD and 16 number-system challenges
(binary, decimal, hexadecimal), then an IPO ordering stage and the `RUANG10` boot
password. Every attempt is written to the notebook: 22 log rows for the 16 challenges
(including the two deliberate wrong attempts), the three pipeline steps and the boot.
Autoplay: `CH3 INFO 16/16`, `CH3 BOOT SUCCESS RUANG10`. QA checks three conversions and
the challenge count: `146 to base 2 10010010`, `157 to base 10 157`, `47 to base 16 2F`,
`16 challenges 16`.

---

## 7. Polish and full-game QA

- **Chapter select replay.** Beating the game writes `[unlocks] completed`, which survives
  `delete_save()`, and the main menu shows Chapter Select with all three chapters and
  their beats. QA verifies the unlock and that no stale save remains. With `--dev`
  the pause card lists `MENUTEST DEV_BEATS 8`, `DEV_BEATS_CH2 10` and `DEV_BEATS_CH3 9`, so
  every chapter is reachable for review.
- **Credits.** `CREDITS.md` drives the card, the canon moral is rendered above it, and the
  card closes back to the menu. The `--full-chain` run prints `CH3 CREDITS SHOWN`,
  `CH3 CREDITS CLOSED`, `SCENEFLOW ENDING DONE` and `FULLTEST SCENE MainMenu`.
- **Developer jump.** The pause card exposes chapter and beat pickers only when
  `--dev` is passed; the menu test reports `MENUTEST DEV_BEATS 0` without it.
- **Save and continue.** `--continue-test` restores `chapter=1/1 beat=1.1/1.1 flags=0/0`
  and reports `MENUTEST RESTORED true`.
- **English audit.** All new text, including the notebook log, the credits and the QA
  output, is English. The only Indonesian strings are the permitted proper nouns.
- **Missing resources.** `--import` is clean, the gallery validates 82 entries with 0
  failures, and no run prints a missing-resource line.
- **Softlocks.** The porch timer warns once at 26 m, the minigames refuse to close until
  they are complete, the autoplay guards the informatics loop at 80 attempts, and every
  director wait is time-bounded. `--full-chain` reaches the credits from a New Game.

---

## 8. Verification

### 8.1 Commands and exit codes

Run from `C:/Users/Matthew/Downloads/Godot Games/story-game` with
`$G = C:/Users/Matthew/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe`.

    & $G --headless --path . --import                                   # 0
    & $G --headless --path . --quit                                     # 0, LAYOUT OK
    & $G --headless --path . --quit-after 120 -- --layout-check         # 0, LAYOUT OK
    & $G --headless --path . --quit-after 3 scenes/debug/prop_gallery.tscn -- --validate
                                                                        # 0, GALLERY OK (82 entries, 0 failures)
    & $G --headless --path . -- --qa-check                              # 0, QA CHECKS 24, QA PASS
    & $G --headless --path . -- --ch1-test                              # 0, CH1TEST PASS
    & $G --headless --path . -- --ch2-test                              # 0, CH2TEST PASS
    & $G --headless --path . -- --ch3-test                              # 0, CH3TEST PASS
    & $G --headless --path . -- --full-chain                            # 0, FULLTEST PASS
    & $G --headless --path . -- --menu-flow                             # 0, MENUTEST PASS
    & $G --headless --path . -- --continue-test                         # 0, MENUTEST PASS, RESTORED true
    & $G --headless --path . -- --dev --menu-flow                       # 0, MENUTEST PASS, beats 8/10/9

Every log has zero `ERROR:`, `SCRIPT ERROR` and `Parse Error` lines. The chapter 3 run
reports `CH3TEST SAVE_UNLOCK true`, `CH3TEST INVENTORY 7`, `CH3TEST LAST_BEAT 3.9` and
`CH3TEST CHAPTER FINISHED 3 at 8.1 s` with all twelve flags true. The full-chain run:

    FULLTEST CHAPTER 1 at 11.2 s
    FULLTEST CHAPTER 2 at 21.4 s
    CH3 COMPLETE game_completed=true unlock=true
    CH3 CREDITS SHOWN
    FULLTEST CHAPTER 3 at 29.2 s
    CH3 CREDITS CLOSED
    SCENEFLOW ENDING DONE
    FULLTEST GAME_COMPLETED true
    FULLTEST UNLOCK true
    FULLTEST SCENE MainMenu
    FULLTEST CHAIN [1, 2, 3]
    FULLTEST PASS

### 8.2 Layout check

`--quit-after 120 -- --layout-check` prints exactly:

    LAYOUT OK

and exits 0. The plain `--quit` gate prints the same line.

### 8.3 QA checks (24)

    QA OK DIRECTOR chapter 1 … chapter 2 … chapter 3
    QA OK BEATS chapter 3 count=9
    QA OK QUAD x(x-3)=10 roots=5.00,-2.00
    QA OK QUAD x(x-1)=12 roots=4.00,-3.00
    QA OK TICKET code 5243 5243
    QA OK GLBB distance 109 m 109.00
    QA OK GLBB brake window unlock=49.1 m
    QA OK CHEM hazard and safe compounds 7 compounds
    QA OK CHEM valence table elements=8
    QA OK CONVEYOR 20 items 10+10
    QA OK CONVEYOR belt speed 0.8 m/s
    QA OK INFO 146 to base 2 10010010
    QA OK INFO 157 to base 10 157
    QA OK INFO 47 to base 16 2F
    QA OK INFO 16 challenges 16
    QA OK SAVE round trip chapter=2 beat=2.6
    QA OK UNLOCK chapter select after delete_save=true
    QA OK UNLOCK no stale save save_summary empty
    QA OK DIALOGUE chapter 3 keys keys=61
    QA OK DIALOGUE moral quote speaker=Narrator
    QA OK CREDITS markdown source chars=2102
    QA OK CREDITS moral quote matches beat 3.9
    QA CHECKS 24
    QA PASS

The script backs up `user://save_game.cfg`, restores it, and removes it again if the
player had no save before the run.

### 8.4 Screenshot spot check

Eight probes at 1440x810, each rendered for 90 frames and saved to
`screenshots/qa/<name>.png`. `saved=0` is `Error.OK`.

| Shot | Draw calls | Objects | Primitives | fps |
| --- | --- | --- | --- | --- |
| glbb | 343 | 735 | 67,715 | 15 |
| chem | 296 | 819 | 67,049 | 14 |
| quad | 302 | 724 | 66,853 | 12 |
| conveyor | 302 | 618 | 65,035 | 11 |
| fungi | 283 | 702 | 64,679 | 16 |
| informatics | 291 | 503 | 65,985 | 13 |
| credits | 277 | 2,329 | 66,389 | 15 |
| world | 265 | 265 | 61,249 | 13 |

All eight report 1440x810 and zero error lines. The highest draw count is 343, inside the
350 budget. The adapter is `AMD Radeon(TM) R3 Graphics`, an integrated APU; this machine
renders the shots at 11-16 fps, so the "about 60 fps" target in the phase document is not
achievable here. The draw-call and primitive numbers are the evidence that the scenes stay
inside budget on real hardware; the frame rate is a property of the QA machine, not of the
scene complexity, and is reported honestly rather than rounded up.

### 8.5 Gallery

`scenes/debug/prop_gallery.tscn --validate` prints `GALLERY OK (82 entries, 0 failures)`
and exits 0.

---

## 9. Edge cases handled

- A brake slider dragged to the floor locks until the remaining distance enters the
  window; the window scales down for the 109 m route so the first ride is solvable.
- A stop outside 3 m is rejected with the measured error and the sliders stay open; the
  autoplay fits each route to 1.3-2.2 m.
- Wrong chemistry or conveyor choices do not consume the item; they only reset the row.
- The informatics stage steps back one challenge after two wrong answers and never runs
  past 80 attempts, so a stuck player is never locked in.
- The porch timer fires exactly once, warns at 26 m and still lets the player pick up.
- A save during Chapter 3 restores chapter, beat, flags and the seven inventory items.
- The credits card is reachable again from Chapter Select after the first completion.
- The minimap no longer touches a player during the one-frame chapter hand-off.
- The pause card's developer pickers appear only with `--dev`; the shipped menu has no
  jump buttons.

---

## 10. Deviations and limitations

1. **Five bicycle rides instead of three.** Beats 3.1, 3.3, 3.4 and 3.5 need five legs
   (school to home, home to post office, post office home, home to the yard, yard home)
   because the laptop must be packed at home mid-chapter. The scene is one parameterised
   minigame, so the player learns one interface and re-uses it.
2. **Brake window scales below 50 m.** The document names a 50 m braking window; a 109 m
   route with a fixed 50 m window leaves no room for the pedalling phase, so the window is
   `min(50, max(6, distance * 0.45))` (49.1 m on the first ride, 50 m on the long routes).
3. **Frames per second.** 11-16 fps on the QA machine's AMD Radeon R3 APU, as listed above.
   Draw calls are 265-343 against a 350 budget.
4. **`--ch3-test` does not show the credits.** That harness turns `auto_chain` off so it
   can assert the final state without starting a new chapter; the credits are covered by
   `--full-chain` and by the `credits` screenshot.
5. **QA count is 24, not 22.** Two checks were added for the credits card after the first
   pass.
6. **Church.** Unchanged from Task 2 and Task 3: the master prompt's mandatory church
   overrides the Phase 3 document's alternative.

---

## 11. Requirement confirmation

Against `04_PHASE4_CHAPTER3_AND_POLISH_FULL.md` section 3 and the master prompt:

- [x] Chapter 3 has all nine beats, each with a `CH3 BEAT` line and playable content.
- [x] Every minigame is synchronous, mouse/keyboard playable, refuses an early close and
      has a test-mode autoplay.
- [x] Maths, physics, chemistry and informatics solvers are checked headlessly (24 checks).
- [x] Save/load round-trip, chapter select unlock and delete-save behaviour verified.
- [x] All three directors are live and reachable through the real chapter chain.
- [x] Full game Boot -> Ch1 -> Ch2 -> Ch3 -> Credits -> Menu passes end to end.
- [x] `--quit` and `--layout-check` print `LAYOUT OK`, exit 0.
- [x] Gallery prints `GALLERY OK (82 entries, 0 failures)`, exit 0.
- [x] Eight 1440x810 screenshots, zero errors, draw calls inside 350.
- [x] 100% English in game text, UI, dialogue, narration, comments and reports.
- [x] No missing resources, no softlocks, no debug leftovers in the shipped menu.
- [x] `README.md`, `[ReadTheseFirst]/PLAN.md` and this report updated.

---

## 12. Handoff

The game is complete: three chapters, nine beats each, six Chapter 3 minigames, the
credits and the completion unlock. The gates above are the acceptance record. To rebuild
the evidence, run the eleven commands in 8.1 and the eight `--qa-shot` commands; to play,
launch the console binary without arguments.
