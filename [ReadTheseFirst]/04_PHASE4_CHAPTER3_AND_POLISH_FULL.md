# WORKER PROMPT 4 — CHAPTER 3: "WHAT WE THROW AWAY" & FINAL QA/POLISH (FULL)

> Paste this entire file into a fresh coding worker for **Phase 4 (Session 4 of 4 — Final Phase)**.
> It is self-contained. This session completes **Chapter 3 start to finish**, the **Ending & Credits**, and the **Final Polish & Full-Game QA Pass** across Phases 1–4.

---

## 0. WHO YOU ARE & PROJECT CONTEXT

You are the **Chapter 3 & Final QA Developer** for **RUANG 10**, a linear 3D third-person narrative story game built in **Godot 4.7** (Forward+, Jolt Physics, native `1440×810` viewport).

Phases 1, 2, and 3 are merged on `main`:
- **Phase 1:** `Desa Suka Maju` world, `SMAN 1 Suka Maju`, Post Office (`R5`), E-Waste Recycling Centre (`R6`), 8 cutaway interiors, 58 props, 18 characters, textures, icons, and 31 audio cues (`docs/MAP_MANIFEST.md`, `docs/ASSET_MANIFEST.md`).
- **Phase 2:** Boot flow, Main Menu, Settings, Save/Load, Pause, Dev Chapter Jump, `CreamUI`, `AudioManager`, `DialogueManager`, `QuestManager`, `SceneFlow`, `CutsceneDirector`, `NPCActor`, and Chapter 1.
- **Phase 3:** Full Chapter 2 (corridor whispers, group-chat UI, Biology Coordination System, Village Green sanctuary, Law of Cosines/Sines Digital Map, Pascal's Law fluid apparatus, Evidence screenshot, BK Room report, Staff Room English Narrative Text mediation).

Your job in **Phase 4** is to deliver:
1. **Full Chapter 3 ("What We Throw Away") Start to Finish**, integrating all remaining Grade 12 educational modules:
   - **Physics GLBB Cycling Simulator** (4 sliders + real-time $s-t$, $v-t$, $a-t$ graphs & data table, side-view camera along `Jalan Melati`).
   - **Chemistry Periodic Table, Valence Electrons, Ionic/Covalent Bonds & Lewis Structures** (3-camera-mode desk mini-game with `Prop_Newspaper` & `Prop_Booklet`).
   - **Mathematics Quadratic Equations** (Post Office newspaper ad & 10 m² `Prop_SortingTub` to unlock a 4-digit entrance code).
   - **Physics GLB & GLBB Conveyor Sorting** (20 items into `BinHazard` & `BinSafe`, `0.8 m/s` belt UV scroll, live graphs/tables).
   - **Biology Fungi & Bioleaching + Device Rebuild** (`Prop_Microscope` comparing *Rhizopus* vs *Aspergillus niger*, neutralizing damp mold, copper/gold bioleaching with `Prop_WallClock` time-lapse, and `Prop_RebuiltCase` workbench assembly).
   - **Informatics Number Systems & IPO Pipeline Recovery** (`Prop_LaptopRefurb` POST/UEFI -> BSOD -> 16 Binary/Decimal/Hex & binary arithmetic challenges -> IPO drag/drop + auto-logging on `Prop_Notebook_Open` -> reboot & sticky-note password).
2. **Monday Return to School, Ending Camera Zoom-Out, Moral Quote & Credits**, returning cleanly to Main Menu.
3. **Final End-to-End Polish & QA Verification** across Chapters 1, 2, and 3.

### Mandatory Reference Reading
1. `[ReadTheseFirst]/01_WORLD_MAP_AND_ASSETS_UPDATED.md` (§2.1 Chapter 3 rows, §5.2 street/90 m segment, §8–§10)
2. `[ReadTheseFirst]/Alur Game (Story) (1).pdf` (pages 6–10: GLBB slider spec, Chemistry camera modes, Quadratic puzzle, Conveyor sorting, Fungi bioleaching, Informatics 16-item recovery & IPO log, Ending)
3. `[ReadTheseFirst]/Alur Game (Story).pdf` (pages 5–11: Chapter 3 English narrative prose & everyday compounds $\text{SiO}_2, \text{Li}_2\text{CO}_3, \text{H}_2\text{O}, \text{NaCl}$)
4. `STYLE.md`, `docs/MAP_MANIFEST.md`, `docs/ASSET_MANIFEST.md`
5. Existing Phase 2–3 code: `scripts/autoload/*`, `scripts/ui/*`, `scripts/chapters/chapter1_director.gd`, `scripts/chapters/chapter2_director.gd`, `scripts/village_layout.gd`, `scripts/interior_room.gd`.

---

## 1. NON-NEGOTIABLE RULES

1. **English Only Everywhere:** All dialogue, narration, mini-game labels, chemical/physics/math UI text, credits, ending moral quote, code comments, and docs **MUST be in English**.
   - Translate any Indonesian dialogue/notes from `Alur Game (Story) (1).pdf` faithfully into natural English (e.g., `"aku harus ambil koran!"` -> `"I need to grab the newspaper first!"`, `"hmm.. Aku cek lagi deh."` -> `"Hmm... I should double-check that."`, `"Benar"` / `"Salah"` -> `"Correct"` / `"Wrong"`).
   - Only allowed Indonesian proper nouns/honorifics: `RUANG 10`, `Indah Pradipta`, `SMAN 1 Suka Maju`, `Desa Suka Maju`, `Jalan Melati`, `Jalan Daur Ulang`, `Warung Bu Tini`, character names (`Ibu Sri`, `Pak Darto`, `Bu Ratna`, `Bu Sari`, `Pak Hendra`, `Pak Joko`, `Pak Sigit`, `Pak Umar`, `Dimas`, `Ayu`, `Rizki`, `Sinta`), and `Ibu / Bu / Pak`.
2. **Strict Visual & Style Lock (`STYLE.md` & `docs/MAP_MANIFEST.md` §1):**
   - Preserve `1440×810`, soft plush diorama forms, blob shadows, 40° FOV / −12° pitch / 6.1 m default camera, `curve_strength = 0.0007` outdoors / `0.0` indoors, and Cream UI (`#FBF4E4`/`#FFFDF3`, `#5B4636`, `#E7D9BE`, `cursor_glove.png`).
   - Only switch away from the 6.1 m rig during dedicated scripted cutscenes (e.g., side-view GLBB cycling camera or 3-angle Chemistry desk camera) and always restore `CameraPivot` cleanly afterward!
3. **Use Real `VillageLayout` Distances & Contract Child Nodes:**
   - Do **not** fake route distances where real map coordinates exist (`Route_PostOffice_Start` `(-79, 0, 6.5)` -> `Route_PostOffice_End` `(80, 0, 6.5)` is `159 m`, containing the locked `90 m` straight carriageway `x +6..+96`; `Route_Recycling_Start` `(80, 0, 6.5)` -> `Route_Recycling_End` `(79, 0, 27)` via `x = +65` spur!). Scale the GLBB cycling targets cleanly to real world geometry so Indah visibly cycles along `Jalan Melati` and `Jalan Daur Ulang` and stops right in front of the real destination!
   - Always animate Phase 1's exact contract child nodes (`Prop_BatterySwollen/Cell`, `Prop_Conveyor/Belt`, `Prop_SortingBins/BinHazard`, `Prop_SortingBins/BinSafe`, `Prop_WallClock/HandHour`, `Prop_WallClock/HandMinute`, `Prop_Notebook_Open/PageL`, `Prop_Notebook_Open/PageR`, `Prop_RebuiltCase/CaseTop`/`CaseBottom`/`Ports`, `Prop_Bicycle/WheelF`/`WheelR`).

---

## 2. EXACT PHASE 1 ANCHORS, NPCS & PROPS FOR CHAPTER 3

Verify these exact names from `scripts/village_layout.gd`, `scripts/interior_room.gd`, `docs/MAP_MANIFEST.md`, and `docs/ASSET_MANIFEST.md`:
- **Zones & Route Anchors:**
  - `R4` School Bike Rack `(33, 0, 0.5)`, `Waypoint_SchoolGate` `(30, 0, 4)`.
  - `R1` Indah's Home: `Spot_Bicycle` `(-84, 0, -6.5)`, `Door_Village_to_IndahHome` `(-79, 0, -8.45)`.
  - `Jalan Melati` & `Jalan Daur Ulang`: `Route_PostOffice_Start` `(-79, 0, 6.5)`, `Route_PostOffice_End` `(+80, 0, 6.5)`, `Waypoint_PostOffice` `(+80, 0, 4)`, `Route_Recycling_Start` `(+80, 0, 6.5)`, `Route_Recycling_End` `(+79, 0, 27)`.
  - `R5` Post Office: `Spot_PostCounter` `(80, 0, -3)`, `Spot_NPC_PakSigit_Counter` `(80, 0, -4.6)`, `Spot_PostBox` `(87, 0, -2)`, `Spot_SortingTub` `(86, 0, 0)`.
  - `R6` Recycling Yard: `Spot_NPC_PakJoko_Shed` `(79, 0, 23.4)`, `Door_Village_to_EWasteShed` `(79, 0, 24.55)`.
  - `R4` Warehouse & Scrap Yard: `Door_Village_to_Warehouse` `(56, 0, -38.45)`, `Spot_ScrapPile` `(56, 0, -32)`, `Spot_FungusBoards` `(52, 0, -34)`.
- **Interiors:**
  - `indah_home.tscn`: `Spawn_IndahHome_1` `(0, 0, -3.1)`, `Spot_LivingRoom` `(0, 0, 0.4)`, `Spot_TV` `(-2.4, 0.65, -3.0)`, `Spot_Newspaper` `(-1.1, 0.46, -0.7)`, `Spot_Laptop` `(3.9, 0.75, -2.4)`, `Spot_Notebook` `(1.2, 0.75, 2.35)`, `Spot_Bag` `(-4.8, 0.58, 1.8)`.
  - `ewaste_shed.tscn`: `Spawn_EWasteShed_1` `(0, 0, -3.6)`, `Spot_Conveyor` `(0, 0.9, 1.2)`, `Spot_SortingBins` `(4.2, 0, 2.2)`, `Spot_Workbench` `(-4.2, 0, 1.2)`, `Spot_Microscope` `(3.4, 0.8, 0)`, `Spot_ComponentCrates` `(-4.4, 0, -2.8)`, `Spot_SortingTub` `(0, 0, -2.8)`, plus `DampPallet` / `Prop_ShedFungus` at `(2.1, 0.12, -2.95)` and `SortingDiagram` on north wall!
  - `school_warehouse.tscn`: `Spawn_Warehouse_1` `(0, 0, -2.7)`, `Spot_WarehouseShelves` `(-3.5, 0, -2.5)`, `DeadPCCase` props.
  - `classroom_x4.tscn`: `Spot_SeatIndah` `(3.875, 0, 2.9)`.
- **Chapter 3 Hero Props & Characters:**
  - Props: `prop_bicycle`, `prop_tv` (`Screen`, `DialL`, `DialR`, `Antenna`), `prop_battery_swollen` (`Cell`), `prop_newspaper` (`Page`, `Headline`), `prop_booklet` (`Cover`, `Pages`), `prop_sorting_tub` (`Tub`), `prop_conveyor` (`Belt`, `Roller_1..8`, `Motor`, `RailL`, `RailR`, `EStop`), `prop_sorting_bins` (`BinHazard`, `BinSafe`), `prop_microscope` (`Stage`, `Lens`, `Eyepiece`, `Mirror`), `prop_slides` (`Slide_1..3`), `prop_fungus_rhizopus` (`Colony`), `prop_fungus_aspergillus` (`Colony`, `Dish`), `prop_workbench` (`Top`, `Vice`, `ToolWall`), `prop_rebuilt_case` (`CaseTop`, `CaseBottom`, `Ports`), `prop_wall_clock` (`HandHour`, `HandMinute`), `prop_laptop_refurb` (`Lid`, `Screen`), `prop_notebook_open` (`PageL`, `PageR`), `prop_ewaste_pile`.
  - Characters: `pak_darto`, `pak_sigit`, `pak_joko`, `indah`, `ayu`, `dimas`, `rizki`, `sinta`, `bu_ratna`.
  - Icons: `icon_battery`, `icon_newspaper`, `icon_booklet`, `icon_laptop_old`, `icon_laptop_good`, `icon_copper_wire`, `icon_fan`, `icon_chip`, `icon_fungus`, `icon_board`, `icon_casing`, `icon_glove`, `icon_notebook`.
  - Audio: `music_hope`, `music_worry`, `music_village`, `music_school`, `music_ending`, `amb_village_day`, `amb_shed`, `amb_warehouse`, `sfx_bike_bell`, `sfx_bike_freewheel`, `sfx_conveyor_loop`, `sfx_solder`, `sfx_page`, `sfx_notification`, `sfx_laptop_open`, `sfx_typing_loop`, `sfx_ui_blip`, `sfx_ui_confirm`, `sfx_water_pour`.

---

## 3. CHAPTER 3 — COMPLETE STORY & MINI-GAME SPECIFICATION

Create `scripts/chapters/chapter3_director.gd`, `scripts/dialogue/chapter3_dialogue.gd`, the five Chapter 3 mini-game modules (`scripts/minigames/ch3_*.gd` + `.tscn`), `scripts/chapters/ch3_world_hooks.gd`, and `scripts/ui/ending_credits.gd` (+ `.tscn`).

### Beat 3.1 — GLBB Cycling Simulator: School Gate -> Home (`ch3_glbb_bike_sim.gd`)
- **Transition:** Title card **`CHAPTER 3`** / *What We Throw Away* -> fade in at `SMAN 1 Suka Maju` (`SKY_DAY`, `music_village.wav`).
- **Quest:** *"Go to the school bicycle rack (`(33, 0, 0.5)`) and ride your bicycle home."*
- Pressing `E` at the bicycle triggers a brief push-out cutscene to `Waypoint_SchoolGate` `(30, 0, 4)`, then **switches camera to a clean side-view 3D tracking shot** (`Prop_Bicycle` animated along `Jalan Melati`, `WheelF` & `WheelR` spinning by angular speed $v / R$, `sfx_bike_freewheel.wav`, `sfx_bike_bell.wav`).
- **Physics GLBB HUD & Controls:**
  - **Graphs:** Top-right live $v-t$ graph; Left-side live $s-t$ and $a-t$ graphs rendered cleanly in Cream UI.
  - **4 Sliders + Start Button:**
    1. **Initial Position ($s_0$):** Adjustable from `0 m` (at school gate) up to `20 m` (forecourt start offset). Locks immediately when **`Start Ride`** is pressed.
    2. **Acceleration ($a$):** Center at `0` with live numeric value badge above the thumb. At departure, the **negative braking half is locked** so player accelerates positively; once within **`50 m` of the destination**, the negative side unlocks so player slides into negative deceleration to brake!
    3. **Velocity Limit ($v_{\max}$):** Caps Indah's peak cycling speed (`m/s`).
    4. **Acceleration Duration ($t$):** Sets how many seconds Indah pedals before coasting ($a$ automatically returns to `0` so she coasts at constant velocity!).
  - **Win / Retry Conditions:**
    - **Success:** Speed reaches `0 m/s` (or $\le 0.25\text{ m/s}$ braking halt) within **`±3 m`** of the target stop line (`Building_IndahHome` gate, using real world distance `109 m` from `(30, 0, 6.5)` to `(-79, 0, 6.5)` or configured route span!). Acceleration slider locks to `0`, and a **Full Kinematics Data Table & $s-t$, $v-t$, $a-t$ Graphs Summary Modal** opens before Indah walks inside.
    - **Failure:** Stopping too early (`< target - 3 m`) or overshooting past the house gently displays why (e.g., `"Stopped short!"` / `"Overshot! Try braking earlier or lowering acceleration time."`) and resets to `0 m` so the player adjusts parameters cleanly.
- *(Reuse `ch3_glbb_bike_sim.gd` cleanly with parameterized `route_name`, `start_pos`, `end_pos`, `s0_max`, `brake_unlock_dist = 50.0` for all Chapter 3 bike rides!)*

### Beat 3.2 — Swollen Battery Discovery & TV Forest Fire Alert (`indah_home.tscn`)
- Cutscene in `indah_home.tscn` (`music_worry.wav`):
  - `Pak Darto` (`pak_darto`) is dozing peacefully on the living-room sofa while `Prop_TV` (`Spot_TV`, `Screen` glowing) plays a news broadcast.
  - Indah sets down her bag (`Spot_Bag`), pulls out `Prop_LaptopOld` at her study desk (`Spot_Laptop`), smells a sharp chemical odor, flips the laptop, and swaps/reveals **`Prop_BatterySwollen`** (`Cell` visibly bulged!).
  - Panicking, she removes the battery and rushes past the living room toward the front door to toss it in household trash—when the TV news catches her attention:
    - **TV Reporter:** *"Breaking news: A rapidly spreading forest fire near the regency ridge is suspected to have been triggered by chemical reactions from improperly discarded electronic waste—especially damaged batteries! Researchers have distributed newspapers and mini science guidebooks to households and are asking citizens to identify the hazardous compounds and submit findings at the Post Office."*
  - Indah immediately places the swollen battery inside a **safe ventilated metal safety box** away from anything flammable (`Prop_Crate` / safety container on porch/desk).

### Beat 3.3 — Porch Pickup & Chemistry Periodic Table / Bonding Mini-Game (`ch3_chemistry_bonding.gd`)
- **Quest (10-Minute Gentle Countdown Timer):** *"Step outside the front door to collect the delivered newspaper and Mini Science Guidebook, then analyze the fire compounds at your desk."*
  - If the player tries to wander away from `R1` toward school/road before grabbing the newspaper, Indah says: *"I need to grab the newspaper first!"*
  - If the 10-minute timer expires, a brief news alert explains the fire spread further and cleanly restarts from the TV news beat.
- Collect `Prop_Newspaper` (`icon_newspaper.png`) + `Prop_Booklet` (`icon_booklet.png`) at porch -> interact with bedroom study desk (`Spot_Laptop` / `Spot_Notebook`).
- **Chemistry Mini-Game (`ch3_chemistry_bonding.gd`):**
  - **3 Camera Modes (toggleable buttons / keys `1`, `2`, `3`):**
    1. **Overview Mode:** Side-by-side desk view of `Prop_Newspaper` (left) and `Prop_Booklet` (right).
    2. **Booklet Zoom Mode:** Interactive flippable **Mini Science Guidebook** (`sfx_page.wav`) showing **2 detailed elements per spread** (`Atomic Number`, `Symbol`, `Electron Configuration`, `Valence Electrons`, `Group & Period`, `Periodic Properties` + reactivity notes for $\text{Li}, \text{F}, \text{O}, \text{C}, \text{H}, \text{Si}, \text{Na}, \text{Cl}$) plus an **Everyday Compounds Gallery** ($\text{SiO}_2$ in microchips, $\text{Li}_2\text{CO}_3$ in lithium batteries, $\text{H}_2\text{O}$, $\text{NaCl}$).
    3. **Newspaper Zoom Mode:** Focuses on the elements detected at the forest fire site.
  - **Interactive Compound & Lewis Structure Builder:**
    - Combine reactive elements from the fire site to build **at least 3 hazardous fire-triggering ionic/covalent compounds** complete with **Lewis electron-dot/transfer diagrams**:
      - **Hazardous Targets (Correct):** Ionic **$\text{Li}_2\text{O}$**, **$\text{LiF}$**; Covalent **$\text{CH}_4$**, **$\text{SiO}_2$** -> shows compound formula, Lewis structure (electron transfer arrows for ionic / shared electron pairs for covalent), and **"Correct — Hazardous Fire Trigger!"** badge.
      - **Non-Hazardous Combinations (e.g., $\text{H}_2\text{O}$ or $\text{NaCl}$):** Shows compound formula cleanly with **"Wrong Target — Stable/non-fire compound! Check reactive battery & fuel elements."**
    - Completing `3/3` completes the emergency chemical report (`icon_booklet.png` / report ready!).

### Beat 3.4 — GLBB Cycling Run 2 (`Route_PostOffice_Start` -> `Route_PostOffice_End`) & Quadratic Entrance Code (`ch3_quadratic_code_puzzle.gd`)
- **GLBB Run 2:** Push `Prop_Bicycle` to `Route_PostOffice_Start` `(-79, 0, 6.5)` -> ride east along `Jalan Melati` (`159 m` real route distance including the `90 m` straight carriageway `x +6..+96`) to `Route_PostOffice_End` `(+80, 0, 6.5)` / `Waypoint_PostOffice` `(+80, 0, 4)`.
- **Post Office (`Building_PostOffice`, `Spot_PostCounter`):**
  - Interact with **`Pak Sigit`** (`Spot_NPC_PakSigit_Counter`): Indah submits her chemical report! Pak Sigit thanks her warmly and hands her a **fresh newspaper** (`Prop_Newspaper` bearing the verbatim headline **`"E-WASTE FIRE SPREADS THROUGH REGENCY FOREST"`**).
- **Mathematics Quadratic Equation Puzzle (`ch3_quadratic_code_puzzle.gd`):**
  - Inside the newspaper is an advertisement for the newly opened **E-Waste Recycling Centre** offering a **free refurbished mid-range laptop** to visitors who complete an educational tour—provided they solve the quadratic math challenge to generate the **4-digit entrance ticket code**!
  - Camera/UI focuses on the Cream Newspaper Ticket Card referencing the **10 m² rectangular sorting tub (`Prop_SortingTub`):**
    - **Problem 1 (Sorting Tub Geometry):** Area $= 10\text{ m}^2$, Length $= x$, Width $= x - 3$.
      - Build model: $x(x - 3) = 10 \implies x^2 - 3x - 10 = 0 \implies (x - 5)(x + 2) = 0 \implies x_1 = 5, x_2 = -2$.
      - Reject negative root $x = -2$ because physical length $> 0$ -> valid dimensions **`5` m** (length) and **`2` m** (width) -> first two ticket digits **`5` `2`**!
    - **Problem 2 (paired quadratic challenge on ticket, e.g., tray partition or fee model yielding 2 positive/valid digits such as $x^2 - 7x + 12 = 0$ or $x(x-1)=12 \implies x = 4, 3$ -> digits `4`, `3` or `3`, `4` clearly specified on the ticket!).**
  - Entering the 4-digit code into the ticket input validates cleanly; wrong code displays Indah's line: **`"Hmm... I should double-check that math."`** Correct code stamps **`TICKET UNLOCKED`**!

### Beat 3.5 — Collect Old Laptop & Battery -> GLBB Cycling Run 3 (`Route_Recycling_Start` -> `Route_Recycling_End`)
- Brief quest step back to `indah_home.tscn` to safely pack `Prop_LaptopOld` and the boxed `Prop_BatterySwollen` for recycling (`icon_laptop_old.png`, `icon_battery.png`).
- Ride via `ch3_glbb_bike_sim.gd` from `Route_Recycling_Start` `(80, 0, 6.5)` / home to `Route_Recycling_End` `(79, 0, 27)` down the `Jalan Daur Ulang` spur (`x = +65`)!

### Beat 3.6 — E-Waste Recycling Centre (`ewaste_shed.tscn`): Conveyor GLB/GLBB + Fungi Bioleaching + Device Rebuild
- Enter `Door_Village_to_EWasteShed` `(79, 0, 24.55)` into `ewaste_shed.tscn` (`amb_shed.wav`, `music_hope.wav`).
- Inspect the refurbished laptop display card, then speak to **`Pak Joko`** (`pak_joko`) at the counter/entrance:
  - Indah hands over her 4-digit ticket. Pak Joko welcomes her warmly, equips her with protective hazard gear (`icon_glove.png` + safety status badge), and gives a quick tour explaining why hazardous e-waste must never mix with regular trash (`SortingDiagram` & `Prop_EWastePile`).
- **Mini-Game 1 — Physics GLB & GLBB Conveyor Sorting (`ch3_conveyor_glb_glbb.gd`):**
  - Interact at `Spot_Conveyor` (`Prop_Conveyor` `Belt` UV scrolling at `0.8 m/s`, `Roller_1..8` rotating, `sfx_conveyor_loop.wav` playing, `Prop_SortingBins` `BinHazard` yellow/hazard left & `BinSafe` teal/recycle right).
  - **Physics Controls + Sorting Mechanics:**
    - Includes a **GLB (Constant Velocity $v = 0.8\text{ m/s}$)** conveyor phase and a **GLBB (Accelerated/Decelerated transfer ramp)** phase allowing inspection/tuning of $(s_0, v_0/v, a, t)$ with live **`s-t`, `v-t`, `a-t` graphs & data table**!
    - **20 distinct randomized e-waste items** ride down `Belt` toward an interactive central **diverter paddle**: tilt **Left (`A`/`←`) -> `BinHazard`** (swollen lithium batteries, leaked capacitors, CRT leaded glass, mercury switches) or **Right (`D`/`→`) -> `BinSafe`** (clean aluminum casings, copper wire coils, brushless fans, steel heatsinks, ABS frames).
    - Top-center counter shows **`Items Remaining: N / 20`**. **3 wrong sorts** restarts the sorting run cleanly with helpful item feedback.
- **Mini-Game 2 — Biology Fungi Microscope & Bioleaching (`ch3_fungi_microscope_and_assembly.gd`):**
  - Move to `Spot_Microscope` (`Prop_Microscope`, `Prop_Slides`, `Prop_FungusRhizopus`, `Prop_FungusAspergillus`) and inspect damp pallet (`DampPallet`, `Prop_ShedFungus`).
  - **Step A — Microscope Comparison:** View high-detail Cream Microscope Viewport slides comparing:
    - ***Rhizopus*** (`mold_gray.png` — fuzzy grey-white hyphae & dark pinhead sporangia that thrive on damp discarded boards and corrode/damage circuits).
    - ***Aspergillus niger*** (`mold_green.png` — yellow-green culture that secretes organic acids used beneficially in **bioleaching** to dissolve & recover copper and gold from crushed PCBs!).
  - **Step B — Chemical Treatment + Bioleaching Time-Lapse:**
    - Using compound clues from the Chemistry guide, select the neutralizing treatment for harmful *Rhizopus* mold on damp boards (`Correct` cleans the board).
    - Drip *Aspergillus niger* culture (`sfx_water_pour.wav`) onto crushed PCB pieces (`pcb_green.png`) -> watch **`Prop_WallClock` (`HandHour` and `HandMinute`)** spin rapidly forward several hours while green mold dissolves corrosion and leaves gleaming gold/copper contacts!
- **Mini-Game 3 — Workbench Element/Material Inspection & Rebuilt Device Assembly (`Spot_Workbench`, `Spot_ComponentCrates`, `Prop_RebuiltCase`):**
  - At `Spot_Workbench`, inspect recovered parts (`icon_copper_wire`, `icon_chip`, `icon_fan`, `icon_casing`), verify key elements/materials (silicon $\text{Si}$, copper $\text{Cu}$, lithium $\text{Li}$, polymer casing), and click/snap parts cleanly into **`Prop_RebuiltCase`** (`CaseBottom` -> `PCB` -> `Ports` -> `CaseTop`) with `sfx_solder.wav`!
- **Reward Cutscene:**
  - `Pak Joko` congratulates Indah, takes her old laptop + swollen battery for safe hazardous containment, and gifts her **`Prop_LaptopRefurb`** (`prop_laptop_refurb.tscn`, carrying a small sticky note with the login password)!
  - Night/dusk settles outside (`SKY_DUSK`) as the shop closes. Indah rides home (`GLBB Run 4` via `ch3_glbb_bike_sim.gd`).

### Beat 3.7 — Bedroom Recovery Mini-Game: Informatics Number Systems & IPO Log (`ch3_informatics_recovery.gd`)
- Walk inside `indah_home.tscn` (`Pak Darto` still resting on sofa). Interact with study desk (`Spot_Laptop`, `Spot_Notebook`).
- **Cutscene:** Indah places `Prop_LaptopRefurb` on her desk, feels deeply grateful, and presses the power button (`sfx_laptop_open.wav`).
  - Screen passes **POST** and **UEFI (BIOS)** -> crashes into a soft cream-bordered **BSOD** offering **`[E / Click] Manual Recovery Mode`**!
- **Informatics Mini-Game (`ch3_informatics_recovery.gd`):**
  - **Stage 1 — 16 Number-System & Binary Arithmetic Challenges:**
    - Clean terminal card asks 16 sequential conversions/operations one by one (e.g., `Binary -> Decimal`, `Decimal -> Binary`, `Hex -> Binary`, `Hex -> Decimal`, binary addition/subtraction, such as `"Convert Binary 10010010 -> Decimal"` / `"Hex 2F -> Binary"`):
    - Correct -> advances (`1/16 .. 16/16`).
    - **Error Rule:** 1st wrong answer on a prompt -> retry that same prompt; 2nd consecutive wrong answer on the same prompt -> step back one prompt (`idx - 1`, clamped `>= 0`).
    - Completing `16/16` flashes **`MAIN AUTO RECOVERY RECEIVED`**!
  - **Stage 2 — IPO Pipeline Drag/Click Ordering + Automatic Open-Notebook Logging:**
    - Spawn/display **`Prop_Notebook_Open`** (`PageL`, `PageR`) right beside `Prop_LaptopRefurb`!
    - Player drags or clicks cards into **Input -> Process -> Output** slots (with animated progress bar + spinning loader circle between stages).
    - **Auto-Logging on `Prop_Notebook_Open` (HUD Notebook View + 3D `PageL`/`PageR`):** Every recovery attempt automatically writes an **IPO Log Entry**:
      - `Input`: Recovery code / password entered
      - `Process`: Number conversion & OS block restoration
      - `Expected Output`: Successful OS Boot
      - `Actual Output`: `FAIL` (if retry needed) or `SUCCESS`!
  - **Stage 3 — Reboot & Sticky-Note Password:**
    - Prompt **`[E] Reboot System`** -> screen fades briefly -> OS boots cleanly -> enter the sticky-note password shown beside the laptop (e.g. `SUKAMAJU10` or `RUANG10` clearly printed on the sticky note!) -> Desktop Home Screen loads!
- **Rest Timelapse:** Indah smiles (`face_indah_happy.png`), tidies her desk and uniform, and sleeps peacefully (`SKY_NIGHT` -> `SKY_DAY`).

### Beat 3.8 — Monday Return to SMAN 1 Suka Maju, Warehouse/Scrap Rescue & Final Scene
- **Morning Cutscene (`SKY_DAY`, `music_ending.wav`):**
  - Indah wakes energized in her uniform and returns to `SMAN 1 Suka Maju` (`classroom_x4.tscn` + `school_warehouse.tscn` / `Spot_ScrapPile`).
  - Instead of showing off her refurbished laptop, Indah organizes a collaborative peer workshop:
    - Takes classmates (`Ayu`, `Dimas`, `Rizki`, `Sinta`) to check salvageable components in `school_warehouse.tscn` (`Spot_WarehouseShelves` / dead desktop PCs) and `R4` Scrap Yard (`Spot_ScrapPile`) safely, and demonstrates battery care + proper e-waste recycling!
    - Helps a classmate troubleshoot and repair their struggling device using her newly learned hardware and recovery skills!
- **Zoom-Out Finale:** Camera gently pulls upward and outward from `SMAN 1 Suka Maju` beneath the bright morning sky (`CamShot_SchoolExterior` -> slow wide crane pull-back), fading smoothly to black.

### Beat 3.9 — Moral Quote, Credits & Return to Main Menu (`ending_credits.gd`)
- Warm presentation over dark-cream backdrop (`music_ending.wav`):
  1. **Ending Moral Quote:**
     > *"Limitations are not the end of our journey, but the beginning of learning, empathy, and innovation. By using knowledge wisely, respecting one another in digital spaces, and caring responsibly for technology and electronic waste, every person can bring real change to others and our environment."*
  2. **Credits Scroll / Card:** Creators, story & script writers, Grade 12 cross-curricular contributors (Physics, Chemistry, Biology, Mathematics, Informatics, English, Geography), and Godot engine/art acknowledgments (`CREDITS.md`).
  3. **Clean Return to Main Menu:** Saves full game completion (`SaveManager`), unlocks Free Chapter Replay in Chapter Select, and transitions smoothly back to `main_menu.tscn`!

---

## 4. FINAL POLISH & FULL-GAME QA AUDIT (PHASES 1–4)

Perform a thorough polish and QA pass across the **entire game** (`Chapters 1, 2, and 3`):
1. **State & Controls Safety:** Verify `player.controls_enabled`, `DialogueManager.dialogue_open`, `CameraPivot.debug_freeze`, and `curve_strength` are ALWAYS restored properly after every cutscene, door transition, mini-game, pause menu, and chapter jump!
2. **Audio Consistency:** Confirm smooth music crossfading (`music_village`, `music_school`, `music_worry`, `music_hope`, `music_ending`), zone-accurate ambiences, no harsh abrupt cuts, and working Settings volume sliders across all mini-games.
3. **Save / Load & Dev Chapter Jump:** Test saving mid-Chapter 1, mid-Chapter 2, mid-Chapter 3, quitting, relaunching, clicking **Continue**, AND jumping directly to every Chapter/Beat via Dev Mode!
4. **Regression & Technical Verification:**
   - `godot --headless --path . --quit` -> 0 errors, 0 missing resources.
   - `godot --headless --path . --quit-after 120 -- --layout-check` -> **`LAYOUT OK`**.
   - `godot --headless --path . --quit-after 3 scenes/debug/prop_gallery.tscn -- --validate` -> **`GALLERY OK`**.
   - Automated QA test script verifying math/physics/chemistry/informatics mini-game solvers, save/load round-trips, and all 3 chapter directors.
   - Live/screenshot spot check across gameplay, mini-games, menus, and ending at `1440×810` against `STYLE.md` (`≤ 350` draw calls along normal routes, `~60 fps` warm target, Cream UI legible, 100% English except allowed proper nouns).

### Final Report Required
Deliver a complete summary of Chapter 3 files, mini-games, polish fixes made across earlier phases, automated QA/headless outputs, `--layout-check` result, and any known edge cases.
