class_name Ch3ChemistryBonding
extends MinigameBase

## Chapter 3 Chemistry interactive learning media:
## 1. Interactive Periodic Table & Element Explorer (6 required attributes)
## 2. Ionic & Covalent Bond Simulator with custom-drawn Lewis Structures
## 3. Everyday-Life Product Compounds & Household Fire-Hazard Check

const ELEMENTS := {
	"H": {"name": "Hydrogen", "z": 1, "config": "1 (1s1)", "valence": 1, "group": "1 (IA)", "period": "1", "col": 0, "row": 0, "cat": "nonmetal", "radius": "53 pm", "ionization": "1312 kJ/mol", "electronegativity": "2.20", "note": "One valence electron; shares 1 pair in covalent bonds (H2O, CH4)."},
	"Li": {"name": "Lithium", "z": 3, "config": "2, 1 (1s2 2s1)", "valence": 1, "group": "1 (IA)", "period": "2", "col": 0, "row": 1, "cat": "alkali", "radius": "167 pm", "ionization": "520 kJ/mol", "electronegativity": "0.98", "note": "Soft alkali metal; loses 1 electron easily in battery cells (LiF, Li2O, Li2CO3)."},
	"C": {"name": "Carbon", "z": 6, "config": "2, 4 (1s2 2s2 2p2)", "valence": 4, "group": "14 (IVA)", "period": "2", "col": 2, "row": 1, "cat": "nonmetal", "radius": "67 pm", "ionization": "1086 kJ/mol", "electronegativity": "2.55", "note": "Forms 4 covalent bonds; backbone of fuels (CH4) and circuit plastics."},
	"N": {"name": "Nitrogen", "z": 7, "config": "2, 5 (1s2 2s2 2p3)", "valence": 5, "group": "15 (VA)", "period": "2", "col": 3, "row": 1, "cat": "nonmetal", "radius": "56 pm", "ionization": "1402 kJ/mol", "electronegativity": "3.04", "note": "Shares 3 electrons to reach an octet; major component of air."},
	"O": {"name": "Oxygen", "z": 8, "config": "2, 6 (1s2 2s2 2p4)", "valence": 6, "group": "16 (VIA)", "period": "2", "col": 4, "row": 1, "cat": "nonmetal", "radius": "48 pm", "ionization": "1314 kJ/mol", "electronegativity": "3.44", "note": "Needs 2 electrons; forms ionic oxides (Li2O) and covalent water/silica (H2O, SiO2)."},
	"F": {"name": "Fluorine", "z": 9, "config": "2, 7 (1s2 2s2 2p5)", "valence": 7, "group": "17 (VIIA)", "period": "2", "col": 5, "row": 1, "cat": "halogen", "radius": "42 pm", "ionization": "1681 kJ/mol", "electronegativity": "3.98", "note": "Highest electronegativity; pulls 1 electron from metals to form ionic fluorides (LiF)."},
	"Na": {"name": "Sodium", "z": 11, "config": "2, 8, 1 ([Ne] 3s1)", "valence": 1, "group": "1 (IA)", "period": "3", "col": 0, "row": 2, "cat": "alkali", "radius": "190 pm", "ionization": "496 kJ/mol", "electronegativity": "0.93", "note": "Alkali metal; donates 1 valence electron to chlorine to make table salt (NaCl)."},
	"Mg": {"name": "Magnesium", "z": 12, "config": "2, 8, 2 ([Ne] 3s2)", "valence": 2, "group": "2 (IIA)", "period": "3", "col": 1, "row": 2, "cat": "alkaline", "radius": "145 pm", "ionization": "738 kJ/mol", "electronegativity": "1.31", "note": "Loses 2 valence electrons to form Mg2+ ions in alloys and antacids."},
	"Si": {"name": "Silicon", "z": 14, "config": "2, 8, 4 ([Ne] 3s2 3p2)", "valence": 4, "group": "14 (IVA)", "period": "3", "col": 2, "row": 2, "cat": "metalloid", "radius": "111 pm", "ionization": "786 kJ/mol", "electronegativity": "1.90", "note": "Metalloid backbone of microchips and silica glass (SiO2)."},
	"P": {"name": "Phosphorus", "z": 15, "config": "2, 8, 5 ([Ne] 3s2 3p3)", "valence": 5, "group": "15 (VA)", "period": "3", "col": 3, "row": 2, "cat": "nonmetal", "radius": "98 pm", "ionization": "1012 kJ/mol", "electronegativity": "2.19", "note": "Shares 3 electrons in covalent compounds; used in matchboxes and fertilizers."},
	"S": {"name": "Sulfur", "z": 16, "config": "2, 8, 6 ([Ne] 3s2 3p4)", "valence": 6, "group": "16 (VIA)", "period": "3", "col": 4, "row": 2, "cat": "nonmetal", "radius": "88 pm", "ionization": "1000 kJ/mol", "electronegativity": "2.58", "note": "Gains or shares 2 electrons; used in vulcanized rubber and batteries."},
	"Cl": {"name": "Chlorine", "z": 17, "config": "2, 8, 7 ([Ne] 3s2 3p5)", "valence": 7, "group": "17 (VIIA)", "period": "3", "col": 5, "row": 2, "cat": "halogen", "radius": "79 pm", "ionization": "1251 kJ/mol", "electronegativity": "3.16", "note": "Halogen with 7 valence electrons; gains 1 electron from Na to form table salt (NaCl)."},
}

