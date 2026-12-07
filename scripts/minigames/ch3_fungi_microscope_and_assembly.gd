class_name Ch3FungiAssembly
extends MinigameBase

## Three linked steps at the recycling centre: microscope comparison, mould
## treatment plus bioleaching time-lapse on the wall clock, then the rebuilt
## case assembly on the workbench.

var _step := 0
var _fungi_answer := -1
var _treatment_answer := -1
var _assembly_index := 0
var _assembly_done := false
var _status: Label
var _clock: Node3D
var _case: Node3D
var _sections: Array = []
var _assembly_buttons: Array = []
var _material_pickers: Array = []
var _materials_status: Label
var _close_button: Button

const PARTS := [
	["Copper wire coil", 0],
	["Silicon chip", 1],
	["Swollen battery cell", 2],
	["ABS outer casing", 3],
]
const MATERIALS := ["Copper (Cu)", "Silicon (Si)", "Lithium (Li)", "Polymer (ABS)"]

const ASSEMBLY := ["CaseBottom", "PCB", "Ports", "CaseTop"]

func _init() -> void:
	card_anchor = "center"
	shade_alpha = 0.24

func attach_rig(clock: Node3D, case_node: Node3D) -> void:
	_clock = clock
	_case = case_node

func _build() -> void:
	closable = false
	header("Damp boards and dead machines", "Compare the two slides, treat the mould, let the culture work, then build the case back up.")
	_sections.append(_build_microscope())
	_sections.append(_build_treatment())
	_sections.append(_build_materials())
	_sections.append(_build_assembly())
	_status = CreamUI.label("", 20, CreamUI.TEXT, true)
	_status.custom_minimum_size = Vector2(860, 0)
	content.add_child(_status)
	_close_button = add_button("Close report", func() -> void: close(1), true)
	_close_button.disabled = true
	_shapes()

func _shapes() -> void:
	for i in range(_sections.size()):
		(_sections[i] as Control).visible = i == 0

func _build_microscope() -> VBoxContainer:
	var box := CreamUI.vbox(8)
	content.add_child(box)
	var slides := CreamUI.hbox(12)
	box.add_child(slides)
	slides.add_child(_slide("Slide 1 - Rhizopus", "Fuzzy grey-white hyphae with dark pinhead sporangia. It grows on damp boards and its acids eat into copper tracks."))
	slides.add_child(_slide("Slide 2 - Aspergillus niger", "Yellow-green colony. It secretes organic acids that dissolve metals out of crushed boards - the basis of bioleaching."))
	box.add_child(CreamUI.label("Which fungus can be used to recover copper and gold?", 19, CreamUI.TEXT))
	var options := ["Rhizopus", "Aspergillus niger", "Neither; both only damage boards"]
	for i in range(options.size()):
		var button := CreamUI.button(String(options[i]), 19, 300)
		button.pressed.connect(_answer_fungi.bind(i))
		box.add_child(button)
	return box

func _slide(title: String, body: String) -> PanelContainer:
	var card := CreamUI.card(14, 18)
	var column := CreamUI.vbox(6)
	card.add_child(column)
	column.add_child(CreamUI.label(title, 19, CreamUI.ACCENT))
	var text := CreamUI.label(body, 17, CreamUI.TEXT, true)
	text.custom_minimum_size = Vector2(380, 90)
	column.add_child(text)
	return card

func _build_treatment() -> VBoxContainer:
	var box := CreamUI.vbox(8)
	content.add_child(box)
	box.add_child(CreamUI.label("Choose the treatment that neutralises the mould on the damp boards.", 19, CreamUI.TEXT))
	var options := [
		"Wash the board with an ethanol fungicidal solution, then dry it completely",
		"Spray it with water and stack it with the other boards",
		"Seal it in a box and leave the mould to finish the job",
	]
	for i in range(options.size()):
		var button := CreamUI.button(String(options[i]), 18, 760)
		button.pressed.connect(_answer_treatment.bind(i))
		box.add_child(button)
	box.add_child(CreamUI.label("Then drip the Aspergillus niger culture onto the crushed PCB.", 18, CreamUI.TEXT_SOFT))
	var drip := CreamUI.button("Drip culture", 20, 240)
	drip.pressed.connect(_drip_culture)
	box.add_child(drip)
	return box

func _build_materials() -> VBoxContainer:
	var box := CreamUI.vbox(8)
	content.add_child(box)
	box.add_child(CreamUI.label("Workbench: name the key material of each recovered part before it goes back into the case.", 19, CreamUI.TEXT))
	for row in PARTS:
		var line := CreamUI.hbox(12)
		box.add_child(line)
		var name_label := CreamUI.label(String(row[0]), 18, CreamUI.TEXT_SOFT)
		name_label.custom_minimum_size = Vector2(240, 0)
		line.add_child(name_label)
		var picker := CreamUI.option_button(280)
		for option in MATERIALS:
			picker.add_item(String(option))
		picker.select(0)
		line.add_child(picker)
		_material_pickers.append(picker)
	var verify := CreamUI.button("Verify materials", 20, 240)
	verify.pressed.connect(_verify_materials)
	box.add_child(verify)
	_materials_status = CreamUI.label("", 18, CreamUI.TEXT_SOFT)
	box.add_child(_materials_status)
	return box

