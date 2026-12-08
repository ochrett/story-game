# Branch A — Asset Forge: completion report

**Branch:** `feat/asset-pass`  
**Base commit:** `0d4a0f7` ("Merge pull request #1 from ochrett/restyle-ac")  
**Author identity:** `u02e5ou02e5 <emanuelm4tth3w@gmail.com>`  
**Remote:** https://github.com/ochrett/story-game  
**Status:** all work committed locally; **push blocked — no credentials available in the build environment** (see §9).

---

## 0. Scope

Branch A builds *content* for the Godot 4.7 "Indah edition" third-person narrative game: textures, face
cards, inventory icons, audio cues, prop scenes, character scenes, Indah's re-dress, a validation
gallery, and this documentation. It deliberately contains **no gameplay**: no menu, dialogue system,
quest, cutscene, save, mini-game, UI scene or chapter logic, and it places nothing in the world.

Branch B owns `scripts/village_kit.gd`, `scripts/village_layout.gd`, `scripts/village_builder.gd`,
`scenes/main.tscn`, `scenes/world/interiors/*`, `scripts/camera_rig.gd`, `docs/MAP_MANIFEST.md` and
`screenshots/map_*`. **None of those paths was modified on this branch** — verified with
`git diff --stat 0d4a0f7..HEAD -- <those paths>`, which is empty.

---

## 1. What was built

| Deliverable | Count | Location |
|---|---|---|
| Surface textures | 30 | `textures/*.png` |
| Safety stencils | 2 | `textures/safety_icon_{hazard,recycle}.png` |
| Face cards (512 px) | 10 | `textures/face_*.png` |
| Inventory icons (128 px) | 19 | `textures/icon_*.png` |
| Audio cues | 31 | `audio/*.wav` (51.1 MB) |
| Prop scenes | 58 | `scenes/props/prop_<name>.tscn` |
| Character scenes | 18 | `scenes/characters/<id>.tscn` |
| Player re-dress | 1 | `scripts/indah_visual.gd` |
| Shared helpers | 2 | `scripts/prop_kit.gd`, `scripts/debug/prop_gallery.gd` |
| Gallery scene | 1 | `scenes/debug/prop_gallery.tscn` |
| Manifest | 1 | `docs/ASSET_MANIFEST.md` |
| Screenshots | 17 | `screenshots/asset_*.png` (1440×810) |

Total: 305 files changed, +34 835 / −3 lines, of which only two are pre-existing files
(`tools/generate_assets.py`, `scenes/player.tscn`).

### 1.1 Textures

Soft, tileable, 256–512 px, no pure black, no neon, no photographic or downloaded material: school
plaster, cement floor, wood floor, wood desk, gravel, road dirt, roof terracotta, weathered blue roof,
blackboard slate, cardboard, book cover, newspaper layout, notebook page, wall map (paddy bands, city
grid, road, railway), class rules poster, three batik variants (lilac, teal, terracotta), hijab fabric,
white uniform, navy fabric, brushed metal, rust patina, conveyor belt, PCB green, circuit traces, black
chip, mould grey, mould green, platter sheen, plus the two single-colour safety stencils.

### 1.2 Faces and icons

Ten 512 px face cards: five Indah expressions (neutral, happy, determined, sad, worried), a neutral
student, smug and sorry teens, kind and strict adults. Nineteen 128 px inventory icons drawn on the
standard cream card with a dark outline, no text.

### 1.3 Audio

44.1 kHz / 16-bit / mono WAV, all synthesised: 5 music themes (village, school, hope, worry, ending),
6 ambience beds (village day, school yard, classroom, corridor, shed, warehouse) and 20 SFX (bell,
bike bell, freewheel, fan spin-up, three footsteps, HDD click and spin, laptop hinge, notification,
page, plunger, shutter, solder, conveyor and typing loops, two UI cues, water pour). Every loop is
seam-accurate: the generator writes whole periods and fades the seam, so the last sample joins the
first without a click.

