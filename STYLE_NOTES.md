# Style Notes — Willow Bay, after *Animal Crossing: City Folk / Wild World*

Reference set used for the audit: wizard player beside a boar at a cottage, overhead town
map, golden axe by the striped cliff, four players fishing, rainy shore with an umbrella and
a pig, downtown plaza with the ATM. All assets here are drawn by `tools/generate_assets.py`
and built from Godot primitives; nothing is taken from Nintendo's game.

## What the reference actually looks like

- **Camera** — fixed, slightly elevated third person, small field of view (~40°), so the
  ground fills the lower two thirds and the horizon sits high in the sky band.
- **Ground** — a single bright, warm yellow-green lawn with fine clover stipple. Paths are
  soft irregular sand/mud ovals, never rectangles with visible seams.
- **Forms** — everything is rounded. Trees are stacked plush discs or big soft lumps; roofs
  are flat saturated planes; nothing has a hard bevel or a facet highlight.
- **Light** — strong sky bounce, low contrast, no cast shadows from the sun. Characters and
  props sit on soft grey-blue oval contact shadows.
- **Sky** — a deep-to-pale gradient with hand-painted, very soft scalloped clouds.
- **Palette** — grass `#74AC4E`, path `#C9923A`/`#E0B25A`, sand `#F0DDB0`, sky `#174CC2` to
  `#9ACDF5`, roofs `#2B5FC8`/`#D8323A`/`#E88A2A`/`#7CBF3A`, plaster `#F8F1E4`,
  timber `#9B4A32`, door `#A8482A`, fence `#F5F5F0`, water `#3FA6E0` to `#1757A8`.
- **Characters** — two heads tall, huge round head, tiny legs, cream face card with dot eyes
  and a blush, soft round muzzles for animals.
- **UI** — rounded cream speech bubbles, dark brown text, a chunky outline-free typeface.

## How the project reproduces it

| Element | Implementation |
| --- | --- |
| Sky/light | `ProceduralSkyMaterial` gradient (curve 0.10, deep `#174CC2` to `#A8D8F4`), ambient `#E6EEDD` at 0.75, sun 0.98, fill 0.26, shadows disabled, depth fog 0.30 from 48 m to 230 m with 0.12 aerial perspective |
| World curve | terrain and prop shaders sample `shaders/world_curve.gdshaderinc`, which bends the horizon down using `curve_strength` (0.0007) and `curve_camera_position`, written each frame by `world.gd`. The ocean is deliberately flat and fades to a sky-synced `horizon_color`; the overview sets `_flat_world` so the map stays level |
| Ground | `textures/grass.png` (warm base + fine stipple + tiny clovers), `dirt_patch.png`, `sand.png`, `plaza.png` |
| Materials | `Style.world_material()` (half-Lambert, roughness 1, specular 0.05) and `Style.flat_lit()` for untextured painted surfaces such as walls and roofs |
| Contact shadows | `Style.blob_shadow()` — one feathered `blob_shadow.png` quad, `render_priority` 10 |
| Camera | `scripts/camera_rig.gd`: distance 6.1, pitch −12°, FOV 40, smoothed follow, Tab to pull back to an overview. Staged views use 38–42° and a lower eye line so the horizon sits near 30% of the frame |
| Characters | `scripts/player_visual.gd` (wizard: cream star hat, teal band, square sunglasses, Hawaiian shirt, overalls) and `scripts/villager.gd` (boar, pig) |
| UI | `scripts/hud.gd` — rounded cream speech bubble, prompt tag, glove cursor |

## Tuning parameters that matter most

- `camera_rig.pitch_deg` (−12) — horizon height. More negative lowers the sky.
- `camera_rig.distance` (6.1) — how much town is visible around the player.
- `curve_strength` in `project.godot` — curvature of the horizon.
- `grass.png` base colour — drives the whole mood of the image.
- `Style.shadow_material()` tint alpha (0.52) — how heavy contact shadows feel.

## Beach, terrace and horizon pass

- The south edge is now a real 17° sand slope from z 22 down to the water, with a matching
  collision slab, so the player can walk from the lawn onto the beach and back.
- The shore has a leaning palm built from a continuous tapered trunk with raised leaf scars
  (not stacked blocks), nine serrated frond cards, three coconuts and a blob shadow.
- Beach dressing: green/cream eight-gore parasol, striped towel, six pastel shells, a
  five-arm starfish, a trail of small footprints and a single row of low waterline foam.
- The seabed sits at −10 m so the water shader grades from turquoise shallows to deep blue.
- The north terrace was widened to 19.5 × 13 m and its access ramp moved to the west edge, so
  the far islands no longer peek over the cottage roofline. Distant islands reuse the pale
  cliff strata.
- Ridge clouds were lifted and shrunk; fog now starts at 34 m, restoring saturated sea and sky.
- The glove cursor is hidden in staged reference views; gameplay still shows it.

## Final cliff, axe and horizon pass

- The east outcrop was stretched from 10 m to 15 m so its end stays outside the close-up.
  Its grass lip was thinned, lightened to `#A8D07E`, and the wall texture tiling squared to
  `7.0 × 1.0`.
- The cliff texture was rebuilt with muted rose/tan strata plus twelve long vertical
  fractures and far fewer bright specks. It now reads as weathered rock rather than
  confetti or plywood.
- The golden axe is a real axe head built as a custom double-sided prism: a narrow eye at
  the handle, a flared blade, a hooked beard and a separate bright cutting edge, turned
  toward the cliff camera. The handle is ringed wood with a dark grip; a low-energy warm
  omni light gives the blade a small glint. It sits in a bark stump on the grass at
  `(21.6, 0, 10.6)`, with rocks and flowers dressing the base.
- The south beach now spans the full island width (54 m), and its collision, slope and sand
  seam were aligned. The walkable boundary is z 31.6.
- The ocean plane is 30000 × 30000 and uncurved, so it extends past the visible horizon.
  Its below-horizon sky color is matched exactly to the water fade. The gray horizon band
  disappeared once the plane stopped ending inside the frame; the transition is now a soft
  sky/water gradient, not a hard line.
- The overview flattens the terrain and hides the distant horizon islands for a clean map
  read. The six verification views are `talk`, `overview`, `cliff`, `shore`, `rain` and
  `plaza`.
- The plaza ATM gained a cream plaque with dark `ATM` lettering so the blue machine reads
  immediately; the plaza view hides the foreground villager for a clean composition.

## Remaining differences

- The island is still a rectangular diorama slab: the beach edge is straight and the
  corners are square. The reference town has an irregular coastline and rounded bluffs.
- The cliff is a flat wall with a painted grass lip. The reference uses chunky, layered
  rock volumes with overhangs and embedded boulders.
- Boar/pig faces are face cards plus 3D muzzles; the reference wraps a painted muzzle patch
  around the 3D form.
- Clouds are lit sphere clusters rather than painted scalloped cards, and the distant
  islands are smooth mounds on simple cliff bases.
- Rain has streaks, ripples and an umbrella, but wet-ground sheen, puddles, splash decals
  and the full fishing/tool animation set are still staged rather than systemic.
- The ATM, stall and lamps are convincing from the fixed camera but remain simple rounded
  boxes up close.
