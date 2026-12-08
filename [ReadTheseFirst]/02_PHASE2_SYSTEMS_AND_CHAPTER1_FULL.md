# WORKER PROMPT 2 — BOOT FLOW, CORE SYSTEMS & CHAPTER 1 (FULL)

> Paste this entire file into a fresh coding worker for **Phase 2 (Session 2 of 4)**.
> It is self-contained. Work **only** on Phase 2 deliverables; do **not** implement Chapter 2 or Chapter 3 story content or mini-games.

---

## 0. WHO YOU ARE & PROJECT CONTEXT

You are the **Gameplay Systems & Chapter 1 Developer** for **RUANG 10**, a linear 3D third-person narrative story game built in **Godot 4.7** (Forward+, Jolt Physics, native `1440×810` viewport).

Phase 1 (World Map, Buildings, 8 Cutaway Interiors, 58 Props, 18 Character Models, Textures, Icons, and 31 Audio Cues) has already been built and merged onto `main`. Your job in **Phase 2** is to bring the game to life with:
1. **Boot Intro (`"Ruang 10 presents"`), Main Menu, Settings, Save/Load, Pause Menu, and Dev Chapter-Jump Mode**.
2. **Core Gameplay Frameworks**: Cream UI system, Dialogue/Narration/Speech-Bubble engine, Quest & 3D Waypoint + Mini-Map tracker, Backpack Inventory HUD chip, Door/Interior Scene Transition Manager, Scripted Cutscene & Camera Director, Runtime NPC Actor Controller, and Bus-based Audio Manager.
3. **Chapter 1 ("The Technological Divide") Start to Finish**, integrating all Grade 12 educational subject beats (English Narrative Text, Geography Rural–Urban Spatial Analysis, Informatics Diagnostics, Mathematics Battery Derivative/Optimization, Physics Magnetic Field & Electromagnetic Induction in HDDs, and Chemistry Voltaic/Galvanic Cells in Lithium-Ion Batteries).

### Mandatory Reference Reading (Do This Before Editing Anything)
Read these files in order so every path, marker, helper, shader rule, and story beat is exact:
1. `[ReadTheseFirst]/01_WORLD_MAP_AND_ASSETS_UPDATED.md` (read-only reference — never edit or commit `[ReadTheseFirst]/`)
2. `[ReadTheseFirst]/Alur Game (Story) (1).pdf` and `[ReadTheseFirst]/Alur Game (Story).pdf` (storyline reference)
3. `[ReadTheseFirst]/Artikel Ilmiah R-10 KLS-12.pdf` (Grade 12 Physics HDD TP 12.5 material)
4. `[ReadTheseFirst]/Artikel Ilmiah R-10 KLS-12 (1).pdf` (Grade 12 Chemistry Voltaic Cell + Math optimization material)
5. `STYLE.md`, `STYLE_NOTES.md`, `project.godot`, `docs/MAP_MANIFEST.md`, `docs/ASSET_MANIFEST.md`
6. `scripts/style.gd`, `scripts/props.gd`, `scripts/player.gd`, `scripts/camera_rig.gd`, `scripts/hud.gd`, `scripts/indah_visual.gd`, `scripts/village_layout.gd`, `scripts/village_kit.gd`, `scripts/village_builder.gd`, `scripts/interior_room.gd`.

---

## 1. NON-NEGOTIABLE RULES

1. **English Only Everywhere:** Every single in-game text string, dialogue line, narration box, UI button, tooltip, setting, quest objective, sign, code comment, and documentation file **MUST be in English**.
   - **Only allowed Indonesian proper nouns/honorifics:** `RUANG 10`, `Indah Pradipta`, `SMAN 1 Suka Maju`, `Desa Suka Maju`, `Jalan Melati`, `Warung Bu Tini`, cast names (`Ibu Sri`, `Pak Darto`, `Bu Ratna`, `Bu Sari`, `Pak Hendra`, `Pak Joko`, `Pak Sigit`, `Pak Umar`, `Dimas`, `Ayu`, `Rizki`, `Sinta`), and honorifics (`Ibu`, `Bu`, `Pak`).
   - Note: Early Indonesian PDF drafts wrote `SDN Suka Maju 03` / `SMA Suka Maju 03` / `Indah Sari`, which Phase 1 officially updated and locked to **`Indah Pradipta`** and **`SMAN 1 Suka Maju`** (`VillageLayout.SCHOOL_NAME` and the 3D school gate sign). Always use **`Indah Pradipta`** and **`SMAN 1 Suka Maju`**.
2. **Strict Visual & Style Lock (`STYLE.md` & `docs/MAP_MANIFEST.md` §1):**
   - Preserve the **soft plush diorama** style, `1440×810` native viewport (`canvas_items`, `expand`), `2× MSAA`, `FXAA`. Never introduce pixelation, CRT filters, hard cast shadows, pure black (`#000000`), or neon colors.
   - Preserve the **40° FOV / −12° pitch / 6.1 m** third-person camera rig (`scripts/camera_rig.gd`, `query.collision_mask = 1`), blob shadows (`y >= 0.085`), and world-curve shader discipline (`curve_strength = 0.0007` outdoors, `0.0` in interiors and overview/topdown).
   - **Cream UI Language:** Rounded cream panels (`#FBF4E4` / `#FFFDF3`), soft brown text (`#5B4636`), warm tan borders (`#E7D9BE` / `#D9C9A8`), sage green accents (`#4FA277`), soft navy/slate `#2E3F63`, terracotta alerts (`#C0503E`), generous padding, `cursor_glove.png` visible when UI/menus capture pointer, no pixel fonts, no harsh black shadows.
   - Reuse existing `Style`, `VillageKit`, `VillageLayout`, and Phase 1 props/characters (`scenes/props/*.tscn`, `scenes/characters/*.tscn`, `textures/*.png`, `audio/*.wav`). Never restyle or delete Phase 1 assets or `scenes/legacy/*`.
