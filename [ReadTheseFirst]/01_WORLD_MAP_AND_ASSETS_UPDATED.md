# WORKER PROMPT 1 — WORLD MAP, BUILDINGS & ASSET PASS (v2 · "Indah" edition)

> Paste this entire file into the worker for session 1. It is self-contained. Sessions 2–4 depend on the
> contracts you establish here, so follow the naming, coordinates, paths and manifest **exactly**.
> Every position in this document is a **world coordinate in metres** unless it says "local". Do not guess,
> round, "improve" or re-centre any number. If a number looks wrong, build it anyway, then record the concern
> in `docs/MAP_MANIFEST.md` under "Deviations / concerns".

---

## 0. WHO YOU ARE THIS SESSION

You are the **world and asset builder** for a 3D third-person narrative game in **Godot 4.7** (Forward+, Jolt).
This is **session 1 of 4**.

| Session | Scope |
| --- | --- |
| **1 (you)** | The world: village map, school, interiors, every building/prop/character/texture/UI-asset/audio asset. **No gameplay logic.** |
| 2 | Boot flow, main menu, settings, framework systems, and **Chapter 1** start → finish |
| 3 | **Chapter 2** start → finish |
| 4 | **Chapter 3** start → finish, plus the final polish/QA pass |

**This session is asset and environment production only.** Do not implement menus, dialogue trees, quests,
cutscene scripting, chapter logic, save files, mini-games, or story progression. The world must be
*walkable and beautiful*, not *playable as a story*.

The project is a finished **art-direction prototype** (a soft, plush, diorama-style island built from rounded
low-poly primitives with hand-painted textures). That look is the identity of the game and is **not up for
revision**. You are replacing its *content* (island → Indonesian village) while keeping its *language*
(forms, palette, light, camera, UI, audio) exactly as it is.

Everything in the game — every line of dialogue, every sign, every code comment, every doc — is in **English**.
Indonesian is allowed only for these proper nouns and honorifics: `Indah Pradipta`, `SMAN 1 Suka Maju`,
`Desa Suka Maju`, `Jalan Melati`, `Warung Bu Tini`, `RUANG 10`, the character names in §8, and the honorifics
`Ibu / Bu / Pak`.

---

## 0.1 WHAT CHANGED FROM v1 (this overrides any older note you may have seen)

| # | v1 said | v2 says | Why |
| --- | --- | --- | --- |
| 1 | Protagonist **Bagas Pradipta**, boy, age 10, fourth grade (SD) | Protagonist **Indah Pradipta**, **girl, age 16, Grade 10 (SMA), class X-4** | Story change requested by the author |
| 2 | Player visual = a new model | Player visual = **the existing prototype player rig, kept as-is**, re-dressed in an SMA uniform (§4) | Author wants the trial-test character kept as the main model |
| 3 | School `SDN Suka Maju 03` | School **`SMAN 1 Suka Maju`** (one constant, `SCHOOL_NAME`) | "SDN" means elementary school |
| 4 | Cast is a fourth-grade class (2.5 heads) | Cast is a Grade-10 class: **same rig as Indah**, scale 1.00 ± 0.04; adults 1.04–1.12 | Keeps every character in one proportion system |
| 5 | No post office, e-waste shop inside the school shed | Added **Post Office**, **E-Waste Recycling Centre** (separate compound), **Counselling (BK) room**, TV-news living room, newspaper delivery | The latest story outline (Chapter 3) needs them |
| 6 | Zone table with overlapping rectangles (terraces overlapped the road; the lane overlapped the road and the home) | **Rebuilt, non-overlapping coordinate plan**, map is now **192 × 110 m** | Overlaps were the main cause of misplacement |
| 7 | "40° camera" | Camera is **FOV 40°, pitch −12°, distance 6.1 m** (see §3.2) | The old line was ambiguous |
| 8 | Buildings had no stated facing | **Every key building faces south (+Z)** toward the default camera; yaw table in §3.1 | Fixed camera looks north |
| 9 | Corridor was only an interior | Corridor is **part of the exterior** and is also instanced alone for photos | Open-sided; Chapter 2 walks it continuously |
| 10 | No interior camera plan | **Cutaway interiors + camera layer rule** (§3.6, §7.0) | The fixed camera sits 6 m behind the player; rooms are small |
| 11 | No layout verification | **Single source of truth** `scripts/village_layout.gd` + automated position check (§15) | Misplacement must be caught by a script, not by eye |

---

## 1. READ THESE FIRST (in this order)

1. `README.md` — what the prototype contains and how to run it.
2. `STYLE.md` — the visual law. Every prop, texture, UI element and character must obey it.
3. `STYLE_NOTES.md` — why the look works and the tuning values that matter.
4. `project.godot` — viewport, input actions, shader globals (`curve_strength = 0.0007`).
5. `scripts/style.gd` — the material/mesh helper library you build everything through.
6. `scripts/props.gd` — the existing prop vocabulary (`build_house`, `build_tree`, `build_fence_run`, `build_lamp`, `build_bench`, `build_mailbox`, `build_sign`, `build_palm`, `build_bush`, `build_rock`, `build_flowers`).
7. `scripts/world.gd` — how the island is assembled (environment, sky modes, rain, HUD, `--view=` staging). **Copy its discipline; do not edit it.**
8. `scripts/player.gd`, `scripts/camera_rig.gd`, `scripts/hud.gd`, `scripts/player_visual.gd`, `scripts/villager.gd`.
9. `shaders/world.gdshader`, `shaders/world_curve.gdshaderinc`, `shaders/shadow.gdshader`.
10. `tools/generate_assets.py` — the procedural texture/audio generator. Every new texture and sound is added here.

Do not skip this reading pass. Do not restyle, retune or "improve" any of it.

---

## 2. THE GAME (context for the world you are building)

**Working title:** `RUANG 10` — presented in the boot intro as *"Ruang 10 presents"*.
**Genre:** linear 3D third-person story game, ~1.5–2 hours, three chapters, one storyline, no branching.
**Audience:** Indonesian secondary-school students; the in-game cast is a **Grade-10 class (X-4)**.
**Setting:** `Desa Suka Maju`, a small village at the **edge of a city**, present day. Rice fields and dirt
roads on one side, a faint city skyline on the far horizon. No fantasy, no magic, no combat.

**Story in one paragraph.** Indah Pradipta, 16, comes from the poorest family in her class at SMAN 1 Suka Maju.
When her teacher announces that the next test must be taken on a laptop, her parents work hard and buy her a
worn second-hand one whose hard disk is dead. She scores the highest mark in the class anyway — and is then
bullied online for it, because her laptop is old. With her teacher's help she learns to answer cruelty with
evidence and empathy. Finally she learns that discarded electronics still hold working parts, learns the
science inside them, and rebuilds a device for a classmate who has none.

**Tone:** warm, gentle, sunlit. Poverty is shown with *wear, fading and small repairs* — never dirt, grime,
rust streaks, litter or squalor. Bullying is shown through words on screens and body language, never violence.
Nothing in this world is ugly. It is a kind place where a hard thing happens.

### 2.1 Story beats → the places and props they need (build every row; do not script any of them)

| Chapter | Beat | Place / prop that must exist | Anchor you must provide |
| --- | --- | --- | --- |
| 1 | Indah walks out of her house carrying her school bag; narration shows the home is remote, on the city's edge | Home door, porch, backpack on her, isolated home plot, camera-friendly wide view | `Door_Village_to_IndahHome`, `CamShot_HomeRemote` |
| 1 | Walk to school by following a waypoint | Road, gate, forecourt | `Waypoint_SchoolGate` |
| 1 | Cutscenes of the school exterior and of Indah seated **at the far back, window-side edge** of class X-4 | School facade, classroom seats | `CamShot_SchoolExterior`, `Spot_SeatIndah` |
| 1 | Teacher announces a laptop-based test; school NPCs chat in bubbles | Teacher, 3+ background students in the yard | `Spot_TeacherDesk`, NPC spots in §8.3 |
| 1 | Walk home; parents promise a laptop; "A few days later" parents arrive with an unlabelled box; Indah opens the used laptop | Living room: sofa, low table, TV; a **cardboard box** prop | `Spot_LivingRoom`, `Prop_BoxUnmarked` |
| 1 | Try the laptop at her bedroom desk; storage is almost full; SSD works, HDD does not | Bedroom desk with `Prop_LaptopOld` | `Spot_Laptop`, `Spot_HDD` |
| 1 | Physics cutscene: laptop parts separate, zoom to the HDD, magnet / electromagnetic induction | `Prop_HDD_Exploded`, `Prop_HDD_Assembled` | `Spot_HDD` |
| 1 | "Exam Day": put school things in the bag, carry the bag to school | Notebook, pencil case, books, bag hook | `Spot_Bag`, `Spot_Notebook` |
| 1 | Exam in class with classmates' better laptops; connection problems; highest score next day | Class X-4 with 30 seats, `Prop_LaptopGood`, `Prop_Router` | `Anchor_DeskTop_Seat_R#_C#` |
| 2 | Group-chat bullying appears on the laptop screen | Phone prop, laptop screen texture | `Prop_Phone` |
| 2 | Awkward walk in the school corridor and class; classmates whisper and avoid her | Corridor (40 m), class X-4 | `Spot_Corridor_*` |
| 2 | Sine/cosine puzzle with distances/angles between the router and seats (digital map) | Router on the wall, seats on a measurable grid | `Spot_Router`, seat grid in §7.2 |
| 2 | Fluid (pressure) experiment in the lab or yard | `Prop_FluidApparatus` | `Spot_FluidDemo` |
| 2 | Take a screenshot as evidence; report to the homeroom teacher; mediation scene | Staff room with round mediation table; counselling (BK) room | `Spot_MediationTable`, `Spot_BKChairs` |
| 3 | Swollen laptop battery; TV news about an e-waste fire; newspaper + science booklet delivered | `Prop_TV`, `Prop_Newspaper`, `Prop_Booklet`, swollen battery, porch | `Spot_TV`, `Spot_Newspaper` |
| 3 | Bicycle to the post office (distance, speed, acceleration puzzle) | `Prop_Bicycle`, straight 90 m road, post office | `Route_PostOffice_Start/End`, `Waypoint_PostOffice` |
| 3 | Postman gives a free newspaper with a recycling-centre ad; quadratic puzzle (sorting tub area 10 m²) | Post office counter; sorting tub 5 m × 2 m | `Spot_PostCounter`, `Prop_SortingTub` |
| 3 | Bicycle to the recycling centre; sort e-waste on a constant-speed conveyor into hazardous / safe bins | Recycling centre, conveyor, two bins | `Route_Recycling_Start/End`, `Spot_Conveyor` |
| 3 | Microscope: Rhizopus vs Aspergillus niger, bioleaching on a motherboard | Microscope station, fungi props | `Spot_Microscope`, `Spot_FungusBoards` |
| 3 | Element/bonding inspection of components; rebuild a device in a casing | Component crates, workbench, `Prop_RebuiltCase` | `Spot_Workbench`, `Spot_ComponentCrates` |
| 3 | Laptop OS recovery mini-game (binary/hex), notebook IPO log beside the laptop | `Prop_LaptopRefurb`, `Prop_Notebook_Open` | `Spot_Laptop`, `Spot_Notebook` |
| 3 | Return to school; share recycling knowledge; build devices for classmates; school warehouse and scrap yard exploration | Warehouse, scrap yard with damp boards and fungus | `Spot_ScrapPile`, `Spot_FungusBoards`, `Spot_WarehouseShelves` |

