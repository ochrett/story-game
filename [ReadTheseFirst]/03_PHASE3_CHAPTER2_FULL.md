# WORKER PROMPT 3 — CHAPTER 2: "WORDS THAT SPREAD" (FULL)

> Paste this entire file into a fresh coding worker for **Phase 3 (Session 3 of 4)**.
> It is self-contained. Work **only** on Chapter 2; do **not** implement Chapter 3 story beats, GLBB cycling, or recycling workshop mini-games.

---

## 0. WHO YOU ARE & PROJECT CONTEXT

You are the **Chapter 2 Narrative & STEM Systems Developer** for **RUANG 10**, a linear 3D third-person narrative story game built in **Godot 4.7** (Forward+, Jolt Physics, native `1440×810` viewport).

Phases 1 and 2 are already merged on `main`:
- **Phase 1:** Full `Desa Suka Maju` world (`192×110 m`), `SMAN 1 Suka Maju`, 8 cutaway interiors, 58 props, 18 character scenes, textures, icons, and 31 audio cues (`docs/MAP_MANIFEST.md`, `docs/ASSET_MANIFEST.md`).
- **Phase 2:** Boot intro, Main Menu, Settings, Save/Load, Pause, Dev Chapter Jump, `CreamUI`, `AudioManager`, `GameState`, `DialogueManager` (dialogues + narration + ambient world speech bubbles), `QuestManager` (waypoints + mini-map + backpack chip), `SceneFlow` (clean interior/exterior transitions), `CutsceneDirector`, `NPCActor`, and full Chapter 1.

Your job in **Phase 3** is to implement **Chapter 2 ("Words That Spread") start to finish**, plugging cleanly into `ChapterRunner` (`res://scripts/chapters/chapter2_director.gd`) and Dev Chapter Jump, while faithfully integrating every Grade 12 subject beat:
1. **Physics Advanced — Pascal's Law (`Prop_FluidApparatus`):** Uniform pressure propagation in an enclosed fluid (`science_lab.tscn` `Spot_FluidDemo`) + visual analogy for how one harmful digital post spreads impact across an entire social circle.
2. **Biology — Coordination System (`Sistem Koordinasi`):** How visual/auditory bullying stimuli pass through Sensory Organs -> Nervous System (Brain) -> Endocrine System (Adrenal glands releasing **adrenaline** and **cortisol** during stress).
3. **Mathematics Advanced — Law of Cosines & Law of Sines:** Real runtime geometric puzzle on the Digital Map (computing triangle route distances/angles from live `VillageLayout` & `classroom_x4` `Spot_Router` + `Anchor_DeskTop_Seat_R#_C#` coordinates—zero hardcoded lies!).
4. **English Advanced — Narrative Text (`Orientation`, `Complication`, `Resolution`):** Structuring the mediation reflection and narrative resolution in English.

### Mandatory Reference Reading
Read these before editing:
1. `[ReadTheseFirst]/01_WORLD_MAP_AND_ASSETS_UPDATED.md` (§2.1 Chapter 2 rows, §7.2 desk grid, §8–§10)
2. `[ReadTheseFirst]/Alur Game (Story) (1).pdf`, `[ReadTheseFirst]/Alur Game (Story) (2).pdf`, `[ReadTheseFirst]/Alur Game (Story).pdf` (Chapter 2 storyline & trig diagram)
3. `STYLE.md`, `docs/MAP_MANIFEST.md`, `docs/ASSET_MANIFEST.md`
4. Phase 2 codebase: `scripts/autoload/*`, `scripts/ui/cream_ui.gd`, `scripts/systems/npc_actor.gd`, `scripts/chapters/chapter1_director.gd` (follow its conventions!), `scripts/village_layout.gd`, `scripts/interior_room.gd`.

---

## 1. NON-NEGOTIABLE RULES

1. **English Only Everywhere:** Every dialogue line, chat message, ambient bubble, narrative text, math/physics/biology card, UI button, comment, and doc **MUST be in English**.
   - **Important Translation Note:** In the Indonesian story PDFs, the bully's direct message reads `"Kamu ngapain si sekolah disini mending keluar aja sana dasar miskin"`. Translate it naturally into English (e.g., `"Why do you even bother coming to this school? Just drop out already—you're way too poor to belong here."`).
   - Only allowed Indonesian proper nouns/honorifics: `RUANG 10`, `Indah Pradipta`, `SMAN 1 Suka Maju`, `Desa Suka Maju`, `Jalan Melati`, `Warung Bu Tini`, character names (`Ibu Sri`, `Pak Darto`, `Bu Ratna`, `Bu Sari`, `Pak Hendra`, `Pak Joko`, `Pak Sigit`, `Pak Umar`, `Dimas`, `Ayu`, `Rizki`, `Sinta`), and `Ibu / Bu / Pak`.