const COMPOUNDS := {
	"Li|O": {"formula": "Li2O", "bond": "ionic", "hazard": true, "name": "Lithium oxide", "product": "Damaged lithium battery residue", "note": "Corrosive white powder left when a lithium cell vents. Reacts with water and heat."},
	"F|Li": {"formula": "LiF", "bond": "ionic", "hazard": true, "name": "Lithium fluoride", "product": "Lithium battery electrolyte salt", "note": "Toxic electrolyte salt from a damaged cell when exposed to heat or fire."},
	"C|H": {"formula": "CH4", "bond": "covalent", "hazard": true, "name": "Methane", "product": "Household cooking fuel / biogas", "note": "Flammable covalent gas that turns a small spark into a moving fire front."},
	"O|Si": {"formula": "SiO2", "bond": "covalent", "hazard": true, "name": "Silicon dioxide", "product": "Window glass, sand & microchip silica", "note": "Safe as solid glass, but fine silica dust from crushed boards scars lungs."},
	"H|O": {"formula": "H2O", "bond": "covalent", "hazard": false, "name": "Water", "product": "Drinking water & household tap water", "note": "Stable polar covalent molecule. Does not burn."},
	"Cl|Na": {"formula": "NaCl", "bond": "ionic", "hazard": false, "name": "Sodium chloride", "product": "Kitchen table salt", "note": "Everyday ionic crystal lattice. Safe in food and household storage."},
	"C|O": {"formula": "CO2", "bond": "covalent", "hazard": false, "name": "Carbon dioxide", "product": "Sparkling drinks & fire extinguishers", "note": "Linear covalent molecule; already oxidized carbon."},
}

const EVERYDAY_PRODUCTS := [
	{"formula": "NaCl", "name": "Sodium chloride", "bond": "Ionic", "product": "Kitchen Table Salt"},
	{"formula": "H2O", "name": "Water", "bond": "Covalent", "product": "Drinking Water"},
	{"formula": "SiO2", "name": "Silicon dioxide", "bond": "Covalent", "product": "Glass & Microchips"},
	{"formula": "Li2CO3", "name": "Lithium carbonate", "bond": "Ionic", "product": "Lithium Battery Material"},
	{"formula": "CH4", "name": "Methane", "bond": "Covalent", "product": "Household Cooking Fuel"},
	{"formula": "CO2", "name": "Carbon dioxide", "bond": "Covalent", "product": "Fire Extinguisher & Soda"},
]

