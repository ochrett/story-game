# Polish v8 — Junior Feedback & Curriculum Alignment Report

> **Instructions for Worker:** Check off each `- [ ]` item only after verifying it in code and headless/layout checks. Do NOT regress any fixes from `POLISH_V5_REPORT.md`, `POLISH_V6_REPORT.md`, or `POLISH_V7_REPORT.md`. Keep all in-game UI, questions, and dialogue in English (preserving only allowed Indonesian proper nouns/honorifics).

---

## 1. Chapter 2 — Math Quiz ("Fastest Route Home")

### Formula Display (All Questions Q1–Q5)
- [x] Display the formula `"BC Formula = √(AB² + AC² - 2 × AB × AC × cos(A))"` visibly throughout the entire Math Quiz (Q1 through Q5). If a formula is already present and identical, keep it; prioritize displaying this exact formula over any other formulas.

### Questions 1, 2, and 3 — Simplified Clean Triangle
- [x] Replace the current decimal-heavy triangle (`AC 102.24 m`, `AB 34.01 m`, `angle A 93.5 deg`, `angle B 68.5 deg`) in Q1–Q3 with a simpler, clean integer triangle using round numbers and round angles (no decimals), while keeping the same building names: **Church (A)**, **School Gate (B)**, **Home (C)**.
  - Recommended exact integer values: **`AB = 50 m`**, **`AC = 80 m`**, **`angle A = 60°`** (which yields exact integer `BC = √(50² + 80² - 2 × 50 × 80 × cos(60°)) = √(2500 + 6400 - 4000) = √4900 = 70 m`).
- [x] In the Q1–Q3 triangle illustration, display **only**:
  - Distance **`AB`** (e.g., `AB 50 m`)
  - Distance **`AC`** (e.g., `AC 80 m`)
  - **`angle A`** (e.g., `60°`)
  - `BC = ?` on the BC side (do **not** display `angle B` or the solved value of `BC`).
- [x] **Q1:** Keep the existing question text (*"You know two sides of the triangle and the angle between them. Which rule finds the missing side BC?"*) and options (`Pythagorean theorem`, `Law of Sines`, `Simple average of the two sides`, `Law of Cosines` — correct: `Law of Cosines`).
- [x] **Q2:** Update the question and answer options to match the new clean numbers (`AB = 50 m`, `AC = 80 m`, `angle A = 60°`, correct answer `70 m` with 3 plausible distractors) and ensure the Q2 illustration shows only `AB`, `AC`, `angle A`, and `BC = ?`.
- [x] **Q3:** Use the same new Q1–Q2 illustration (`AB`, `AC`, `angle A`, `BC = ?`) and rewrite the question to be clearer while keeping the **exact same answer options** (`AB only, because it touches B`, `The perimeter of the triangle`, `BC, the side opposite angle A`, `No angle can be found from these measurements` — correct: `BC, the side opposite angle A`). For example: *"Now that you have side BC, you want to find the angle at School Gate (B) using the Law of Sines. Which measurement must you pair with angle A to solve for angle B?"*

### Questions 4 and 5 — Replace with `MathQuiz4.jpeg` & `MathQuiz5.jpeg`
- [x] Replace the old Q4 and Q5 with the new questions and triangle illustrations from `[ReadTheseFirst]/MathQuiz4.jpeg` and `[ReadTheseFirst]/MathQuiz5.jpeg`.
- [x] Draw the Q4 and Q5 triangle diagrams natively in Godot UI (matching the game's vector/Control style rather than pasting raw screenshots with baked-in buttons):
  - Isosceles layout: **`CHURCH (A)`** at top (`120°`), **`HOME (C)`** at bottom-left (`30°`), **`SCHOOL GATE (B)`** at bottom-right (`30°`), and **`BC = ?`** along the bottom edge.
- [x] **Q4 (`MathQuiz4.jpeg`):**
  - Diagram labels: `AC = 60 m`, `AB = 60 m`, `angle A = 120°`, `angle C = 30°`, `angle B = 30°`, `BC = ?`.
  - Question: *"Angle A (120°) is the widest corner on the map, while AB and AC are both 60 m. What distance makes the most sense for BC?"*
  - Options:
    - `A. 45 m`
    - `B. 60 m`
    - `C. 85 m`
    - `D. 104 m` *(Correct)*
- [x] **Q5 (`MathQuiz5.jpeg`):**
  - Diagram labels: `AC = 50 m`, `AB = 50 m`, `angle A = 120°`, `angle C = 30°`, `angle B = 30°`, `BC = ?`.
  - Question: *"Angle A (120°) is the widest corner on the map, while AB and AC are both 50 m. What distance makes the most sense for BC?"*
  - Options:
    - `A. 35 m`
    - `B. 50 m`
    - `C. 71 m`
    - `D. 87 m` *(Correct)*

---

## 2. Chapter 3 — Chemistry Minigame / Quiz (10th Grade Rubric Alignment)

> **References:** Inspect `[ReadTheseFirst]/ChemAssessmentRubric.jpeg` and `[ReadTheseFirst]/04_PHASE4_CHAPTER3_AND_POLISH_FULL.md` before modifying Chapter 3 Chemistry scenes/scripts.

Audit and update the Chapter 3 Chemistry minigame(s) and interactive UI so that all **4 criteria** in `ChemAssessmentRubric.jpeg` are clearly satisfied:

- [x] **Criterion 1 — Interactive Learning Media (Periodic Table, Periodic Properties, Ionic & Covalent Bonds):**
  - Ensure the Chemistry minigame/module functions as an interactive digital learning experience covering the periodic table of elements, periodic properties, and both ionic and covalent bond formation.
- [x] **Criterion 2 — Element Exploration (All 6 Required Attributes):**
  - Ensure the element exploration view/inspector explicitly displays all 6 attributes for each explored element:
    1. Atomic number
    2. Electron configuration
    3. Valence electrons
    4. Group
    5. Period
    6. Periodic properties (e.g., atomic radius, ionization energy, electronegativity)
- [x] **Criterion 3 — Ionic & Covalent Bond Simulation with Lewis Structures:**
  - Ensure the bond formation simulation covers both **ionic bonds** and **covalent bonds** and visually renders **Lewis structures** (electron-dot diagrams showing electron transfer for ionic bonds and shared electron pairs for covalent bonds).
- [x] **Criterion 4 — Everyday-Life Product Compounds:**
  - Include a clear variety of compounds that correspond to real **everyday products** (e.g., $\text{NaCl}$ / table salt, $\text{H}_2\text{O}$ / drinking water, $\text{SiO}_2$ / glass or silica, $\text{Li}_2\text{CO}_3$ or $\text{CH}_4$ / household fuel or battery materials), explicitly labeling the everyday product each compound makes up.

---

## 3. Final Verification
- [x] Verify Chapter 2 Math Quiz Q1–Q5 flow, formula display, diagrams, options, and correct answers end-to-end.
- [x] Verify Chapter 3 Chemistry minigame/exploration/simulation flow and all 4 rubric criteria end-to-end.
- [x] Verify global `Escape` skip still works cleanly on both quizzes/minigames and restores mouse cursor visibility.
- [x] Run `godot --headless --path . --quit` (no script/parse errors).
- [x] Run `godot --headless --path . --quit-after 120 -- --layout-check` (no UI overlap or clipping).