3. **Preserve Phase 1 Verification CLI:** Keep `--view=`, `--shot=`, `--layout-check`, `--rain`, `--dusk`, `--night` working when `scenes/main.tscn` runs directly or when CLI args are passed at startup!
4. **No Premature Scope Creep:** Implement **Phase 2 ONLY** (Boot, Menus, Core Systems, and Chapter 1). Do **not** build Chapter 2 or Chapter 3 story scenes/mini-games, though `GameState`/`ChapterRunner` must support cleanly unlocking and loading Chapters 2 and 3 via `ResourceLoader.exists()` in later phases.

---

## 2. CRITICAL PHASE 1 INTEGRATION NOTES (FIX THESE CLEANLY)

Inspect the merged Phase 1 codebase first and handle these known technical realities:

1. **Avoid the Hidden Interior Physics Trap in `village_builder.gd`:**
   - Phase 1's `village_builder.gd` `_build_interiors()` instantiates all 8 rooms under `Interiors` at `Vector3.ZERO` and hides them (`visible = false`). In Godot 4 / Jolt Physics, **invisible `StaticBody3D` nodes still collide with the player** at `(0, 0, 0)` (right inside the Rice Terraces)!
   - **Fix in `village_builder.gd` + `SceneFlow`:** During normal gameplay, keep `_world` cached in memory and **remove `_world` from the scene tree (`remove_child(_world)`) when inside an interior**, and **only keep the single active interior room instantiated in the tree at `Vector3.ZERO`** (freeing it and re-adding `_world` when returning outside). For `--layout-check` and `--view=<interior>`, temporarily mount/validate rooms as Phase 1 expects so `LAYOUT OK` and all 19 `--view=` flags keep passing!
2. **Audio Loop Modes (`LOOP_FORWARD`):**
   - As documented in `docs/ASSET_MANIFEST.md` §5 and §12, the 13 looping WAV files (`music_village`, `music_school`, `music_hope`, `music_worry`, `music_ending`, `amb_village_day`, `amb_school_yard`, `amb_classroom`, `amb_corridor`, `amb_shed`, `amb_warehouse`, `sfx_conveyor_loop`, `sfx_typing_loop`) are sample-accurate seamless WAVs, but `.wav.import` may not have `edit/loop_mode=1` set yet.
   - In `AudioManager` (and/or by updating `.wav.import` metadata cleanly), when loading a looping `AudioStreamWAV`, enforce `wav.loop_mode = AudioStreamWAV.LOOP_FORWARD`, `wav.loop_begin = 0`, and if `wav.loop_end <= 0`, compute `wav.loop_end = wav.data.size() / 2` (16-bit mono = 2 bytes per sample) so loops never stop after one playthrough! Also replace Phase 1's placeholder `music_day.wav` + `ambience_waves.wav` in `village_builder.gd` with `AudioManager`!
3. **Controls Hint Accuracy:**
   - `project.godot` binds `overview` to `Tab` (`keycode 4194306`), whereas Phase 1's placeholder HUD text wrote `M overview`. Update the controls strip to show **`WASD  Move    Shift  Sprint    E  Interact    Tab  Overview    Esc  Pause`** (and optionally accept `M` too if helpful).
4. **Asset Path Verification:**
   - Check `docs/ASSET_MANIFEST.md` vs `docs/MAP_MANIFEST.md` in case any optional prop name in `village_builder.gd` differs slightly (e.g., `prop_bike_rack.tscn` vs `prop_bicycle_rack.tscn`, `prop_old_chair.tscn` vs `prop_plastic_chair.tscn`). Always verify exact paths on disk before referencing them; keep `VillageKit.place_prop()` fallback warnings clean.

---

## 3. EXACT PHASE 1 ANCHOR & ASSET CONTRACT REFERENCE

### Key World Coordinates & Markers (`scripts/village_layout.gd`)
- **Player Spawn (Exterior Start):** `(-79.0, 0.07, 2.0)`, `rotation.y = 0.0` (facing north `-Z` toward `Building_IndahHome`).
- **Zones:** `R1` Indah's home plot `(-92..-66, -34..+4)`, `R2` Neighbour lane `(-64..-44, -32..+4)`, `R3` Rice terraces `(-42..-4, -48..+4)`, `R4` School compound `(+4..+64, -48..+4)`, `R5` Post office `(+70..+90, -16..+4)`, `R6` Recycling yard `(+64..+94, +14..+40)`, `R7` Village green `(-96..+58, +14..+55)`, Street `Jalan Melati` (`Z +6..+12`).
- **Doors Used in Phase 2 / Core System (wire ALL 16 pairs in `VillageLayout.DOORS`):**
  - `Door_Village_to_IndahHome` `(-79, 0, -8.45)` <-> `Door_IndahHome_to_Village` `(0, 0, -3.96)` -> spawns `Spawn_IndahHome_1` `(0, 0, -3.1)` / `Spawn_IndahHome_2` `(-79, 0, -7.4)`
  - `Door_Village_to_ClassroomX4` `(11.5, 0, -17.95)` <-> `Door_ClassroomX4_to_Village` `(-5.96, 0, 1.2)` -> spawns `Spawn_ClassroomX4_1` `(-5, 0, 1.2)` / `Spawn_ClassroomX4_2` `(11.5, 0, -17)`
  - `Door_Village_to_Corridor`, `Door_Village_to_StaffRoom`, `Door_Village_to_BKRoom`, `Door_Village_to_ScienceLab`, `Door_Village_to_Warehouse`, `Door_Village_to_EWasteShed` and all their `*_to_Village` return doors (wired generically via `target_scene` and `target_spawn` metadata!).