2. **IMPORTANT WORLD-MAP RULE — NO NON-EXISTENT LOCATIONS:**
   - Early Indonesian story drafts (`Alur Game (Story) (1).pdf` / `(2).pdf`) mentioned a church (`gereja`) for Indah's quiet 2-hour retreat. **Phase 1 did NOT build any church building in `Desa Suka Maju`.**
   - **You MUST NOT invent a church or break the Phase 1 map.** Instead, use the real peaceful Phase 1 sanctuary designed for reflection: **the quiet Village Green bench (`Prop_Bench_GreenA` at `(-56, 0, 20)` in zone `R7`) overlooking the calm `R3` Rice Terraces**! Update the objective text cleanly to match this real location (*"Step away from the school crowd and rest at the quiet Village Green bench overlooking the rice terraces"*).
3. **Strict Visual & Style Lock (`STYLE.md` & `docs/MAP_MANIFEST.md` §1):**
   - Preserve `1440×810`, 40° FOV / −12° pitch / 6.1 m camera rig, blob shadows, `curve_strength = 0.0007` outdoors / `0.0` indoors, and Cream UI (`#FBF4E4`/`#FFFDF3`, `#5B4636`, `#E7D9BE`, `cursor_glove.png`).
   - Show cyberbullying purely through on-screen chat UI, phone/tablet props, ambient speech bubbles, and expression cards (`face_teen_smug.png` -> `face_teen_sorry.png`, `face_indah_worried.png`, `face_indah_sad.png`, `face_indah_determined.png`)—never physical violence.
4. **No Premature Scope Creep:** Implement **Chapter 2 ONLY**. Do not implement Chapter 3 beats (swollen battery, TV fire news, GLBB bicycle rides, post office quadratic puzzle, or e-waste shed).

---

## 2. EXACT PHASE 1 ANCHORS, NPCS & PROPS FOR CHAPTER 2

Verify these exact Phase 1 names from `scripts/village_layout.gd`, `scripts/interior_room.gd`, `docs/MAP_MANIFEST.md`, and `docs/ASSET_MANIFEST.md`:
- **Exterior Zones & Anchors:**
  - `R4` School Compound: `Door_Village_to_ClassroomX4` `(11.5, 0, -17.95)`, `Door_Village_to_Corridor` `(5.98, 0, -16.4)`, `Door_Village_to_StaffRoom` `(12.5, 0, -30.95)`, `Door_Village_to_BKRoom` `(24.5, 0, -30.95)`, `Door_Village_to_ScienceLab` `(38.0, 0, -30.95)`, `Waypoint_SchoolGate` `(30, 0, 4)`.
  - Exterior Corridor & Yard NPCs: `Spot_NPC_Dimas_Corridor` `(12, 0, -16.3)`, `Spot_NPC_StudentC_Corridor` `(16, 0, -16.3)`, `Spot_NPC_Ayu_Corridor` `(20, 0, -16.3)`, `Spot_NPC_Rizki_Yard` `(42, 0, -6)`, `Spot_NPC_StudentA_Yard` `(38, 0, -8)`, `Spot_NPC_StudentB_Yard` `(40, 0, -10)`, `Spot_NPC_BuRatna_Yard` `(34, 0, -6)`.
  - Quiet Sanctuary (`R7` Village Green overlooking `R3` Terraces): `Prop_Bench_GreenA` `(-56, 0, 20)` / `Prop_Bench_GreenB` `(-36, 0, 24)`.
  - Home (`R1`): `Door_Village_to_IndahHome` `(-79, 0, -8.45)`.
