# story-game

A linear 3D story game built with Godot 4.7.

## Controls

- **WASD** — move (relative to the camera)
- **Space** — jump
- **Right Mouse (hold and drag)** — orbit the third-person camera

## Project layout

- `scenes/main.tscn` — ground, lighting, and the player instance
- `scenes/player.tscn` — bean character and fixed third-person camera
- `scripts/player.gd` — camera-relative movement and jumping
- `scripts/camera_rig.gd` — right-drag orbit with clamped pitch
- `shaders/ground.gdshader` — simple world-space grid
