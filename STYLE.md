# Story Game — Visual Style Guide

The game looks like a bright, chunky console-era island: simple low-poly assets,
flat colors, cleanly rendered edges, and a cheerful daytime palette. The reference is
the smooth Animal Crossing-style look — low-poly *assets*, not a pixelated *render*.

Existing content already follows these rules. Everything added later must too.

## Rendering

- Render at native resolution: **1440x810** internal viewport and window
  (`project.godot`), `stretch/mode="canvas_items"`. Never use a 480x270-style
  low-res viewport, `stretch/mode="viewport"`, or nearest-neighbor upscaling.
- 2x MSAA on 3D, TAA and screen-space AA off. Edges stay crisp and stable, not jagged
  or shimmering.
- All 3D materials use `shaders/ps1.gdshader`:
  - `albedo` — flat color, no textures.
  - `emission` — optional soft glow for windows and lamps.
  - `flat_shading` — true, giving clean faceted low-poly planes.
- **No vertex snapping.** Geometry must not wobble or swim as the camera moves. The
  low-poly style comes from the blocky shapes and flat colors, not screen jitter.
- Textures (for future content) use linear filtering with mipmaps, low resolution
  (128–256 px), painted by hand. No nearest filtering, no pixel-art upscaling.
- No vignette, CRT/scanline overlay, dithering, or intentional pixelation.

## Palette

| Use | Color (linear) |
| --- | --- |
| Grass | `0.26, 0.52, 0.17` |
| Grass alt | `0.22, 0.47, 0.15` |
| Grass tile border | `0.2, 0.42, 0.13` |
| Path / dirt | `0.72, 0.58, 0.38` / `0.66, 0.52, 0.34` |
| Dirt yard | `0.6, 0.48, 0.32` / `0.55, 0.43, 0.28` |
| Wall plaster | `0.86, 0.8, 0.66` |
| Roof clay | `0.56, 0.23, 0.16` |
| Door / crate wood | `0.44, 0.27, 0.15` / `0.6, 0.43, 0.24` |
| Stone | `0.62, 0.62, 0.58` |
| Fence wood | `0.7, 0.53, 0.32` |
| Pine foliage | `0.23, 0.52, 0.19` / `0.18, 0.44, 0.15` |
| Round canopy | `0.21, 0.52, 0.19` / `0.16, 0.43, 0.15` |
| Bush / hill | `0.2, 0.49, 0.18` / `0.24, 0.44, 0.2` |
| Flowers | yellow `0.95, 0.78, 0.2`, red `0.82, 0.24, 0.2`, pink `0.9, 0.52, 0.68` |
| Sky top / horizon | `0.25, 0.52, 0.85` / `0.72, 0.85, 0.93` |
| Fog | `0.78, 0.87, 0.92` |
| Warm sun / cool fill | `1, 0.97, 0.9` / `0.6, 0.72, 0.9` |

Colors are bright and saturated but soft — toy-like, never neon or muddy. Keep large
surfaces in the green/earth family; save strong reds, yellows, and pinks for small
props and story beats.

## Geometry

- Build from boxes, prisms, cylinders, and low-segment spheres. Cylinders use 5–8 radial
  segments; spheres use 5–7 segments and 3–4 rings. Crisp facets are welcome; smooth
  subdivided surfaces are not.
- Characters are blocky and stubby: head ~1/4 of total height, visible hair cap, dark
  eyes, chunky boots. Keep silhouettes readable from the fixed camera.
- Buildings are boxes with prism gable roofs, flat oversized door/window slabs, and a
  chimney. Trim is separate boxes — no bevels.
- Props live in `scenes/props/` as self-contained scenes so they can be reused. Solid
  props get a `StaticBody3D` + collision shape.
- Distant set dressing (hills, clouds) should not cast shadows.

## Ground

- Ground, paths, and yards use `shaders/ground.gdshader`: world-space square tiles with
  a soft rounded highlight inside each tile, a subtle darker seam, and organic color
  patches. It should read as a mowed lawn, not a pixel grid.
- Grass: `cell_size = 3.0`, `line_width = 0.05`.
- Path: `cell_size = 1.0`, warm tan palette.
- Dirt yard: `cell_size = 1.5`, sits just above the grass (y ≈ 0.015).
- The ground plane does not cast shadows, which avoids shadow acne on the large plane.

## Lighting, sky, fog

- One warm `DirectionalLight3D` sun (energy ≈ 1.2, soft shadows, bias 0.5,
  normal bias 2.0, max distance 40) plus a dim cool fill light (≈ 0.25).
- `WorldEnvironment`: procedural gradient sky (bright blue to pale horizon), ambient
  light from the sky (≈ 0.85), Filmic tonemapping with exposure ≈ 1.04, saturation
  ≈ 1.1. No glow and no vignette.
- Depth fog is light blue-white and gentle: `fog_depth_begin ≈ 40`,
  `fog_depth_end ≈ 160`. The horizon stays visible with soft hills and clouds.
- Mood: clear late-morning island weather. For night/rain beats, darken the sky and fog
  and add warm point lights, but keep the flat shading, clean edges, and palette logic.

## UI and future content

- UI is clean and readable at native resolution: simple flat-color panels, short labels,
  no faux low-res pixel fonts or dithering.
- New content must match the same low-poly vocabulary and palette. No photoreal textures,
  normal maps, rim lighting, bloom-heavy effects, or smooth animation curves.
- When in doubt, make the shape chunkier and the color flatter — then render it clean.