const BOND_SIMULATIONS := [
	{"id": "NaCl", "label": "Na + Cl -> NaCl (Ionic)", "bond": "ionic", "formula": "NaCl", "product": "Kitchen Table Salt", "desc": "Na (valence 1) transfers 1 electron to Cl (valence 7), forming [Na]+ and [:Cl:]- ions."},
	{"id": "LiF", "label": "Li + F -> LiF (Ionic)", "bond": "ionic", "formula": "LiF", "product": "Battery Electrolyte Salt", "desc": "Li (valence 1) transfers 1 electron to F (valence 7), forming [Li]+ and [:F:]- ions."},
	{"id": "Li2O", "label": "2Li + O -> Li2O (Ionic)", "bond": "ionic", "formula": "Li2O", "product": "Vented Battery Residue", "desc": "Two Li atoms each transfer 1 electron to O (valence 6), forming 2[Li]+ and [:O:]2- ions."},
	{"id": "H2O", "label": "2H + O -> H2O (Covalent)", "bond": "covalent", "formula": "H2O", "product": "Drinking Water", "desc": "Oxygen shares 1 electron pair with each Hydrogen atom, leaving 2 lone pairs on O."},
	{"id": "CH4", "label": "C + 4H -> CH4 (Covalent)", "bond": "covalent", "formula": "CH4", "product": "Household Cooking Fuel", "desc": "Carbon (valence 4) shares 4 electron pairs with 4 Hydrogen atoms to complete its octet."},
	{"id": "SiO2", "label": "Si + 2O -> SiO2 (Covalent)", "bond": "covalent", "formula": "SiO2", "product": "Glass & Microchips", "desc": "Silicon (valence 4) shares 2 electron pairs (double bond) with each Oxygen atom."},
]

const QUESTIONS := [
	{
		"prompt": "A phone battery is swelling in the e-waste box. Which compound is the hazardous one?",
		"options": ["H2O - Water", "Li2O - Lithium oxide", "NaCl - Sodium chloride"],
		"correct": 1,
		"why": "Li2O is the corrosive residue from a venting lithium cell. Water and table salt are not the fire hazard here.",
	},
	{
		"prompt": "Which gas can turn a small spark in a damaged device into a moving fire?",
		"options": ["CO2 - Carbon dioxide", "H2O - Water", "CH4 - Methane"],
		"correct": 2,
		"why": "CH4 is methane and it burns. CO2 is already burnt carbon, and water is stable.",
	},
	{
		"prompt": "Which dust from crushed circuit boards is harmful to breathe?",
		"options": ["SiO2 - Silicon dioxide", "NaCl - Sodium chloride", "CO2 - Carbon dioxide"],
		"correct": 0,
		"why": "Fine silica dust (SiO2) scars lungs and can carry fire. Salt and carbon dioxide are not the board-dust hazard.",
	},
]

var _tab := 0
var _selected_element := "Li"
var _selected_sim := 0
var _sim_step := 1
var _simulated_ionic := false
var _simulated_covalent := false
var _step := 0
var _quiz_done := false

var _tab_buttons: Array[Button] = []
var _body: VBoxContainer
var _inspector_label: RichTextLabel
var _lewis_canvas: Control
var _sim_info: Label
var _status: Label
var _next_button: Button
var _close_button: Button
var _option_buttons: Array[Button] = []

func _init() -> void:
	card_anchor = "center"
	shade_alpha = 0.30

func _build() -> void:
	closable = false
	card.custom_minimum_size = Vector2(1020, 0)
	subtitle_label.custom_minimum_size = Vector2(960, 0)
	header("Chemistry Interactive Lab", "Explore the Periodic Table, simulate Ionic & Covalent Lewis bonds, and complete the Fire Check.")

	var tabs := CreamUI.hbox(8)
	var tab_names := ["1. Periodic Table & Properties", "2. Ionic & Covalent Bonds (Lewis)", "3. Everyday Products & Fire Check"]
	for i in tab_names.size():
		var btn := CreamUI.button(tab_names[i], 16, 0)
		btn.pressed.connect(_set_tab.bind(i))
		tabs.add_child(btn)
		_tab_buttons.append(btn)
	content.add_child(tabs)

	_body = CreamUI.vbox(8)
	content.add_child(_body)

	_close_button = add_button("Close report", func() -> void: close(1), true)
	_close_button.disabled = true
	_next_button = add_button("Next question", _advance, true)
	_next_button.visible = false
	_set_tab(0)

func _set_tab(index: int) -> void:
	_tab = index
	for i in _tab_buttons.size():
		var active := i == _tab
		_tab_buttons[i].add_theme_stylebox_override(
			"normal",
			CreamUI.style(CreamUI.ACCENT if active else CreamUI.BG_LIGHT, CreamUI.ACCENT if active else CreamUI.BORDER_DARK, 12, 8)
		)
		_tab_buttons[i].add_theme_color_override("font_color", CreamUI.BG_LIGHT if active else CreamUI.TEXT)
	_render_tab()

func _clear_body() -> void:
	for child in _body.get_children():
		_body.remove_child(child)
		child.queue_free()
	_option_buttons.clear()
	_lewis_canvas = null