- **Interiors Used:**
  - `classroom_x4.tscn`: `Spawn_ClassroomX4_1` `(-5, 0, 1.2)`, `Spot_SeatIndah` `(3.875, 0, 2.9)`, `Spot_Router` `(5.88, 2.30, -2.60)`, all 30 `Anchor_DeskTop_Seat_R<row>_C<col>` (`C1..6` X `[-3.875, -2.325, -0.775, 0.775, 2.325, 3.875]`, `R1..5` Z `[-2.50, -1.15, 0.20, 1.55, 2.90]`, `y = 0.75`), `CamShot_ClassroomBack`.
  - `school_corridor.tscn` (`40 × 3.2 m`): `Spawn_Corridor_1` `(-18.8, 0, 0)`, `Spot_Corridor_West` `(-16, 0, 0)`, `Spot_Corridor_East` `(16, 0, 0)`, `CamShot_CorridorLength`.
  - `science_lab.tscn`: `Spawn_ScienceLab_1` `(-4.2, 0, 2.0)`, `Spot_FluidDemo` `(0, 0.9, -1.0)` holding **`Prop_FluidDemo`** (`scenes/props/prop_fluid_apparatus.tscn`: children **`PlungerA`**, **`PlungerB`**, **`Gauge`**, **`Float`**, **`Water`**, **`Tube`**, note `Gauge/Needle` inside `Gauge`!), `CamShot_ScienceLab`.
  - `indah_home.tscn`: `Spawn_IndahHome_1` `(0, 0, -3.1)`, `Spot_Laptop` `(3.9, 0.75, -2.4)`, `Spot_Notebook` `(1.2, 0.75, 2.35)`, `Spot_LivingRoom` `(0, 0, 0.4)`.
  - `bk_room.tscn`: `Spawn_BKRoom_1` `(-3.2, 0, 0)`, `Spot_BKChairs` `(0, 0, 0.4)`, `CamShot_BKRoom`.
  - `staff_room.tscn`: `Spawn_StaffRoom_1` `(-5.5, 0, 1.4)`, `Spot_MediationTable` `(3.2, 0, 0.4)`, `CamShot_StaffRoom`.
- **Props & Characters Needed:**
  - `scenes/props/prop_phone.tscn` (`Screen`), `scenes/props/prop_tablet.tscn` (`Screen`), `scenes/props/prop_laptop_old.tscn` (`Lid`, `Base`, `Screen`), `scenes/props/prop_fluid_apparatus.tscn` (already placed in `science_lab.tscn`).
  - Characters: `dimas.tscn` (use `face_teen_smug.png` initially, swap to `face_teen_sorry.png` in Beat 2.9!), `rizki.tscn`, `ayu.tscn`, `student_a.tscn`, `student_b.tscn`, `student_c.tscn`, `bu_sari.tscn` (place in `bk_room.tscn` & `staff_room.tscn`), `bu_ratna.tscn`, `pak_hendra.tscn` (place in `science_lab.tscn` during the lab beat!).
  - Icons: `icon_phone.png`, `icon_evidence.png`, `icon_laptop_old.png`, `icon_notebook.png`.
  - Audio: `music_worry.wav`, `music_school.wav`, `music_village.wav`, `music_hope.wav`, `amb_school_yard.wav`, `amb_corridor.wav`, `amb_classroom.wav`, `amb_village_day.wav`, `sfx_notification.wav`, `sfx_ui_blip.wav`, `sfx_ui_confirm.wav`, `sfx_plunger.wav`, `sfx_water_pour.wav`, `sfx_shutter.wav`, `sfx_page.wav`.

---

## 3. CHAPTER 2 — COMPLETE STEP-BY-STEP STORY & GAMEPLAY SPECIFICATION

Create `scripts/chapters/chapter2_director.gd`, `scripts/dialogue/chapter2_dialogue.gd`, `scripts/ui/chat_overlay.gd` (+ `.tscn`), `scripts/ui/evidence_capture.gd`, and the three Chapter 2 STEM modules (`scripts/minigames/ch2_biology_coordination_viz.gd`, `scripts/minigames/ch2_trig_map_puzzle.gd`, `scripts/minigames/ch2_pascal_fluid_lab.gd`) with clean Cream UI scenes.