- **Waypoints & CamShots:**
  - `Waypoint_SchoolGate` `(30, 0, 4)`
  - `CamShot_HomeRemote` cam `(-79, 4.2, 26)` -> look `(-79, 1.6, -8)`
  - `CamShot_SchoolExterior` cam `(30, 4.6, 34)` -> look `(30, 2.2, -4)`
  - `CamShot_HomeInterior` cam `(0, 2.35, 6.8)` -> look `(0, 0.9, -0.8)` (fov `42`)
  - `CamShot_ClassroomBack` cam `(0, 2.4, 7.4)` -> look `(3.9, 1.0, 2.9)` (fov `40`) (note `village_builder.gd` uses `(0, 2.45, 5.9)` -> `(0.2, 0.9, -2.0)` fov `46` when framing front-to-back; use `CamShot_ClassroomBack` or smooth angle on Indah at `R5_C6` `(3.875, 0, 2.9)`!).
- **Interior `indah_home.tscn` Anchors:**
  - `Spot_LivingRoom` `(0, 0, 0.4)`, `Spot_BoxUnmarked` `(1.6, 0.75, 2.35)`, `Spot_Notebook` `(1.2, 0.75, 2.35)`, `Spot_Laptop` `(3.9, 0.75, -2.4)`, `Spot_HDD` `(4.2, 0.75, -2.4)`, `Spot_Bag` `(-4.8, 0.58, 1.8)`, `Spot_TV` `(-2.4, 0.65, -3.0)`, `Spot_Newspaper` `(-1.1, 0.46, -0.7)`.
- **Interior `classroom_x4.tscn` Anchors:**
  - `Spot_SeatIndah` `(3.875, 0, 2.9)` (`Anchor_DeskTop_Seat_R5_C6` at y `0.75`), `Spot_Laptop` `(3.875, 0.75, 2.9)`, `Spot_HDD` `(4.12, 0.75, 2.75)`, `Spot_Notebook` `(3.40, 0.75, 2.9)`, `Spot_Bag` `(3.875, 0.58, 3.32)`, `Spot_TeacherDesk` `(0, 0, -3.0)`, `Spot_Blackboard` `(0, 0, -3.9)`, `Spot_WallMap` `(-2.8, 1.6, -3.9)`, `Spot_NoticeBoard` `(-5.7, 1.5, -1.0)`, `Spot_Router` `(5.88, 2.30, -2.60)`, `Spot_NPC_BuRatna_Class` `(0, 0, -2.4)`, `Spot_NPC_Sinta_Class` `(3.9, 0, -2.4)`.
- **NPCs & Props:**
  - Characters (`scenes/characters/<id>.tscn`): `indah`, `ibu_sri`, `pak_darto`, `bu_ratna`, `pak_umar`, `dimas`, `ayu`, `rizki`, `sinta`, `student_a`, `student_b`, `student_c`, `neighbour_a`, `neighbour_b`. Each has `Body`, `Head`, `Face` (`Sprite3D`), `ArmL`, `ArmR`, `LegL`, `LegR`, `BlobShadow`.
  - Props (`scenes/props/prop_<name>.tscn`):
    - `prop_box_unmarked` (`Lid`, `Tape`)
    - `prop_laptop_old` (`Lid`, `Base`, `Screen`, `Keyboard`, `Sticker`)
    - `prop_laptop_good` (`Lid`, `Screen`)
    - `prop_hdd_exploded` (`CaseTop`, `CaseBottom`, `Platter_1`, `Platter_2`, `Spindle`, `ActuatorArm`, `ReadHead`, `Magnet`, `PCB`, `Chip_1`, `Chip_2`, `SATA`, `Screw_1..6`)
    - `prop_hdd_assembled`, `prop_battery_swollen` (`Cell`), `prop_router` (`LED_1..4`, `AntennaA`, `AntennaB`), `prop_wall_map` (`Poster`), `prop_notebook` (`Cover`, `Pages`, `Pencil`), `prop_school_bag` (`Flap`, `Pocket`), `prop_blackboard` (`Board`, `Tray`).
  - Icons (`textures/icon_*.png`): `icon_bag`, `icon_notebook`, `icon_pencil_case`, `icon_laptop_old`, `icon_laptop_good`, `icon_book`, `icon_board`, etc.
  - Faces (`textures/face_*.png`): `face_indah_neutral`, `face_indah_happy`, `face_indah_worried`, `face_indah_sad`, `face_indah_determined`, `face_adult_kind`, `face_adult_strict`, `face_teen_smug`, `face_teen_sorry`, `face_student_neutral`, `face_blink`, `face_happy`, `face_surprised`.
  - Audio (`audio/*.wav`): `music_village`, `music_school`, `music_hope`, `music_worry`, `amb_village_day`, `amb_school_yard`, `amb_corridor`, `amb_classroom`, `sfx_ui_blip`, `sfx_ui_confirm`, `sfx_blip`, `sfx_page`, `sfx_bell_school`, `sfx_laptop_open`, `sfx_typing_loop`, `sfx_fan_spinup`, `sfx_hdd_spin`, `sfx_hdd_click`, `sfx_notification`, `sfx_footstep_dirt`, `sfx_footstep_cement`, `sfx_footstep_wood`.

---

## 4. CORE SYSTEMS TO BUILD

