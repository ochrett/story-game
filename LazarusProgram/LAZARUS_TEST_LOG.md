# RUANG 10 Companion - Lazarus Test Log

**Project:** `RUANG10Guide.lpi` (Lazarus / Free Pascal, LCL)
**Scope:** STEM Calculator tab (tools C1-C12). Guidebook tabs are read-only text.

## Honest status

- The machine used to write the code had **no `fpc` / `lazbuild`**, so the project was **not compiled and the cases below were not run in the app**.
- The "Expected" values were computed independently in Python from the formulas in `GUIDEBOOK_SPEC.md`. They match the spec's own check examples.
- Fill in the **Result** column (Pass / Fail) when you run the app in Lazarus. Build with `lazbuild RUANG10Guide.lpi` or open the `.lpi` and press F9.

How to use: open the tool in the left list, type the inputs, press **Calculate** (or Enter). Blank = leave empty. Message text is shown in the output box and the status line turns red.

## A. Normal inputs

| # | Tool | Inputs | Expected | Result |
|---|------|--------|----------|--------|
| A1 | C1 Battery | E=24, a=5, b=34, p=0.80 | D = 26.8 W; R = 54 min (0.90 h); dR/dp = -109 min per unit | |
| A2 | C1 Battery | as A1 + T_req=90, p_min=0.55 | Runtime check "Too short"; verdict "Too short"; margin -36 min | |
| A3 | C1b Compare | E=24, a=5, b=34, T=90, pmin=0.55, rows 1.00 / 0.55 | one verdict line per typed row, no winner marked | |
| A4 | C2 Loss | 2 %, 15 min, 45 min | 3.00 intervals; total loss 6.0 % | |
| A5 | C3 Storage | 64, 23 | free 41.0 GB; used 35.9 % | |
| A6 | C4 Mode A | AB=5, AC=7, A=60 | BC = 6.24 m (BC² = 39); B = 76.1°; C = 43.9°; AB+AC = 12.00 m; "direct line shorter by 5.76 m" | |
| A7 | C4 Mode B | AB=3, AC=4, BC=5 | A = 90.0° ; note that B and C are acute | |
| A8 | C5 Slant | dx=2, dy=1.5, dz=5.5 | slant 6.04; floor 5.85; Manhattan 9.00 | |
| A9 | C6 Pascal | d1=0.10, d2=0.25, F1=20 | A1 0.007854; A2 0.049087; ratio 6.25; P 2546 Pa; F2 125 N | |
| A10 | C7 Braking | v0=12, a=3 | stopping distance 24.00 m; braking time 4.00 s | |
| A11 | C7 Braking | v0=10, a=2.5, route=109 | stop 20.00 m; "Press Brake when 20.00 m remain, i.e. after 89.00 m" | |
| A12 | C8 Belt | v0=1, a=0.5, t_accel=3, t=2 | v 2.00 m/s; s 3.00 m | |
| A13 | C8 Belt | same, t=6 | v 2.50 m/s; s 12.75 m | |
| A14 | C8 Belt | same, L=10 | crossed at t = 4.90 s (cruise branch) | |
| A15 | C9 Coefficients | a=1, b=-5, c=6 | disc 1.00; roots 3 and 2; ordered pair (3, 2) | |
| A16 | C9 Rectangle | area=15, d=2 | sides (5, 3); other root -3 rejected | |
| A17 | C10a Converter | 45, from 10, to 2 | 101101; hex view via To=16 gives 2D; bit length 6 | |
| A18 | C10a Converter | A7, from 16, to 10, ladder Yes | decimal 167; ladder lines shown | |
| A19 | C10b Arithmetic | 101101 + 1011 | 111000, decimal 45 + 11 = 56 | |
| A20 | C10b Arithmetic | 101101 - 1011 | 100010, decimal 45 - 11 = 34 | |
| A21 | C11 Reference | Li, O | Lithium oxide, Li2O, ionic, element records for Li and O | |
| A22 | C11 Reference | formula `nacl` (any case) | Sodium chloride, NaCl, ionic | |
| A23 | C12 Units | 45, min -> h | factor 1 min = 0.016667 h; 0.75 h | |

## B. Empty and invalid inputs (must never crash)

