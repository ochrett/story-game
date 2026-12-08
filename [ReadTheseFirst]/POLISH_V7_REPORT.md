# Polish v7 Checklist (Chapter Select & Beat Initialization Audit)

## Context & Playtest Findings
I tested the Chapter Select feature across Chapters 1, 2, and 3.
- **Passed** = Loaded into the beat with a visible quest/cutscene in the right place.
- **Failed** = Spawned the player outside Indah's house with no/invisible quest, only updating to the next quest after manually walking to the right location with no guide.

### Observed Results:
- `1.4`: Passed
- `1.6`: Passed
- `1.8`: Passed
- `2.2`: **Failed**
- `2.4`: **Failed**
- `2.6`: **Failed**
- `2.8`: **Failed**
- `3.2`: **Failed**
- `3.4`: Passed
- `3.6`: Passed quest visibility, **BUT** the cutscene takes place in the wrong place (the camera is pointed toward Pak Joko who is outside, and the quest/minigame after it also takes place in the wrong location).
- `3.7`: **Failed** (quest is invisible)
- `3.8`: **Failed** (spawns outside with invisible quest)

## Tasks
- [x] **Full Chapter Select Audit (Chapters 1, 2, and 3 — ALL Subchapters):** Investigate why Chapter 2 (`2.2`, `2.4`, `2.6`, `2.8`, and any other `2.x` beats) and Chapter 3 (`3.2`, `3.7`, `3.8`, and any other `3.x` beats) spawn outside Indah's house with no visible quest when launched from Chapter Select. Fix `ChapterRunner` / `chapter2_director.gd` / `chapter3_director.gd` so **every** subchapter in Chapter Select:
  1. Warps the player to the exact right exterior/interior room and spawn point for that beat.
  2. Sets all prerequisite `GameState` flags and backpack inventory items needed for that beat.
  3. Displays a clear, visible quest objective in the top-left HUD immediately (never blank).
- [x] **Fix Subchapter `2.8` via Chapter Select:** Ensure Subchapter `2.8` starts in the proper location with a visible quest instead of requiring the player to walk to the counseling room on their own to trigger the next cutscene/quest.
- [x] **Fix Subchapters `3.2`, `3.7`, & `3.8` via Chapter Select:** Ensure `3.2` starts properly with a visible quest (instead of requiring manual entry into the house), and ensure `3.7` and `3.8` spawn in the right locations with visible quest objectives immediately.
- [x] **Fix Subchapter `3.6` Location & Camera Bug:** When jumping to `3.6` via Chapter Select, ensure the player and cutscene are placed **inside** the E-Waste Shed (`ewaste_shed.tscn`), not pointing the camera at Pak Joko outside, and ensure the quest/minigame right after it also runs inside the E-Waste Shed.
- [x] **Verify Every Beat in Chapter Select:** Test jumping to **all** beats across Chapters 1, 2, and 3 (via script/headless or live verification) and confirm every single beat spawns in the correct room/exterior spot with a non-empty, visible quest objective, plus run `godot --headless --path . --quit` and `godot --headless --path . --quit-after 120 -- --layout-check`.