### Beat 2.1 — Opening Conflict Cutscene (`classroom_x4.tscn`)
- **Transition:** Black title card **`CHAPTER 2`** / *Words That Spread* -> fade in to `classroom_x4.tscn` (`music_worry.wav` soft, `amb_classroom.wav`).
- **Cutscene (`CamShot_ClassroomBack`):**
  - `Dimas` (`face_teen_smug.png`), `Rizki`, and `StudentC` stand near the middle desks while Indah sits at `Spot_SeatIndah` (`R5_C6`) beside `Prop_LaptopOld`.
  - Dialogue:
    - `Rizki`: *"No way. Top score in the entire class, on that clunky hand-me-down?"*
    - `Dimas`: *"Seriously—look at how thick that thing is. How did someone whose family can barely afford a decent computer beat all of us?"*
    - `Indah` (`face_indah_worried.png`): *(Quietly closes `Prop_LaptopOld`'s lid and looks down.)*

### Beat 2.2 — Whispering Corridor & Class Group-Chat Bullying (`school_corridor.tscn` / `R4` Yard)
- **Quest:** *"Step out into the school corridor and yard."*
- Player walks out of `classroom_x4.tscn` into `R4` yard or `school_corridor.tscn` (`Spot_Corridor_West` -> `Spot_Corridor_East`).
- **Dynamic Ambient Bullying Speech Bubbles:**
  - As Indah passes within `4.5 m` of `Dimas`, `Rizki`, `StudentA`, `StudentB`, `StudentC`, `DialogueManager.spawn_world_bubble()` pops hurtful remarks above their heads (e.g., *"Must've borrowed answers."*, *"Looks like a fossil on her desk."*, *"Careful, don't catch lag!"*).
  - Meanwhile, **`Ayu`** (`Spot_NPC_Ayu_Corridor`) steps slightly closer with a warm expression: *"Don't listen to them, Indah. You earned every point fairly."*
- **Group-Chat Upload Cutscene (`chat_overlay.tscn` + `Prop_Phone`):**
  - Triggered as Indah reaches the corridor exit / school yard (`~5–8 s` of corridor walk):
  - `Dimas` sneaks a quick photo gesture (`sfx_shutter.wav`) toward `Prop_LaptopOld` / Indah's backpack.
  - `sfx_notification.wav` chimes rapidly! A clean **Cream Phone / Class X-4 Group Chat Overlay** (`scripts/ui/chat_overlay.gd`) slides in from the right:
    - Shows a stylized illustration/thumbnail of `Prop_LaptopOld` posted by **`Dimas`** in **"Class X-4 Study Group"** with caption: *"Guess our class champ runs on a brick from 2012 lol."*
    - Mockery cascades as **`Rizki`** and anonymous classmates add teasing replies & reactions while the message counter ticks upward (`Shared to 12 peers -> 28 peers`).
  - **Physics Pressure-Spread Analogy Card (Brief Story Beat):**
    - Narrator / Indah's Physics tie-in: *"Just like we learned in Physics—a single push inside a connected system doesn't stay in one spot. Through peer-to-peer chatter, one mocking post spreads pressure everywhere at once."*

### Beat 2.3 — Biology Integration: Coordination System Stress Response (`ch2_biology_coordination_viz.gd`)
- Immediately following the chat escalation, Indah holds her chest and steps aside (`indah_visual.set_expression("sad")`, heart-rate audio/visual pulse gentle).
- Open a sleek, empathetic **Cream Biology Interactive Panel: "How Your Body Reacts to Digital Stress"** (3 interactive step tabs players step through cleanly):
  1. **Sensory System (`Sensory Reception`):** Visual stimuli (humiliating photo & words on screen) enter through the **eyes**; auditory stimuli (mocking whispers & laughter) enter through the **ears**.
  2. **Nervous System (`Central Processing`):** Sensory neurons transmit signals to the **brain** (limbic system & cortex), triggering emotional responses: anxiety, embarrassment, lowered confidence, and the urge to withdraw from classmates.
  3. **Endocrine / Hormone System (`Stress Response`):** The hypothalamus signals the **adrenal glands**, releasing **adrenaline** (raising heart rate and alertness) and **cortisol** (sustaining heightened stress).
- Interactive check (1 quick matching question connecting `Sensory Stimulus -> Brain Processing -> Adrenaline/Cortisol`) reinforces comprehension without breaking mood, ending with Indah thinking: *"Even words on a screen affect both mind and body... I need some quiet air away from here."*

### Beat 2.4 — Retreat to the Village Green Overlooking the Rice Terraces -> `"2 Hours Later..."`
- **Quest:** *"Leave the school grounds and rest at the quiet Village Green bench overlooking the rice terraces (`Prop_Bench_GreenA` at `(-56, 0, 20)`)."*
- Waypoint points smoothly west out of `SMAN 1 Suka Maju`, down `Jalan Melati`, across the green to `Prop_Bench_GreenA` in zone `R7` (facing the calm `R3` rice terraces).
- Reaching and pressing `E` on `Prop_Bench_GreenA`:
  - Camera frames Indah sitting quietly looking across the sunlit paddy fields (`music_village.wav` gentle).
  - Fade to black -> Title Card: **`2 Hours Later...`** -> sky transitions to **`SKY_DUSK`** (warm amber evening light)!
  - Fade in: Indah feels steadier. Suddenly `sfx_notification.wav` chimes on `Prop_Phone` / `Prop_Tablet`!
  - **Message from Pak Hendra (Physics Teacher):** *"Reminder to Class X-4: Tonight's Science Project worksheet on **Pascal's Law (Fluid Pressure)** is due by evening—design/verify how pressure transmits in connected cylinders/tubes!"*
  - Indah checks the dusk sky: *"Oh no—I need to get home before dark and finish my fluid project!"*

### Beat 2.5 — Mathematics Advanced: Law of Cosines & Sines Digital Map Puzzle (`ch2_trig_map_puzzle.gd`)
- **Quest:** *"Open the Digital Map to calculate the fastest route home before dark."*
- **Cream Digital Map Trigonometry Panel (`ch2_trig_map_puzzle.gd`):**
  - Renders a clean cream top-down schematic of **Desa Suka Maju** using **real coordinates from `VillageLayout`** (plus an interactive **Classroom Router Signal Angle Check** sub-card derived live from `classroom_x4.tscn` `Spot_Router` and `Anchor_DeskTop_Seat_R#_C#` so zero values are baked or fake!):
  - **Step 1 — Fastest Route Home (Law of Cosines):**
    - Displays 3 triangle vertices across Desa Suka Maju (matching `Alur Game (Story).pdf` p.4–5's exact triangle structure adapted to real map points or clean scaled distances):
      - Point $A$ = **Village Green Sanctuary**, Point $B$ = **School Gate Shortcut**, Point $C$ = **Indah's Home** (or shown with real map scale: e.g., leg $AB$, leg $AC$, and included angle $\angle BAC = 60^\circ$, with clean worked numbers such as $AB = 30\text{ m}, AC = 50\text{ m}, \angle BAC = 60^\circ \implies BC = \sqrt{30^2 + 50^2 - 2(30)(50)\cos 60^\circ} = \sqrt{1900} \approx 43.59\text{ m}$—plus a second option **Law of Sines** $a/\sin A = b/\sin B$ checking the **Classroom X-4** `Spot_Router` -> `Anchor_DeskTop_Seat_R5_C6` angle/distance computed live from `VillageLayout.DESK_COLUMNS` & `DESK_ROWS`!).
    - Player selects the correct trigonometric formula (`Law of Cosines` / `Law of Sines`) and calculated distance from 4 clear options.
    - Selecting the right answer highlights the fastest route in sage green on the map and spawns a clear waypoint trail straight along `Jalan Melati` to `Building_IndahHome`! (Wrong choice gently shows step-by-step hint `"Check cos 60° = 0.5 — try computing a² + b² − 2ab cos C again!"`.)

### Beat 2.6 — Pascal's Law Fluid Experiment & Home Study (`science_lab.tscn` / `indah_home.tscn`)
- **Way to integrate both `indah_home.tscn` study AND `science_lab.tscn`'s `Prop_FluidApparatus`:**
  1. Player follows the chosen fast route home (`Door_Village_to_IndahHome`), entering `indah_home.tscn` as `SKY_DUSK`/`SKY_NIGHT` settles outside.
  2. At `Spot_Notebook` / `Spot_Laptop`, Indah opens her science notebook and runs her **Interactive Pascal's Law Fluid Simulation (`ch2_pascal_fluid_lab.gd`)** (rendering the real `prop_fluid_apparatus.tscn` 3D rig OR allowing players to test it interactively at `Spot_FluidDemo` in `science_lab.tscn` too!):
     - **Interactive 3D Apparatus Control:**
       - Drives **`Prop_FluidApparatus`** contract nodes: **`PlungerA`** (narrow cylinder, diameter $d_1 = 0.14\text{ m}$), **`PlungerB`** (wide cylinder, diameter $d_2 = 0.28\text{ m}$ — area $A_2 = 4 A_1$!), **`Water`**, **`Tube`**, **`Gauge`** (needle rotates smoothly), and **`Float`** (bobs upward!).
       - Player adjusts input force $F_1$ slider/press button (`sfx_plunger.wav`, `sfx_water_pour.wav`) -> watches **`PlungerA`** depress, water pressure $P = F_1 / A_1$ propagate uniformly across `Tube` (`Gauge/Needle` climbs), lifting **`PlungerB`** with $F_2 = 4 F_1$!
       - Live Cream HUD readout computes real Pascal's Law values ($P = F_1/A_1 = F_2/A_2$) and links back to the chapter theme: *"In a closed fluid system, pressure applied anywhere spreads undiminished in all directions—just like careless words in a closed group chat."*
  3. Montage finishes: Indah writes down her experimental conclusion and turns in for the night.

### Beat 2.7 — `"A Few Days Later..."`: Direct Harassment Message & Evidence Screenshot
- **Title Card Transition:** Fade to black -> **`A few days later...`** -> fade in to `school_corridor.tscn` / `R4` school yard (`SKY_DAY`, `music_worry.wav`, `amb_corridor.wav`).
- **Cutscene:** Indah checks `Prop_Tablet` (`Spot_Corridor_West` / corridor entrance).
- `sfx_notification.wav`: A harsh direct message pops onto the Cream Chat Overlay:
  > **Unknown / Class Group:** *"Why do you even go to school here? Just drop out already—you're way too poor to belong here."*
- Indah freezes, hands trembling slightly (`face_indah_sad.png`), then takes a deep breath and shifts to **`face_indah_determined.png`**:
  - *"Fighting back with anger won't fix this... Bu Sari once told us to document bullying calmly and report it."*
- **Interactive Screenshot Evidence Beat (`evidence_capture.gd`):**
  - Prompt appears on the chat screen: **`[E / Click] Capture Screenshot Evidence`**.
  - Pressing `E` or clicking triggers a soft cream camera shutter flash + `sfx_shutter.wav`, stamps **`EVIDENCE SAVED — Timestamped Chat Log`**, and adds **`icon_evidence.png` (`Chat Evidence`)** to Indah's top-left Backpack Inventory chip!

### Beat 2.8 — Walk to BK Counselling Room & Report to Bu Sari (`bk_room.tscn`)
- **Quest:** *"Take your saved evidence to Bu Sari in the Counselling (BK) Room (`Wing B`, middle door `Door_Village_to_BKRoom`)."*
- As Indah walks through `school_corridor.tscn` and across the service court toward `Door_Village_to_BKRoom` `(24.5, 0, -30.95)`, lingering classmates (`Dimas`, `Rizki`, `StudentA`, `StudentC`) trigger painful ambient speech bubbles (`"Better off transferring out."`, `"Why stay if everyone's laughing?"`).
- Entering `Door_Village_to_BKRoom` transitions cleanly into `bk_room.tscn` (`Spawn_BKRoom_1` `(-3.2, 0, 0)`, calm warm interior, `Spot_BKChairs` `(0, 0, 0.4)`).
- **`Bu Sari`** (`scenes/characters/bu_sari.tscn`, `face_adult_kind.png`) is seated/standing beside `Spot_BKChairs`.
- Interact / auto-cutscene (`CamShot_BKRoom`):
  - Indah hands over the tablet (`icon_evidence.png`) and explains the cyberbullying calmly.
  - `Bu Sari`: *"You handled this with remarkable courage, Indah. Not retaliating—and keeping clear evidence—helps us address this properly. You deserve a safe space to learn. Tomorrow, Bu Ratna and I will hold a mediation session."*

### Beat 2.9 — `"Next Day..."`: Staff Room Mediation & English Narrative Text (`staff_room.tscn`)
- **Title Card Transition:** Fade to black -> **`Next Day...`** -> fade in to `staff_room.tscn` (`Spot_MediationTable` `(3.2, 0, 0.4)`, `CamShot_StaffRoom`, `music_hope.wav`).
- **Scene Setup:** Around the round mediation table at `Spot_MediationTable`: `Bu Ratna`, `Bu Sari`, `Indah`, `Dimas` (starting with `face_teen_smug.png` -> uncomfortable), and `Rizki`.
- **English Advanced Integration — Narrative Text Structure (`Orientation`, `Complication`, `Resolution`):**
  - The mediation dialogue & reflection panel explicitly walks through and labels the **three parts of an English Narrative Text** cleanly inside a cream story-reflection card + character dialogue:
    1. **[Orientation]:** `Bu Sari` recaps the context: how Class X-4 transitioned to laptop-based exams and Indah worked tirelessly alongside her parents' sacrifice to earn the highest score.
    2. **[Complication]:** `Bu Ratna` shows the documented chat evidence and explains how jealousy turned into online mockery and exclusion—linking back to **Pascal's Law** (words spreading pressure across the whole class) and **Biology** (real stress responses from adrenaline and cortisol).
    3. **[Resolution]:** Interactive gentle prompt where Indah expresses how the comments affected her without hostility, and `Bu Sari` guides `Dimas` & `Rizki` toward empathy.
  - **`Dimas` Face Swap & Apology:**
    - `Dimas`'s `Head/Face` swaps cleanly from `face_teen_smug.png` -> **`face_teen_sorry.png`**!
    - `Dimas`: *"Seeing the impact written out like that... I didn't think a joke in a chat could hurt someone that deeply. I'm truly sorry, Indah. Having an older laptop never made you lesser—you earned that top score."*
    - `Rizki`: *"I'm sorry too, Indah. I shouldn't have piled on."*
    - `Indah` (`face_indah_happy.png`): *"Thank you for listening and owning up to it. Let's make Class X-4 a place where everyone feels welcome."*
  - **Quick Narrative Text Structure Check (Optional 1-step Reflection):** Player confirms matching the three story moments to **Orientation / Complication / Resolution** for their English journal.

### Beat 2.10 — Chapter 2 Finale
- Fade to black -> **`FIN — CHAPTER 2`** (hold 2.5 s) -> fade out -> fade in **Moral Value Card**:
  > *"Words spoken in digital spaces leave real marks on real people. Technology should be used to encourage and uplift one another with empathy—never to belittle or exclude."*
- Save Chapter 2 completion via `SaveManager`:
  - If `ResourceLoader.exists("res://scripts/chapters/chapter3_director.gd")`, proceed into Chapter 3; otherwise show `"Chapter 2 Complete! Returning to Main Menu (Chapter 3 unlocks in Phase 4)."` and return to Main Menu cleanly.

---

## 4. VERIFICATION & DEFINITION OF DONE

Run all checks yourself:
1. `godot --headless --path . --quit` -> exit 0, zero script or resource errors.
2. `godot --headless --path . --quit-after 120 -- --layout-check` -> **`LAYOUT OK`**.
3. **End-to-End Chapter 2 Playthrough (both from Chapter 1 transition AND via Dev Chapter Jump -> Chapter 2):**
   - Verify no church reference exists anywhere; quiet retreat uses `R7` Village Green bench (`Prop_Bench_GreenA`) overlooking `R3` Rice Terraces (`2 Hours Later...` -> `SKY_DUSK`).
   - Verify ambient corridor/yard speech bubbles, Group Chat upload UI (`sfx_notification`), and Biology Coordination System interactive panel (Sensory -> Nervous -> Adrenaline/Cortisol).
   - Verify Mathematics Law of Cosines & Law of Sines Digital Map puzzle computes real coordinates from `VillageLayout` / `classroom_x4` anchors at runtime.
   - Verify Pascal's Law `Prop_FluidApparatus` animation drives `PlungerA`, `PlungerB`, `Gauge/Needle`, and `Float` smoothly with real area ratio math.
   - Verify Evidence Screenshot adds `icon_evidence.png` to backpack, `Bu Sari` BK Room dialogue works, Staff Room mediation swaps `Dimas`'s face from `face_teen_smug.png` to `face_teen_sorry.png`, English Narrative Text (Orientation / Complication / Resolution) plays cleanly, and `FIN — CHAPTER 2` saves properly.
4. **English & Style Check:** 100% English strings (except allowed proper nouns), cream UI consistency, zero Chapter 3 scope creep.

### Final Report Required
List every file created/modified, headless & `--layout-check` outputs, full Chapter 2 playthrough verification notes, and any caveats.
