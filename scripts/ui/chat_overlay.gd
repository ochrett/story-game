class_name ChatOverlay
extends CanvasLayer

## The cream group-chat card. The Chapter 2 director feeds it posts line by
## line, then asks it for a screenshot, which is the moment the player turns
## a bullying message into evidence.

signal finished(result: int)

const PANEL_WIDTH := 720.0

var _root: Control
var _card: PanelContainer
var _scroll: ScrollContainer
var _feed: VBoxContainer
var _title: Label
var _subtitle: Label
var _counter: Label
var _prompt: Label
var _capture: EvidenceCapture
var _busy := false
var _captured := false
var _closed := false

func _ready() -> void:
	layer = 24
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false
	get_viewport().size_changed.connect(_layout)

func _build() -> void:
	_root = Control.new()
	_root.name = "Root"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	var dim := CreamUI.backdrop(Color(0.10, 0.08, 0.06, 0.18))
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)
	_card = CreamUI.card(18, 22)
	_card.custom_minimum_size = Vector2(PANEL_WIDTH, 0)
	_root.add_child(_card)
	var column := CreamUI.vbox(8)
	_card.add_child(column)
	var head := CreamUI.hbox(12)
	column.add_child(head)
	head.add_child(CreamUI.icon("icon_phone.png", 44))
	var titles := CreamUI.vbox(2)
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(titles)
	_title = CreamUI.label("Class X-4 Study Group", 24, CreamUI.TEXT)
	titles.add_child(_title)
	_subtitle = CreamUI.label("28 members", 17, CreamUI.TEXT_SOFT)
	titles.add_child(_subtitle)
	_counter = CreamUI.label("", 17, CreamUI.TEXT_SOFT)
	_counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	head.add_child(_counter)
	column.add_child(CreamUI.spacer(4))
	_scroll = ScrollContainer.new()
	_scroll.custom_minimum_size = Vector2(PANEL_WIDTH - 36.0, 360.0)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(_scroll)
	_feed = CreamUI.vbox(8)
	_feed.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_feed)
	_prompt = CreamUI.label("", 20, CreamUI.ACCENT)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.visible = false
	column.add_child(_prompt)
	_capture = EvidenceCapture.new()
	_capture.name = "Evidence"
	_root.add_child(_capture)
	_layout()

func _layout() -> void:
	var view := get_viewport().get_visible_rect().size
	if _card == null:
		return
	_card.position = Vector2(view.x - PANEL_WIDTH - 46.0, 54.0)

func open(group_name: String, caption := "") -> void:
	_title.text = group_name
	_subtitle.text = caption if caption != "" else "28 members"
	visible = true
	_layout()

func add_post(author: String, text: String, icon_name := "icon_phone.png") -> void:
	var row := CreamUI.hbox(10)
	row.add_child(CreamUI.icon(icon_name, 34))
	var column := CreamUI.vbox(2)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(CreamUI.label(author, 19, CreamUI.TEXT))
	var body := CreamUI.label(text, 19, CreamUI.TEXT_SOFT, true)
	body.custom_minimum_size = Vector2(PANEL_WIDTH - 130.0, 0)
	column.add_child(body)
	row.add_child(column)
	_feed.add_child(row)
	await get_tree().process_frame
	var bar := _scroll.get_v_scroll_bar()
	if bar:
		_scroll.scroll_vertical = int(bar.max_value)

func set_shared(count: int) -> void:
	_counter.text = "Shared to %d peers" % count

func run_feed(group_name: String, posts: Array, caption := "", shared_from := 12, shared_to := 28, step := 0.55) -> void:
	open(group_name, caption)
	set_shared(shared_from)
	await get_tree().process_frame
	var total := posts.size()
	for i in total:
		var post: Array = posts[i]
		var icon_name := String(post[2]) if post.size() > 2 else "icon_phone.png"
		add_post(String(post[0]), String(post[1]), icon_name)
		AudioManager.play_sfx("sfx_notification.wav", -9.0)
		var span := float(shared_to - shared_from)
		set_shared(shared_from + int(round(span * float(i + 1) / float(maxi(total, 1)))))
		if not GameState.test_mode:
			await get_tree().create_timer(step).timeout
	await get_tree().process_frame

func await_evidence(prompt_text: String) -> bool:
	_prompt.text = prompt_text
	_prompt.visible = true
	_captured = false
	_busy = true
	if GameState.test_mode:
		await get_tree().create_timer(0.6).timeout
		_capture_now()
	while _busy:
		await get_tree().process_frame
	_prompt.visible = false
	return _captured

func _capture_now() -> void:
	if not _busy:
		return
	_busy = false
	_captured = true
	_capture.capture()
	print("CHAT EVIDENCE SAVED")

func _unhandled_input(event: InputEvent) -> void:
	if not _busy:
		return
	var hit := event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT:
			hit = true
	if hit:
		_capture_now()
		get_viewport().set_input_as_handled()

func close(result := 0) -> void:
	if _closed:
		return
	_closed = true
	visible = false
	finished.emit(result)
	queue_free()