---

## 3. LOCKED ENGINE FACTS (read before building; every item below was measured from the real code)

### 3.1 Coordinate system and facing (the #1 cause of misplacement — memorise this)

- **1 unit = 1 m. Y is up. Ground is y = 0.**
- **+X = east = screen right. −X = west = screen left.**
- **−Z = north = away from the default camera = "up" on the screen. +Z = south = toward the camera.**
- The default camera sits **south of the player and looks north**. The player's front is **−Z** at yaw 0.
- **Buildings and props have their front on local +Z** (so they face the camera at yaw 0), exactly like
  `Props.build_house` (door at local z +2.7).
- A node with `rotation_degrees.y = θ` turns a prop's front to world direction `(sin θ, 0, cos θ)`:

| Front faces | Yaw for a **building/prop** (front = local +Z) | Yaw for a **character** (front = local −Z) |
| --- | --- | --- |
| South (+Z, toward default camera) | 0 | 180 |
| East (+X) | 90 | −90 |
| North (−Z) | 180 | 0 |
| West (−X) | −90 | 90 |

- Every building origin is at **ground level, footprint centre**. `W` is the size along local X, `D` along local Z.
- `Marker3D` nodes live at **ground level** (y = 0, or the floor-top height of the slab they stand on) unless a
  table gives a height.
- Positions in tables are written `(X, Z)` or `(X, Y, Z)`.

### 3.2 Player, camera and scale (real values from the code)

| Thing | Value |
| --- | --- |
| Player body | `CharacterBody3D`, capsule **radius 0.34, height 1.55**, capsule centre at y 0.8, `floor_max_angle` 0.87 rad (50°), `floor_snap_length` 0.5 |
| (Villager NPC capsule, for reference) | radius 0.32, height 1.35 |
| Walk / sprint speed | 4.1 / 6.2 m/s; jump 7.0 m/s with gravity 24 (≈ 1.0 m jump) |
| Player model height | feet y 0 → head top ≈ **1.66 m**; head sphere diameter 0.78 m centred at y 1.27 |
| Camera | `distance 6.1`, `pitch −12°`, **FOV 40°**, `follow_height 1.78`, `follow_speed 7.0`, `look_ahead 0.22`; Tab = overview pull-back (distance 25, pitch −53) |
| Camera position | ≈ 5.97 m behind (south of) the player and ≈ 3.05 m high; its collision ray ignores nothing (mask all layers) — see §3.6 |
| Doorways | **≥ 1.3 m wide clear, ≥ 2.2 m high clear** (the capsule is 0.68 m wide) |
| Thresholds / steps | ≤ 0.10 m. Slopes ≤ 17°. Raised floors use a ramp or a bevelled lip, never a step above 0.10 m |
| Jump clearance | Do not rely on it. Nothing in the story requires jumping |

### 3.3 The world-curve and material traps (each of these will visibly break the map if ignored)

The horizon "rolling log" curve lowers every vertex by `0.0007 × (distance from the camera in XZ)²` metres.
At 20 m the drop is 0.28 m, at 40 m 1.1 m, at 60 m 2.5 m, at 100 m 7 m. It is applied **in the vertex shader only**.

| # | Trap | Rule |
| --- | --- | --- |
| G1 | `Style.flat_lit()` returns a `StandardMaterial3D` that **does not bend**. A wall made with it floats above the curved ground in the distance (the trial cottage only escaped because it is near the camera) | Use `Style.flat_material(tint)` (world shader, plaster texture) or `Style.world_material()` for **every world-anchored surface** (walls, roofs, floors, fences, trunks). Use `flat_lit` only inside interiors and for tiny props held near the player |
| G2 | The curve moves **vertices**, so a mesh with huge triangles cannot bend | Every curved mesh larger than **3 m** horizontally must be subdivided to **≤ 2 m cells**: ground `PlaneMesh` (`subdivide_width/depth`), `BoxMesh` (`subdivide_width/height/depth`), cliff walls, roofs of long wings (build roofs of Wing A from **4 m segments**), ribbons. The trial ground is `54×44` with `27×22` subdivisions — copy that ratio |
| G3 | `Style.ground_quad()` makes a **single quad** | Use it only for patches ≤ 4 m. Roads, paths, plaza floors, field markings and every overlay longer than 4 m must be built with `VillageKit.ribbon()` / `VillageKit.subdivided_plane()` (§14.2) |
| G4 | `world.gd` writes `curve_camera_position` from the active camera **every frame** and sets `curve_strength` to 0 in overview. If you forget, the whole village warps around a fixed point | `village_builder.gd` must do exactly the same in `_process`, and also set `curve_strength = 0` for `--view=topdown`, `--view=overview` and inside interiors |
| G5 | Backdrop (distant hills, city skyline) must not sink | Duplicate the material and `set_shader_parameter("use_curve", false)` for backdrop meshes only |
| G6 | `Style.blob_shadow()` forces `y ≥ 0.085` | Every ground overlay sits **below 0.085** (use the Y-layer table below) so shadows are never hidden |
| G7 | `Style.flat_label()` is a **billboard** with an outline | It is for floating tags only. **Signs use a new non-billboard `VillageKit.sign_label()`** (§14.2) |
| G8 | `tools/generate_assets.py` has a hard-coded Windows path `ROOT = r"C:\Users\Jia\Documents\story-game"` and a **global** RNG seed (`random.seed(7)`, `np.random.seed(7)`) | Change `ROOT` to `os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))` (the only allowed edit to old lines). **Append** all new generators after the existing code, and begin each new generator with its own `random.seed(k); np.random.seed(k)` so existing textures stay byte-identical |
| G9 | Material cache keys include the tint hex | Reuse tints; never create a unique material per instance. Max ~120 distinct world materials in the village |
| G10 | `Props.build_house()` is the cottage; the village houses are **different buildings** | Do not call it for village houses. Reuse its *vocabulary* (§6.1) through a new `VillageKit.build_building()` |

**Y-layer table (ground overlays; metres above y = 0):**

| Layer | Y |
| --- | --- |
| Ground plane | 0.000 |
| Road ribbon | 0.020 |
| Ditch bed | 0.022 |
| Paths / gravel / forecourt | 0.025 |
| Dirt and damp patches | 0.028 |
| Painted lines | 0.032 |
| Puddles / ditch water | 0.036 |
| Blob shadows | ≥ 0.085 (forced) |

### 3.4 Helper API you must use (exact signatures from the code)

- `Style.world_material(tex_name, tint=WHITE, uv_scale=ONE, emission=BLACK)` — curved, half-Lambert.
- `Style.flat_material(tint, uv_scale=(2,2))` — world shader with `plaster.png`.
- `Style.flat_lit(tint)` — **interior / tiny props only** (G1).
- `Style.foliage_material(tex, tint, uv_scale, alpha_cut)`; `Style.overlay_material(tex, tint, uv_scale, opacity)`;
  `Style.unshaded_material(tex, tint, use_curve)`; `Style.water_material()`.
- Meshes: `Style.sphere(r, h, seg, rings)`, `Style.capsule`, `Style.cylinder(top, bottom, h, seg)`, `Style.quad`,
  `Style.superellipsoid(radii, roundness, seg, rings)` (the rounded-box workhorse; `roundness` 0.25–0.5 = boxy-soft,
  0.85 = pillowy), `Props.box(size)`, `Props.prism(size)`.
- `Style.add_mesh(parent, mesh, mat, pos, rot_deg, scale, node_name)` — **always pass `node_name`** for anything a
  later session might touch.
- `Style.blob_shadow(parent, pos, size, y)`; `Style.ground_quad(...)` (≤ 4 m only); `Style.face_sprite(parent, tex, pos, size)`.
- `Props.add_collider(parent, size, pos, rot_deg, node_name)` → `StaticBody3D` with a box.
- Existing prop builders to **reuse as-is**: `build_tree` (`"hardwood"`, `"fruit"`; **never use `"cedar"`** — no conifers in an Indonesian village),
  `build_palm`, `build_bush`, `build_rock`, `build_flowers`, `build_lamp`, `build_bench`, `build_mailbox`, `build_fence_run` (white picket, used only at the post office and school garden).

### 3.5 Environment constants (copy verbatim into `village_builder.gd`; they are the look)

- Ambient `#E6EEDD` @ **0.75**; Sun `#FFF2CF` @ **0.98**, rotation (−52, −32, 0), **shadows off**; Fill `#BFD8FF` @ **0.26**, rotation (−18, 150, 0).
- Filmic tonemap, exposure **0.9**, white **6.0**; glow on (intensity 0.3, bloom 0.08, softlight); SSAO/SSIL/SSR/SDFGI/volumetric fog **off**.
- Depth fog: colour `#D9EFFB`, density **0.30**, begin **48**, end **230**, aerial perspective 0.12, sky affect 0.28, curve 1.2.
- Sky: top `#174CC2` → horizon `#A8D8F4`, curve 0.10. Mode dictionaries `SKY_DAY`, `SKY_DUSK`, `SKY_NIGHT`, `SKY_RAIN` are copied **unchanged** from `world.gd`, plus the `_set_mode()`, `_apply_sky()`, `_build_rain()`, `_build_clouds()`, `_build_hud()`, `_start_audio()` functions (copy-adapt; do not subclass `world.gd`).
- Village "morning" = `SKY_DAY` with the sun colour `#FFE8C0` and energy 0.95. Interiors: ambient `#F4EBDD` @ 0.95, **no fog**, no sun, **two** `OmniLight3D` (`#FFF0D6`, energy 0.9, range 7.5, shadows off) at (±W/4, H − 0.4, 0).
- Clouds: keep the trial's cloud builder, drifting east at 0.55 m/s, span 150 m.

### 3.6 Collision layers and the interior camera rule

The camera's collision ray uses **all layers**, and interiors need one wall removed for the camera. Therefore:

- **Layer 1** = every visible solid (ground, walls, props, furniture).
- **Layer 2** = invisible helpers only: map-boundary rails, the **cutaway (south) wall collider** of every interior, ceiling guards.
- **Allowed engine edits (exactly these, nothing else):**
  1. `scripts/camera_rig.gd`, inside `_apply_camera`: change `query.collision_mask = 0xFFFFFFFF` to `query.collision_mask = 1`.
  2. `scenes/player.tscn` (Indah's player scene): add `collision_mask = 3` to the root `CharacterBody3D` (so Indah collides with layers 1 and 2).
  3. `scenes/player.tscn`: change the `Visual` node's script to `res://scripts/indah_visual.gd` (see §4).
  4. `tools/generate_assets.py`: the `ROOT` fix in G8, then append-only.
  5. `scenes/main.tscn`: becomes the village sandbox (§14.1).
- Keep the original wizard player available: copy the **original** `scenes/player.tscn` to `scenes/legacy/player_wizard.tscn` before editing, and have `scenes/legacy/island_preview.tscn` use it.

---
## 4. THE PLAYER — INDAH PRADIPTA (the prototype rig, re-dressed)

**Do not rebuild the character.** The prototype player rig is the main model by the author's request. Copy
`scripts/player_visual.gd` to `scripts/indah_visual.gd` and re-dress the copy. `player_visual.gd` itself stays
untouched, so the original wizard keeps working in `scenes/legacy/island_preview.tscn`.

### 4.1 Measured rig — do not change a number

| Part | Real value in `player_visual.gd` |
| --- | --- |
| Body group | `Model` (Node3D) at the local origin; everything below hangs off it |
| Head | sphere **r 0.39** (Ø 0.78), scaled `(1.02, 1.0, 0.96)`, pivot at **y 1.27** |
| Torso | superellipsoid radii `(0.30, 0.23, 0.21)`, roundness 0.5, centre **y 0.79** |
| Arm pivots | `(±0.34, 0.89, 0)`; sleeve sphere r 0.10, forearm capsule **r 0.072 h 0.27**, mitten sphere **r 0.082** |
| Leg pivots | `(±0.115, 0.46, 0)`; capsule **r 0.082 h 0.34**, foot superellipsoid `(0.115, 0.075, 0.17)` at y −0.36 |
| Face card | `Sprite3D`, 1.08 m wide, at `(0, −0.015, −0.398)` **with `rotation_degrees.y = 180`** |
| Blink | `face_blink.png` swapped in for 0.14 s, every 2.5–5.5 s |
| Walk cycle | legs ±0.65 rad, arms ∓0.55 rad, body bob up to 0.045 m |
| Total height | **≈ 1.66 m** feet to crown (≈ 2.1 heads) — the cast's height unit |
| Blob shadow | `Style.blob_shadow(world, ..., 1.15)`, ray-projected to the floor, scaled by air height |

The 1.66 m height and the 0.78 m head are **locked**. Every other character scales from this rig; do not
invent a new proportion system.

### 4.2 Required edits inside `scripts/indah_visual.gd`

1. Name the animated nodes exactly `Model`, `Head`, `ArmL`, `ArmR`, `LegL`, `LegR`, `Body`, `Face`,
   `BlobShadow`. The prototype leaves several unnamed; name them in the copy. Keep every pivot position and
   rotation above, so the existing walk/idle/jump code keeps working unchanged.
2. **Remove** the star hat, the square sunglasses, the Hawaiian-shirt and overalls textures, the gold buckle.
   Do **not** call `_build_tools()`, and do **not** define `select_slot()`, `current_tool()` or `use_tool()`.
   `player.gd` guards every tool call with `has_method()`, and `hud.gd` reveals the tool chip only through
   `show_tool()`, which then never fires (the chip is built hidden). So tools vanish and Q / 1–5 / F do
   nothing — **`player.gd`, `hud.gd` and `project.godot` stay untouched.**
3. Keep `_create_shadow()`, `_update_shadow()`, the blink timer and `set_expression()`. Add `worried`, `sad`
   and `determined` cases to `set_expression()`. Drop the umbrella branch entirely.
4. Keep the rig's existing mesh calls where they are; only swap materials and the parts listed in 4.3.

### 4.3 Indah's dress (textures from §11)

| Part | Mesh | Texture / tint |
| --- | --- | --- |
| Shirt body | superellipsoid `(0.30, 0.24, 0.215)` at y 0.80 | `uniform_white.png` `#FBF7EE` |
| Collar | two superellipsoids `(0.105, 0.045, 0.028)`, tilted ±22°, at y 1.015, z −0.19 | flat `#2C3E6B` |
| Breast pocket | box `(0.10, 0.06, 0.018)` at (−0.125, 0.925, −0.205) | flat `#F2EDE1` |
| Name tag | box `(0.095, 0.028, 0.012)` at (0.115, 0.955, −0.208) | flat `#FFFFFF` + `VillageKit.sign_label` "INDAH" |
| Skirt | cylinder top 0.285, bottom 0.395, h 0.36, at y 0.47 | `fabric_navy.png` `#2E3F63` |
| Socks | capsule r 0.084, h 0.14, at y 0.20 on each leg pivot | flat `#F4F1E8` |
| Shoes | superellipsoid `(0.118, 0.072, 0.175)` at y −0.365 | flat `#2A2A2E`, sole strip `#E9E5DA` |
| Hair | sphere r 0.405, scaled `(1.02, 0.92, 1.0)`, at y +0.055; bob mass at the nape; low ponytail capsule r 0.075, h 0.42, behind | flat `#2B2320`, highlight `#3A302B` |
| Fringe | 5 tapered tufts across the brow, as the prototype does | `#2B2320` |
| Backpack | superellipsoid `(0.19, 0.25, 0.115)` at (0, 0.84, +0.235) | `fabric_navy.png` `#33507F` |
| Straps | two superellipsoids `(0.042, 0.22, 0.028)` at ±0.14, y 0.90, z −0.16 | `#2C4468` |
| Patch | box `(0.055, 0.045, 0.008)` on the front pocket | flat `#C0503E` |
| Pencil | cylinder r 0.008, h 0.16, behind the right ear | flat `#E8BE45` |
| Face | existing face card on `Face` | `face_indah_*.png` (§8.2) |

Worn, never dirty: one scuffed shoe edge (a 0.01 m darker inset strip), one repaired strap seam, a soft fade on
the backpack's lower corner. No rips, no stains, no grime.

### 4.4 Scene wiring

- Copy the **original** `scenes/player.tscn` → `scenes/legacy/player_wizard.tscn` *before* editing anything, and
  point `scenes/legacy/island_preview.tscn` at that copy (§3.6).
- In the live `scenes/player.tscn`: root `collision_mask = 3`; the `Visual` node's script becomes
  `res://scripts/indah_visual.gd`; nothing else changes. Capsule stays **r 0.34, h 1.55**.
- `E` keeps working: `player.gd` scans the group **`interactable`** for members with `interact()`,
  `get_prompt_text()` or a `prompt_text` property within 2.6 m, and shows the prompt itself. Later sessions add
  props to that group; this session must not.
- Spawn the player in `scenes/main.tscn` at **(−79, 0.07, +2.0)** facing north (`rotation.y = 0`) — the first
  frame of Chapter 1, on the home path looking at her door.

### 4.5 What must not change in the player

Walk 4.1 / sprint 6.2 / jump 7.0 / gravity 24 / acceleration 22 / turn 11; the `CameraPivot` rig; the Tab
overview; the `Tool` input actions (they simply have no listener now). No new movement, no new states, no
animation authoring beyond the re-dress.

---

## 5. THE WORLD — ONE COORDINATE PLAN, NO OVERLAPS

**Footprint: 192 × 110 m.** Playable **X −96 … +96**, **Z −55 … +55**. 1 unit = 1 m, ground at y = 0.

### 5.1 The two rules that make this plan correct

1. **Every building stands on the NORTH side of the street it faces**, so its front (local +Z) points south
   toward both the road and the default camera. Nothing important is ever seen from the back.
2. **Zones never overlap.** Every rectangle below is disjoint; a prop is only placed inside the rectangle that
   owns it. `scripts/village_layout.gd` (§14.3) holds these rectangles as constants, and the automated check in
   §15.3 proves that no placement escapes its zone.

### 5.2 Zones (world metres, `(X, Z)`)

| ID | Zone | X | Z | Size | Contents |
| --- | --- | --- | --- | --- | --- |
| **R1** | Indah's home plot | −92 … −66 | −34 … +4 | 26 × 38 | House 9 × 7 at (−79, −12), porch, packed-earth yard, clothesline, water jar, bicycle leaning on the wall, papaya tree, low wooden fence, gravel path to the road, one bare bulb over the porch |
| **R2** | Neighbour lane | −64 … −44 | −32 … +4 | 20 × 36 | Two **non-enterable** houses (7 × 6 at (−59, −18) and (−49, −10)), shared water tap, potted plants, hanging laundry, narrow alley between them, three chickens (props only), the corner **warung** 3.4 × 2.6 at (−46, −4) |
| **R3** | Rice terraces | −42 … −4 | −48 … +4 | 38 × 52 | Two stepped paddy levels (y 0 and y 0.45) with 0.25 m earth bunds, shallow water quads, young rice rows, a scarecrow, bund path, one dead tree |
| **R4** | School compound | +4 … +64 | −48 … +4 | 60 × 52 | See §7 |
| **R5** | Post office | +70 … +90 | −16 … +4 | 20 × 20 | Counter building 8 × 6 at (+80, −6), notice board, bicycle stands, red post box, paved apron |
| **R6** | E-waste recycling centre | +64 … +94 | +14 … +40 | 30 × 26 | Gated compound, open shed 8 × 7 at (+79, +21), sorting yard, tubs, weighbridge plate, signboard |
| **R7** | Village green (south apron) | −96 … +58 | +14 … +55 | 154 × 41 | Mown grass, ditch with one plank footbridge, banana clumps, footpath, two benches, boundary hedge |
| **R8** | Backdrop (not walkable) | beyond ±96 / ±55 | — | — | Layered paddy haze, three soft hills, faint **city skyline silhouette to the east** |

The street band is carved **between R1–R6 and R7** and belongs to no zone rectangle:

| Street | Centreline | Width | Extent | Notes |
| --- | --- | --- | --- | --- |
| **Jalan Melati** | z = +9; a gentle S from x −88 to +10, then dead straight to +96 | 6.0 m carriageway + 2.0 m grass verge each side (z +6 … +12) | X −88 … +96 | Dirt with tyre ruts, 0.04 m crown, open drainage ditch on the south side at z +12.3 with one **plank footbridge** at x −30; utility poles every 14 m on the north verge with sagging wire spans |
| **Jalan Daur Ulang** (spur) | x = +65, from z +12 to +40 | 5.0 m | T-junction at (+65, +12) | Gravel, connects the road to the recycling-centre gate at (+79, +27) |
| **School approach** | x = +30 | 4.0 m | z +12 … +4 | Paved, joins the school forecourt |

**The straight carriageway from x +6 to x +96 is exactly 90 m** — that is the segment the Chapter 3
distance/speed puzzle measures. Do not shorten or curve it. The home door (−79, −8.5) to the school gate
(+30, +4) walk is ≈ 115 m; that is the Chapter 1 walk.

### 5.3 Map edge and horizon

- Same treatment as the island: a **rounded grass lip** (`superellipsoid`, radii 0.16–0.30, `#7FA85C`) along all
  four edges at y 0.03, and a **striped earth wall** (`cliff.png`, uv `(13.5, 1.3)`) dropping 5.2 m below it. No
  visible rectangle corner may sit inside the camera's 6.1 m reach; the lip curve hides them.
- **Boundary colliders live on layer 2 only** (never visible fences): four `StaticBody3D` boxes at x ±96.3 and
  z ±55.3, 4 m tall, named `Bound_N/E/S/W`.
- Backdrop: three `superellipsoid` hills at (−40, −150), (+30, −170), (+120, −120) in `#93BE8E` over a pale cliff
  base; a **city skyline** of 14 boxes, 12–34 m tall, at x +150 … +210, z −30, colour `#B9CBD4`, with
  `use_curve = false` (§3.3 G5) so it never sinks, and fog doing the rest. It must read as a smudge, never as
  detail.
- The south apron ends in paddy haze at z +55, not water. **There is no ocean anywhere in this map.**

### 5.4 Ground overlay plan

Reuse the Y-layer table in §3.3 exactly. Additionally:

- The road is a **ribbon** built by `VillageKit.ribbon()` from the control points above (G3), 4 m segments,
  crown 0.04 m, `road_dirt.png` uv `(1.4, 3.2)`.
- The school forecourt, post-office apron and recycling yard are `subdivided_plane()` patches at y 0.025,
  `cement_floor.png`, ≤ 2 m cells.
- Paddy water is the existing water shader with `rain_amount` driven by the weather flag, placed at y 0.036
  inside 0.25 m bunds, and never larger than a 9 × 12 m quad without subdivision.
- Damp patches by the shed and the scrap yard use `dirt_patch.png` at y 0.028, opacity 0.55 — a *damp* tone, not
  a dark stain.

---

## 6. BUILDING VOCABULARY (§6.1) — `VillageKit.build_building()`

`Props.build_house()` is the blue cottage and **must not be used for any village building** (G10). Copy its
*vocabulary* — plaster body, trim skirting, board corners, gable, oversized roof, arched door, shuttered
windows — into one parameterised builder in the new `scripts/village_kit.gd`.

### 6.1 The builder

```
VillageKit.build_building(parent, spec: Dictionary) -> Node3D
```

| Key | Type | Meaning |
| --- | --- | --- |
| `name` | String | root node name, e.g. `"Building_IndahHome"` |
| `pos` | Vector3 | footprint centre at ground level |
| `yaw` | float | degrees; front is local +Z, so 0 = faces south |
| `size` | Vector2 | `(W, D)` footprint in metres |
| `height` | float | wall height — 2.6–3.2 village, 3.6 school |
| `wall_tex` / `wall_tint` | String / Color | `plaster.png` or `school_plaster.png` |
| `roof` | String | `gable`, `hip`, `flat`, `lean`, `corrugated` |
| `roof_tex` / `roof_tint` | String / Color | `roof_terracotta.png`, `roof_weathered_blue.png` |
| `door` | Vector2 | `(width, height)` at local +Z, offset by `door_x` |
| `windows` | Array | per window `{x, y, w, h, shutter: bool}` on the front face |
| `porch` | bool / Vector2 | awning + posts + a 0.10 m slab |
| `open_side` | int | 0 = none, 1 = south face open (corridor, shed): pillars, no wall |

Rules baked into it:

- The body is a **rounded** volume: `superellipsoid` at roundness 0.18, or a `BoxMesh` with every vertical edge
  softened by a 0.06 m trim strip. No hard 90° silhouette.
- Walls, roofs and floors use `Style.world_material()` / `Style.flat_material()` — **never `flat_lit`** on a
  building (G1).
- **Roofs are built from ≤ 4 m segments** with `subdivide_width/height` set (G2). The 40 m school wing roof is
  10 segments, not one slab.
- Any wall face wider than 3 m gets `BoxMesh.subdivide_width = ceil(W / 2)`.
- Blob shadow at the base; `Props.add_collider` on layer 1; a doorway gap at least **1.3 × 2.2 m**.
- Return the root with named children `Body`, `Roof`, `Door`, `Windows`, `Porch`, `Collider` — later sessions
  animate the door.

### 6.2 The building specs this map needs

| Building | Size | Pos | Yaw | Roof | Notes |
| --- | --- | --- | --- | --- | --- |
| `Building_IndahHome` | 9 × 7 | (−79, −12) | 0 | gable, terracotta | Older and smaller; one repaired edge strip in `rust_patina` (soft patina only); bare bulb over the porch; low wooden fence at the yard |
| `Building_NeighbourA` | 7 × 6 | (−59, −18) | 0 | gable, weathered blue | Closed door, one warm lit window. Not enterable |
| `Building_NeighbourB` | 7 × 6 | (−49, −10) | 0 | gable, terracotta | Same; laundry line across the alley |
| `Building_Warung` | 3.4 × 2.6 | (−46, −4) | 0 | lean, corrugated | Closed roller shutter, small bench, hanging sachets; `sign_label` "WARUNG BU TINI" |
| `Building_PostOffice` | 8 × 6 | (+80, −6) | 0 | hip, weathered blue | Cream plaster, blue band, counter window, red post box on a post; `sign_label` "KANTOR POS" |
| `Building_RecyclingCentre` | 8 × 7 | (+79, +21) | 0 | lean, corrugated | Open front (`open_side = 1`), workbench, conveyor stub, two bins; `sign_label` "PUSAT DAUR ULANG E-WASTE" |
| `Building_Warehouse` | 10 × 7 | (+56, −42) | 0 | corrugated | See §7.1 |
| `Wing_A` / `Wing_B` | 40 × 8 | see §7.1 | 0 | gable, terracotta | School blocks, `wall_tex = school_plaster.png` |

Signs are **never** `Style.flat_label()` (G7). Use `VillageKit.sign_label()` (§14.2): a non-billboard
`Label3D` on a thin plate, `pixel_size 0.004`, no outline, facing local +Z.

---

## 7. THE SCHOOL — SMAN 1 SUKA MAJU

One constant, `SCHOOL_NAME := "SMAN 1 Suka Maju"`, feeds every sign, label and later dialogue line. The gate
board is a crisp `Label3D` (`VillageKit.sign_label`), never a painted texture.

### 7.0 Camera plan for school and interiors (the cutaway rule)

The camera sits **5.97 m south of the player, 3.05 m high**, and its ray uses layer 1 only (§3.6). So:

- **Every building's front faces +Z**, and every interior's **south (+Z) wall carries its collider on layer 2**
  while keeping its geometry. The camera then never collides, and the player still cannot walk out.
- Interior **ceiling at 3.0 m** (corridor 2.9 m, warehouse 4.2 m), so a 3.05 m camera slides under it.
- Ceilings cast nothing; no interior has a directional light. **Two** `OmniLight3D` per room as §3.5.
- Interiors opt out of the curve (`curve_strength = 0`) and use `Style.flat_lit` freely (G1 is about *exterior*
  walls only).
- Rooms are entered at floor level 0; the only step allowed anywhere is a **0.10 m** threshold, never more.

### 7.1 The compound (R4: X +4 … +64, Z −48 … +4)

Two parallel wings with the covered corridor between them, exactly as the brief describes, and a service court
between the two wings. All coordinates are world metres.

| Element | Footprint / pos | Notes |
| --- | --- | --- |
| **Gate + name sign** | gate at **(+30, +4)**, facing +Z | Two plaster pillars 0.45 × 0.45 × 2.4 m with cream caps, low iron gate standing open, board `SMAN 1 SUKA MAJU` above at y 2.1 |
| **Forecourt** | X +24 … +36, Z +1 … +4 | Paved apron, painted line, bicycle dismount point |
| **Guard post** | 2.4 × 2.2 at (+18, +1.5) | Kiosk, stool, wall calendar, broom; `Pak Umar`'s spot outside |
| **Flag pole** | (+26, +1.0) | 6 m pole, small paved apron, painted ring |
| **Yard / field** | X +8 … +52, Z −14.8 … +2 | Worn grass, two painted goal posts at x +10 and +50, basketball hoop at (+48, −12), painted court lines |
| **Wing A — classrooms** | 40 × 8, centre **(+26, −22)**; Z −26 … −18; X +6 … +46 | Three rooms in a row. **X-4 is the WEST room** (X +6.5 … +19), nearest the west corridor entrance. Cream plaster, muted terracotta roof built in 4 m segments, blue shutters, wide windows |
| **Corridor (selasar)** | 40 × 3.2, centre **(+26, −16.4)**; Z −18 … −14.8 | Open on its south side (+Z), square pillars every 4 m, shoe shelves, two notice boards, wall clock, potted plants, drinking-water station, one bench |
| **Service court** | X +6 … +46, Z −31 … −26 | 5 m gap between the wings: water tank, bins, two clothes lines, a tap. Reachable from both corridor ends |
| **Wing B — office / BK / lab** | 40 × 8, centre **(+26, −35)**; Z −39 … −31; X +6 … +46 | Fronts +Z onto the service court. **Staff room WEST** (X +6 … +19), **BK room MIDDLE** (X +19 … +30), **science lab EAST** (X +30 … +46) |
| **Corridor links** | 3.2 wide at X +6 … +9.2 and X +42.8 … +46, Z −31 … −14.8 | Covered walkways joining the corridor to Wing B |
| **Warehouse (gudang)** | 10 × 7 at (+56, −42); X +51 … +61, Z −45.5 … −38.5 | Corrugated shed, 6 × 5 m door opening facing +Z, stacked crates and dead furniture visible inside |
| **Scrap yard** | X +48 … +64, Z −38 … −28 | Open ground east of the wing: damp pallet with fungus boards, crates, a dead CRT, a tarp, weeds. Boundaries are the buildings and the map wall, not a fence |
| **Toilet block + tank** | 5 × 4 at (+8, −44); X +5.5 … +10.5, Z −46 … −42 | Small tiled block, tap row; blue water tank on a stand at (+12, −44) |
| **Bicycle racks** | 4.5 m run at (+33, +0.5) | Rounded metal loops, 6 slots, one bicycle parked |
| **School garden** | X +54 … +62, Z −26 … −4 | Flower beds, two mango trees (`build_tree("fruit")`), a bench, herb patch, compost bin; white picket only here (§3.4) |
| **Notice board** | on the corridor at (+26, 2.0, −14.75), facing +Z | Glass front, four pinned blank papers |

### 7.2 Classroom X-4 — interior seat grid (the measuring surface)

Interior scene `scenes/world/interiors/classroom_x4.tscn`, **12 × 8 m**, local origin at floor centre, entered
at y 0. Local axes follow the world convention: **local −Z = the blackboard wall**, **local +X = the window
wall**, **local −X = the door wall**, **local +Z = the cutaway wall** (geometry kept, collider on layer 2).

- Blackboard: 4.2 × 1.2 at local (0, 1.55, −3.92); teacher desk 1.6 × 0.7 at (0, 0, −3.0).
- Windows: six, 1.5 × 1.4, along +X at x 5.92, y 1.45, z −2.4 … +2.4.
- Door: 1.4 × 2.2 at local (−5.9, 0, +1.2) — opens to the corridor.
- Ceiling fans: two at (±2.6, 2.85, −0.6), pivots named `FanPivot_A/B`.
- **30 desks: 6 columns × 5 rows.**

| Axis | Values (local metres) |
| --- | --- |
| Columns C1 … C6 (X) | **−3.875, −2.325, −0.775, +0.775, +2.325, +3.875** (1.55 m pitch, symmetric about 0) |
| Rows R1 … R5 (Z) | **−2.50, −1.15, +0.20, +1.55, +2.90** (1.35 m pitch; R1 is the front row, R5 the back row) |
| Desk top | y 0.75, desk 0.62 × 0.42, chair centre at z + 0.42 |

- Anchors: **`Anchor_DeskTop_Seat_R<row>_C<col>`**, one `Marker3D` per seat at its desk-top centre
  (e.g. `Anchor_DeskTop_Seat_R5_C6` at local `(3.875, 0.75, 2.90)`). 30 of them, named exactly.
- **Indah's seat is `R5_C6`** — back row, window-side edge, which is the story's first image of her.
- `Spot_Router` on the window wall at local **(5.88, 2.30, −2.60)**; the physical router prop bolts there.
- `Spot_SeatIndah` at the same point as `Anchor_DeskTop_Seat_R5_C6`, y 0.
- **Do not bake distances or angles.** Session 2 derives every router-to-seat distance from these anchors at
  runtime, so the sine/cosine puzzle can never disagree with the furniture.
- Other anchors: `Spot_TeacherDesk` (0, 0, −3.0), `Spot_Blackboard` (0, 0, −3.9), `Spot_WallMap`
  (−2.8, 1.6, −3.9), `Spot_NoticeBoard` (−5.7, 1.5, −1.0), `Spot_ShoeRack` (−5.6, 0, +2.6),
  `Spot_Laptop` on Indah's own desk top, `Spot_HDD` beside it, `Spot_Bag` hanging on the `Spot_SeatIndah`
  chair back.

---

## 8. THE CAST — visual models only, no AI, no dialogue

### 8.1 One rig, three scale bands

All characters are the **same rig as Indah** (§4.1): oversized round head, tiny body, stubby limbs, mitten
hands, oval feet, face card, no fingers. Nothing is re-proportioned.

| Band | Scale | Height | Used by |
| --- | --- | --- | --- |
| Indah | 1.00 | 1.66 m | `indah` |
| Classmates | 1.00 ± 0.04 | 1.60–1.73 m | `dimas`, `ayu`, `rizki`, `sinta`, `student_a/b/c` |
| Adults | 1.04 – 1.12 | 1.73–1.86 m | parents, teachers, `pak_joko`, `pak_sigit`, `pak_umar` |

Deliver each as `scenes/characters/<id>.tscn` — a `Node3D` containing the model, its blob shadow, and named
children `Head`, `ArmL`, `ArmR`, `LegL`, `LegR`, `Body`, `Face`, `BlobShadow`. **No `CharacterBody3D`, no
colliders, no scripted behaviour.** Session 2 wraps them.

Descriptions below are dress only. Every character is clean and tidy; poverty shows as *wear, fading and small
repairs*.

| ID | Character | Design notes |
| --- | --- | --- |
| `indah` | Indah Pradipta, 16, class X-4 | As §4.3. Worn but clean second-hand uniform; the only student without a phone |
| `ibu_sri` | Mother | Muted teal batik blouse `#63A9A0` with a cream motif, long brown skirt, hair bun, sandals, apron. Warm, tired eyes (`face_adult_kind`) |
| `pak_darto` | Father | Faded blue work shirt `#7C93A8`, sleeves rolled to the elbow, dark trousers, soft cap, sandals, kind tired eyes |
| `bu_ratna` | Homeroom teacher, X-4 (Indonesian) | Terracotta batik blouse `#C97A5A`, navy pencil skirt, glasses, lanyard, clipboard under one arm |
| `bu_sari` | Counsellor (BK) | Lilac blouse `#A88BC0`, soft cardigan, folder, glasses; sitting posture props in her room |
| `pak_hendra` | Physics teacher | White lab coat `#F6F4EF` over a shirt and tie, glasses, goggles pushed up on his head |
| `pak_joko` | E-waste centre owner | Teal-grey overalls `#6E8E88`, work gloves in the pocket, flat cap, boots, warm smile |
| `pak_sigit` | Postman | Khaki shirt `#B9A87E`, shoulder bag, peaked cap, shorts, sandals |
| `dimas` | Classmate, the one who posts the photo | Slightly taller (scale 1.04), very neat uniform, side-parted hair, new shoes, phone in hand. Two face sets: `face_teen_smug`, `face_teen_sorry` |
| `ayu` | Classmate, kind | Pastel lilac hijab `#E7DDF0`, neat uniform, tablet under her arm |
| `rizki` | Classmate, follows Dimas | Rounder (scale 1.03), messy hair, untucked shirt, one shoe strap undone |
| `sinta` | Class president | Immaculate uniform, name tag, clipboard, hair tied back |
| `pak_umar` | School guard | Khaki uniform `#9C9464`, cap, a broom or a watering can in hand |
| `student_a/b/c` | Background students | Boy / girl / hijab girl, swappable uniform accents so a crowd never looks cloned |
| `neighbour_a/b` | Background adults | Two variants for the lane; one watering a plant, one on a stool |

### 8.2 Face textures (256 px, appended to `tools/generate_assets.py`)

New: `face_indah_neutral`, `face_indah_happy`, `face_indah_worried`, `face_indah_sad`,
`face_indah_determined`, `face_adult_kind`, `face_adult_strict`, `face_teen_smug`, `face_teen_sorry`,
`face_student_neutral`.

Reuse as-is: `face_neutral`, `face_happy`, `face_surprised`, `face_blink` (every character shares
`face_blink`). All face cards keep the prototype's dark oval eyes, soft blush and small mouth, at the same
1.08 m card size, so the blink swap keeps working.

### 8.3 NPC spots (anchors only — no scripts, no bubble UI)

`Marker3D`, y = 0, named `Spot_NPC_<Who>_<Where>`:

| Anchor | World pos | Facing | Used for |
| --- | --- | --- | --- |
| `Spot_NPC_BuRatna_Class` | classroom local (0, 0, −2.4) | +Z | The laptop-test announcement |
| `Spot_NPC_BuRatna_Yard` | (+34, −6) | +Z | Yard chat after class |
| `Spot_NPC_PakUmar_Gate` | (+22, +2.4) | +Z | Gate greeting |
| `Spot_NPC_StudentA_Yard` | (+38, −8) | +Z | Background chat bubble |
| `Spot_NPC_StudentB_Yard` | (+40, −10) | +Z | Background chat bubble |
| `Spot_NPC_StudentC_Corridor` | (+16, −16.3) | +Z | Whispering pair, west half |
| `Spot_NPC_Dimas_Corridor` | (+12, −16.3) | +Z | The corridor walk in Chapter 2 |
| `Spot_NPC_Ayu_Corridor` | (+20, −16.3) | +Z | The kind classmate |
| `Spot_NPC_Rizki_Yard` | (+42, −6) | +Z | Follower, with Dimas |
| `Spot_NPC_Sinta_Class` | classroom local (+3.9, 0, −2.4) | +Z | Class president at the board |
| `Spot_NPC_NeighbourA_Lane` | (−52, −6) | +Z | Lane dressing |
| `Spot_NPC_NeighbourB_Lane` | (−58, −12) | +Z | Lane dressing |
| `Spot_NPC_PakSigit_Counter` | (+80, −4.6) | +Z | Post office counter |
| `Spot_NPC_PakJoko_Shed` | (+79, +23.4) | +Z | Recycling centre door |

Place the models at these anchors as static dressing so the map reads as inhabited; session 2 turns them into
behaviour.

---

## 9. THE INTERIORS — eight scenes, cutaway, own local origin

Each interior is its own scene with **its local origin at floor centre, y = 0**, a ceiling, a collider-less
south wall (§7.0), and **two** `OmniLight3D` at `(±W/4, H − 0.4, 0)` — `#FFF0D6`, energy 0.9, range 7.5,
shadows off. Ambient `#F4EBDD` @ 0.95, no fog, no sun, `curve_strength = 0`.

| Scene | Footprint | Height | Contents |
| --- | --- | --- | --- |
| `scenes/world/interiors/indah_home.tscn` | 11 × 8 | 2.9 | Living room (sofa, low table, old CRT TV on a wooden stand, framed family photo, shelf with school photos and a jar of pens, the card table where the unmarked box is opened), Indah's bedroom 4 × 4 (narrow bed, study desk under the window, wall shelf, one poster, backpack hook), kitchen nook (rice cooker, kettle, dish rack), front porch with two plastic chairs |
| `scenes/world/interiors/classroom_x4.tscn` | 12 × 8 | 3.0 | Exactly §7.2: 30 desks, teacher desk, blackboard + chalk tray, wall clock, two ceiling fans, six windows, shoe rack by the door, **village–city wall map**, "class rules" poster, bookshelf, broom in the corner |
| `scenes/world/interiors/school_corridor.tscn` | 40 × 3.2 | 2.9 | The corridor instanced on its own for photographs and for Chapter 2's continuous walk: colonnade on one side, classroom doors, notice boards, shoe shelves, clock, drinking-water station, one bench, potted plants |
| `scenes/world/interiors/staff_room.tscn` | 13 × 8 | 2.9 | Four desks with stacked papers, filing cabinet, shelf, kettle, and the **round mediation table** (Ø 2.2 m, four chairs) by the window with a soft curtain |
| `scenes/world/interiors/bk_room.tscn` | 8 × 6 | 2.9 | Counsellor's desk, two soft chairs facing each other, low table with tissues, shelf of folders, a plant, a curtain, a wall poster about asking for help; calm and private |
| `scenes/world/interiors/science_lab.tscn` | 10 × 8 | 3.0 | Four lab benches with stools, sink + tap, shelf of labelled jars, the **fluid apparatus** on the demo bench, fume hood (closed), periodic-table chart, eyewash, first-aid box, gas taps |
| `scenes/world/interiors/school_warehouse.tscn` | 10 × 7 | 4.2 | Shelving, stacked crates, rolled banners, old chairs, two dead desktop PCs, dust motes in a light shaft, a single hanging bulb |
| `scenes/world/interiors/ewaste_shed.tscn` | 12 × 9 | 3.6 | 6 m conveyor with motor housing and side rails, two sorting bins (hazardous / non-hazardous), workbench with a pegboard tool wall, microscope station with a stool, component crates, the **e-waste pile**, a damp pallet with fungus boards, a chalkboard with a sorting diagram, gloves and goggles on hooks |

Interior rule of thumb: the room is seen from outside more often than from inside, because the camera stays
5.97 m away. So the **rear wall and both side walls carry the visual weight** (posters, shelves, windows) and
the front half of the floor stays clear enough that the camera's line to Indah is never blocked by furniture
taller than 1.2 m within 2 m of the south wall.

### 9.1 Doors, spawns and the scene contract

- Every door is a **frame + collider** with a `Marker3D` just inside and just outside.
- Naming, exact: `Door_<from>_to_<to>` (e.g. `Door_Village_to_IndahHome`) and `Spawn_<scene>_<n>`
  (e.g. `Spawn_IndahHome_1` inside, `Spawn_IndahHome_2` outside on the porch).
- Store intent as **metadata only**: `set_meta("target_scene", "res://...")`, `set_meta("target_spawn",
  "Spawn_X_1")`. **No transition script** — session 2 writes it.
- Clear opening **≥ 1.3 m wide, ≥ 2.2 m high**; thresholds flush; **no step above 0.10 m** anywhere.
- Interiors are not physically connected to the exterior. They are separate scenes in the same world
  convention (local origin at floor centre).

### 9.2 The door table (build all 16)

| From | To | Door node | Target spawn |
| --- | --- | --- | --- |
| Village | IndahHome | `Door_Village_to_IndahHome` | `Spawn_IndahHome_1` |
| IndahHome | Village | `Door_IndahHome_to_Village` | `Spawn_IndahHome_2` |
| Village | ClassroomX4 | `Door_Village_to_ClassroomX4` | `Spawn_ClassroomX4_1` |
| ClassroomX4 | Village | `Door_ClassroomX4_to_Village` | `Spawn_ClassroomX4_2` |
| Village | Corridor | `Door_Village_to_Corridor` | `Spawn_Corridor_1` |
| Corridor | Village | `Door_Corridor_to_Village` | `Spawn_Corridor_2` |
| Village | StaffRoom | `Door_Village_to_StaffRoom` | `Spawn_StaffRoom_1` |
| StaffRoom | Village | `Door_StaffRoom_to_Village` | `Spawn_StaffRoom_2` |
| Village | BKRoom | `Door_Village_to_BKRoom` | `Spawn_BKRoom_1` |
| BKRoom | Village | `Door_BKRoom_to_Village` | `Spawn_BKRoom_2` |
| Village | ScienceLab | `Door_Village_to_ScienceLab` | `Spawn_ScienceLab_1` |
| ScienceLab | Village | `Door_ScienceLab_to_Village` | `Spawn_ScienceLab_2` |
| Village | Warehouse | `Door_Village_to_Warehouse` | `Spawn_Warehouse_1` |
| Warehouse | Village | `Door_Warehouse_to_Village` | `Spawn_Warehouse_2` |
| Village | EWasteShed | `Door_Village_to_EWasteShed` | `Spawn_EWasteShed_1` |
| EWasteShed | Village | `Door_EWasteShed_to_Village` | `Spawn_EWasteShed_2` |

The exterior `Door_*` frames sit in their building's front wall at the §7.1 coordinates; the interior `Door_*`
frames sit in the room's −X wall (classroom, staff room, BK room, lab) or −Z wall (home, warehouse, shed),
whichever the plan puts away from the cutaway side.

### 9.3 `Spot_*` anchors

`Marker3D`, y at floor or table top, one per reserved interaction. Build all of these:

`Spot_SeatIndah`, `Spot_Laptop`, `Spot_HDD`, `Spot_Bag`, `Spot_Notebook`, `Spot_TV`, `Spot_Newspaper`,
`Spot_LivingRoom`, `Spot_TeacherDesk`, `Spot_Blackboard`, `Spot_WallMap`, `Spot_NoticeBoard`, `Spot_Router`,
`Spot_Corridor_West`, `Spot_Corridor_East`, `Spot_MediationTable`, `Spot_BKChairs`, `Spot_FluidDemo`,
`Spot_PeriodicTable`, `Spot_WarehouseShelves`, `Spot_ScrapPile`, `Spot_FungusBoards`, `Spot_Conveyor`,
`Spot_SortingBins`, `Spot_Workbench`, `Spot_ComponentCrates`, `Spot_Microscope`, `Spot_PostCounter`,
`Spot_PostBox`, `Spot_SortingTub`, `Spot_Bicycle`, `Spot_Clothesline`, `Spot_WaterJar`, `Spot_Scarecrow`.

Anchors are inert: no scripts, no UI, no groups. A later session attaches behaviour to the name.

### 9.4 Waypoint, route and camera anchors

These are the anchors the §2.1 beat table names. They are `Marker3D`s with no trail, no arrow and no script;
session 2 draws the waypoint and measures the routes.

| Anchor | Kind | World position | Reserved for |
| --- | --- | --- | --- |
| `Waypoint_SchoolGate` | Marker3D | (+30, 0, +4) | Chapter 1 walk target |
| `Waypoint_PostOffice` | Marker3D | (+80, 0, +4) | Chapter 3 ride target |
| `Route_PostOffice_Start` | Marker3D | (−79, 0, +6.5) | Start of the bike run, home gate |
| `Route_PostOffice_End` | Marker3D | (+80, 0, +6.5) | End of the bike run, post office |
| `Route_Recycling_Start` | Marker3D | (+80, 0, +6.5) | Start of the second run, post office |
| `Route_Recycling_End` | Marker3D | (+79, 0, +27) | Recycling-centre gate |
| `CamShot_HomeRemote` | Marker3D + metadata | cam (−79, 4.2, +26), look (−79, 1.6, −8) | The "remote, at the city's edge" wide shot |
| `CamShot_SchoolExterior` | Marker3D + metadata | cam (+30, 4.6, +34), look (+30, 2.2, −4) | The school facade shot |
| `CamShot_ShedInterior` | Marker3D + metadata | cam (+79, 2.6, +12), look (+79, 1.2, −2) | The e-waste shed reveal |
| `CamShot_ClassroomBack` | Marker3D + metadata | cam local (0, 2.4, +7.4), look (3.9, 1.0, +2.9) | Indah at the back, window side |

`Route_*` markers sit on the road surface at the verge, never in the ditch. The start and end pairs are the
only two points session 2 needs to derive distance, speed and acceleration; **do not add a third** unless the
manifest says why.

---

## 10. HERO PROPS (good from the fixed camera *and* in close-up)

Every prop is a scene under `scenes/props/` unless noted, built from `Style` meshes, with a blob shadow when it
stands on the ground and a collider when it is solid. **Node names below are contracts** — later sessions
animate them, so they must exist exactly.

### 10.1 Devices

| Prop | File | Public child nodes | Notes |
| --- | --- | --- | --- |
| `Prop_LaptopOld` | `scenes/props/prop_laptop_old.tscn` | `Lid`, `Base`, `Screen`, `Keyboard`, `Sticker` | 15", **3 cm** thick body, chunky 1.8 cm bezel, two USB-A ports on the right, **one rubber foot missing** (a 4 mm gap at the back-left corner), faded graphite shell `#4C5259`, cartoon-cloud sticker on the lid, one hairline scratch on the front-right corner. Must read *old*, not *broken* |
| `Prop_LaptopGood` | `prop_laptop_good.tscn` | `Lid`, `Screen` | Thin silver `#C9CDD2`, 1.6 cm body, 0.6 cm bezel; one variant with a soft glowing logo strip (`Emission`) |
| `Prop_Tablet` | `prop_tablet.tscn` | `Screen` | 10", 0.8 cm, cream bezel, soft blue back `#8FB3D9` |
| `Prop_Phone` | `prop_phone.tscn` | `Screen` | Rounded slab, dark glass `#1F2429`, camera bump. Physical prop only; the chat UI is session 2's |
| `Prop_Bag` | `prop_school_bag.tscn` | `Flap`, `Pocket` | Navy backpack, front pocket, one worn strap edge, small red patch |
| `Prop_Router` | `prop_router.tscn` | `LED_1..4`, `AntennaA`, `AntennaB` | White rounded box 0.22 × 0.16 × 0.045, two antennas, four tiny LEDs, wall bracket |
| `Prop_BatterySwollen` | `prop_battery_swollen.tscn` | `Cell` | Laptop battery pack with a **visible rounded bulge** — soft, not split; the bulge is geometry, never a crack texture |
| `Prop_LaptopRefurb` | `prop_laptop_refurb.tscn` | `Lid`, `Screen` | Mid-range refurb: clean silver-grey, one fresh sticker, a small "REFURBISHED" tag |

### 10.2 The HDD kit (the physics cutscene subject)

`Prop_HDD_Exploded` (`prop_hdd_exploded.tscn`) — every part an individually named child, all separated along a
soft axis so session 2 can tween them:

`CaseTop`, `CaseBottom`, `Platter_1`, `Platter_2`, `Spindle`, `ActuatorArm`, `ReadHead`, `Magnet`,
`PCB`, `Chip_1`, `Chip_2`, `SATA`, `Screw_1` … `Screw_6`.

Platters are **matte sheen, not chrome** (`platter_sheen.png`, roughness 0.45, metallic 0.15) so they never
flash a mirror at the camera. Also provide `Prop_HDD_Assembled` (`prop_hdd_assembled.tscn`) as one closed unit.

### 10.3 Science and workshop

| Prop | File | Public child nodes | Notes |
| --- | --- | --- | --- |
| `Prop_FluidApparatus` | `prop_fluid_apparatus.tscn` | `PlungerA`, `PlungerB`, `Gauge`, `Float`, `Water`, `Tube` | Two clear cylinders joined by a tube, two plungers of different diameter (0.14 / 0.28 m), pressure gauge with a needle, small float, clamp stand |
| `Prop_Microscope` | `prop_microscope.tscn` | `Stage`, `Lens`, `Eyepiece`, `Mirror` | Base, arm, stage with clips, three objectives, LED mirror |
| `Prop_EWastePile` | `prop_ewaste_pile.tscn` | `PileRoot` + `Piece_1 … Piece_12` | ≥ 12 distinct rounded pieces: CRT shell, tower PC, CPU chip, cooling fan, PSU, coiled cable, **swollen battery pack**, keyboard, phone carcass, two boards, capacitor cylinders, heat sink. Soft-edged and desaturated — never jagged trash |
| `Prop_FungusRhizopus` | `prop_fungus_rhizopus.tscn` | `Colony` | Grey-white fuzzy cluster with tiny black pinheads on damp cardboard |
| `Prop_FungusAspergillus` | `prop_fungus_aspergillus.tscn` | `Colony`, `Dish` | Yellow-green colony on a board and in a petri dish |
| `Prop_Slides` | `prop_slides.tscn` | `Slide_1..3` | Three blank slides in a tray |
| `Prop_Workbench` | `prop_workbench.tscn` | `Top`, `Vice`, `ToolWall` | Bench with a pegboard wall carrying screwdrivers (3 sizes), soldering iron + stand, multimeter, wire cutters, tweezers, a spool of solder |
| `Prop_Conveyor` | `prop_conveyor.tscn` | `Belt`, `Roller_1..8`, `Motor`, `RailL`, `RailR`, `EStop` | 6 m belt, visible rollers, motor housing, side rails, two legs, rubber belt material; `Label3D` placard "0.8 m/s" |
| `Prop_SortingBins` | `prop_sorting_bins.tscn` | `BinHazard`, `BinSafe` | Hazardous: warm yellow `#F0C045` + black triangle icon. Non-hazardous: teal `#63A9A0` + recycling icon. **Shape + text, never colour alone** |
| `Prop_SortingTub` | `prop_sorting_tub.tscn` | `Tub` | 5 × 2 m shallow tub — the quadratic-puzzle object, 10 m² |
| `Prop_RebuiltCase` | `prop_rebuilt_case.tscn` | `CaseTop`, `CaseBottom`, `Ports` | Empty device casing with ports, ready for the assembly beat |
| `Prop_PeriodicTable` | `prop_periodic_table.tscn` | `Poster`, `Cell_1..12` | 1.2 × 0.8 m wall poster, 12 element cells as `Label3D` (symbol + atomic number) |
| `Prop_WallMap` | `prop_wall_map.tscn` | `Poster` | 1.2 × 0.9 m painted poster, 512 px texture, `Label3D` place names "Desa Suka Maju" and "Kota"; paddy fields meeting the city grid. This is the geography beat |

### 10.4 Everyday objects

| Prop | File | Public child nodes | Notes |
| --- | --- | --- | --- |
| `Prop_TV` | `prop_tv.tscn` | `Screen`, `DialL`, `DialR`, `Antenna` | Old CRT on a wooden stand, rounded cream-grey `#D9D2C4`, two dials, bent antenna, a soft glow plane for the screen, a doily on top |
| `Prop_Newspaper` | `prop_newspaper.tscn` | `Page`, `Headline` | Folded broadsheet, 512 px layout texture, crisp `Label3D` headline plate "E-WASTE FIRE SPREADS THROUGH REGENCY FOREST" |
| `Prop_Booklet` | `prop_booklet.tscn` | `Cover`, `Pages` | Pocket-size science guide, cream cover, staple binding, 3D page block |
| `Prop_Notebook` | `prop_notebook.tscn` | `Cover`, `Pages`, `Pencil` | A5 lined notebook with an open variant `Prop_Notebook_Open` (`prop_notebook_open.tscn`, nodes `PageL`, `PageR`) for the Chapter 3 IPO log |
| `Prop_BoxUnmarked` | `prop_box_unmarked.tscn` | `Lid`, `Tape` | Plain cardboard box, no label, one strip of packing tape, worn corner. The used-laptop box |
| `Prop_Bicycle` | `prop_bicycle.tscn` | `WheelF`, `WheelR`, `Frame`, `Basket`, `Bell` | Rounded tube frame, basket, bell, fenders, rear rack, navy `#33507F` |
| `Prop_SchoolDesk` | `prop_school_desk.tscn` | `DeskTop`, `Chair`, `NameSlot` | Rounded, scuffed edges, name-tag slot; instanced 30× in the classroom |
| `Prop_TeacherDesk` | `prop_teacher_desk.tscn` | `Top`, `Drawers` | Wider, one drawer, a stack of books |
| `Prop_Blackboard` | `prop_blackboard.tscn` | `Board`, `Tray` | Blackboard with chalk tray, chalk and eraser |
| `Prop_WallClock` | `prop_wall_clock.tscn` | `HandHour`, `HandMinute` | Pivots for the later sped-up clock beat |
| `Prop_CeilingFan` | `prop_ceiling_fan.tscn` | `FanPivot` | Three blades on a pivot node; rotation left to session 2 |
| `Prop_ShoeRack` | `prop_shoe_rack.tscn` | `Shelf_1..3` | Wooden rack, a few pairs of shoes |
| `Prop_Bookshelf` | `prop_bookshelf.tscn` | `Shelf_1..4` | Books as rounded blocks, no readable text |
| `Prop_NoticeBoard` | `prop_notice_board.tscn` | `Glass`, `Paper_1..4` | Glass front, four pinned blank papers |
| `Prop_WaterTank` | `prop_water_tank.tscn` | `Tank`, `Stand`, `Tap` | Blue tank on a stand |
| `Prop_WaterJar` | `prop_water_jar.tscn` | `Jar`, `Ladle` | Terracotta jar with a ladle, home yard |
| `Prop_Clothesline` | `prop_clothesline.tscn` | `Line`, `Cloth_1..4` | Two posts, sagging line, four soft cloths |
| `Prop_Scarecrow` | `prop_scarecrow.tscn` | `Cross`, `Hat`, `Coat` | Round hat, patched coat, gentle face |
| `Prop_CompostBin` | `prop_compost_bin.tscn` | `Bin`, `Lid` | Rounded bin with a lid |
| `Prop_UtilityPole` | `prop_utility_pole.tscn` | `Pole`, `Crossarm`, `Wire` | 7 m pole, crossarm, sagging wire span scaled per span |
| `Prop_Footbridge` | `prop_footbridge.tscn` | `Plank_1..3`, `RailL`, `RailR` | Plank bridge over the ditch |
| `Prop_Gate` | `prop_school_gate.tscn` | `PillarL`, `PillarR`, `GateL`, `GateR`, `Sign` | Two plaster pillars with cream caps, low iron gate standing open, name board |
| `Prop_FlagPole` | `prop_flag_pole.tscn` | `Pole`, `Flag` | 6 m pole, small paved apron |
| `Prop_GoalPost` | `prop_goal_post.tscn` | `PostL`, `PostR`, `Bar` | Painted wooden goal |
| `Prop_BasketballHoop` | `prop_basketball_hoop.tscn` | `Backboard`, `Rim` | Rounded backboard, soft rim |
| `Prop_BikeRack` | `prop_bike_rack.tscn` | `Loop_1..6` | Six rounded metal loops |
| `Prop_PostBox` | `prop_post_box.tscn` | `Box`, `Slot`, `Flag` | Red post box on a post, post office |
| `Prop_WarungCounter` | `prop_warung_counter.tscn` | `Counter`, `Shutter` | Closed roller shutter, small bench, hanging sachets |
| `Prop_Crate` / `Prop_Box` | `prop_crate.tscn` | `Lid` | Rounded crates and boxes in three sizes, reused everywhere |
| `Prop_OldChair` | `prop_old_chair.tscn` | `Seat`, `Back` | Stackable, for the warehouse |
| `Prop_HangingBulb` | `prop_hanging_bulb.tscn` | `Bulb`, `Light` | Bare bulb on a cord, warm 0.35-energy omni, shadows off |
| `Prop_DustMotes` | `prop_dust_motes.tscn` | `Motes` | `GPUParticles3D`, 60 particles, 0.5–1.2 mm, slow drift, in the warehouse light shaft |
| `Prop_RiceTuft` | `prop_rice_tuft.tscn` | — | One low tuft for `MultiMeshInstance3D`; the terraces instance it, never place by hand |
| `Prop_Tarp` | `prop_tarp.tscn` | — | Draped tarp over crates in the scrap yard |

Every prop above also gets a **`get_prompt_text()`-free** presence: this session does not make anything
interactive, and nothing joins the `interactable` group.

---

## 11. TEXTURES (256–512 px, appended generators, fixed seeds)

Reuse unchanged: `grass`, `dirt`, `dirt_patch`, `sand`, `plaza`, `cliff`, `plaster`, `roof_*`, `door_wood`,
`bark`, `leaf`, `palm_frond`, `flower_*`, `awning_stripes`, `umbrella_*`, `blob_shadow`, `rain_streak`,
`cursor_glove`, `caustic`, `face_*`, `shirt_white`, `overalls`, `hat_stars`.

New (each in its own generator with `random.seed(k); np.random.seed(k)` first — G8):

| Texture | Size | Use |
| --- | --- | --- |
| `road_dirt` | 512 | Packed earth carriageway with two soft tyre ruts, no stones |
| `gravel` | 256 | Home path, recycling spur |
| `cement_floor` | 512 | Forecourt, post-office apron, corridor floor |
| `school_plaster` | 512 | School walls: cream with a faint patch of fading, no streaks |
| `roof_terracotta` | 512 | Muted soft tiles, rows with a thick eave shade |
| `roof_weathered_blue` | 512 | The same tiles, blue-grey, faded on one edge |
| `blackboard` | 512 | Slate with faint chalk dust, no gibberish writing |
| `wood_desk` | 256 | Desk tops, scuffed at the front edge only |
| `wood_floor` | 512 | Interior floors, wide boards |
| `batik_teal` / `batik_terracotta` / `batik_lilac` | 256 | Simple repeating motif (dots, petals, a wave), no cultural caricature, no figures |
| `uniform_white` | 256 | Shirt fabric with a soft weave |
| `fabric_navy` | 256 | Skirt, backpack, trousers |
| `hijab_fabric` | 256 | Ayu's lilac hijab, fine matte weave |
| `pcb_green` | 512 | Board base with masked areas |
| `circuit_traces` | 512 | Traces for `pcb_green` overlay |
| `metal_brushed` | 256 | Ports, rails, hinges |
| `platter_sheen` | 256 | Matte radial sheen for the HDD platters |
| `chip_black` | 128 | IC bodies |
| `mold_gray` / `mold_green` | 256 | Rhizopus and Aspergillus colonies |
| `newspaper_layout` | 512 | Four columns of grey text bars, one photo block, no readable words |
| `book_cover` | 256 | Cream booklet cover with a thin border |
| `notebook_page` | 512 | Ruled lines, faint margin |
| `wall_map` | 512 | Paddy fields meeting a city grid, soft coast of colour |
| `poster_rules` | 512 | Class rules layout: a heading bar and five blank lines |
| `safety_icon_hazard` / `safety_icon_recycle` | 128 | Flat white icon on transparent, used on the bins |
| `conveyor_belt` | 256 | Rubber with a fine cross-hatch |
| `cardboard` | 256 | Corrugation on the edges, flat faces |
| `rust_patina` | 256 | **Soft** patina, used only on the home's roof edge and the shed's hinges — never as dirt anywhere |

Rules: linear filtering **with mipmaps**, no nearest, no hard black, no neon, no photo textures, no downloads.
Max ~120 distinct world materials (tint reuse, G9).

---

## 12. AUDIO (synthesized in the same script, `wave`, looping)

| Cue | Length | Brief |
| --- | --- | --- |
| `music_village` | 60 s | Warm kalimba + soft strings, ≈ 88 bpm |
| `music_school` | 55 s | Lighter ukulele + glockenspiel, ≈ 100 bpm |
| `music_worry` | 50 s | Sparse felt piano, minor, ≈ 72 bpm |
| `music_hope` | 55 s | Warm swell, major, ≈ 84 bpm |
| `music_ending` | 65 s | Gentle full arrangement, returns the village theme |
| `amb_village_day` | 55 s | Birds, one distant motorbike, wind in bamboo |
| `amb_school_yard` | 50 s | Children far away, birds, a ball |
| `amb_corridor` | 50 s | Muffled chatter, footsteps |
| `amb_classroom` | 45 s | Room tone, a ceiling fan |
| `amb_shed` | 55 s | Insects, distant traffic, a loose sheet of roofing |
| `amb_warehouse` | 45 s | Hollow room tone |
| `sfx_laptop_open`, `sfx_typing_loop`, `sfx_fan_spinup`, `sfx_hdd_spin`, `sfx_hdd_click` | 0.3–4 s | Laptop and drive beats |
| `sfx_ui_blip`, `sfx_ui_confirm`, `sfx_page`, `sfx_notification` | 0.1–0.6 s | Cream UI, soft sine/triangle |
| `sfx_bell_school` | 3 s | Two-tone hand bell, warm |
| `sfx_footstep_dirt`, `sfx_footstep_cement`, `sfx_footstep_wood` | 0.2 s each | Three surfaces |
| `sfx_bike_bell`, `sfx_bike_freewheel` | 0.4 / 2 s | Bicycle |
| `sfx_conveyor_loop` | 5 s | Motor + belt |
| `sfx_solder`, `sfx_water_pour`, `sfx_plunger`, `sfx_shutter` | 0.6–2 s | Workshop and home |

Loop points must be declared (`loop_mode = LOOP_FORWARD`) exactly as `world.gd` does.

---

## 13. UI ASSETS (icons now, UI in session 2)

128 px PNGs, drawn by the same script, soft outline, cream field, no gradients harsher than 20%:

`icon_book`, `icon_pencil_case`, `icon_bottle`, `icon_bag`, `icon_laptop_old`, `icon_laptop_good`,
`icon_evidence`, `icon_copper_wire`, `icon_fan`, `icon_chip`, `icon_battery`, `icon_fungus`, `icon_board`,
`icon_casing`, `icon_newspaper`, `icon_booklet`, `icon_notebook`, `icon_phone`, `icon_glove` (reuses the cursor).

No UI scene, no theme changes, no menu work this session.

---

## 14. CODE KIT, BOOT SCENE AND STAGING VIEWS

New files, all in English with English comments:

`scripts/village_layout.gd`, `scripts/village_kit.gd`, `scripts/village_builder.gd`,
`scripts/indah_visual.gd`, plus the eight interior scenes and the prop scenes above.

### 14.1 `scenes/main.tscn` becomes the village sandbox

Keep the existing node skeleton (`Player` + `CameraPivot/Camera3D`), add `Village` (`Node3D`, script
`village_builder.gd`), and change nothing else structurally. It must boot **straight into the village** with
Indah controllable by WASD / Shift / Space / E.

`village_builder.gd` mirrors `world.gd`'s discipline and method names, adapted, not subclassed:

`_ready()`, `_process()`, `_build_environment()`, `_build_ground()`, `_build_road()`, `_build_home()`,
`_build_lane()`, `_build_terrace()`, `_build_school()`, `_build_post_office()`, `_build_recycling()`,
`_build_dressing()`, `_build_horizon()`, `_build_clouds()`, `_build_rain()`, `_build_hud()`,
`_apply_view()`, `_read_view()`, `_read_weather_flag()`, `_set_mode()`, `_apply_sky()`, `_flash_bubble()`.

Copy from `world.gd` unchanged (§3.5): `SKY_DAY`, `SKY_DUSK`, `SKY_NIGHT`, `SKY_RAIN`, `_sky_blend`
behaviour, `_build_clouds()` (drift 0.55 m/s, span 150 m), `_build_rain()`, `_build_hud()`, `_start_audio()`.

**`_process` must be exactly this important part** (G4):

```gdscript
var cam := get_viewport().get_camera_3d()
if cam:
    RenderingServer.global_shader_parameter_set("curve_camera_position", cam.global_position)
if _flat_world or _inside_interior:
    RenderingServer.global_shader_parameter_set("curve_strength", 0.0)
```

and restore `0.0007` when back outside. `_flat_world` is true for `--view=topdown` and `--view=overview`;
`_inside_interior` is true whenever an interior camera shot is staged.

### 14.2 `scripts/village_kit.gd` — the helpers G1–G9 ask for

```
VillageKit.ribbon(parent, points: PackedVector3Array, width: float, tex: String, uv: Vector2,
                  y: float, name: String) -> MeshInstance3D
```
Builds a curved strip from control points, **4 m segments**, y-layered per §3.3. Used for Jalan Melati, the
spur, the ditch and every path longer than 4 m. Never `Style.ground_quad()` for these (G3).

```
VillageKit.subdivided_plane(parent, size: Vector2, divisions: Vector2, tex: String, tint: Color,
                            pos: Vector3, y: float, name: String) -> MeshInstance3D
```
A `PlaneMesh` with `subdivide_width/depth` set so cells are **≤ 2 m** (G2). Used for the forecourts, the
paddy water, the yard and the school garden beds.

```
VillageKit.sign_label(parent, text: String, pos: Vector3, height: float, yaw: float,
                      colour: Color, name: String) -> Label3D
```
**Non-billboard** (G7), `pixel_size 0.004`, `outline_size 0`, parented to a 0.03 m plate with
`metal_brushed` or plank material. The only way to write a sign in this map.

```
VillageKit.subdivide_box(size: Vector3, cell: float = 2.0) -> BoxMesh
```
`BoxMesh` with `subdivide_*` set from `size / cell`; used by every wall, roof slab and long crate (G2).

```
VillageKit.add_camshot(parent, name: String, cam_pos: Vector3, look_at: Vector3, fov: float = 40.0) -> Marker3D
```
A `Marker3D` named `CamShot_*` with `set_meta("cam_pos")`, `set_meta("look_at")`, `set_meta("fov")`.
`_apply_view()` reads it and calls `CameraPivot.debug_frame()` — the same mechanism `world.gd` already uses, so
staged screenshots need no new camera code.

Material discipline: everything goes through `Style.world_material`, `Style.flat_material`,
`Style.foliage_material`, `Style.overlay_material`, `Style.water_material`. `Style.flat_lit` only inside
interiors and for props held within 3 m of the player (G1). Never build a material inside a loop over
instances (G9).

### 14.3 `scripts/village_layout.gd` — the single source of truth

One `const` dictionary of zone rectangles, building footprints, street control points, seat grid values,
door coordinates and `Spot_*` positions, plus:

```gdscript
static func zone_of(p: Vector3) -> String
static func in_zone(id: String, p: Vector3, margin: float = 0.0) -> bool
static func validate_all() -> Array[String]        # returns a list of problems, empty when clean
```

`validate_all()` is called by `village_builder.gd` at the end of `_ready()` when `--layout-check` is present,
and prints `LAYOUT OK` or the failing list. It checks:

1. No two zone rectangles overlap.
2. **Every** `Building_*` footprint centre sits inside exactly one zone, with its whole footprint inside it.
3. Every `Spot_*`, `Anchor_*`, `Door_*` and `Spawn_*` node in the tree is inside a zone or inside an interior
   root, never in the street band by accident and never outside ±96 / ±55.
4. Every `Door_*` has both `target_scene` and `target_spawn` metadata, and the target scene exists.
5. Every building's `rotation_degrees.y` is a multiple of 90 and its front faces +Z unless it is a listed
   exception.
6. Every `Prop_*` node's x/z is inside a zone (the street band is allowed only for street furniture:
   utility pole, footbridge, bench, sign, post box).

