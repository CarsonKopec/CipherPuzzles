extends Control

const PUZZLES := [
	{
		"title": "TRANSMISSION 1 / 5",
		"instruction": "DECODE THE SYMBOLS",
		"clue": "▲  ◆  ●  ■",
		"key": "▲=S    ◆=T    ●=A    ■=R",
		"answer": "STAR",
		"pool": ["S", "T", "A", "R", "B", "M"],
	},
	{
		"title": "TRANSMISSION 2 / 5",
		"instruction": "READ IT BACKWARD",
		"clue": "N  O  O  M",
		"key": "FLIP THE LETTERS",
		"answer": "MOON",
		"pool": ["M", "O", "N", "E", "P", "R"],
	},
	{
		"title": "TRANSMISSION 3 / 5",
		"instruction": "MATCH THE GLYPHS",
		"clue": "△  ◇  ○  □  ▽",
		"key": "△=A    ◇=L    ○=I    □=E    ▽=N",
		"answer": "ALIEN",
		"pool": ["A", "L", "I", "E", "N", "O", "R"],
	},
	{
		"title": "TRANSMISSION 4 / 5",
		"instruction": "NUMBERS = LETTERS  (A=1)",
		"clue": "18 - 15 - 2 - 15 - 20",
		"key": "R=18   O=15   B=2   T=20",
		"answer": "ROBOT",
		"pool": ["R", "O", "B", "T", "A", "E", "S"],
	},
	{
		"title": "TRANSMISSION 5 / 5",
		"instruction": "SHIFT EACH LETTER BACK BY 3",
		"clue": "F  R  P  H  W",
		"key": "F→C   R→O   P→M   H→E   W→T",
		"answer": "COMET",
		"pool": ["C", "O", "M", "E", "T", "S", "P"],
	},
]

const BG_COLOR := Color(0.05, 0.05, 0.07)
const TEXT_COLOR := Color(1.0, 0.7, 0.2)
const WIN_COLOR := Color(1.0, 0.3, 0.7)
const DIM_COLOR := Color(0.6, 0.45, 0.15)

var puzzle_index := 0
var current_input: Array[String] = []
var slot_labels: Array[Label] = []
var letter_buttons: Array[Button] = []
var status_label: Label
var advance_button: Button
var root: VBoxContainer
var solved := false


func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = BG_COLOR
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 40)
	margin.add_theme_constant_override("margin_right", 40)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	root = VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 0)
	margin.add_child(root)

	_show_puzzle(0)


func _show_puzzle(idx: int) -> void:
	puzzle_index = idx
	current_input.clear()
	slot_labels.clear()
	letter_buttons.clear()
	solved = false
	for c in root.get_children():
		c.queue_free()

	var p: Dictionary = PUZZLES[idx]

	root.add_child(_expanding_label(p["title"], 40, DIM_COLOR, 1.0))
	root.add_child(_expanding_label(p["instruction"], 52, TEXT_COLOR, 1.0))
	root.add_child(_expanding_label(p["clue"], 96, TEXT_COLOR, 2.0))
	root.add_child(_expanding_label(p["key"], 36, DIM_COLOR, 1.0))
	root.add_child(_make_slot_row(String(p["answer"]).length()))
	root.add_child(_make_letter_row(p["pool"]))
	root.add_child(_expanding_centered(_make_clear_button(), 1.0))

	status_label = _expanding_label("", 52, WIN_COLOR, 1.0)
	root.add_child(status_label)

	advance_button = _make_advance_button()
	advance_button.visible = false
	root.add_child(_expanding_centered(advance_button, 1.0))


func _expanding_label(text: String, size: int, color: Color, stretch: float) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_font_size_override("font_size", size)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lbl.size_flags_stretch_ratio = stretch
	return lbl


func _make_slot_row(count: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.size_flags_stretch_ratio = 2.0
	row.add_theme_constant_override("separation", 20)
	for i in count:
		var slot := Label.new()
		slot.text = "_"
		slot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		slot.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		slot.add_theme_color_override("font_color", TEXT_COLOR)
		slot.add_theme_font_size_override("font_size", 96)
		slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slot.size_flags_vertical = Control.SIZE_EXPAND_FILL
		row.add_child(slot)
		slot_labels.append(slot)
	return row


func _make_letter_row(pool_data: Array) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.size_flags_stretch_ratio = 2.0
	row.add_theme_constant_override("separation", 16)
	var pool: Array = pool_data.duplicate()
	pool.shuffle()
	for letter in pool:
		var btn := Button.new()
		btn.text = String(letter)
		btn.add_theme_font_size_override("font_size", 56)
		btn.add_theme_color_override("font_color", TEXT_COLOR)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
		btn.pressed.connect(_on_letter_pressed.bind(String(letter)))
		row.add_child(btn)
		letter_buttons.append(btn)
	return row


func _make_clear_button() -> Button:
	var btn := Button.new()
	btn.text = "< CLEAR"
	btn.custom_minimum_size = Vector2(280, 0)
	btn.add_theme_font_size_override("font_size", 36)
	btn.add_theme_color_override("font_color", TEXT_COLOR)
	btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	btn.pressed.connect(_on_clear_pressed)
	return btn


func _make_advance_button() -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(400, 0)
	btn.add_theme_font_size_override("font_size", 40)
	btn.add_theme_color_override("font_color", WIN_COLOR)
	btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if puzzle_index < PUZZLES.size() - 1:
		btn.text = "NEXT TRANSMISSION >"
	else:
		btn.text = "> RESTART <"
	btn.pressed.connect(_on_advance_pressed)
	return btn


func _expanding_centered(child: Control, stretch: float) -> HBoxContainer:
	var wrap := HBoxContainer.new()
	wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	wrap.size_flags_stretch_ratio = stretch
	wrap.add_child(child)
	return wrap


func _on_letter_pressed(letter: String) -> void:
	if solved:
		return
	var answer: String = PUZZLES[puzzle_index]["answer"]
	if current_input.size() >= answer.length():
		return
	current_input.append(letter)
	status_label.text = ""
	_refresh_slots()
	if current_input.size() == answer.length():
		_check_answer()


func _on_clear_pressed() -> void:
	if solved or current_input.is_empty():
		return
	current_input.pop_back()
	status_label.text = ""
	_refresh_slots()


func _on_advance_pressed() -> void:
	var next_idx := (puzzle_index + 1) % PUZZLES.size()
	_show_puzzle(next_idx)


func _refresh_slots() -> void:
	for i in slot_labels.size():
		slot_labels[i].text = current_input[i] if i < current_input.size() else "_"


func _check_answer() -> void:
	var answer: String = PUZZLES[puzzle_index]["answer"]
	var guess := "".join(PackedStringArray(current_input))
	if guess == answer:
		solved = true
		if puzzle_index == PUZZLES.size() - 1:
			status_label.text = "ALL TRANSMISSIONS DECODED"
		else:
			status_label.text = "DECODED"
		for btn in letter_buttons:
			btn.disabled = true
		advance_button.visible = true
	else:
		status_label.text = "TRY AGAIN"
		await get_tree().create_timer(0.6).timeout
		if not solved:
			current_input.clear()
			_refresh_slots()
