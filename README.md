# RUANG 10

A linear, third-person narrative game in Godot 4.7 (Forward+, Jolt Physics, native
1440x810). Indah Pradipta is an eleventh-grade student at SMAN 1 Suka Maju in Desa
Suka Maju. The game walks her through three chapters about the technology gap at home,
rumours that travel faster than the truth, and the electronic waste the village throws
away — with the school subjects she is studying (informatics, mathematics, physics,
chemistry, biology, English) turned into playable scenes instead of lectures.

The look is a soft plush diorama: rounded low-poly forms, hand-painted textures, blob
shadows and a cream interface. Every model, texture and sound in this repository is
generated inside the project. No third-party game assets are used.

![Village overview](screenshots/map_village_overview.png)

## Current state

| Phase | Scope | Status |
| --- | --- | --- |
| 1 | World map, props, interiors, characters, staging views | complete and verified |
| 2 | Boot flow, core systems, Chapter 1 | complete and verified |
| 3 | Chapter 2 | complete and verified |
| 4 | Chapter 3, polish, final QA | complete and verified |

Phase 2 turned the map into a game: a boot card, a main menu with Continue, New Game and
Settings, one autosave slot, a pause menu, a cream HUD with chapter pill, objective
tracker, backpack, minimap and interaction prompt, and Chapter 1 in eight playable beats
from the opening narration to the top-score reveal and the moral card.

A Chapter 1 playtest pass then tightened the hand-off back to play: menus use the system
pointer (no offset glove sprite), the camera sits at a 1.35 m follow height so the whole
player stays in frame, cutscenes clear their look-at tilt and cannot leave Tab overview
active, and the old floating quest sphere is a flat ground ring that hides indoors and in
cutscenes. The Chapter 1 errands now update the pack objective item by item, stage the
school approach as gate -> classroom door -> seat, point at the bed, the box and the school
gate they name, and the HDD physics card is a four-scene animated explanation instead of a
written report or quiz.

A Chapter 2 playtest pass then closed four hand-off problems. Chapter 2 now opens directly
in Classroom X-4, so no unmarked walk from Indah's house is needed. The four classmates at
Sinta's desk stand in the room's open aisles instead of inside the desk grid or the corner
wardrobe. The long corridor shot sits at the east end looking back west and waits for the pan
to finish before the scene continues. The chapter title card also fully hides after its fade; its
still-visible empty card had been swallowing the first click on the church quiz options.

A Chapter 3 playtest pass then removed the remaining dead ends. The bicycle model is staged at
the school rack before the quest, the ride scenes are one-button timing demos that cannot
fail the story, Pak Darto has something to say, and the opened home box no longer respawns.
Pak Sigit now stands at an outdoor Post Office counter under a readable sign, villagers glance
around instead of staring in unison, and every ride places Indah at the route end whether she
stops cleanly or not. The conveyor sits on the shed floor, the Manual Recovery quiz is six
challenges, Monday immediately points at the school, and the warehouse exit has a lit green
`EXIT` sign over a clear centre aisle. Chapter Select is on the main menu from the first
launch, so a presentation can jump to any beat without replaying the earlier chapters.

A final Chapters 1-3 polish pass then closed the remaining collision, staging and objective
defects. House and school fences now collide, every interior door gap has an invisible
blocker, and the classroom/corridor front wall no longer opens onto the yard. The classroom
has a proper teacher platform, raised board, relocated clock, visible Ayu and Dimas, and a
pack-laptop objective at the correct desk. Indah's bedroom is fully enclosed, with the
wardrobe clear of the door, the bag on the floor, and the laptop absent until the gift
reveal. World NPCs glance in different directions and turn toward Indah nearby without
walking. Chapter 2's corridor shot, quiz answer shuffle, science-lab hand-off and mediation
facing are fixed; Chapter 3's bicycle is rebuilt, Pak Sigit's counter is clear of the door,
both rides into the house end with an explicit enter-house objective, the shed doors collide,
and both Chapter 3 quizzes now recover from a wrong answer. Chapter Select's Start Chapter
buttons open each chapter at its own first beat and opening location.