### 14.4 Staging views

`--view=` names, all implemented in `_apply_view()`:

`default`, `village_overview`, `home_ext`, `home_int`, `road`, `terrace`, `post_office`, `recycling`,
`school_gate`, `school_yard`, `corridor_view`, `classroom`, `staff_room`, `bk_room`, `lab`, `warehouse`,
`ewaste_shed`, `indah_closeup`, `topdown`.

Interior views set `_inside_interior = true`, place the player at the room's `Spawn_*_1`, and frame through
`CamShot_*`. `topdown` and `village_overview` set `_flat_world = true`.

Screenshot command (same method as the prototype, 1440 × 810, dummy audio):

```powershell
godot --path . --resolution 1440x810 --audio-driver Dummy `
  --write-movie screenshots/map_school_gate.png --quit-after 7 -- --view=school_gate
```

Add `--rain`, `--dusk` or `--night` for the mood variants. `--layout-check` runs the §14.3 validator before
the first frame.

---

## 15. VERIFICATION (do it yourself, headless/offscreen only)

### 15.1 Must pass

1. **Parse/load:** `godot --path . --headless --quit` → zero script errors, zero missing resources, and the
   `LAYOUT OK` line from §14.3.
2. **Boot:** the game opens in the village, Indah is on the home path, the tool chip is absent, and E shows no
   prompt anywhere (nothing is interactable yet).
3. **Walk test:** home → yard → road → school gate → yard → corridor → classroom X-4 → back out → staff room →
   BK room → lab → warehouse → scrap yard. For each interior, confirm from inside that the doorway is
   physically passable and every room is reachable on its own. Session 2 wires transitions; you are only
   proving the doorways work and each interior exists.
4. **Collision audit:** no falling through floors, no snagging on thresholds (0.10 m max), no climbing walls,
   no floating props, and no prop clipping the camera at 6.1 m on the walking route. The 0.34 m capsule must
   fit every door (1.3 m clear).
5. **Curve audit:** no wall, roof or fence floats above the ground at distance; no long surface shows a bend
   crease; the skyline and hills never sink (G5).
6. **Shadow audit:** nothing casts a real shadow; every character and ground prop has a blob shadow that is
   never buried under an overlay (G6).

### 15.2 Screenshot set

Save to `screenshots/map_<zone>.png`, one per view in §14.4 (all 19). Each frame must read at a glance:
rounded forms, soft light, no hard shadow bands, and the horizon at roughly 25–30 % of the frame height.
`indah_closeup` must show a clean, readable face card at 1.0–1.5 m.

### 15.3 The automated layout check

Run `--layout-check` and keep its output in the manifest. **A zone overlap or an out-of-zone anchor is a
build failure, not a note.** This is what replaced the v1 habit of eyeballing coordinates.

### 15.4 Style audit against `STYLE.md`

Palette respected (large surfaces green/earth, saturation soft); no neon; no pure black; no pixel textures;
textures 256–512 px with mipmaps; UI-free; no conifer (`cedar`) trees anywhere (§3.4); no visible cloud
facets; no ocean.

### 15.5 Performance read

Per zone, record FPS and `Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)` and
`RENDER_TOTAL_PRIMITIVES_IN_FRAME` in the manifest. Targets: **60 fps at 1440 × 810**, ≤ 350 draw calls and
≤ 250 k triangles per zone. Use `MultiMeshInstance3D` for rice tufts, grass clumps, fence posts, desks and
the e-waste pile's small pieces.

### 15.6 What you may not do to pass

No disabling the validator, no widening zone margins, no removing colliders to "fix" a snag, no deleting a
check. If a number in this brief is genuinely unbuildable, build it as written, record the failure and the
reason under "Deviations / concerns" in the manifest.

---

## 16. DELIVERABLE: `docs/MAP_MANIFEST.md`

The contract sessions 2–4 read. It must list, accurately:

1. `## Style lock` — the five non-negotiables (rounded forms, soft palette, no hard shadows, 40° FOV / 12°
   pitch / 6.1 m camera, cream UI), restated so a later session can check itself.