| # | Tool | Inputs | Expected message / behaviour | Result |
|---|------|--------|------------------------------|--------|
| B1 | any | all fields empty | "Input needed: please enter a value for ..." (names the first empty field) | |
| B2 | C1 | E = `abc` | `"Usable battery energy E" must be a number ... You typed: "abc".` | |
| B3 | C1 | E = `24,0` (comma) | accepted as 24.0 | |
| B4 | C1 | E = `1,000.5` | rejected as not a number (no thousands separators) | |
| B5 | C1 | E = `nan` or `inf` | rejected as not a number | |
| B6 | C1 | E = 1e20 | "is too large. Please use a value below ..." | |
| B7 | C1 | E = 0 | "Enter values greater than zero for E, a and b." | |
| B8 | C1 | p = 1.5 or p = -0.1 | "The performance fraction p must be between 0 and 1 ..." | |
| B9 | C2 | interval = 0 | "The interval length must be greater than zero minutes." (no division by zero) | |
| B10 | C2 | total = -5 | "The total time cannot be negative." | |
| B11 | C3 | capacity=64, used=80 | warning that used space is larger than capacity | |
| B12 | C3 | capacity = -1 | "The capacity must be greater than zero GB." | |
| B13 | C4 | Mode A, angle = 0 / 180 / 200 / -5 | "The included angle A must be greater than 0° and less than 180°." | |
| B14 | C4 | Mode B, sides 1, 2, 10 | "These sides cannot form a triangle ..." | |
| B15 | C4 | side AB = -3 | "Side lengths must be greater than zero." | |
| B16 | C5 | dx=dy=dz=0 | warning that both points are the same place | |
| B17 | C6 | d1 = 0 | "Both diameters must be greater than zero (so the area A1 is not zero)." | |
| B18 | C6 | F1 = -5 | "The push force F1 must be greater than zero newtons." | |
| B19 | C6 | d1=0.25, d2=0.10 | still calculates; note "force reducer, not a lift" | |
| B20 | C7 | a = 0 | "The braking deceleration must be greater than zero ..." | |
| B21 | C7 | v0 = -3 | "The cruise speed v0 cannot be negative." | |
| B22 | C8 | t and L both empty | "Input needed: enter a query time t, a belt length L, or both." | |
| B23 | C8 | t_accel = 0 | "The acceleration time t_accel must be greater than zero seconds." | |
| B24 | C8 | v0=0, a=0 | "The belt never moves ..." | |
| B25 | C9 | Coefficients, a = 0 | "Not a quadratic; this is a linear equation ..." | |
| B26 | C9 | a=1, b=0, c=1 | "No real roots (the discriminant is negative)." | |
| B27 | C9 | Rectangle, area = -4 | "The area must be greater than zero. A side cannot be negative or zero." | |
| B28 | C10a | `1012`, from 2 | `"2" is not a valid binary (allowed digits: 0 and 1).` | |
| B29 | C10a | `1G`, from 16 | `"G" is not a valid hexadecimal ...` | |
| B30 | C10a | `0x2D`, from 16 | message names "X" and says to type digits only, no 0x prefix | |
| B31 | C10a | `-5`, from 10 | "Negative values are out of scope ..." | |
| B32 | C10a | 30 digits of `9`, from 10 | "is too large to convert (the limit is 63 binary digits)." | |
| B33 | C10b | A = `12` | `"2" is not a valid binary ...` | |
| B34 | C10b | 1011 - 101101 | "The result would be negative, which is out of scope ..." | |
| B35 | C11 | symbol 1 = `L1` | `"L1" is not an element symbol ...` | |
| B36 | C11 | Li, Cl | "This pair is not one of the household compounds in the guidebook." | |
| B37 | C11 | all empty | "Input needed ..." plus element and compound lists | |
| B38 | C12 | 5, from m to kN | "These two units measure different things ..." | |

## C. Boundary values

| # | Tool | Inputs | Expected | Result |
|---|------|--------|----------|--------|
| C1 | C1 | p = 0 | D = a; dR/dp = 0 | |
| C2 | C1 | p = 1 | allowed; D = a + b | |
| C3 | C2 | total < interval (10 min vs 15 min) | note "The total is shorter than one interval." | |
| C4 | C2 | loss large so total loss > 100 | shows 100.0 % "(charge exhausted)" | |
| C5 | C3 | used = capacity | free 0.0 GB; fits = No if required > 0 | |
| C6 | C4 | Mode A, A = 90, AB=3, AC=4 | BC = 5.00; B and C acute note | |
| C7 | C4 | Mode A, A = 120 | B and C acute; note shown | |
| C8 | C4 | Mode B, sides 3, 4, 7 | rejected (degenerate: 3 + 4 = 7) | |
| C9 | C7 | v0 = 0 | "Already stopped ..." (no error) | |
| C10 | C7 | route shorter than stopping distance | "route is shorter than the stopping distance ..." | |
| C11 | C8 | L equal to the distance covered while accelerating | solved in the accelerating branch | |
| C12 | C9 | a=1, b=-2, c=1 | "One repeated root: x = 1" | |
| C13 | C9 | Rectangle, d = 0, area = 9 | sides (3, 3) | |
| C14 | C10a | `0` any base | result `0`, bit length 1 | |
| C15 | C10a | `FFFFFFFFFFFFFFF` (15 F) from 16 | works; 60 bits | |
| C16 | C10a | `7FFFFFFFFFFFFFFF` from 16 | works (largest value); one more F digit is rejected as too large | |
| C17 | C10b | 1 - 1 | 0 | |
| C18 | C6 | very small d1 (1e-9) | calculates or shows a clear message; never crashes | |
| C19 | C12 | value 0 | 0 in the target unit | |

## Notes

- Fields marked optional may be left empty. Required empty fields give a clear message instead of using a hidden default.
- p, p_min and similar fractions outside 0 to 1 are rejected with a message (not silently clamped).
- Any unexpected numeric problem is caught in the form and shown as a message in the output box.