func _render_tab() -> void:
	_clear_body()
	_next_button.visible = false
	match _tab:
		0:
			_build_periodic_tab()
		1:
			_build_bond_sim_tab()
		_:
			_build_products_quiz_tab()

func _build_periodic_tab() -> void:
	var row := CreamUI.hbox(14)
	_body.add_child(row)

	var left_card := CreamUI.card(12, 12, CreamUI.BG)
	left_card.custom_minimum_size = Vector2(460, 0)
	row.add_child(left_card)
	var left_col := CreamUI.vbox(6)
	left_card.add_child(left_col)
	left_col.add_child(CreamUI.label("Periodic Table (Periods 1-3, Main Groups)", 16, CreamUI.TEXT, false))

	var grid := GridContainer.new()
	grid.columns = 7
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	left_col.add_child(grid)

	var headers := ["P\\G", "1", "2", "14", "15", "16", "17"]
	for h_text in headers:
		var lbl := CreamUI.label(h_text, 14, CreamUI.TEXT_SOFT, false)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.custom_minimum_size = Vector2(56, 24)
		grid.add_child(lbl)

	for p in range(3):
		var p_lbl := CreamUI.label("P%d" % (p + 1), 14, CreamUI.TEXT_SOFT, false)
		p_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		p_lbl.custom_minimum_size = Vector2(56, 44)
		grid.add_child(p_lbl)
		for g in range(6):
			var sym := _element_at(p, g)
			if sym == "":
				var spacer := Control.new()
				spacer.custom_minimum_size = Vector2(56, 44)
				grid.add_child(spacer)
			else:
				var data: Dictionary = ELEMENTS[sym]
				var btn := CreamUI.button("%d\n%s" % [int(data["z"]), sym], 14, 0)
				btn.custom_minimum_size = Vector2(56, 44)
				btn.pressed.connect(_select_element.bind(sym))
				grid.add_child(btn)

	left_col.add_child(CreamUI.label("Trends: Across a period -> atomic radius decreases; ionization energy & electronegativity increase.", 14, CreamUI.TEXT_SOFT, true))

	var right_card := CreamUI.card(14, 12, CreamUI.BG)
	right_card.custom_minimum_size = Vector2(490, 320)
	row.add_child(right_card)
	var right_col := CreamUI.vbox(6)
	right_card.add_child(right_col)
	right_col.add_child(CreamUI.label("Element Inspector (All 6 Properties)", 17, CreamUI.ACCENT, false))

	_inspector_label = RichTextLabel.new()
	_inspector_label.bbcode_enabled = true
	_inspector_label.fit_content = true
	_inspector_label.scroll_active = false
	_inspector_label.custom_minimum_size = Vector2(460, 260)
	_inspector_label.add_theme_color_override("default_color", CreamUI.TEXT)
	_inspector_label.add_theme_font_size_override("normal_font_size", 15)
	right_col.add_child(_inspector_label)
	_select_element(_selected_element)

func _element_at(period_idx: int, group_idx: int) -> String:
	for sym in ELEMENTS:
		var data: Dictionary = ELEMENTS[sym]
		if int(data["row"]) == period_idx and int(data["col"]) == group_idx:
			return String(sym)
	return ""

func _select_element(sym: String) -> void:
	_selected_element = sym
	if _inspector_label == null:
		return
	var d: Dictionary = ELEMENTS[sym]
	_inspector_label.text = (
		"[b]%s (%s)[/b]\n" % [String(d["name"]), sym] +
		"1. Atomic Number: [b]%d[/b]\n" % int(d["z"]) +
		"2. Electron Configuration: [b]%s[/b]\n" % String(d["config"]) +
		"3. Valence Electrons: [b]%d[/b]\n" % int(d["valence"]) +
		"4. Group: [b]%s[/b]\n" % String(d["group"]) +
		"5. Period: [b]%s[/b]\n" % String(d["period"]) +
		"6. Periodic Properties:\n" +
		"   - Atomic Radius: %s\n" % String(d["radius"]) +
		"   - Ionization Energy: %s\n" % String(d["ionization"]) +
		"   - Electronegativity: %s\n" % String(d["electronegativity"]) +
		"[i]%s[/i]" % String(d["note"])
	)