func _verify_materials() -> void:
	var correct := 0
	for i in range(_material_pickers.size()):
		var picker := _material_pickers[i] as OptionButton
		var want := int(PARTS[i][1])
		if picker.selected == want:
			correct += 1
		else:
			print("CH3 MATERIAL WRONG %s" % String(PARTS[i][0]))
	if correct == PARTS.size():
		print("CH3 MATERIALS 4 Copper Si Li Polymer")
		_materials_status.text = "All four materials confirmed. The parts can go back into the case."
		_advance(4)
	else:
		_materials_status.text = "%d of %d materials confirmed. Check the silicon chip and the battery cell." % [correct, PARTS.size()]

func _build_assembly() -> VBoxContainer:
	var box := CreamUI.vbox(8)
	content.add_child(box)
	box.add_child(CreamUI.label("Workbench assembly: click the four parts in the order the case closes.", 19, CreamUI.TEXT))
	var row := CreamUI.hbox(10)
	box.add_child(row)
	for part in ASSEMBLY:
		var button := CreamUI.button(String(part), 18, 190)
		button.pressed.connect(_assemble.bind(String(part)))
		row.add_child(button)
		_assembly_buttons.append(button)
	return box

func _answer_fungi(index: int) -> void:
	_fungi_answer = index
	if index == 1:
		print("CH3 FUNGI CORRECT 1")
		_status.add_theme_color_override("font_color", CreamUI.ACCENT)
		_status.text = "Correct. Aspergillus niger produces organic acids that leach copper and gold from crushed boards."
		_advance(1)
	else:
		print("CH3 FUNGI WRONG %d" % index)
		_status.add_theme_color_override("font_color", CreamUI.ALERT)
		_status.text = "Not that one. Slide 2 is the yellow-green colony that dissolves metals. Choose Aspergillus niger."

func _answer_treatment(index: int) -> void:
	_treatment_answer = index
	if index == 0:
		print("CH3 TREATMENT CORRECT 1")
		_advance(2)
	else:
		print("CH3 TREATMENT WRONG %d" % index)
		_status.text = "Water feeds the mould and stacking spreads it. Try again."

func _drip_culture() -> void:
	if _treatment_answer != 0:
		_status.text = "Treat the mould first."
		return
	print("CH3 CLOCK ADVANCE 6h")
	if _clock != null:
		var hour := _clock.find_child("HandHour", true, false)
		var minute := _clock.find_child("HandMinute", true, false)
		if hour is Node3D:
			(hour as Node3D).rotation.z -= deg_to_rad(180.0)
		if minute is Node3D:
			(minute as Node3D).rotation.z -= deg_to_rad(2160.0)
	_status.text = "Six hours later: the culture has dissolved the corrosion. Gold and copper contacts are clean."
	print("CH3 BIOLEACH copper=1 gold=1")
	_advance(3)

func _assemble(part: String) -> void:
	if _assembly_done:
		return
	if _assembly_index >= ASSEMBLY.size():
		return
	if part == String(ASSEMBLY[_assembly_index]):
		_assembly_index += 1
		print("CH3 ASSEMBLY STEP %d %s" % [_assembly_index, part])
		if part == "CaseBottom" and _case != null:
			var bottom := _case.find_child("CaseBottom", true, false)
			if bottom is Node3D:
				(bottom as Node3D).visible = true
		if _assembly_index >= ASSEMBLY.size():
			_assembly_done = true
			print("CH3 ASSEMBLY 4")
			_status.text = "The case closes cleanly. It is a working computer again."
			_advance(5)
	else:
		_assembly_index = 0
		_status.text = "That order does not close the case. Start from the bottom shell."
		print("CH3 ASSEMBLY RESET %s" % part)

func _advance(step: int) -> void:
	_step = step
	if _sections.size() >= 4:
		(_sections[0] as Control).visible = step < 1
		(_sections[1] as Control).visible = step >= 1 and step < 2
		(_sections[2] as Control).visible = step >= 2 and step < 3
		(_sections[3] as Control).visible = step >= 3
	if step >= 5:
		_status.text = "Case rebuilt and the metals recovered. Ready for Pak Joko."
		if _close_button:
			_close_button.disabled = false

func _autoplay() -> void:
	await get_tree().process_frame
	_answer_fungi(1)
	_answer_treatment(0)
	_drip_culture()
	for i in range(_material_pickers.size()):
		(_material_pickers[i] as OptionButton).select(int(PARTS[i][1]))
	_verify_materials()
	for part in ASSEMBLY:
		_assemble(String(part))
	await get_tree().process_frame
	_test_close(1 if _assembly_done else 0)

