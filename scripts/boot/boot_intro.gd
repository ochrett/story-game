extends Control

## "Ruang 10 presents": the only screen before the menu. Command line runs of
## the Phase 1 contracts skip it so the screenshot and layout gates stay
## byte-identical to the verified build.

const PASSTHROUGH := ["--layout-check", "--view=", "--shot=", "--menu-test"]

func _ready() -> void:
	CreamUI.set_cursor(false)
	var args := OS.get_cmdline_user_args()
	var engine_args := OS.get_cmdline_args()
	for arg in args:
		if String(arg).begins_with("--qa-shot="):
			_spawn_shot_probe.call_deferred()
			return
		if String(arg) == "--qa-check":
			_spawn_qa_check.call_deferred()
			return
		if String(arg) == "--full-chain":
			_spawn_full_chain.call_deferred()
			return
		if String(arg) == "--select-audit":
			_spawn_select_audit.call_deferred()
			return
		if String(arg) == "--ch3-test":
			_spawn_ch3_test.call_deferred()
			return
		if String(arg) == "--ch2-test":
			_spawn_ch2_test.call_deferred()
			return
		if String(arg).begins_with("--ch1-test"):
			_spawn_ch1_test.call_deferred()
			return
		if String(arg) == "--menu-flow" or String(arg) == "--continue-test":
			_spawn_menu_test.call_deferred()
			return
	if DisplayServer.get_name() == "headless" or engine_args.has("--quit") or engine_args.has("--headless"):
		_passthrough()
		return
	for arg in args:
		for prefix in PASSTHROUGH:
			if String(arg).begins_with(prefix):
				_passthrough()
				return
	_build()
	_run()

func _spawn_full_chain() -> void:
	var harness := load("res://scripts/tests/full_chain.gd") as Script
	if harness == null:
		push_error("boot: full chain harness missing")
		get_tree().quit(2)
		return
	var node := Node.new()
	node.name = "FullChain"
	node.set_script(harness)
	SceneFlow.add_child(node)

func _spawn_ch1_test() -> void:
	var harness := load("res://scripts/tests/ch1_playthrough.gd") as Script
	if harness == null:
		push_error("boot: chapter 1 test harness missing")
		get_tree().quit(2)
		return
	var node := Node.new()
	node.name = "Ch1Playthrough"
	node.set_script(harness)
	SceneFlow.add_child(node)

func _spawn_ch2_test() -> void:
	var harness := load("res://scripts/tests/ch2_playthrough.gd") as Script
	if harness == null:
		push_error("boot: chapter 2 test harness missing")
		get_tree().quit(2)
		return
	var node := Node.new()
	node.name = "Ch2Playthrough"
	node.set_script(harness)
	SceneFlow.add_child(node)

func _spawn_shot_probe() -> void:
	var probe := load("res://scripts/tests/shot_probe.gd") as Script
	if probe == null:
		push_error("boot: shot probe missing")
		get_tree().quit(2)
		return
	var node := Node.new()
	node.name = "ShotProbe"
	node.set_script(probe)
	SceneFlow.add_child(node)

func _spawn_qa_check() -> void:
	var harness := load("res://scripts/tests/qa_checks.gd") as Script
	if harness == null:
		push_error("boot: QA checks missing")
		get_tree().quit(2)
		return
	var node := Node.new()
	node.name = "QaChecks"
	node.set_script(harness)
	SceneFlow.add_child(node)

func _spawn_ch3_test() -> void:
	var harness := load("res://scripts/tests/ch3_playthrough.gd") as Script
	if harness == null:
		push_error("boot: chapter 3 test harness missing")
		get_tree().quit(2)
		return
	var node := Node.new()
	node.name = "Ch3Playthrough"
	node.set_script(harness)
	SceneFlow.add_child(node)

## Every beat of Chapters 1-3 through the Chapter Select path: spawn, quest
## and (for 3.6) the room the cutscene plays in.
func _spawn_select_audit() -> void:
	var harness := load("res://scripts/tests/chapter_select_audit.gd") as Script
	if harness == null:
		push_error("boot: chapter select audit missing")
		get_tree().quit(2)
		return
	var node := Node.new()
	node.name = "SelectAudit"
	node.set_script(harness)
	SceneFlow.add_child(node)

func _spawn_menu_test() -> void:
	var harness := load("res://scripts/tests/menu_playthrough.gd") as Script
	if harness == null:
		push_error("boot: menu test harness missing")
		get_tree().quit(2)
		return
	var node := Node.new()
	node.name = "MenuPlaythrough"
	node.set_script(harness)
	SceneFlow.add_child(node)
	get_tree().change_scene_to_file.call_deferred("res://scenes/boot/main_menu.tscn")

func _passthrough() -> void:
	get_tree().change_scene_to_file.call_deferred("res://scenes/main.tscn")

func _build() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var backdrop := CreamUI.backdrop(Color("#FBF4E4"))
	add_child(backdrop)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var column := CreamUI.vbox(6)
	center.add_child(column)
	var logo := _logo()
	column.add_child(logo)
	var studio := CreamUI.title("RUANG 10", 84, CreamUI.TEXT)
	studio.name = "StudioName"
	column.add_child(studio)
	var presents := CreamUI.title("presents", 30, CreamUI.TEXT_SOFT)
	presents.name = "Presents"
	column.add_child(presents)
	studio.modulate.a = 0.0
	presents.modulate.a = 0.0
	logo.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(logo, "modulate:a", 1.0, 0.9)
	tween.parallel().tween_property(studio, "modulate:a", 1.0, 0.9)
	tween.parallel().tween_property(presents, "modulate:a", 1.0, 1.3)

## The Serviam mark sits above the studio name and fades in on the same curve,
## so the card reads as one gesture instead of a stack of separate pops.
func _logo() -> TextureRect:
	var r := TextureRect.new()
	r.name = "ServiamLogo"
	r.texture = Style.texture("serviam_logo.png")
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(150, 144)
	r.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

func _run() -> void:
	await get_tree().create_timer(2.6).timeout
	await _leave()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("interact") or event.is_action_pressed("jump"):
		_leave()
		get_viewport().set_input_as_handled()

var _leaving := false

func _leave() -> void:
	if _leaving:
		return
	_leaving = true
	get_tree().change_scene_to_file("res://scenes/boot/main_menu.tscn")