func _build_bond_sim_tab() -> void:
	var btn_row := GridContainer.new()
	btn_row.columns = 3
	btn_row.add_theme_constant_override("h_separation", 8)
	btn_row.add_theme_constant_override("v_separation", 6)
	_body.add_child(btn_row)
	for i in BOND_SIMULATIONS.size():
		var sim: Dictionary = BOND_SIMULATIONS[i]
		var btn := CreamUI.button(String(sim["label"]), 15, 0)
		btn.custom_minimum_size = Vector2(316, 36)
		btn.pressed.connect(_select_sim.bind(i))
		btn_row.add_child(btn)

	var sim_card := CreamUI.card(14, 10, CreamUI.BG)
	_body.add_child(sim_card)
	var sim_col := CreamUI.vbox(6)
	sim_card.add_child(sim_col)

	var ctrl_row := CreamUI.hbox(10)
	sim_col.add_child(ctrl_row)
	var before_btn := CreamUI.button("Step 1: Valence Atoms", 15, 0)
	before_btn.pressed.connect(func() -> void: _set_sim_step(0))
	var after_btn := CreamUI.button("Step 2: Lewis Bond Structure", 15, 0)
	after_btn.pressed.connect(func() -> void: _set_sim_step(1))
	ctrl_row.add_child(before_btn)
	ctrl_row.add_child(after_btn)

	_lewis_canvas = Control.new()
	_lewis_canvas.custom_minimum_size = Vector2(930, 170)
	_lewis_canvas.draw.connect(_draw_lewis)
	sim_col.add_child(_lewis_canvas)

	_sim_info = CreamUI.label("", 16, CreamUI.TEXT, true)
	_sim_info.custom_minimum_size = Vector2(930, 0)
	sim_col.add_child(_sim_info)
	_select_sim(_selected_sim)

func _select_sim(idx: int) -> void:
	_selected_sim = idx
	_sim_step = 1
	var sim: Dictionary = BOND_SIMULATIONS[_selected_sim]
	if String(sim["bond"]) == "ionic":
		_simulated_ionic = true
	else:
		_simulated_covalent = true
	_update_sim_info()
	if _lewis_canvas != null:
		_lewis_canvas.queue_redraw()

func _set_sim_step(step_val: int) -> void:
	_sim_step = step_val
	_update_sim_info()
	if _lewis_canvas != null:
		_lewis_canvas.queue_redraw()

func _update_sim_info() -> void:
	if _sim_info == null:
		return
	var sim: Dictionary = BOND_SIMULATIONS[_selected_sim]
	var badge := "Ionic %s | Covalent %s" % ["[OK]" if _simulated_ionic else "[ ]", "[OK]" if _simulated_covalent else "[ ]"]
	_sim_info.text = "%s (%s Bond) — Everyday Product: %s\n%s  |  Explored: %s" % [
		String(sim["formula"]),
		String(sim["bond"]).capitalize(),
		String(sim["product"]),
		String(sim["desc"]),
		badge,
	]

func _draw_lewis() -> void:
	if _lewis_canvas == null:
		return
	var sim: Dictionary = BOND_SIMULATIONS[_selected_sim]
	var id := String(sim["id"])
	var w := _lewis_canvas.size.x
	var h := _lewis_canvas.size.y
	var cy := h * 0.5
	var font := ThemeDB.fallback_font

	if _sim_step == 0:
		_draw_valence_preview(id, w, cy, font)
		return

	match id:
		"NaCl":
			_draw_ionic_pair("Na", "+", "Cl", "-", w * 0.5, cy, font)
		"LiF":
			_draw_ionic_pair("Li", "+", "F", "-", w * 0.5, cy, font)
		"Li2O":
			_draw_ionic_triad("Li", "+", "O", "2-", w * 0.5, cy, font)
		"H2O":
			_draw_covalent_h2o(w * 0.5, cy, font)
		"CH4":
			_draw_covalent_ch4(w * 0.5, cy, font)
		"SiO2":
			_draw_covalent_sio2(w * 0.5, cy, font)