### 4.1 `project.godot` Autoloads & Boot Entry
Register Autoloads cleanly in `project.godot`:
1. `GameState` (`res://scripts/autoload/game_state.gd`)
2. `AudioManager` (`res://scripts/autoload/audio_manager.gd`)
3. `SaveManager` (`res://scripts/autoload/save_manager.gd`)
4. `DialogueManager` (`res://scripts/autoload/dialogue_manager.gd`)
5. `QuestManager` (`res://scripts/autoload/quest_manager.gd`)
6. `SceneFlow` (`res://scripts/autoload/scene_flow.gd`)
7. `CutsceneDirector` (`res://scripts/autoload/cutscene_director.gd`)

Set `run/main_scene="res://scenes/boot/boot_intro.tscn"`.
**Important CLI Pass-Through:** In `boot_intro.gd` `_ready()`, check `OS.get_cmdline_user_args()`. If `--layout-check`, `--view=`, or `--shot=` is present, immediately `get_tree().change_scene_to_file("res://scenes/main.tscn")` on frame 1 so Phase 1 staging/validation commands continue to run identically!

### 4.2 Boot Intro, Main Menu, Settings, Pause & Dev Mode
1. **`scenes/boot/boot_intro.tscn` + `scripts/boot/boot_intro.gd`:**
   - Warm dark-cream backdrop (`#2B241E` or warm dawn gradient) fading cleanly into centered cream title card: **`Ruang 10 presents`** (2.6–3.0 s hold, skippable after 0.5 s via `E`, `Space`, or left-click) -> smooth fade into Main Menu.
2. **`scenes/boot/main_menu.tscn` + `scripts/boot/main_menu.gd`:**
   - Renders a live 3D background vista of **Desa Suka Maju** (e.g., an overview angle overlooking `Building_IndahHome`, `R3` rice terraces, `Jalan Melati`, and `SMAN 1 Suka Maju` with drifting clouds and world curve active, or a clean non-interactive `VillageMenuBg` wrapper using `village_builder.gd` with player hidden and camera framed gracefully).
   - Cream-styled left/center menu panel (`CreamUI`):
     - Game Title: **`RUANG 10`** + subtitle *"A Story of Access, Empathy, and Renewal"*.
     - **Play** (starts fresh at Chapter 1 Beat 1.1).
     - **Continue** (enabled when `SaveManager.has_save()`, shows saved Chapter & Objective).
     - **Chapter Select / Dev Mode** (panel showing Chapters 1, 2, 3 and Beat jump buttons when Dev Mode is toggled ON — Chapters 2 & 3 automatically detect `ResourceLoader.exists("res://scripts/chapters/chapter2_director.gd")` / `chapter3_director.gd` and show `"Locked / Coming in Phase 3"` until those files exist, unless Dev Mode inspects available beats!).
     - **Settings** (opens Settings overlay).
     - **Quit** (`get_tree().quit()`).
   - `music_village.wav` plays gently on the menu.
3. **`scenes/ui/settings_menu.tscn` & `scenes/ui/pause_menu.tscn`:**
   - **Settings (`user://settings.cfg`):** Master Volume, Music Volume, Ambience Volume, SFX Volume sliders; Window Mode (Windowed `1440×810` / Fullscreen); Text Speed (`Normal` / `Fast` / `Instant`); Controls Reference table (`WASD`, `Shift`, `Space`, `E`, `Tab`, `Esc`).
   - **Pause Menu (`Esc` during free roam):** Resume, Save Game, Settings, Dev Tools / Chapter-Beat Jump (toggleable), Return to Main Menu, Quit.