2. Every scene path, its footprint in local metres, its spawn ids and what it contains.
3. Every door pair: from-scene → to-scene, both marker ids, metadata values.
4. Every `Spot_*` and `Anchor_*` with its world (or interior-local) position and the interaction it reserves.
5. Every prop scene path and its public child-node names.
6. Every character scene path, its scale, its named child nodes and its available face textures.
7. Every new texture and audio file with its intended use.
8. The `--view=` names and the exact command that produces each screenshot.
9. Draw calls and triangle counts per zone, plus measured FPS.
10. `## Deviations / concerns` — every departure from this brief and every number that looked wrong, with the
    reason you built it anyway.

---

## 17. DEFINITION OF DONE

- [ ] One continuous, walkable 192 × 110 m village: home plot, neighbour lane, Jalan Melati, rice terraces,
      full school compound, post office, recycling centre, village green.
- [ ] Eight interiors exist and are furnished, each reachable in isolation and photographable.
- [ ] Every character, hero prop, texture, icon and audio cue in §8–§13 is built and named per convention.
- [ ] Indah is the visible player, dressed from the prototype rig, with tools hidden and nothing else changed
      in movement or camera.
- [ ] The wizard survives in `scenes/legacy/player_wizard.tscn` + `scenes/legacy/island_preview.tscn`; no
      prototype file is deleted.
- [ ] `--layout-check` prints `LAYOUT OK`, with zero zone overlaps and zero out-of-zone placements.
- [ ] `docs/MAP_MANIFEST.md` is complete and accurate, including the performance numbers.
- [ ] Nineteen screenshots exist and the style audit passes.
- [ ] No menus, dialogue, quests, cutscenes, saves, mini-games or chapter logic were added.
- [ ] Every string in code, comments, docs, signs and labels is English, except the allowed proper nouns
      `Ruang 10`, `Indah Pradipta`, `SMAN 1 Suka Maju`, `Desa Suka Maju`, `Jalan Melati`, `Warung Bu Tini`,
      the character names in §8.1 and the honorifics `Ibu / Bu / Pak`.

**Do not** build menus, boot flow, dialogue, objectives, mini-games, chat UI, chapter scripting, save files or
Chapter 1–3 content. Session 2 does the first of those and treats this manifest as the source of truth.

**At the end of your session, report:** what you built, every file added or changed, the screenshot list, the
layout-check output, the draw-call and triangle numbers per zone, and every gap a later session must close.