func _draw_valence_preview(id: String, w: float, cy: float, font: Font) -> void:
	var left_sym := "Na"
	var left_dots := 1
	var right_sym := "Cl"
	var right_dots := 7
	match id:
		"LiF":
			left_sym = "Li"; left_dots = 1; right_sym = "F"; right_dots = 7
		"Li2O":
			left_sym = "Li"; left_dots = 1; right_sym = "O"; right_dots = 6
		"H2O":
			left_sym = "H"; left_dots = 1; right_sym = "O"; right_dots = 6
		"CH4":
			left_sym = "C"; left_dots = 4; right_sym = "H"; right_dots = 1
		"SiO2":
			left_sym = "Si"; left_dots = 4; right_sym = "O"; right_dots = 6
	_draw_atom_with_dots(Vector2(w * 0.34, cy), left_sym, left_dots, font, CreamUI.TEXT)
	_lewis_canvas.draw_string(font, Vector2(w * 0.48, cy + 6), "+", HORIZONTAL_ALIGNMENT_CENTER, 30, 24, CreamUI.TEXT_SOFT)
	_draw_atom_with_dots(Vector2(w * 0.64, cy), right_sym, right_dots, font, CreamUI.TEXT)
	_lewis_canvas.draw_string(font, Vector2(w * 0.5 - 180, cy + 64), "Valence electrons ready before bonding", HORIZONTAL_ALIGNMENT_CENTER, 360, 15, CreamUI.TEXT_SOFT)

func _draw_ionic_pair(cat: String, cat_chg: String, an: String, an_chg: String, cx: float, cy: float, font: Font) -> void:
	_draw_bracket_ion(Vector2(cx - 120, cy), cat, cat_chg, 0, font)
	_draw_transfer_arrow(Vector2(cx - 56, cy - 26), Vector2(cx + 38, cy - 26))
	_lewis_canvas.draw_string(font, Vector2(cx - 42, cy - 34), "1 e- transfer", HORIZONTAL_ALIGNMENT_CENTER, 84, 13, CreamUI.ACCENT)
	_draw_bracket_ion(Vector2(cx + 115, cy), an, an_chg, 8, font)

func _draw_ionic_triad(cat: String, cat_chg: String, an: String, an_chg: String, cx: float, cy: float, font: Font) -> void:
	_draw_bracket_ion(Vector2(cx - 185, cy), cat, cat_chg, 0, font)
	_draw_transfer_arrow(Vector2(cx - 122, cy - 24), Vector2(cx - 52, cy - 24))
	_draw_bracket_ion(Vector2(cx, cy), an, an_chg, 8, font)
	_draw_transfer_arrow(Vector2(cx + 122, cy - 24), Vector2(cx + 52, cy - 24))
	_draw_bracket_ion(Vector2(cx + 185, cy), cat, cat_chg, 0, font)
	_lewis_canvas.draw_string(font, Vector2(cx - 140, cy + 62), "2 electrons transferred to Oxygen octet", HORIZONTAL_ALIGNMENT_CENTER, 280, 14, CreamUI.ACCENT)

func _draw_covalent_h2o(cx: float, cy: float, font: Font) -> void:
	var po := Vector2(cx, cy)
	var ph1 := Vector2(cx - 110, cy)
	var ph2 := Vector2(cx + 110, cy)
	_draw_atom_label(ph1, "H", font)
	_draw_atom_label(po, "O", font)
	_draw_atom_label(ph2, "H", font)
	_draw_shared_pair(Vector2(cx - 55, cy), true)
	_draw_shared_pair(Vector2(cx + 55, cy), true)
	_draw_lone_pair(po + Vector2(0, -32), false)
	_draw_lone_pair(po + Vector2(0, 32), false)
	_lewis_canvas.draw_string(font, Vector2(cx - 150, cy + 64), "2 shared pairs + 2 lone pairs on O", HORIZONTAL_ALIGNMENT_CENTER, 300, 14, CreamUI.ACCENT)

func _draw_covalent_ch4(cx: float, cy: float, font: Font) -> void:
	var pc := Vector2(cx, cy)
	_draw_atom_label(pc, "C", font)
	_draw_atom_label(pc + Vector2(-105, 0), "H", font)
	_draw_atom_label(pc + Vector2(105, 0), "H", font)
	_draw_atom_label(pc + Vector2(0, -64), "H", font)
	_draw_atom_label(pc + Vector2(0, 64), "H", font)
	_draw_shared_pair(pc + Vector2(-52, 0), true)
	_draw_shared_pair(pc + Vector2(52, 0), true)
	_draw_shared_pair(pc + Vector2(0, -32), false)
	_draw_shared_pair(pc + Vector2(0, 32), false)