An atmosphere pass then gave the village a real sky. `scripts/atmosphere.gd` holds 26 named
moments (morning, golden hour, sunset, dusk, night, dawn, overcast, rain, storm, the smoke
days) that blend into each other over a few seconds, driving one `shaders/sky.gdshader`:
the sun and moon rise and set along a short arc that always faces the camera, the distant
hills are painted by the sky in each moment's own horizon colour, and the dawn sun carries a
short lens flare that fades as it climbs. Rain is a sparse sheet of thin streaks over a wet
ground shader with faint ripple rings, with a looping rain bed under it; a storm adds a
purple bolt, a whole-sky flash and thunder that lags the flash by 0.7-1.9 s. Chapter beats
call `SceneFlow.set_sky("ch2_sunset", 6.0)` so each scene changes time of day on its own.

Phase 3 added Chapter 2, "Words That Spread", in ten playable beats: the mocking
comment in Classroom X-4, a corridor of whispers that follow Indah as she walks, a
Class X-4 group chat that pushes the peer count from 12 to 28 while she reads it, a
stress-response panel on the nervous and endocrine systems, the church pew where the sky
turns to dusk, a trigonometry route puzzle solved from the real map coordinates, Pascal's
law on a hydraulic lift (in the notebook, then again on the science lab apparatus), a
harassment message that she captures as screenshot evidence, the counselling room, and a
staff-room mediation that ends with Dimas and Rizki wearing the sorry face.

Phase 4 added Chapter 3, "What We Throw Away", in nine beats that carry the story to
Monday morning: five bicycle rides with a one-button timing demo (cruise, brake, see the
stopping distance), the swollen battery and the television forest-fire alert,
a ten-minute porch timer, a three-question Household Chemistry quiz, the Post Office
quadratic ticket
(code 5243) on the 10 m2 sorting tub, a twenty-item GLB/GLBB conveyor sort into the hazard
and safe bins, Aspergillus niger bioleaching on the wall clock plus a workbench rebuild, the
six-challenge informatics recovery with the IPO log written on the notebook, the Monday
workshop, the school zoom-out, the moral quote and the credits card. Chapter Select is
available from the first launch and survives New Game; each chapter has a Start Chapter
button that opens its first beat and its own location. Finishing the game still records the
completion seal.

The world is a single seamless village with ten exterior buildings, nine cutaway
interiors, 21 staging views and a layout validator that refuses to load a broken map.
The playable character is Indah. She carries no tools: the only things in her backpack are
the notebook, the pencil case, the second-hand laptop and the bag the story gives her, and the
HUD chip shows exactly those.

## Run it

```powershell
godot --path .                       # windowed, starts at the boot card and the main menu
godot --path . -- --dev              # same, plus the developer chapter and beat jump
godot --headless --path . --quit     # load everything, print the layout verdict
```

### Controls

| Input | Action |
| --- | --- |
| **W A S D** | Move relative to the camera |
| **Shift** | Sprint |
| **Space** | Jump |
| **E** | Talk, read, pick up, advance dialogue, confirm a choice |
| **Esc** | Pause: resume, settings, back to the main menu, quit |
| **Tab** | Pull the camera back to the map overview and back |
| **Right mouse drag** | Orbit the camera around Indah |

The keyboard map is the same one the chapters are written against; Chapter 1-3
prompts use `E` for every interaction so nothing has to be relearned mid-story.

### Debug overlay

Press **F1 + F2 + F3** together (any order, within one second) to toggle a
self-contained debug layer: a live FPS/performance panel in the top-right and a
command console in the bottom-right. Press `/` while it is open to type commands.
**F4** (or the `−` button in the panel header) collapses the performance panel to
a compact FPS bar and expands it again. `/freecam true`, `/fly true`,
`/noclip true` and `/camera_unlock true` are the movement and camera switches;
`/help` lists every command. Closing the overlay (the same chord) always returns
the camera, player physics and console to normal. See
[`scripts/debug/README.md`](scripts/debug/README.md) for the full key/command table
and the three-step porting note for the v7 branch.

