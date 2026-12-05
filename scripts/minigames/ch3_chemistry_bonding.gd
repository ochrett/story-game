class_name Ch3ChemistryBonding
extends MinigameBase

## Newspaper and mini guidebook on the study desk: three camera modes, a
## flippable element booklet and a compound builder that needs three
## hazardous fire compounds before the report can be submitted.

const ELEMENTS := {
	"Li": {"z": 3, "config": "2, 1", "valence": 1, "group": "1", "period": "2", "note": "Soft metal, loses one electron easily. The anode in a lithium cell."},
	"F": {"z": 9, "config": "2, 7", "valence": 7, "group": "17", "period": "2", "note": "Most reactive non-metal. Pulls one electron from almost anything."},
	"O": {"z": 8, "config": "2, 6", "valence": 6, "group": "16", "period": "2", "note": "Gains two electrons, or shares two. Every fire here wants oxygen."},
	"C": {"z": 6, "config": "2, 4", "valence": 4, "group": "14", "period": "2", "note": "Forms four bonds, which is why carbon is in every fuel and every board."},
	"H": {"z": 1, "config": "1", "valence": 1, "group": "1", "period": "1", "note": "One electron, one bond. Half of every fuel molecule."},
	"Si": {"z": 14, "config": "2, 8, 4", "valence": 4, "group": "14", "period": "3", "note": "Metalloid backbone of every chip and most glass."},
	"Na": {"z": 11, "config": "2, 8, 1", "valence": 1, "group": "1", "period": "3", "note": "Gives away its outer electron. The other half of table salt."},
	"Cl": {"z": 17, "config": "2, 8, 7", "valence": 7, "group": "17", "period": "3", "note": "Reacts with most metals, and with the organics in old capacitors."},
}

const COMPOUNDS := {
	"Li|O": {"formula": "Li2O", "bond": "ionic", "hazard": true, "name": "Lithium oxide", "note": "Corrosive white powder left when a lithium cell vents. Reacts with water and heat."},
	"F|Li": {"formula": "LiF", "bond": "ionic", "hazard": true, "name": "Lithium fluoride", "note": "Electrolyte salt from a damaged cell. Toxic fumes once it reaches a fire."},
	"C|H": {"formula": "CH4", "bond": "covalent", "hazard": true, "name": "Methane", "note": "The fuel that turns a small spark into a moving fire front."},
	"O|Si": {"formula": "SiO2", "bond": "covalent", "hazard": true, "name": "Silicon dioxide", "note": "Silica dust from crushed glass and boards. Fine dust carries fire and scars lungs."},
	"H|O": {"formula": "H2O", "bond": "covalent", "hazard": false, "name": "Water", "note": "Stable. It corrodes boards, but it does not burn."},
	"Cl|Na": {"formula": "NaCl", "bond": "ionic", "hazard": false, "name": "Sodium chloride", "note": "Table salt. Harmless in a household bin."},
	"C|O": {"formula": "CO2", "bond": "covalent", "hazard": false, "name": "Carbon dioxide", "note": "Already burnt carbon. A product of the fire, not a cause."},
}

const ORDER := ["Li", "F", "O", "C", "H", "Si", "Na", "Cl"]
const GALLERY := ["SiO2 - microchips and glass", "Li2CO3 - lithium battery electrolyte", "H2O - water", "NaCl - table salt"]

var _mode := 0
var _spread := 0
var _built: Array = []
var _done := false
var _pick_a: OptionButton
var _pick_b: OptionButton
var _status: Label
var _badge: Label
var _progress: Label
var _lewis: LewisView
var _booklet_text: Label
var _panels: Array = []
var _mode_buttons: Array = []
var _submit: Button

