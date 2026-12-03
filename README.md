# story-game

A linear 3D story game built with Godot 4.7, styled as a chunky PS1-era adventure:
flat-shaded low-poly geometry, a 480x270 pixelated view, tile-grid grass, warm fog, and
a fixed third-person camera.

See [STYLE.md](STYLE.md) for the visual rules every new prop, character, and UI element
must follow.

## Controls

- **WASD** — move (relative to the camera)
- **Space** — jump
- **Right Mouse (hold and drag)** — orbit the third-person camera

## Project layout

- `scenes/main.tscn` — ground, sky/fog, lighting, houses, props, player instance
- `scenes/player.tscn` — blocky character and fixed third-person camera
- `scenes/props/` — reusable low-poly props (pine tree, round tree)
- `scripts/player.gd` — camera-relative movement and jumping
- `scripts/camera_rig.gd` — right-drag orbit with clamped pitch
- `shaders/ps1.gdshader` — albedo-only material with vertex snapping and flat shading
- `shaders/ground.gdshader` — world-space tile grid with organic color patches
- `shaders/vignette.gdshader` — screen-edge darkening overlay
- `STYLE.md` — palette, geometry, lighting, and UI rules for future content