### 1.4 Props (58)

Lab and repair (20): laptops old/refurb/good, tablet, phone, router, swollen battery, HDD exploded and
assembled, fluid apparatus, microscope, e-waste pile, two mould cultures, slides, workbench, conveyor,
two sorting bins, sorting tub, rebuilt case.  
School (14): periodic table poster, wall map, CRT TV, newspaper, booklet, notebook, open notebook,
unmarked box, bicycle, school desk, teacher desk, blackboard, wall clock, ceiling fan.  
Village and yard (24): shoe rack, bookshelf, notice board, water tank, water jar, clothesline,
scarecrow, compost bin, utility pole, footbridge, school gate, flag pole, goal posts, basketball hoop,
bike rack, post box, warung counter, crate, old chair, hanging bulb, dust motes, rice tuft, tarp,
school bag.

Conventions honoured by every prop: root `Node3D` named `Prop_<Name>`, front on local **+Z**, lowest
point on y = 0, `BlobShadow` at y ≥ 0.085, `StaticBody3D` collider where the prop is solid, named
contract children for animation, no `interactable` group and no `interact()`/prompt text.

### 1.5 Characters (18)

`indah`, `ibu_sri`, `pak_darto`, `bu_ratna`, `bu_sari`, `pak_hendra`, `pak_joko`, `pak_sigit`, `dimas`,
`ayu`, `rizki`, `sinta`, `pak_umar`, `student_a/b/c`, `neighbour_a/b`. Plain `Node3D` roots facing
local **−Z** (matching the player), no script, no collider, children `Body`, `LegL`, `LegR`, `ArmL`,
`ArmR`, `Head`, `Face`, `BlobShadow` (+ `Hair`/`Hijab`/`Cap`/`Bag` where applicable). Scale bands:
Indah 1.00, classmates 1.00 ± 0.04, adults 1.04–1.12, applied on the root only.

### 1.6 Indah re-dress

`scripts/indah_visual.gd` rebuilds the player mesh in `_ready()` from `Style` primitives: pleated navy
skirt, white blouse with collar, two-tone hair with brow fringe tufts and a ponytail, navy backpack with
zip and trim, chest pocket and name plate, 512 px face card. Palette: skin `#F3D3B0`, hair `#2B2320`,
uniform `#FBF7EE`, navy `#2E3F63`, collar `#2C3E6B`, bag `#33507F`, patch `#C0503E`.

`scenes/player.tscn` changed in exactly two lines: the `3_visual` node now uses
`res://scripts/indah_visual.gd`, and the root `collision_mask` is `3` instead of `1` so the player
collides with Branch B's interior layer 2. The untouched original scene is preserved byte-for-byte at
`scenes/legacy/player_wizard.tscn` (verified identical to `0d4a0f7:scenes/player.tscn`).

### 1.7 Tooling and validation

`scripts/prop_kit.gd` (`class_name PropKit`) holds the shared prop vocabulary: sign plank and label,
rounded box, plate, disc, knob, tube, ground shadow, button row. `scripts/debug/prop_gallery.gd` plus
`scenes/debug/prop_gallery.tscn` instantiate all 76 deliverables on a lit cement apron, label each with
its id, and validate every contract child name. Options: `--validate`, `--only=<id>`, `--scene=<path>`,
`--cols=N`. The gallery is never referenced by `scenes/main.tscn`.

---

## 2. Commits (all on `feat/asset-pass`, on top of `0d4a0f7`)

