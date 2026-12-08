# Merge v6.5 Features onto Polish v7 Checklist

## Goal
Bring the 2 new features from `origin/v6.5-lazarus-debug-menu` (branched from `qa/polish-v6-lazarus`) into my current `qa/polish-v7` build:
1. **School logo in the boot intro**
2. **In-game debug menu**

**CRITICAL RULE:** Preserve 100% of my `qa/polish-v7` fixes (especially Chapter Select, beat initialization, `LazarusProgram/`, `lazarus_launcher.gd`, and all `POLISH_V5`/`V6`/`V7` fixes). Do **NOT** overwrite or regress any `qa/polish-v7` code, and do **NOT** touch or delete `[ReadTheseFirst]/`.

## Tasks
- [x] **Fetch & Inspect `origin/v6.5-lazarus-debug-menu`:** Run `git fetch origin`, then inspect `git log qa/polish-v6-lazarus..origin/v6.5-lazarus-debug-menu --oneline` and `git diff qa/polish-v6-lazarus..origin/v6.5-lazarus-debug-menu --stat` to see every file and change made for the 2 features.
- [x] **Merge / Port the 2 Features Safely onto `qa/polish-v7`:**
  - Merge or cherry-pick `origin/v6.5-lazarus-debug-menu` into the current `qa/polish-v7` branch (or port the exact feature changes cleanly if there are conflicts).
  - If any merge conflict touches `scripts/chapters/*` or anything fixed in Polish v5–v7, **keep `qa/polish-v7`'s logic** and only integrate the hooks needed for the in-game debug menu and boot intro school logo.
  - Ensure any new logo texture/assets (`.png`, `.import`, scenes, scripts) from `origin/v6.5-lazarus-debug-menu` are included cleanly.
- [x] **Verify No Regressions on Both Features + Polish v7:**
  - Confirm `scenes/boot/boot_intro.tscn` (and its script/logo asset) loads cleanly with the school logo and zero missing-resource errors.
  - Confirm the in-game debug menu opens, functions cleanly, and does not break `Escape` / pause / cursor visibility / Chapter Select or `LazarusProgram` launching.
  - Run `godot --headless --path . --quit` -> exit `0`, zero errors.
  - Run `godot --headless --path . --quit-after 120 -- --layout-check` -> `LAYOUT OK`.