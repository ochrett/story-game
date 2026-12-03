# Credits and Asset Provenance

## Original project

`story-game` was cloned from `https://github.com/ochrett/story-game` and restyled in
place on the `restyle-ac` branch. The island geometry, characters, props, UI and sound
effects in this repository were authored for this build.

## Engine and tools

- **Godot Engine 4.7.2** (Forward+, Jolt physics) — MIT license.
- **Python 3.15** with **Pillow**, **NumPy** and **OpenCV** — used only at build time by
  `tools/generate_assets.py`.
- Godot's built-in default UI font and theme.

## Textures

Every PNG in `textures/` is painted procedurally by `tools/generate_assets.py` with fixed
random seeds. The script draws the turf, dirt, sand, plaza diamonds, cliff strata, bark,
palm fronds, flowers, cottage plaster/roof/shutters/awning, umbrella gores, star-hat
stars, faces, rain streak, glove cursor, caustics and blob shadow. No image is downloaded
or traced from a Nintendo asset.

## Audio

Every WAV in `audio/` is synthesized by the same script with Python's `wave` module:
`music_day.wav`, `ambience_waves.wav`, `ambience_rain.wav`, `sfx_axe.wav`,
`sfx_splash.wav`, `sfx_blip.wav` and `sfx_pop.wav`. No commercial samples are used.

## Reference study

The restyle was built by studying six *Animal Crossing: City Folk* / *Wild World*
reference images supplied with the brief (cottage conversation, overhead town map,
golden axe at a striped cliff, shore fishing, rainy shore with umbrella, plaza/ATM).
Those images are **not** included in the repository and none of their pixels, models,
textures or sounds were copied. They were used only to derive proportions, palette,
composition, camera framing and lighting behavior. *Animal Crossing* is a trademark of
Nintendo; this project is an unaffiliated style study.