| Commit | Subject |
|---|---|
| `a6bc207` | build(assets): extend the generator with textures, faces, icons and audio |
| `fdda067` | feat(assets): add 32 textures, 10 face cards and 19 inventory icons |
| `79850d8` | feat(audio): add 5 music, 6 ambience and 20 SFX cues |
| `2cb24cc` | feat(props): add 58 prop scenes and the PropKit helper |
| `3bce064` | feat(characters): add 18 character scenes and re-dress Indah |
| `840672a` | feat(debug): add the asset gallery and its validation pass |
| `be471ad` | docs: add the asset manifest |
| `abdbac2` | docs(shots): add 17 gallery screenshots |
| `f85a17e` | chore(shots): add the screenshot import files |

The only pre-existing files touched: `tools/generate_assets.py` (append-only; the single edited old line
is the `ROOT` path fix) and `scenes/player.tscn` (two lines, above).

---

## 3. Verification

```
$ godot --headless --path . --quit-after 5
Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org
Willow Bay ready | view=default
```

No errors, no warnings.

```
$ godot --headless --path . --quit-after 3 scenes/debug/prop_gallery.tscn -- --validate
GALLERY OK  (76 entries, 0 failures)
```

76 = 58 props + 18 characters. The validator checks root node names, every contract child name from the
brief's §10.4 table, the character part list, blob-shadow height and the presence of a collider only on
solid props.

---

## 4. Screenshots (17, 1440×810, `screenshots/`)

`asset_gallery_overview.png` (all 76 assets in one frame, 10 columns), then one close-up each:
`asset_prop_laptop_refurb`, `asset_prop_hdd_exploded`, `asset_prop_fluid_apparatus`,
`asset_prop_ewaste_pile`, `asset_prop_periodic_table`, `asset_prop_wall_map`, `asset_prop_school_gate`,
`asset_prop_warung_counter`, `asset_prop_bicycle`, `asset_prop_blackboard`, `asset_prop_sorting_bins`,
`asset_char_indah`, `asset_char_ibu_sri`, `asset_char_ayu`, `asset_char_dimas`, `asset_player_indah`
(the real `scenes/player.tscn`).

---

## 5. Reproducibility of the pre-existing assets

- `tools/generate_assets.py` was run twice from the same inputs: all 139 generated files came out
  byte-identical between runs (deterministic, per-generator seeds).
- Against `0d4a0f7`: **37 of 40** old PNGs are pixel-identical. `bark.png`, `dirt.png` and
  `dirt_patch.png` differ only at shape edges (≤ 1.1 % of pixels, max Δ 185).
- All 7 pre-existing audio cues are byte-identical.
- Every one of the 40 PNGs differs at the *byte* level from the committed file even when pixel-identical:
  a Pillow/zlib build difference, proved by re-saving at compression 0/1/3/6/9 and `optimize=True` (none
  reproduce the committed bytes). Old assets were therefore **never recommitted**; only new files were
  added.

---

## 6. Deviations from the brief (deliberate, documented)

1. **18 character scenes, not 15.** §3.1 says "15 files" but the character table lists 18 ids; all 18
   were built. If the number is a hard cap, delete `student_c`, `neighbour_a`, `neighbour_b`.
2. **Face cards are 512 px, not 256.** `Style.face_sprite()` derives `pixel_size` from 512 (the
   pre-existing `face_neutral.png` is 512), so 256 px cards would have been upscaled.
3. **Audio is 51.1 MB.** 44.1 kHz / 16-bit / mono WAV is the mandated format. The same cues can be
   re-exported as Ogg Vorbis later without changing a single path.
4. **Loop lengths are 0.06–0.09 s under the scripted targets** (e.g. `music_village` 59.94 s for a 60 s
   score): the 10 ms seam fade eats one period.
5. **Scene files are large** (props 20–248 KB, characters 82–219 KB) because each mesh node carries an
   inline material instead of a shared `.tres`. Self-contained and path-stable, but the obvious candidate
   for a later dedup pass.

---

## 7. What was **not** done (gaps for later sessions)

1. **No gameplay of any kind** — no menu, dialogue, quest, cutscene, save, mini-game, UI scene or chapter
   logic (out of scope by design).
