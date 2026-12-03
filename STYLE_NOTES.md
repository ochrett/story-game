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
| Sky/light | `ProceduralSkyMaterial` gradient, ambient `#E6EEDD` at 0.68, sun `#FFF2CF` with shadows disabled, pale depth fog |
| World curve | every world shader samples `shaders/world_curve.gdshaderinc`, which bends the
  horizon down using `curve_strength` (0.0007) and `curve_camera_position`, written each frame by `world.gd` |
| Ground | `textures/grass.png` (warm base + fine stipple + tiny clovers), `dirt_patch.png`, `sand.png`, `plaza.png` |
| Materials | `Style.world_material()` (half-Lambert, roughness 1, specular 0.05) and `Style.flat_lit()` for untextured painted surfaces such as walls and roofs |
| Contact shadows | `Style.blob_shadow()` — one feathered `blob_shadow.png` quad, `render_priority` 10 |
| Camera | `scripts/camera_rig.gd`: distance 6.1, pitch −9.5°, FOV 40, smoothed follow, Tab to pull back to an overview |
| Characters | `scripts/player_visual.gd` (wizard: cream star hat, teal band, square sunglasses, Hawaiian shirt, overalls) and `scripts/villager.gd` (boar, pig) |
| UI | `scripts/hud.gd` — rounded cream speech bubble, prompt tag, glove cursor |

## Tuning parameters that matter most

- `camera_rig.pitch_deg` (−9.5) — horizon height. More negative lowers the sky.
- `camera_rig.distance` (6.1) — how much town is visible around the player.
- `curve_strength` in `project.godot` — curvature of the horizon.
- `grass.png` base colour — drives the whole mood of the image.
- `Style.shadow_material()` tint alpha (0.52) — how heavy contact shadows feel.

## Not yet matched (still to do)

- Boar/pig faces are simple face cards plus 3D muzzles; reference animals have a painted
  muzzle patch that wraps the 3D form.
- Clouds are lighting lit spheres rather than painted scallop shapes.
- Weather (rain, umbrellas), fishing, tools and the cliff scenes from the reference set are
  still being built.
