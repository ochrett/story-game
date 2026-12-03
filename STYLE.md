# Story Game — Visual Style Guide

This project uses a deliberately chunky, PS1-era low-poly look: flat-shaded triangles,
wobbly vertex-snapped geometry, visible tile grids, muted-but-saturated colors, soft warm
light, and thick distance fog. Everything added to the game must follow these rules.

## Rendering

- Internal resolution is **480x270**, stretched with nearest-neighbor filtering
  (`project.godot`). Do not raise it for "clarity"; the low resolution is the style.
- All 3D materials use `shaders/ps1.gdshader`:
  - `albedo` — flat color, no textures.
  - `vertex_snap` — 64 (screen-space vertex jitter).
  - `flat_shading` — true (faceted normals, no smooth interpolation).
- The PS1 shader disables specular and metallic. Use light and color for depth, not shaders.
- The main scene draws a `vignette.gdshader` ColorRect on a CanvasLayer to darken corners.

## Palette

| Use | Color (linear) |
| --- | --- |
| Grass | `0.34, 0.36, 0.24` |
| Grass alt | `0.29, 0.31, 0.21` |
| Grass tile border | `0.24, 0.25, 0.18` |
| Dirt / path | `0.42, 0.37, 0.28` |
| Dirt alt | `0.38, 0.33, 0.25` |
| Wall plaster | `0.62, 0.58, 0.5` |
| Roof clay | `0.4, 0.24, 0.18` |
| Door / crate wood | `0.25, 0.16, 0.1` / `0.36, 0.27, 0.17` |
| Stone | `0.45, 0.45, 0.42` |
| Fence wood | `0.5, 0.42, 0.32` |
| Pine foliage | `0.3, 0.38, 0.22` / `0.24, 0.31, 0.17` |
| Sky horizon / fog | `0.66, 0.65, 0.6` |
| Warm sun | `1, 0.94, 0.82` |
| Cool fill | `0.55, 0.65, 0.85` |

Keep new colors in this dull, earthy family. Saturated accents are allowed only for small
story beats (a red roof, a glowing window, a flower patch), never for large surfaces.

## Geometry

- Build from boxes, prisms, cylinders, and low-segment spheres. Cylinders use 5–8 radial
  segments; spheres use 5–6 segments and 3 rings. No smooth subdivided meshes.
- Characters are blocky: head, torso, two arms, two legs, chunky boots, dark hair/eyes.
  Keep proportions stubby (head ~1/4 of height).
- Buildings are boxes with prism gable roofs, flat oversized door/window slabs, and a
  chimney. Add trim as separate boxes; do not model bevels or trim detail.
- Props live in `scenes/props/` as self-contained scenes so they can be reused. Give
  solid props a `StaticBody3D` + collision shape.

## Ground

- The ground, paths, and yards use `shaders/ground.gdshader`. It draws a world-space
  tile grid with organic color patches.
  - Grass: `cell_size = 3.0`, `line_width = 0.05`, soft border.
  - Dirt path: `cell_size = 1.0`, warmer brown palette.
  - Dirt yard: `cell_size = 1.5`, sits just above the grass plane (y ≈ 0.015).
- Raise plane subdivisions enough for the vertex snapping to wobble edges.

## Lighting, sky, fog

- One warm `DirectionalLight3D` sun with soft shadows, plus a dim cool fill light.
- `WorldEnvironment`: procedural gradient sky, ambient light from the sky, Filmic
  tonemapping, glow, and depth fog with `fog_depth_begin ≈ 9`, `fog_depth_end ≈ 70`.
- The mood is late-afternoon overcast. For future story beats (night/rain), darken the
  sky and fog, reduce sun energy, and add warm point lights — but keep the same fog,
  flat shading, and palette logic.

## UI and future content

- Use the same low-resolution pixel scale for UI: short labels, 8–12 px effective sizes,
  no anti-aliased fonts or vector icons.
- Do not add photoreal textures, normal maps, rim lighting, or smooth animation curves.
  New content should look like it belongs on the same 1997 console disc.