2. **No placement in the world.** Not a single character or prop was added to a world scene; that is
   Branch B's job.
3. **Scene authoring is not regenerable.** Props and characters were written by throwaway GDScript
   authoring scripts that were deleted before the commit; only the `.tscn` output is in the repo. Editing
   a prop means editing the scene by hand or rewriting an authoring script.
4. **`prop_blackboard` ships blank** — no chalk lettering, because the classroom text is not decided.
5. **`prop_bicycle` wheels are solid dark discs** with rim segments inside the tyre thickness: correct at
   gameplay distance, visible as a simplification in extreme close-up.
6. **No character name tags.** A 14 mm name plate on the uniform read as a grey smudge at gameplay
   distance and was removed; if names must be visible, use 0.03 m lettering.
7. **Faces are static cards** — no expression switching, no mouth animation. The `Face` quad already
   swaps textures, so a second card per emotion is the cheapest next step.
8. **Loop flags are not embedded.** The WAVs loop seamlessly, but Godot's WAV import stores the loop flag
   in the import settings, and the headless importer did not apply `edit/loop_mode` here, so the 13 loop
   cues must be flagged **Loop Mode = Forward** in the Import dock (they are listed in
   `docs/ASSET_MANIFEST.md` §5).
9. **No material deduplication** across props (see §6.5).
10. **No audio bus layout, no 3D attenuation curves** — the cues are delivered dry and mono.
11. **No PR opened and nothing merged.** The branch is local only because the push was blocked (§9).

---

## 8. What could not be verified (Branch B's world does not exist on this branch)

- Any integration with `scenes/main.tscn`, `scripts/village_layout.gd`, `scripts/village_builder.gd` or
  the interiors — those files are not on this branch.
- In-world lighting and framing: every asset was rendered only in the neutral gallery, never under the
  village's sun, the classroom's interior rig or the real camera rig.
- The school gate's 5.4 m span against the §3.1 warp/anchor table, and the map manifest's asset
  references.
- Interior layer-2 collision with the new `player.tscn` `collision_mask = 3`: if Branch B's interior walls
  sit on layer 2, confirm the player can still enter every room.
- Audio playback in a mixed bus with reverb, and 3D attenuation in the village.
- Performance at village scale (2 176 nodes across the 76 asset scenes, sparsely instanced props).

---

## 9. Push status

The branch was **not** pushed. This environment has no usable GitHub credential:

- `git push` hangs on the HTTPS credential prompt and fails immediately with
  `fatal: could not read Username for 'https://github.com'` when prompts are disabled;
- there is no stored credential (`~/.git-credentials` absent), no credential helper configured, no
  `GH_TOKEN`/`GITHUB_TOKEN` in the environment, no `gh` CLI installed, and no SSH key (`ssh -T
  git@github.com` → `Permission denied (publickey)`).

GitHub no longer accepts account passwords for HTTPS pushes, so the account name and e-mail supplied for
this task cannot authenticate the push on their own. To publish the branch, from the repository root:

```
git push -u origin feat/asset-pass
```

after storing a personal access token, e.g. `git credential approve` with a `host=github.com` entry, or
`git remote set-url origin https://<token>@github.com/ochrett/story-game.git` (do not commit the token).

Everything is staged for that push: 9 commits (plus one commit adding this report), a clean working
tree except the untracked `[ReadTheseFirst]/` briefing folder, and the author identity above.

---

## 10. Suggested next steps after the merge

1. Open the project once in the editor so Godot imports the 76 new scenes and 92 new textures, then
   re-run `--import` and the gallery validation.
2. Flag the 13 loop cues, then set up the audio buses.
3. Place a handful of props in the classroom and the workshop and check them under the real lighting.
4. Decide the missing interior props (beds, kitchen ware, curtains) and the blackboard text.
5. If repository weight matters, re-export the audio as Ogg Vorbis and deduplicate prop materials into
   shared `.tres` resources.

