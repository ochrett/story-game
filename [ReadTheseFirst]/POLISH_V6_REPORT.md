# Polish v6 Checklist (Minor Fixes & Edge Cases)

## GENERAL
- [x] **Outside E-Waste Shed patio brick walls:** There are 2 brick walls on either side of the E-Waste Shed building's patio. They look fine visually, but they don't have collision enabled for the player. Add proper colliders to both brick walls.

## CHAPTER 1
- [x] **Subchapter 1.4 fast-exit cutscene bug:** When entering Indah's house and quickly exiting back outside before the "Tell the parents" cutscene can start, the cutscene ends up playing outside. If the player is still outside after the `"A few days later..."` text ends, the camera points at the ground outside and the laptop and other components are weirdly floating outside. In testing, this lasted until the end of the chapter, and then the model vanished and could not be found outside or inside the house afterward. Investigate the root cause and fix it cleanly (e.g., briefly disabling player movement/door interaction upon entering until the cutscene begins).

## CHAPTER 2
- [x] **Beginning cutscene fast-exit bug:** At the start of Chapter 2, the player spawns near the classroom exit door. If the player accidentally exits the room before the cutscene triggers, the cutscene plays outside instead (similar to the Chapter 1 laptop issue), and the students who appear in the cutscene also spawn outside—which likely persists for the rest of the chapter. Investigate and fix this cleanly (either spawn the player further away from the exit door when loading Chapter 2, or briefly disable door/player interaction until the cutscene triggers).

## CHAPTER 3
- [x] **"Pick up the delivery" quest props & visual indicators:** After picking up the delivery, remove the 3D models for the newspaper and the guidebook—as well as their visual indicators (the golden circles)—for the rest of the game.
- [x] **"Take a seat in the counseling room" quest (Bu Sari visibility):** When entering the room, Bu Sari is not visible at first and only becomes visible after the cutscene triggers. Make sure Bu Sari is already visible in the room upon entering.
- [x] **"Take the class to the R4 scrap pile and finish the morning workshop" quest (4 friend NPCs):** Once entering the room and letting the cutscene finish, make the 4 friend NPCs turn/stare at Indah whenever she gets close to them.