## Folder map

| Path | What lives there |
| --- | --- |
| `scenes/boot/` | the intro card and the main menu; `project.godot` starts here |
| `scenes/ui/` | HUD, pause card, settings card, chat/evidence overlay |
| `scenes/main.tscn` | the village itself; reachable directly for map work |
| `scenes/player.tscn` | Indah, the camera rig and the movement capsule |
| `scenes/world/interiors/` | one scene per room, each reachable on its own |
| `scenes/props/` | 64 prop scenes, all procedural |
| `scenes/characters/` | 18 character scenes, face cards swappable at runtime |
| `scenes/debug/prop_gallery.tscn` | prop contact sheet used by the validator |
| `scenes/debug/audio_loop_check.tscn` | proves every looping cue loads as `LOOP_FORWARD` |
| `scenes/legacy/` | the retired island prototype, kept as art reference only |
| `scripts/village_layout.gd` | every world coordinate, door pair and anchor in one file |
| `scripts/village_builder.gd` | assembles the map, stages views, runs the validator |
| `scripts/village_kit.gd` | building, roof, door and prop plumbing |
| `scripts/style.gd` | palette, materials, mesh helpers, blob shadows |
| `scripts/world_curve.gd` | curve uniforms and the Label3D curve offset |
| `scripts/interior_room.gd` | the shared cutaway-room builder |
| `scripts/player.gd`, `camera_rig.gd` | movement and the 6.1 m fixed-boom camera |
| `scripts/autoload/` | `GameState`, `AudioManager`, `SaveManager`, `DialogueManager`, `QuestManager`, `SceneFlow`, `CutsceneDirector` |
| `scripts/debug/` | self-contained F1+F2+F3 debug overlay, console and self-test |
| `scripts/ui/` | `CreamUI` palette, HUD, minimap, pause and settings cards |
| `scripts/chapters/` | one director per chapter plus the runner that launches it |
| `scripts/dialogue/` | every spoken line of every chapter in one table |
| `scripts/minigames/` | the teaching puzzles each beat opens |
| `scripts/systems/` | interactable props, doors and character actors |
| `scripts/tests/` | the automated playthroughs used to verify each chapter |
| `shaders/` | world curve, flat/glow, water, foliage and overlay shaders |
| `textures/`, `audio/` | generated assets, all original |
| `tools/generate_assets.py` | regenerates the texture and audio sets |
| `tools/render_staging_views.ps1` | re-renders every staging screenshot |
| `docs/MAP_MANIFEST.md` | zones, doors, spawns, anchors, views, performance |
| `docs/ASSET_MANIFEST.md` | every texture, prop, character and cue with its contract |

## Verify the build

```powershell
$G = 'C:\Users\Matthew\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'

& $G --headless --path . --import        # refresh the global class cache
& $G --headless --path . --quit          # must print LAYOUT OK, zero errors
& $G --headless --path . --quit-after 120 -- --layout-check
& $G --headless --path . scenes/debug/prop_gallery.tscn -- --validate
& $G --headless --path . scenes/debug/audio_loop_check.tscn   # AUDIO LOOP OK
& $G --headless --path . scenes/debug/debug_overlay_selftest.tscn   # DEBUGTEST PASS
& $G --headless --path . -- --ch1-test                        # CH1TEST PASS, then CH2
& $G --headless --path . -- --ch2-test                        # CH2TEST PASS
& $G --headless --path . -- --ch3-test                        # CH3TEST PASS, credits, seal
& $G --headless --path . -- --qa-check                        # QA PASS, 30 checks
& $G --headless --path . -- --full-chain                      # FULLTEST PASS, 1 -> 2 -> 3 -> credits
& $G --headless --path . -- --menu-flow                       # MENUTEST PASS
& $G --headless --path . -- --continue-test                   # MENUTEST RESTORED true
& .\tools\render_staging_views.ps1        # 21 screenshots into screenshots/
```

