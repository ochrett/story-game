extends CanvasLayer

const MINIMAP := preload("res://scripts/ui/minimap.gd")

## The cream HUD: chapter pill, objective tracker with compass, backpack chips,
## the interaction prompt and toast messages. Everything is built in code so the
## palette stays in one place (CreamUI).

var player: CharacterBody3D
var dialogue_open := false

var _root: Control
var _chapter_pill: PanelContainer
var _chapter_label: Label
var _objective_card: PanelContainer
var _objective_title: Label
var _objective_step: Label
var _objective_arrow: Label
var _bag_row: HBoxContainer
var _prompt_pill: PanelContainer
var _prompt_label: Label
var _minimap: Control
var _toast_card: PanelContainer
var _toast_label: Label
var _toast_timer := 0.0
var _prompt_timer := 0.0
var _tick := 0.0

func _ready() -> void:
	name = "GameHUD"
	layer = 5
	add_to_group("ui")
	_build()
	QuestManager.objective_changed.connect(_refresh_objective)
	GameState.inventory_changed.connect(_refresh_bag)
	GameState.beat_changed.connect(func(_c: int, _b: String) -> void: _refresh_chapter())
	_refresh_chapter()
	_refresh_objective()
	_refresh_bag()

func setup(new_player: CharacterBody3D) -> void:
	player = new_player
	if _minimap != null and is_instance_valid(_minimap):
		_minimap.set("player", new_player)

func _build() -> void:
	_root = Control.new()
	_root.name = "HudRoot"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	# Chapter pill, top left.
	_chapter_pill = PanelContainer.new()
	_chapter_pill.add_theme_stylebox_override("panel", CreamUI.style(CreamUI.BG_DIM, CreamUI.BORDER, 18, 16));
	_chapter_pill.position = Vector2(26, 24)
	_chapter_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_chapter_pill)
	_chapter_label = CreamUI.label("", 21, CreamUI.NAVY)
	_chapter_pill.add_child(_chapter_label)

	# Objective tracker under it.
	_objective_card = PanelContainer.new()
	_objective_card.add_theme_stylebox_override("panel", CreamUI.style(Color(1.0, 0.99, 0.95, 0.94), CreamUI.BORDER, 20, 18));
	_objective_card.position = Vector2(26, 82)
	_objective_card.custom_minimum_size = Vector2(392, 0)
	_objective_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_objective_card)
	var obj_col := CreamUI.vbox(4)
	_objective_card.add_child(obj_col)
	_objective_title = CreamUI.label("", 20, CreamUI.ACCENT)
	obj_col.add_child(_objective_title)
	_objective_step = CreamUI.label("", 22, CreamUI.TEXT, true)
	_objective_step.custom_minimum_size = Vector2(350, 0)
	obj_col.add_child(_objective_step)
	var compass_row := CreamUI.hbox(8)
	obj_col.add_child(compass_row)
	_objective_arrow = CreamUI.label("", 26, CreamUI.NAVY)
	compass_row.add_child(_objective_arrow)
	_objective_card.visible = false

	# Backpack, top right.
	var bag_holder := PanelContainer.new()
	bag_holder.add_theme_stylebox_override("panel", CreamUI.style(CreamUI.BG_DIM, CreamUI.BORDER, 18, 12));
	bag_holder.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	bag_holder.position = Vector2(-260, 24)
	bag_holder.custom_minimum_size = Vector2(234, 0)
	bag_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(bag_holder)
	_bag_row = CreamUI.hbox(6)
	bag_holder.add_child(_bag_row)

	# Interaction prompt, bottom centre.
	_prompt_pill = PanelContainer.new()
	_prompt_pill.add_theme_stylebox_override("panel", CreamUI.style(Color(1.0, 0.99, 0.95, 0.94), CreamUI.BORDER_DARK, 18, 18));
	_prompt_pill.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_prompt_pill.position = Vector2(-170, -104)
	_prompt_pill.custom_minimum_size = Vector2(340, 0)
	_prompt_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_prompt_pill)
	_prompt_label = CreamUI.label("", 23, CreamUI.TEXT)
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.custom_minimum_size = Vector2(300, 0)
	_prompt_pill.add_child(_prompt_label)
	_prompt_pill.modulate.a = 0.0

	# Toast, just above the prompt.
	_toast_card = PanelContainer.new()
	_toast_card.add_theme_stylebox_override("panel", CreamUI.style(Color(0.98, 0.96, 0.89, 0.96), CreamUI.BORDER, 16, 16));
	_toast_card.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_toast_card.position = Vector2(-230, -168)
	_toast_card.custom_minimum_size = Vector2(460, 0)
	_toast_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_toast_card)
	_toast_label = CreamUI.label("", 21, CreamUI.TEXT)
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.custom_minimum_size = Vector2(420, 0)
	_toast_card.add_child(_toast_label)
	_toast_card.modulate.a = 0.0

	# Minimap, bottom left.
	var map_holder := PanelContainer.new()
	map_holder.add_theme_stylebox_override("panel", CreamUI.style(CreamUI.BG_LIGHT, CreamUI.BORDER, 16, 8));
	map_holder.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	map_holder.position = Vector2(26, -216)
	map_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(map_holder)
	_minimap = MINIMAP.new()
	map_holder.add_child(_minimap)

	# Pause hint, bottom right.
	var hint := CreamUI.label("Esc  Pause", 18, CreamUI.TEXT_SOFT)
	hint.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	hint.position = Vector2(-150, -44)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(hint)