class LewisView extends Control:
	var formula := ""
	var bond := ""
	var left_symbol := ""
	var right_symbol := ""
	var shared := 2

	func _draw() -> void:
		var font := ThemeDB.fallback_font
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.6), true)
		draw_rect(Rect2(Vector2.ZERO, size), CreamUI.BORDER, false, 1.5)
		draw_string(font, Vector2(10, 22), "Lewis structure", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, CreamUI.TEXT_SOFT)
		if formula == "":
			return
		draw_string(font, Vector2(10, 50), formula, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, CreamUI.TEXT)
		var mid := Vector2(size.x * 0.5, 74)
		draw_string(font, Vector2(20, 80), left_symbol, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, CreamUI.TEXT)
		draw_string(font, Vector2(size.x - 56, 80), right_symbol, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, CreamUI.TEXT)
		for i in range(shared):
			var x := mid.x - 14.0 + float(i) * 10.0
			draw_circle(Vector2(x, mid.y), 3.4, CreamUI.ACCENT)
		var arrow_from := Vector2(20 + float(left_symbol.length()) * 11.0, 74)
		if bond == "ionic":
			draw_line(arrow_from, Vector2(size.x - 64, 74), CreamUI.TEXT, 2.0)
			draw_colored_polygon(PackedVector2Array([Vector2(size.x - 64, 74), Vector2(size.x - 72, 69), Vector2(size.x - 72, 79)]), CreamUI.TEXT)
		else:
			draw_line(arrow_from, Vector2(size.x - 64, 74), CreamUI.TEXT_SOFT, 1.5)
		draw_string(font, Vector2(10, 96), "shared electron pairs" if bond == "covalent" else "electron transfer", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, CreamUI.TEXT_SOFT)

func _init() -> void:
	card_anchor = "center"
	shade_alpha = 0.24

func _build() -> void:
	content.add_theme_constant_override("separation", 8)
	header("Household chemistry", "Build three hazardous compounds from the elements at the ridge fire. Use the guidebook, the newspaper and the Lewis view.")
	var modes := CreamUI.hbox(10)
	content.add_child(modes)
	for index in range(3):
		var names := ["1  Overview", "2  Guidebook", "3  Newspaper"]
		var button := CreamUI.button(names[index], 20, 210)
		button.pressed.connect(_set_mode.bind(index))
		modes.add_child(button)
		_mode_buttons.append(button)
	var overview := CreamUI.hbox(12)
	_panels.append(overview)
	content.add_child(overview)
	overview.add_child(_card_text("NEWSPAPER", "E-WASTE FIRE SPREADS THROUGH REGENCY FOREST\n\nThe ridge fire started from damaged electronic waste. Researchers ask households to identify the hazardous compounds and submit findings at the Post Office."))
	overview.add_child(_card_text("MINI SCIENCE GUIDEBOOK", "Eight elements, two per spread. Check the valence electrons before you build anything; the number of electrons an atom wants decides the formula."))
	var booklet := CreamUI.hbox(12)
	_panels.append(booklet)
	content.add_child(booklet)
	_booklet_text = CreamUI.label("", 18, CreamUI.TEXT, true)
	_booklet_text.custom_minimum_size = Vector2(560, 110)
	var booklet_card := CreamUI.card(18, 20)
	booklet_card.add_child(_booklet_text)
	booklet.add_child(booklet_card)
	var nav := CreamUI.vbox(8)
	booklet.add_child(nav)
	var prev := CreamUI.button("Previous spread", 18, 200)
	prev.pressed.connect(_flip.bind(-1))
	nav.add_child(prev)
	var next := CreamUI.button("Next spread", 18, 200)
	next.pressed.connect(_flip.bind(1))
	nav.add_child(next)
	nav.add_child(CreamUI.label("Everyday compounds: " + ", ".join(GALLERY), 16, CreamUI.TEXT_SOFT, true))
	var paper := CreamUI.vbox(8)
	_panels.append(paper)
	content.add_child(paper)
	paper.add_child(_card_text("THE RIDGE FIRE", "Headline: E-WASTE FIRE SPREADS THROUGH REGENCY FOREST\n\nDetected at the site: Li, F, O, C, H, Si. Damaged cells and burnt fuel are the suspected sources."))
	paper.add_child(CreamUI.label("Read this, then build the compounds at your desk.", 18, CreamUI.TEXT_SOFT))
	var builder := CreamUI.hbox(12)
	content.add_child(builder)
	_pick_a = CreamUI.option_button(150)
	_pick_b = CreamUI.option_button(150)
	for symbol in ORDER:
		_pick_a.add_item(symbol)
		_pick_b.add_item(symbol)
	_pick_b.select(1)
	builder.add_child(_pick_a)
	builder.add_child(_pick_b)
	var build_button := CreamUI.button("Build compound", 20, 220)
	build_button.pressed.connect(_build_compound)
	builder.add_child(build_button)
	_lewis = LewisView.new()
	_lewis.custom_minimum_size = Vector2(320, 96)
	builder.add_child(_lewis)
	_progress = CreamUI.label("Hazardous compounds: 0 / 3", 20, CreamUI.TEXT)
	content.add_child(_progress)
	_status = CreamUI.label("", 19, CreamUI.TEXT_SOFT, true)
	content.add_child(_status)
	_badge = CreamUI.label("", 20, CreamUI.ACCENT)
	content.add_child(_badge)
	_submit = add_button("Submit report", func() -> void: close(1), true)
	_submit.disabled = true
	add_continue("Close")
	_set_mode(0)