func _draw_covalent_sio2(cx: float, cy: float, font: Font) -> void:
	var psi := Vector2(cx, cy)
	var po1 := Vector2(cx - 135, cy)
	var po2 := Vector2(cx + 135, cy)
	_draw_atom_label(po1, "O", font)
	_draw_atom_label(psi, "Si", font)
	_draw_atom_label(po2, "O", font)
	_draw_shared_pair(Vector2(cx - 68, cy - 8), true)
	_draw_shared_pair(Vector2(cx - 68, cy + 8), true)
	_draw_shared_pair(Vector2(cx + 68, cy - 8), true)
	_draw_shared_pair(Vector2(cx + 68, cy + 8), true)
	_draw_lone_pair(po1 + Vector2(-34, -10), true)
	_draw_lone_pair(po1 + Vector2(-34, 10), true)
	_draw_lone_pair(po2 + Vector2(34, -10), true)
	_draw_lone_pair(po2 + Vector2(34, 10), true)
	_lewis_canvas.draw_string(font, Vector2(cx - 170, cy + 64), "Double covalent bonds (O = Si = O)", HORIZONTAL_ALIGNMENT_CENTER, 340, 14, CreamUI.ACCENT)

func _draw_atom_label(pos: Vector2, sym: String, font: Font) -> void:
	_lewis_canvas.draw_circle(pos, 22.0, CreamUI.BG_LIGHT)
	_lewis_canvas.draw_arc(pos, 22.0, 0.0, TAU, 24, CreamUI.BORDER_DARK, 2.0)
	_lewis_canvas.draw_string(font, pos + Vector2(-18, 7), sym, HORIZONTAL_ALIGNMENT_CENTER, 36, 20, CreamUI.TEXT)

func _draw_atom_with_dots(pos: Vector2, sym: String, dots: int, font: Font, dot_color: Color) -> void:
	_draw_atom_label(pos, sym, font)
	var offsets := [
		Vector2(-5, -28), Vector2(5, -28),
		Vector2(28, -5), Vector2(28, 5),
		Vector2(-5, 28), Vector2(5, 28),
		Vector2(-28, -5), Vector2(-28, 5),
	]
	for i in mini(dots, offsets.size()):
		_lewis_canvas.draw_circle(pos + offsets[i], 3.5, dot_color)

func _draw_bracket_ion(pos: Vector2, sym: String, charge: String, dots: int, font: Font) -> void:
	_draw_atom_with_dots(pos, sym, dots, font, CreamUI.ACCENT)
	var bx := 38.0
	var by := 34.0
	_lewis_canvas.draw_line(pos + Vector2(-bx, -by), pos + Vector2(-bx, by), CreamUI.TEXT, 2.0)
	_lewis_canvas.draw_line(pos + Vector2(-bx, -by), pos + Vector2(-bx + 8, -by), CreamUI.TEXT, 2.0)
	_lewis_canvas.draw_line(pos + Vector2(-bx, by), pos + Vector2(-bx + 8, by), CreamUI.TEXT, 2.0)
	_lewis_canvas.draw_line(pos + Vector2(bx, -by), pos + Vector2(bx, by), CreamUI.TEXT, 2.0)
	_lewis_canvas.draw_line(pos + Vector2(bx, -by), pos + Vector2(bx - 8, -by), CreamUI.TEXT, 2.0)
	_lewis_canvas.draw_line(pos + Vector2(bx, by), pos + Vector2(bx - 8, by), CreamUI.TEXT, 2.0)
	_lewis_canvas.draw_string(font, pos + Vector2(bx + 4, -by + 10), charge, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, CreamUI.ALERT)

func _draw_shared_pair(pos: Vector2, vertical: bool) -> void:
	if vertical:
		_lewis_canvas.draw_circle(pos + Vector2(0, -5), 4.0, CreamUI.ACCENT)
		_lewis_canvas.draw_circle(pos + Vector2(0, 5), 4.0, CreamUI.ACCENT)
	else:
		_lewis_canvas.draw_circle(pos + Vector2(-5, 0), 4.0, CreamUI.ACCENT)
		_lewis_canvas.draw_circle(pos + Vector2(5, 0), 4.0, CreamUI.ACCENT)

func _draw_lone_pair(pos: Vector2, vertical: bool) -> void:
	if vertical:
		_lewis_canvas.draw_circle(pos + Vector2(0, -5), 3.5, CreamUI.TEXT)
		_lewis_canvas.draw_circle(pos + Vector2(0, 5), 3.5, CreamUI.TEXT)
	else:
		_lewis_canvas.draw_circle(pos + Vector2(-5, 0), 3.5, CreamUI.TEXT)
		_lewis_canvas.draw_circle(pos + Vector2(5, 0), 3.5, CreamUI.TEXT)