func _refresh_chapter() -> void:
	if GameState.chapter <= 0:
		_chapter_pill.visible = false
		return
	_chapter_pill.visible = true
	_chapter_label.text = GameState.chapter_title()

func _refresh_objective() -> void:
	var has := QuestManager.title != ""
	_objective_card.visible = has
	if not has:
		return
	_objective_title.text = QuestManager.title
	_objective_step.text = QuestManager.step
	_objective_arrow.text = ""

func _refresh_bag() -> void:
	for child in _bag_row.get_children():
		child.queue_free()
	if GameState.inventory.is_empty():
		var empty := CreamUI.label("Backpack empty", 18, CreamUI.TEXT_SOFT)
		_bag_row.add_child(empty)
		return
	for entry in GameState.inventory:
		var item: Dictionary = entry
		var chip := PanelContainer.new()
		chip.add_theme_stylebox_override("panel", CreamUI.style(CreamUI.BG_LIGHT, CreamUI.BORDER, 12, 6));
		chip.tooltip_text = String(item.get("name", ""))
		chip.mouse_filter = Control.MOUSE_FILTER_PASS
		chip.add_child(CreamUI.icon(String(item.get("icon", "icon_notebook.png")), 34))
		_bag_row.add_child(chip)

func set_prompt(text: String) -> void:
	if text == "":
		_prompt_timer = 0.0
		return
	_prompt_label.text = "[E]  " + text
	_prompt_timer = 0.25

func toast(text: String, seconds: float = 3.2) -> void:
	_toast_label.text = text
	_toast_timer = seconds
	_toast_card.modulate.a = 1.0

func _process(delta: float) -> void:
	dialogue_open = DialogueManager.is_blocking()
	if _prompt_timer > 0.0:
		_prompt_timer = maxf(0.0, _prompt_timer - delta)
	_prompt_pill.modulate.a = lerpf(_prompt_pill.modulate.a, 1.0 if _prompt_timer > 0.0 else 0.0, clampf(delta * 10.0, 0.0, 1.0))
	if _toast_timer > 0.0:
		_toast_timer = maxf(0.0, _toast_timer - delta)
		if _toast_timer <= 0.0:
			var tween := create_tween()
			tween.tween_property(_toast_card, "modulate:a", 0.0, 0.4)
	_tick += delta
	if _tick < 0.1:
		return
	_tick = 0.0
	_update_compass()

func _update_compass() -> void:
	if not QuestManager.has_waypoint:
		_objective_arrow.text = ""
		return
	if SceneFlow.current_room != "":
		_objective_arrow.text = "Indoor task"
		return
	var body := player
	if body == null or not is_instance_valid(body):
		body = get_tree().get_first_node_in_group("player") as CharacterBody3D
	if body == null:
		return
	var camera := get_viewport().get_camera_3d()
	var metres := QuestManager.distance_from(body.global_position)
	var arrow := "↑"
	if camera:
		var local := camera.global_transform.affine_inverse() * (QuestManager.waypoint + Vector3(0.0, 1.0, 0.0))
		var flat := Vector2(local.x, -local.z)
		if flat.length() > 0.05:
			var arrows := ["↑", "↗", "→", "↘", "↓", "↙", "←", "↖"]
			var idx := wrapi(int(round(atan2(flat.x, flat.y) / (PI / 4.0))), 0, 8)
			arrow = arrows[idx]
	_objective_arrow.text = "%s  %d m  (%s)" % [arrow, int(round(metres)), QuestManager.waypoint_label]