func _card_text(title: String, body: String) -> PanelContainer:
	var card := CreamUI.card(16, 18)
	var column := CreamUI.vbox(6)
	card.add_child(column)
	column.add_child(CreamUI.label(title, 18, CreamUI.ACCENT))
	var text := CreamUI.label(body, 18, CreamUI.TEXT, true)
	text.custom_minimum_size = Vector2(420, 94)
	column.add_child(text)
	return card

func _set_mode(index: int) -> void:
	_mode = clampi(index, 0, 2)
	for i in range(_panels.size()):
		(_panels[i] as Control).visible = i == _mode
	for i in range(_mode_buttons.size()):
		var button := _mode_buttons[i] as Button
		button.add_theme_stylebox_override("normal", CreamUI.style(CreamUI.ACCENT if i == _mode else CreamUI.BG_LIGHT, CreamUI.ACCENT if i == _mode else CreamUI.BORDER, 16, 14))
	_refresh_booklet()
	print("CH3 CHEM MODE %d" % _mode)

func _flip(step: int) -> void:
	_spread = clampi(_spread + step, 0, 3)
	AudioManager.play_sfx("sfx_page.wav")
	_refresh_booklet()
	print("CH3 CHEM SPREAD %d" % _spread)

func _refresh_booklet() -> void:
	if _booklet_text == null:
		return
	var lines: Array = ["Spread %d of 4" % (_spread + 1)]
	for i in range(2):
		var index := _spread * 2 + i
		if index >= ORDER.size():
			break
		var symbol: String = ORDER[index]
		var data: Dictionary = ELEMENTS[symbol]
		lines.append("%s  Z=%d | electron configuration %s | valence %d | group %s period %s" % [symbol, int(data["z"]), String(data["config"]), int(data["valence"]), String(data["group"]), String(data["period"])])
		lines.append("   " + String(data["note"]))
	_booklet_text.text = "\n".join(lines)

func _build_compound() -> void:
	var a := _pick_a.get_item_text(_pick_a.selected)
	var b := _pick_b.get_item_text(_pick_b.selected)
	if a == b:
		_status.text = "Pick two different elements."
		return
	var pair := [a, b]
	pair.sort()
	var key := "%s|%s" % [String(pair[0]), String(pair[1])]
	if not COMPOUNDS.has(key):
		_status.text = "%s and %s do not form a compound in this guide." % [a, b]
		_badge.text = ""
		return
	var data: Dictionary = COMPOUNDS[key]
	var formula := String(data["formula"])
	_lewis.formula = formula
	_lewis.bond = String(data["bond"])
	_lewis.left_symbol = a
	_lewis.right_symbol = b
	_lewis.shared = 2 if String(data["bond"]) == "covalent" else 1
	_lewis.queue_redraw()
	_status.text = "%s - %s. %s" % [formula, String(data["name"]), String(data["note"])]
	if bool(data["hazard"]):
		if not _built.has(formula):
			_built.append(formula)
			print("CH3 CHEM CORRECT %s" % formula)
		_badge.text = "Correct - Hazardous Fire Trigger!"
	else:
		print("CH3 CHEM WRONG %s" % formula)
		_badge.text = "Wrong Target - Stable/non-fire compound! Check reactive battery and fuel elements."
	_progress.text = "Hazardous compounds: %d / 3" % _built.size()
	if _built.size() >= 3 and not _done:
		_done = true
		_submit.disabled = false
		_progress.text = "Hazardous compounds: 3 / 3 - report ready"
		print("CH3 CHEM REPORT 3")

func _autoplay() -> void:
	await get_tree().process_frame
	for index in range(3):
		_set_mode(index)
		await get_tree().process_frame
	_flip(1)
	var builds := [["Li", "O"], ["Li", "F"], ["C", "H"]]
	for pair in builds:
		_pick_a.select(ORDER.find(String(pair[0])))
		_pick_b.select(ORDER.find(String(pair[1])))
		_build_compound()
		await get_tree().process_frame
	close(1)

