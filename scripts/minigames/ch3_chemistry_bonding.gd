class_name Ch3ChemistryBonding
extends MinigameBase

## A deliberately simple three-question check. The previous compound builder
## required too many clicks and combined element booklets, formulas and bond
## types at once. The chemistry is still the same, but the player now reads a
## short household scenario and picks one clear answer.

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

var _step := 0
var _status: Label
var _next_button: Button
var _close_button: Button
var _option_buttons: Array = []

func _init() -> void:
	card_anchor = "center"
	shade_alpha = 0.30

func _build() -> void:
	closable = false
	header("Household Chemistry", "Three quick checks. Pick one answer, read the feedback, then continue.")
	_close_button = add_button("Close report", func() -> void: close(1), true)
	_close_button.disabled = true
	_next_button = add_button("Next question", _advance, true)
	_next_button.visible = false
	_show_question()

func _clear_content() -> void:
	for child in content.get_children():
		content.remove_child(child)
		child.queue_free()
	_option_buttons.clear()

func _show_question() -> void:
	_clear_content()
	var question: Dictionary = QUESTIONS[_step]
	var label := CreamUI.label(String(question["prompt"]), 22, CreamUI.TEXT, true)
	label.custom_minimum_size = Vector2(860, 0)
	content.add_child(label)
	var options: Array = question["options"]
	for i in options.size():
		var button := CreamUI.button(String(options[i]), 20, 0)
		button.custom_minimum_size = Vector2(860, 0)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_choose.bind(i))
		content.add_child(button)
		_option_buttons.append(button)
	_status = CreamUI.label("Question %d of %d." % [_step + 1, QUESTIONS.size()], 19, CreamUI.TEXT_SOFT, true)
	_status.custom_minimum_size = Vector2(860, 0)
	content.add_child(_status)
	_next_button.visible = false

func _choose(index: int) -> void:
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
		_next_button.visible = false
		_close_button.disabled = false
		_status.text += "\nAll three checks are complete. Close the report."
	else:
		_next_button.visible = true

func _advance() -> void:
	if _step >= QUESTIONS.size() - 1:
		return
	_step += 1
	_show_question()

func _autoplay() -> void:
	await get_tree().process_frame
	for i in QUESTIONS.size():
		var question: Dictionary = QUESTIONS[_step]
		_choose(int(question["correct"]))
		await get_tree().process_frame
		if _step < QUESTIONS.size() - 1:
			_advance()
			await get_tree().process_frame
	_test_close(1)