### 4.3 `CreamUI` (`scripts/ui/cream_ui.gd`) & Shared HUD (`scenes/ui/game_hud.tscn`)
- `CreamUI` (`class_name CreamUI`) provides factory functions for consistent rounded cream panels (`#FFFDF3` / `#FBF4E4`), tan borders (`#E7D9BE`, `3 px`), rounded corners (`18–26 px`), soft brown labels (`#5B4636`), hover/focus states (`sfx_ui_blip` on hover, `sfx_ui_confirm` on press), and `cursor_glove.png` management.
- Persistent **Game HUD** (`group "ui"` compatible with `scripts/player.gd`'s `dialogue_open` and `set_prompt()`!):
  - **Bottom-Left Controls Strip:** Compact cream pill (`WASD Move • Shift Sprint • E Interact • Tab Overview • Esc Pause`).
  - **Bottom-Right Chapter Badge:** Cream pill displaying e.g. `Chapter 1 — The Technological Divide`.
  - **Top-Left Backpack Inventory Chip:** Uses `res://textures/icon_bag.png` (`36×36`) + horizontal row of small cream slots showing carried item icons (`textures/icon_*.png`) with short English hover/label name (e.g., `Notebook`, `Used Laptop`). Hidden when backpack is empty or during full-screen overlays.
  - **Top-Right Quest & Waypoint Tracker:** Active Objective title + bullet sub-step + directional compass arrow & distance in metres (`"42 m → SMAN 1 Suka Maju"`), plus optional toggleable compact **Mini-Map (`M` key)** rendering a clean cream schematic of `Desa Suka Maju` zones (`R1..R7`), `Jalan Melati`, Indah's position dot, and the active quest pin!
  - **Bottom-Center Interact Prompt Pill:** `"E  <Prompt>"` driven smoothly by `player.gd`.

### 4.4 `DialogueManager`, Narration, Choice Pills & World Speech Bubbles
- **Main Dialogue Box:** Cream rounded card at bottom-center (`~880 px` wide, auto-wraps cleanly at `1440×810` and narrower screens). Shows speaker name badge (color-coded sage green for friends/family, warm navy for teachers, brown for Indah), optional character portrait/expression badge, typewriter text (`sfx_blip.wav` gentle pip), `[E / Space]` continue bounce indicator.
- **Narration Banner:** Soft cream top/bottom translucent ribbon for narrator lines (e.g., Orientation/Complication/Resolution narrative text in English).
- **Choice Pills:** 2–4 clean cream buttons for player responses or simple checks (`sfx_ui_confirm`).
- **World Ambient Speech Bubbles (`spawn_world_bubble(target_node, text, duration)`):** Small rounded cream pill projected into screen space above an NPC's head (`Head` + `0.55 m`) or `Label3D`/Canvas control so background students (`StudentA`, `StudentB`, `Rizki`, etc.) can visibly chat in bubbles without freezing player movement!

### 4.5 `SceneFlow`, Door Transitions, & Room Management
- **`SceneFlow`:**
  - Provides `fade_out(duration)`, `fade_in(duration)`, `show_title_card(title, subtitle, hold_sec)` (centered crisp typography over dark warm screen `#1E1915`, used for `"CHAPTER 1"`, `"A few days later..."`, `"Exam Day"`, `"Next Day"`, `"FIN — CHAPTER 1"`).
  - **Universal Door Wiring:** On entering exterior (`main.tscn`) or any interior room, scans `get_tree().get_nodes_in_group("door")`. For each `Door_*` `Marker3D`, creates/attaches an `InteractableDoor` helper joining `"interactable"` with `prompt_text = "Enter <Place>"` / `"Go Outside"` and `interact()` triggering `transition_through_door(door_marker)`.
  - **Physics-Clean Room Swap:**
    - When entering an interior (`target_scene = "res://scenes/world/interiors/<room>.tscn"`): fades out -> removes `_world` from tree cleanly (`remove_child(_world)` keeping it cached!) -> instantiates `target_scene` at `Vector3.ZERO` -> sets interior environment (`BG_COLOR #F4EBDD`, ambient `#F4EBDD @ 0.95`, fog off, `sun`/`fill`/`rain` off, `curve_strength = 0.0`) -> moves `Player` to `target_spawn` (`Spawn_<Room>_1`) + resets `CameraPivot` -> updates `AudioManager` ambience (`amb_classroom`, etc.) -> emits `room_entered(room_id, room_root)` -> fades in!
    - When exiting an interior (`target_scene = "res://scenes/main.tscn"`): fades out -> frees active interior room -> re-adds `_world` to tree -> restores exterior environment & `curve_strength = 0.0007` -> places `Player` at `target_spawn` (`Spawn_<Room>_2`) facing south (+Z, `rotation.y = PI`) -> resets `CameraPivot` -> updates `AudioManager` -> emits `village_entered(world_root)` -> fades in!
  - **Story Door Gating:** Allows active chapter director to set custom lock messages on doors not yet needed or temporarily locked during a scene (e.g. `"I should check my desk first before leaving."`).

### 4.6 `CutsceneDirector`, `NPCActor` & `Player` Integration
- **`CutsceneDirector`:**
  - `begin_cutscene()` / `end_cutscene()`: Calls `player.set_controls(false)`, pauses free-roam prompts, manages camera via `CameraPivot.debug_frame(pos, look, fov)` or smooth camera tweens, restores `rig.debug_freeze = false` + `rig.reset()` on `end_cutscene()`!
  - Helper coroutines: `tween_camera(from_pos, from_look, to_pos, to_look, duration, fov)`, `move_actor_to(actor_node, target_pos, speed)`, `face_towards(actor_node, target_pos)`.
- **`NPCActor` (`scripts/systems/npc_actor.gd`):**
  - Wraps/attaches to Phase 1's `Character_<Id>` `Node3D` nodes (`NPC_BuRatnaClass`, `NPC_Dimas`, etc.) without breaking `.tscn` files:
    - Drives idle breathing (`Body` bob, `Head` micro-sway), walking swing (`LegL`, `LegR`, `ArmL`, `ArmR`), automatic `face_blink.png` blink timer, `set_expression(tex_name)` on `Head/Face` (`Sprite3D`), smooth yaw turning toward Indah, and `"interactable"` group registration with `get_prompt_text()` and `interact()` callback!
- **Footstep Audio in `player.gd` (Minimal Clean Hook):**
  - Add gentle footstep cadence (`sfx_footstep_dirt.wav` on village ground/paths, `sfx_footstep_cement.wav` on school forecourt/corridor/classroom/lab, `sfx_footstep_wood.wav` on home floor/porch/bridge) routed through `AudioManager.play_sfx()`, plus `Player` `set_expression()` pass-through to `indah_visual.gd`.

### 4.7 `ChapterRunner` Hookup (Clean Seam for Phases 3 & 4)
Create `scripts/chapters/chapter_runner.gd` (or method inside `GameState`) mapping:
```gdscript
const CHAPTER_SCRIPTS := {
    1: "res://scripts/chapters/chapter1_director.gd",
    2: "res://scripts/chapters/chapter2_director.gd",
    3: "res://scripts/chapters/chapter3_director.gd",
}
```
When starting or continuing Chapter `N`, check `ResourceLoader.exists(CHAPTER_SCRIPTS[N])`, instantiate it, and attach it cleanly to the active gameplay root.

---

## 5. CHAPTER 1 — "THE TECHNOLOGICAL DIVIDE" (COMPLETE WALKTHROUGH & SUBJECT INTEGRATION)

Build `scripts/chapters/chapter1_director.gd` + `scripts/dialogue/chapter1_dialogue.gd` + Chapter 1 mini-game modules (`scripts/minigames/ch1_*.gd`) covering **every beat below from start to finish**:

### Beat 1.1 — Chapter Title & Opening Cutscene (`R1` Indah's Home)
- **Transition:** Black screen -> **`CHAPTER 1`** / *The Technological Divide* -> fade in to `main.tscn` (`SKY_DAY`, morning sun `#FFE8C0` energy `0.95`, `music_village.wav`, `amb_village_day.wav`).
- **Cutscene (`CamShot_HomeRemote`):**
  - Indah spawns inside/at `Door_Village_to_IndahHome` `(-79, 0, -8.45)` wearing her navy school bag and walks calmly out onto her home path `(-79, 0, 2.0)`.
  - Camera holds on `CamShot_HomeRemote` (`(-79, 4.2, 26)` -> `(-79, 1.6, -8)`), framing her modest plot on the western edge of `Desa Suka Maju`, neighboring houses, rice terraces, and the faint city skyline far to the east.
  - **English Narrative Text (Orientation — `B.Ing TL`):**
    1. *"In a small village at the edge of the city lives a sixteen-year-old student named Indah Pradipta."*
    2. *"Her parents work tirelessly every day just to meet basic household needs. Even so, Indah studies hard and dreams of proving herself at SMAN 1 Suka Maju."*
  - Cutscene ends cleanly; camera blends behind Indah (`(-79, 0.07, 2.0)` facing `Waypoint_SchoolGate` / north-east).

### Beat 1.2 — Walk to SMAN 1 Suka Maju (`R1` -> `Jalan Melati` -> `Waypoint_SchoolGate`)
- **Quest:** *"Follow Jalan Melati east to SMAN 1 Suka Maju."* (Waypoint beacon at `Waypoint_SchoolGate` `(30, 0, 4)`).
- **World NPCs & Optional Flavor:**
  - `Spot_Bicycle` (`Prop_Bicycle`): *"Dad repaired the chain last week—today I'm walking with time to spare."*
  - `NPC_NeighbourA` (`(-52, 0, -6)`): *"Off to school early again, Indah? Have a great day!"*
  - `NPC_NeighbourB` (`(-58, 0, -12)`): *"Keep up the hard work, Indah."*
  - `NPC_PakUmar` (`(22, 0, 2.4)` at Guard Post): *"Good morning, Indah! Almost assembly time—Class X-4 is waiting inside Wing A."*

### Beat 1.3 — School Exterior Reveal, Geography Map Beat, & Teacher Announcement (`classroom_x4.tscn`)
- Reaching `Waypoint_SchoolGate` triggers `CamShot_SchoolExterior` (`(30, 4.6, 34)` -> `(30, 2.2, -4)`) with `sfx_bell_school.wav` and `music_school.wav` + `amb_school_yard.wav`:
  - Narrator: *"At SMAN 1 Suka Maju, students gather beneath the terracotta roofs—some already carrying sleek laptops in padded sleeves."*
- Yard/Corridor NPCs show ambient speech bubbles (`StudentA`, `StudentB`, `Rizki`, `StudentC`, `Dimas`, `Ayu`).
- **Quest:** *"Enter Wing A (`Door_Village_to_ClassroomX4`) and take your seat in Classroom X-4 (back row, window side)."*
- Inside `classroom_x4.tscn` (`amb_classroom.wav`, `FanPivot_A` & `FanPivot_B` spinning):
  - **Grade 12 Geography Beat (`Spot_WallMap` — `Prop_WallMap`, `ch1_geography_map.gd`):**
    - Before/when approaching the front wall map (or triggered automatically as Indah passes `Spot_WallMap` / optional interactive step required before sitting), open a crisp cream **Geography Spatial Study Panel** over `Prop_WallMap` (`Desa Suka Maju` <-> `Kota`):
    - Explains **Rural–Urban Spatial Interaction (`Desa–Kota`)**: how `Desa Suka Maju` relies on agriculture (`R3` rice terraces) while digital infrastructure, fiber hubs, and electronics retail cluster in `Kota` (the eastern city skyline), creating both economic interdependence and a **digital access gap** for peripheral students like Indah. Includes a quick 1-question check or interactive map-pin inspection (`Village Edge`, `Jalan Melati Corridor`, `City Hub`) to earn a `"Spatial Note"` in her notebook!
  - **Seat Cutscene (`Spot_SeatIndah` / `Anchor_DeskTop_Seat_R5_C6` `(3.875, 0, 2.9)`):**
    - Camera frames Indah at her back-row, window-side seat (`CamShot_ClassroomBack` adjusted to show Indah at `R5_C6` and `Bu Ratna` at `Spot_NPC_BuRatna_Class` `(0, 0, -2.4)`).
    - `Bu Ratna` addresses Class X-4 (with speech bubble + dialogue box):
      - *"Good morning, Class X-4. Starting next week, our semester examination will move to a digital testing system. Every student must bring a working laptop."*
    - `Sinta` (`Spot_NPC_Sinta_Class`, `(3.9, 0, -2.4)`) nods dutifully; `Dimas` and `Rizki` murmur excitedly about specs.
    - Indah's expression shifts to `worried`: *"A laptop... for next week's test? Where would my parents ever find money for that?"*

### Beat 1.4 — Walk Home & Parents' Promise (`classroom_x4` -> `R1` -> `indah_home.tscn`)
- **Quest:** *"Leave class and head home to tell Ibu Sri and Pak Darto."*
- Neutral yard/corridor NPC interactions on the way out (`Dimas`: *"Wait, you don't have a laptop yet? Better ask your parents quick."*, `Ayu`: *"Hey Indah, let me know if you need notes!"*, `Bu Ratna`: *"Remember, prepare your devices early so there are no surprises."*).
- Entering `Door_Village_to_IndahHome` triggers a warm living-room cutscene at `Spot_LivingRoom` with `Ibu Sri` (`ibu_sri`, `face_adult_kind.png`) and `Pak Darto` (`pak_darto`).
- Indah hesitantly shares the school announcement. Pak Darto rests a gentle hand on the table; Ibu Sri smiles reassuringly:
  - `Pak Darto`: *"Education matters most, Indah. Your mother and I will work extra shifts and figure something out before your exam."*
  - `Ibu Sri`: *"You just keep studying with all your heart."*

### Beat 1.5 — "A Few Days Later..." & Opening the Unmarked Box (`indah_home.tscn`)
- **Title Card Transition:** Fade to black -> **`A few days later...`** -> fade in to `indah_home.tscn` (`Spot_LivingRoom`, `music_hope.wav`).
- **Cutscene:** `Pak Darto` and `Ibu Sri` walk in from the doorway carrying `Prop_BoxUnmarked` (`Spot_BoxUnmarked` `(1.6, 0.75, 2.35)`).
- Indah asks what it is; Pak Darto gently slides it forward. Camera focuses on `Prop_BoxUnmarked` -> `Tape` peels / `Lid` opens -> `Prop_LaptopOld` (`#4C5259` thick chassis, cloud sticker on lid) is revealed!
- Indah (`face_indah_happy.png`): *"A laptop! Even if it's second-hand, it's mine... Thank you so much, Ibu, Bapak!"*

### Beat 1.6 — Bedroom Laptop Inspection + Informatics, Math, Physics (HDD) & Chemistry (Voltaic Cell) (`Spot_Laptop`, `Spot_HDD`)
- **Quest:** *"Take the used laptop to your bedroom study desk (`Spot_Laptop`) and check its condition."*
- Interact with `Prop_LaptopOld` at `(3.9, 0.75, -2.4)` (`sfx_laptop_open.wav`).
- **Montage:** Clock/light gently shifts slightly while `sfx_typing_loop.wav` & `sfx_fan_spinup.wav` play as Indah studies for several hours. Then she notices sluggish storage and rapid battery drain.
- **Interactive System Inspector (`ch1_laptop_inspector.gd` — Informatics + Grade 12 Math Optimization):**
  - Cream laptop OS diagnostic window opens:
    1. **Storage Tab:** Displays **SSD (64 GB — Healthy, Active)** vs **HDD (500 GB — Read Error / Not Detected)** + triggers `sfx_hdd_click.wav`!
    2. **Battery & Mathematics Optimization Tab (`Artikel Ilmiah R-10 KLS-12 (1).pdf` Item 4):** Shows degraded **Battery Health: 48%**, live **Discharge Curve $C(t)$ & Voltage $V(t)$**, **Derivative Drain Rate $dC/dt$**, and an interactive slider/choice to pick the **optimal power-saving CPU mode (stationary point maximizing remaining exam runtime)** so the battery lasts through a 90-minute test!
- **Seamless 3D Cutscene — Exploded Laptop Components (`Prop_HDD_Exploded` + Voltaic Cell Visualization):**
  1. **Part A — Physics (TP 12.5: Magnetic Field & Electromagnetic Induction in HDD — `ch1_hdd_physics_demo.gd`):**
     - `Prop_LaptopOld` fades/splits and camera glides smoothly into an interactive/guided close-up of **`Prop_HDD_Exploded`** positioned cleanly above `Spot_HDD` (`CaseTop` rises, `Screw_1..6` hover cleanly):
     - **Real-Time Simulation (`Artikel Ilmiah R-10 KLS-12.pdf` p.1–3):**
       - `Platter_1` & `Platter_2` spin around `Spindle` (`sfx_hdd_spin.wav`) with visible concentric ferromagnetic tracks displaying animated **North (warm red)** and **South (cool blue)** magnetic polarity segments.
       - `ActuatorArm` + `ReadHead` sweep across the platter driven by `Magnet` (**Voice Coil Motor**).
       - **3-Step Guided Explanation Tabs / Auto-Beat:**
         - *1. Ferromagnetic Storage:* Millions of microscopic magnetic domains store binary `0` and `1` by magnetic pole orientation.
         - *2. Writing (Electromagnetism):* Current through the `ReadHead` coil generates a magnetic field to align domain polarity on the spinning platter.
         - *3. Reading (Faraday's Law & GMR):* As magnetized domains pass beneath `ReadHead`, changing magnetic flux ($\Delta\Phi$) induces an electrical voltage pulse—shown on a **live induced-voltage signal graph** in the cream HUD—detected by a **Giant Magnetoresistance (GMR)** sensor and decoded back into digital bits!
       - Clicking `"Test Indah's Damaged Drive"` plays `sfx_hdd_click.wav` (`ActuatorArm` stutters) explaining why the mechanical HDD failed, whereas her solid-state **SSD** stores charge electronically with no moving parts!
  2. **Part B — Chemistry (Voltaic / Galvanic Cell in Lithium-Ion Battery — `ch1_battery_chem_demo.gd`):**
     - Camera transitions smoothly to a close-up of the laptop's lithium-ion battery module (`Prop_BatterySwollen` / clean schematic cutaway overlay on cream card synced with 3D model):
     - **Animated Redox Simulation (`Alur Game (Story) (1).pdf` p.3 & `Artikel Ilmiah R-10 KLS-12 (1).pdf`):**
       - Shows **Anode (−)**, **Electrolyte**, **Cathode (+)**, and **External Laptop Circuit**:
         - **Spontaneous Redox Reaction:** Oxidation at the anode releases electrons; reduction at the cathode accepts them, converting **chemical energy -> electrical energy**.
         - Animated $\text{Li}^+$ ions flow through the electrolyte from **anode -> cathode** during discharge while electrons ($e^-$) flow through the **external circuit** to power the laptop!
         - **Degradation & Environmental Responsibility:** Explains that used electrodes lose capacity over cycles (causing fast battery drain) and contain lithium, nickel, and cobalt—so old batteries must eventually be recycled safely rather than discarded carelessly.
- Indah smiles thoughtfully (`determined`): *"My HDD can't read and my battery drains fast—but the SSD still runs, and with power-saving mode tuned, I can still take the test!"*

### Beat 1.7 — "Exam Day": Packing, Classroom Exam & Connection Drops
- **Title Card:** Fade to black -> **`Exam Day`** -> fade in at `indah_home.tscn` (`SKY_DAY`).
- **Quest 1:** *"Pack your notebook (`Spot_Notebook`), pencil case, and used laptop (`Spot_Laptop`) into your school bag (`Spot_Bag`), then head to Classroom X-4."*
  - Interacting with each item adds its `icon_*.png` (`icon_notebook`, `icon_pencil_case`, `icon_laptop_old`, `icon_bag`) to the top-left Backpack Inventory chip!
- **Walk to Classroom X-4 & Exam Cutscene (`Spot_SeatIndah`):**
  - Sitting at `Spot_SeatIndah` (`R5_C6`) switches to `CamShot_ClassroomBack`: surrounding desks now display shiny `Prop_LaptopGood` models while Indah opens `Prop_LaptopOld`.
  - Indah (inner monologue): *"Almost everyone has a faster laptop... Stay calm, Indah. You came to take the exam, not compare belongings."*
  - **Interactive Exam & Connection Drops (`Prop_Router` at `Spot_Router`):**
    - `Bu Ratna`: *"You may begin!"* (`sfx_typing_loop.wav` softly).
    - A clean cream **Digital Exam Card** appears with 3 short narrative/school quiz questions (accessible & encouraging). Twice mid-exam, `Prop_Router` LEDs (`LED_1..4`) blink amber/red (`sfx_notification.wav` / disconnect alert): **"Wi-Fi Disconnected — Older adapter lost signal!"** Player stays calm, clicks **`Reconnect`** (or presses `E`), waits 1.5 s, and finishes answering before `sfx_bell_school.wav` rings!
- **Post-Exam Quest:** *"Pack your laptop back into your bag (`Spot_Laptop`, `Spot_Bag`) and walk out of the school gate."*

### Beat 1.8 — "Next Day", Highest Score Reveal & Chapter 1 Finale
- Exiting the school gate triggers **`Next Day`** title card -> morning at `indah_home.tscn`.
- **Quest:** *"Pack your bag and return to your seat in Classroom X-4 for the exam results."*
- Sitting at `Spot_SeatIndah` triggers the results cutscene (`music_hope.wav`):
  - `Bu Ratna` (`Spot_NPC_BuRatna_Class`): *"I have graded yesterday's digital exam. Everyone worked hard—and the highest score in Class X-4 belongs to... Indah Pradipta!"*
  - `Ayu` and `Sinta` smile and clap (`face_happy.png`); `Dimas` stares in disbelief (`face_teen_smug.png`); Indah beams (`face_indah_happy.png`) thinking of her parents.
- **Chapter 1 Ending Sequence:**
  - Fade to black -> **`FIN — CHAPTER 1`** (hold 2.5 s, fade out) -> fade in **Moral Value Card**:
    > *"Expensive facilities do not define the limits of anyone's achievement. With inclusive digital access and genuine determination, everyone deserves an equal chance to succeed."*
  - Press `E` / Click **`Continue`** -> saves Chapter 1 completion via `SaveManager`:
    - If `ResourceLoader.exists("res://scripts/chapters/chapter2_director.gd")`, proceeds directly into Chapter 2; otherwise shows a warm cream `"Chapter 1 Complete! Returning to Main Menu (Chapters 2 & 3 unlock in Phases 3–4)."` card and returns cleanly to Main Menu.

---

## 6. VERIFICATION & DEFINITION OF DONE

Run every check yourself in Godot 4.7 headless/graphical mode (never weaken checks or fabricate outputs):
1. `godot --headless --path . --quit` -> exit 0, zero script errors, zero missing resource errors.
2. `godot --headless --path . --quit-after 120 -- --layout-check` -> still prints **`LAYOUT OK`** with 0 failures!
3. Regression check: `--view=default`, `--view=classroom`, `--view=home_int` render cleanly without errors; `scenes/debug/prop_gallery.tscn -- --validate` prints `GALLERY OK`.
4. **End-to-End Phase 2 Playthrough Verification (via script/automated test + live playthrough):**
   - Boot intro `"Ruang 10 presents"` -> Main Menu -> Settings (adjust volume, save/reload settings) -> Play Chapter 1.
   - Verify all door transitions (`IndahHome` <-> `Village`, `ClassroomX4` <-> `Village`, plus all other 6 rooms enter/exit cleanly without phantom colliders at `(0,0,0)`!).
   - Verify every Chapter 1 beat (1.1 through 1.8): Geography WallMap study card, Laptop Diagnostics (SSD vs HDD + Battery optimization derivative graph), Exploded HDD Physics cutscene (spinning platters, moving actuator arm, North/South poles, induced voltage waveform), Lithium-Ion Voltaic Cell Redox visualization, Exam Day packing + Wi-Fi disconnect reconnects, Next Day top score announcement, `FIN — CHAPTER 1`, Moral Value Card, Save/Load, and Dev Mode Chapter/Beat Jump!
5. **Style & Language Audit:** Zero non-English UI/dialogue strings outside allowed proper nouns; cream UI palette and 1440×810 legibility preserved; zero Phase 2/3 scope creep.

### Final Report Required
Report: every created/edited file, exact headless check & `--layout-check` outputs, verification walkthrough results across all Chapter 1 beats and systems, and any remaining limitations.
