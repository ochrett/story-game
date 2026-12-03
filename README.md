# Willow Bay

A small third-person island story game in Godot 4.7, restyled after the soft, plush
diorama look of *Animal Crossing: City Folk* and *Wild World*. Every model, texture,
and sound in this repository is generated inside the project; no Nintendo assets are
included.

![Willow Bay cottage](screenshots/01-cottage.png)

## Play

Open the project in **Godot 4.7** and run `scenes/main.tscn`, or launch it from a shell:

```powershell
godot --path .
```

### Controls

| Input | Action |
| --- | --- |
| **W A S D** | Move relative to the fixed camera |
| **Shift** | Sprint |
| **Space** | Jump |
| **E** | Talk, read, pick up, advance dialogue |
| **Q / 1–5** | Cycle or choose the held tool (axe, rod, net, golden axe, umbrella) |
| **F** | Use the held tool |
| **Tab** | Pull back to the island overview and back |
| **Right mouse drag** | Orbit the third-person camera |

## What is in the build

- A walkable island: cottage garden, winding dirt trail, stone plaza, market stall,
  ATM, bench, lamps, a raised northern terrace, a golden axe in a stump below the east
  cliff, and a sand shore with a sloping waterline, palms, parasol, shells, starfish and
  footprints.
- A two-head-tall wizard with a star hat, compact sunglasses, Hawaiian shirt and
  overalls; two animal villagers (Poppy the pig and Barnaby the boar) with dialogue
  and simple requests.
- Held tools with swing/use animation; fishing casts a bobber from the south shore.
- A fixed low-FOV camera with soft follow, collision, and an overview mode.
- Day, dusk, night and rain moods, rain streaks, water ripples and an umbrella.
- A cream, rounded dialogue/prompt UI and glove cursor, all at native 1440×810.

## Screenshots

| View | File |
| --- | --- |
| Cottage conversation | `screenshots/01-cottage.png` |
| Island overview | `screenshots/02-overview.png` |
| Golden axe by the striped cliff | `screenshots/03-cliff.png` |
| South shore | `screenshots/04-shore.png` |
| Rainy shore | `screenshots/05-rain.png` |
| Plaza and ATM | `screenshots/06-plaza.png` |

Regenerate them with the verification views:

```powershell
godot --path . --resolution 1440x810 --audio-driver Dummy `
  --write-movie screenshots/shot.png --quit-after 7 -- --view=talk
```

Views: `default`, `house`, `talk`, `overview`, `shore`, `rain`, `plaza`, `fence`,
`cliff`, `close`. Add `--rain`, `--dusk` or `--night` to the command line for other
moods.

## Documentation

- [STYLE.md](STYLE.md) — the visual rules every new prop, character, texture and UI
  element must follow.
- [STYLE_NOTES.md](STYLE_NOTES.md) — the reference audit, palette rationale, tuning
  parameters and remaining differences.
- [CREDITS.md](CREDITS.md) — asset provenance and the reference set.