func _draw_transfer_arrow(from: Vector2, to: Vector2) -> void:
	_lewis_canvas.draw_line(from, to, CreamUI.ACCENT, 2.5)
	var dir := (to - from).normalized()
	var perp := Vector2(-dir.y, dir.x)
	_lewis_canvas.draw_line(to, to - dir * 10.0 + perp * 5.0, CreamUI.ACCENT, 2.5)
	_lewis_canvas.draw_line(to, to - dir * 10.0 - perp * 5.0, CreamUI.ACCENT, 2.5)

func _build_products_quiz_tab() -> void:
	var prod_card := CreamUI.card(12, 10, CreamUI.BG)
	_body.add_child(prod_card)
	var prod_col := CreamUI.vbox(6)
	prod_card.add_child(prod_col)
	prod_col.add_child(CreamUI.label("Everyday-Life Product Compounds", 16, CreamUI.ACCENT, false))

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	prod_col.add_child(grid)
	for item in EVERYDAY_PRODUCTS:
		var cell := CreamUI.card(8, 6, CreamUI.BG_LIGHT)
		cell.custom_minimum_size = Vector2(304, 0)
		var lbl := CreamUI.label("%s (%s)\n%s - %s" % [String(item["formula"]), String(item["bond"]), String(item["name"]), String(item["product"])], 14, CreamUI.TEXT, true)
		cell.add_child(lbl)
		grid.add_child(cell)

	var quiz_card := CreamUI.card(14, 12, CreamUI.BG)
	_body.add_child(quiz_card)
	var quiz_col := CreamUI.vbox(6)
	quiz_card.add_child(quiz_col)

	var question: Dictionary = QUESTIONS[_step]
	var q_label := CreamUI.label("Fire Hazard Check (%d/%d): %s" % [_step + 1, QUESTIONS.size(), String(question["prompt"])], 18, CreamUI.TEXT, true)
	q_label.custom_minimum_size = Vector2(930, 0)
	quiz_col.add_child(q_label)

	var options: Array = question["options"]
	for i in options.size():
		var button := CreamUI.button(String(options[i]), 17, 0)
		button.custom_minimum_size = Vector2(930, 0)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.disabled = _quiz_done
		button.pressed.connect(_choose.bind(i))
		quiz_col.add_child(button)
		_option_buttons.append(button)

	_status = CreamUI.label("All three checks complete. Close the report." if _quiz_done else "Select the correct compound.", 16, CreamUI.ACCENT if _quiz_done else CreamUI.TEXT_SOFT, true)
	_status.custom_minimum_size = Vector2(930, 0)
	quiz_col.add_child(_status)
	_next_button.visible = false

func _choose(index: int) -> void:
	if _quiz_done:
		return
	var question: Dictionary = QUESTIONS[_step]
	if index != int(question["correct"]):
		_status.text = "Not that one. Read the household clue again and try another answer."
		_status.add_theme_color_override("font_color", CreamUI.ALERT)
		print("CH3 CHEM WRONG step=%d" % _step)
		return
	print("CH3 CHEM RIGHT step=%d" % _step)
	_status.text = String(question["why"])
	_status.add_theme_color_override("font_color", CreamUI.ACCENT)
	for button in _option_buttons:
		button.disabled = true
	if _step >= QUESTIONS.size() - 1:
		_quiz_done = true
		_next_button.visible = false
		_close_button.disabled = false
		_status.text += "\nAll three checks are complete. Close the report."
	else:
		_next_button.visible = true

func _advance() -> void:
	if _step >= QUESTIONS.size() - 1:
		return
	_step += 1
	_render_tab()

func _autoplay() -> void:
	await get_tree().process_frame
	_set_tab(1)
	_select_sim(0)
	_select_sim(3)
	await get_tree().process_frame
	_set_tab(2)
	await get_tree().process_frame
	for i in QUESTIONS.size():
		var question: Dictionary = QUESTIONS[_step]
		_choose(int(question["correct"]))
		await get_tree().process_frame
		if _step < QUESTIONS.size() - 1:
			_advance()
			await get_tree().process_frame
	_test_close(1)
