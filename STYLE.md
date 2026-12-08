# Willow Bay — Visual Style Guide

The target is a **soft plush diorama**: rounded low-poly forms, hand-painted 256–512 px
textures, warm high-ambient light, no hard cast shadows, and a gentle world curve. It is
inspired by the smooth Wii-era *Animal Crossing* look, not by a PS1 render. Everything
added later must follow these rules.

## Rendering

- Native **1440×810** viewport and window (`project.godot`), `stretch/mode="canvas_items"`,
  `aspect="expand"`.
- 2× MSAA on 3D and FXAA on. **No low-resolution viewport, nearest filtering, dithering,
  scanlines, CRT overlay or intentional pixelation.**
- Textures are linear-filtered **with mipmaps**, 256–512 px, and stay slightly soft.
- Materials:
  - `shaders/world.gdshader` — textured, tinted, curved world surfaces. Roughness 1.0,
    specular 0.0, no normal maps.
  - `shaders/foliage.gdshader` — alpha-scissor leaves/fronds, `cull_disabled`,
    `depth_draw_opaque`.
  - `shaders/water.gdshader` — unshaded, alpha 0.85, depth-based shallow/deep mix,
    caustic glints, shore foam and rain rings. The ocean is deliberately **flat**: it
    does not take the world-curve vertex offset, so the sea reaches the skyline instead
    of bending below it. Its `horizon_color` is synced to the sky each frame.
  - `shaders/shadow.gdshader` — soft blue-gray blob shadows on flat quads.
  - `Style.flat_lit()` — matte StandardMaterial for small untextured details.
- Terrain and prop materials share the curve uniforms (`curve_strength = 0.0007`,
  `curve_camera_position`) so the island bends away at the horizon. The ocean and the
  overview camera opt out of the curve (overview sets `_flat_world`), keeping the map
  readable and the waterline level.
- Do not enable directional shadow casting on large ground meshes. Contact is sold with
  blob shadows and ambient occlusion in the texture, never with dark hard bands.

## Palette

| Use | Color |
| --- | --- |
| Turf base | `#6C9D4A` with warm yellow-green mottling |
| Turf light / dark | `#86B45C` / `#5B8A3F` |
| Dirt path | `#C9923A`, `#A8742A`, `#E0B25A`, `#8A5A2B` |
| Sand | `#E8CF98` with fine shell specks |
| Plaza stone | `#CBC5B8` and `#BAB4A7` diamond tiles |
| Cliff strata | muted rose, tan and mauve horizontal bands |
| Water shallow / deep | `#3FA6E0` / `#1757A8`; foam `#8FD0F5` |
| Sky top / horizon | `#174CC2` / `#A8D8F4` |
| Cottage wall | `#F8F1E4` |
| Roof / shutters | `#3F78D2` / `#6E9FCB` |
| Timber / door | `#9B4A32` / `#A8482A` |
| Hat cream / band | `#F6EBD0` / `#2E8E82`, gold stars `#F0C045` |
| Pig / boar coat | `#F2A9B8` / `#B98558` |
| Blush | `#F7A59A` |
| Parasol / towel | cream `#F6EBD0`, gold `#F0C045`, teal `#63A9A0` |

Large surfaces stay in the green/earth family. Strong pinks, reds, golds and teals are
reserved for characters and small props. No neon lime, no pure black, no muddy gray.

## Geometry

- Rounded boxes and superellipsoids first; spheres are squashed for bean-like bodies.
  Cylinders use 16–20 radial segments, spheres 18–24 segments. Silhouettes are smooth, not
  faceted or blocky.
- Characters are **two heads tall**: oversized rounded head, tiny body, stubby limbs,
  mitten hands, simple oval feet. Eyes are dark ovals; blush and a small smile are
  separate flat shapes.
- Buildings are rounded plaster volumes with oversized rounded roofs, cream trim, blue
  shutters and a warm timber door. Chimneys are short and chunky.
- Props are built from the same vocabulary: rounded crates, barrels, stone lamps, a
  striped market stall, a blue ATM with a cream `ATM` plaque, a wooden bench, palms with
  ringed tapered trunks, and the golden axe wedged in a stump by the east cliff.
- Trees: rounded canopy clusters, never cones or pixel foliage. Palms use a single
  tapered ringed trunk and broad serrated fronds.
- Distant islands are smooth green mounds on pale cliff bases; clouds are clusters of
  rounded puffs with no hard edges.

## World and camera

- Island footprint `54 × 44` m (`HALF_X = 27`, `HALF_Z = 22`). North and east/west edges
  drop as striped cliffs; the south edge is a walkable **17° sand slope** into the sea.
  The beach spans the full 54 m width and the south boundary sits at z 31.6. The east
  outcrop is 15 m long so its end stays outside the cliff close-up.
- Raised northern terrace at `y = 2.2`, with a striped cliff face, grass lip and a ramp.
- The camera is a fixed third-person rig: distance **6.1 m**, pitch **−12°**, FOV **40°**,
  follow height **1.35 m**, damped follow, collision ray, and a **Tab** overview pull-back.
  The player stays visible from head to feet. A cutscene hand-off clears the camera's
  local look-at rotation and cancels overview before third-person play resumes.
- Frame the player **lower-center**, the cottage left, and the plaza/bench right. Keep the
  horizon around 25–30% of screen height.

## Light, sky and weather

- Ambient `#E6EEDD` at **0.75** energy; warm sun **0.98**; cool fill **0.26**.
- Filmic tonemapping, exposure **0.9**, white **6.0**.
- Procedural gradient sky: deep blue `#174CC2` top, pale `#A8D8F4` horizon; sky curve
  **0.10**.
- Depth fog: **0.30** density, begin **48 m**, end **230 m**, aerial perspective **0.12**,
  sky affect **0.28**. The horizon should melt into pale blue, never a hard band.
- Day, dusk, night and rain palettes live in `world.gd` (`SKY_DAY`, `SKY_DUSK`,
  `SKY_NIGHT`, `SKY_RAIN`). Rain adds screen-space streaks, water ripples, a desaturated
  sky and the held umbrella.

## UI

- Cream rounded panels (`#FBF4E4`), soft brown text (`#5B4636`), thin tan borders,
  generous padding, no pixel fonts and no hard drop shadows.
- Prompts are small floating pills; dialogue is a larger bottom panel with a name tag.
- Menus use the operating system pointer; free roam hides it while the mouse is captured.
  No custom cursor texture is drawn, so the visible hotspot always matches the real pointer.
- Tool chip, prompts and dialogue must stay legible at 1440×810 and on a phone-width
  window; no fixed pixel layouts that clip.

## Future content checklist

1. Build the shape from rounded primitives, then texture it at 256–512 px.
2. Use a palette entry above or derive a tint from one; keep saturation soft.
3. Give it a blob shadow and a collider if it is solid.
4. Check it from the fixed camera and the overview; no floating props, no clipped slopes.
5. If it moves, use eased sine curves, squash-and-stretch and a small overshoot.
6. Update `STYLE_NOTES.md` when a new tuning value becomes part of the look.