The `--ch1-test` run is a full playthrough: the boot scene starts, New Game is pressed on the
real menu, all eight Chapter 1 beats play with the mini-games driving themselves, the
chapter card saves the game and returns to the menu, and only then the harness checks five
story flags, four backpack items, beat 1.8 and the live scene, and the same run keeps going
into Chapter 2, which proves the chapter hand-off. `--ch2-test` starts Chapter 2 directly and
verifies its ten story flags. `--menu-flow` covers the menu, the pause card and the settings
card, and `--continue-test` proves Continue restores the chapter, beat and flag count that
the save slot holds. `--ch3-test` plays Chapter 3 to the credits and checks twelve story flags,
the completion seal and the returned-to-menu signal; `--qa-check` runs the teaching solvers,
the save/load round-trip, the completion seal, the credits card and all three chapter
director scripts without opening a window. `--full-chain` is the end-to-end run: New Game,
then Chapter 1, 2 and 3 back to back with the automatic hand-off left on, the credits card,
and the return to the main menu. The `--qa-shot` probes render one mini-game or the credits card at
1440x810 and print the frame cost so the 350 draw-call budget can be checked by eye.

The layout validator is the important one. It checks that zones never overlap, that
every building sits inside exactly one zone, that every door resolves to a scene and a
spawn, that every prop belongs to a zone or to its room, and that every building faces
the street. A failing map refuses to boot instead of shipping a broken one.

## Screenshots

| View | File |
| --- | --- |
| Village overview | `screenshots/map_village_overview.png` |
| Jalan Melati | `screenshots/map_road.png` |
| School gate | `screenshots/map_school_gate.png` |
| Classroom X-4 | `screenshots/map_classroom.png` |
| Church exterior | `screenshots/map_church.png` |
| Church interior | `screenshots/map_church_int.png` |
| Plan view | `screenshots/map_topdown.png` |
| Kinematics ride (Chapter 3) | `screenshots/qa/glbb.png` |
| Chemistry desk | `screenshots/qa/chem.png` |
| Entrance ticket | `screenshots/qa/quad.png` |
| Belt sorting | `screenshots/qa/conveyor.png` |
| Damp boards and dead machines | `screenshots/qa/fungi.png` |
| Manual recovery | `screenshots/qa/informatics.png` |
| Ending credits | `screenshots/qa/credits.png` |
| Village at the opening | `screenshots/qa/world.png` |
| HDD cutaway | `screenshots/qa/hdd.png` |
| Classroom with the player in frame | `screenshots/qa/classroom.png` |

## Documentation

- [STYLE.md](STYLE.md) — the visual rules every prop, texture and UI element follows.
- [STYLE_NOTES.md](STYLE_NOTES.md) — palette rationale, tuning values, reference audit.
- [docs/MAP_MANIFEST.md](docs/MAP_MANIFEST.md) — the map contract and its verification log.
- [docs/ASSET_MANIFEST.md](docs/ASSET_MANIFEST.md) — the asset contract.
- [CREDITS.md](CREDITS.md) — asset provenance.
- [`[ReadTheseFirst]/PLAN.md`]([ReadTheseFirst]/PLAN.md) — the phase plan and live checklist.
- [REPORT_TASK_5.md]([ReadTheseFirst]/REPORT_TASK_5.md) — Chapter 1 playtest fix evidence.
- [REPORT_TASK_6.md]([ReadTheseFirst]/REPORT_TASK_6.md) — Chapter 2 playtest fix evidence.
- [REPORT_TASK_7.md]([ReadTheseFirst]/REPORT_TASK_7.md) — Chapter 3 playtest fix evidence.
