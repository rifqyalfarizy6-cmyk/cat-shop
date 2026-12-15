extends CanvasLayer

signal transaction_completed(amount: int)

const ITEMS: Array[Dictionary] = [
	{"name": "ikan", "unit": "ekor"},
	{"name": "susu", "unit": "botol"},
	{"name": "roti", "unit": "buah"},
	{"name": "apel", "unit": "buah"},
]

const COLOR_MUTED := Color(0.627451, 0.67451, 0.772549, 1)
const COLOR_WRONG := Color(1, 0.85098, 0.619608, 1)
const COLOR_OK := Color(0.721569, 1, 0.780392, 1)

@onready var _order_rows: VBoxContainer = $Root/Center/Panel/Content/Receipt/ReceiptBox/OrderRows
@onready var _total_name: Label = $Root/Center/Panel/Content/Receipt/ReceiptBox/TotalRow/TotalName
@onready var _total_value: Label = $Root/Center/Panel/Content/Receipt/ReceiptBox/TotalRow/TotalValue
@onready var _feedback_box: PanelContainer = $Root/Center/Panel/Content/FeedbackBox
@onready var _feedback_label: Label = $Root/Center/Panel/Content/FeedbackBox/FeedbackLabel
@onready var _answer_buttons: Array[Button] = [
	$Root/Center/Panel/Content/AnswerRow/Answer1,
	$Root/Center/Panel/Content/AnswerRow/Answer2,
	$Root/Center/Panel/Content/AnswerRow/Answer3,
]

var _rng := RandomNumberGenerator.new()
var _open: bool = false
var _solved: bool = false
var _attempts: int = 0
var _correct_index: int = 0
var _options: Array[int] = []
var _answer: int = 0
var _reward: int = 0
var _total_label: String = "Total"
var _rows: Array[Dictionary] = []
var _hint: String = ""
var _steps: String = ""
var _distractors: Array[int] = []


func _ready() -> void:
	_rng.randomize()
	for i in _answer_buttons.size():
		_answer_buttons[i].pressed.connect(_on_answer_pressed.bind(i))


func is_open() -> bool:
	return _open


func open() -> void:
	_open = true
	_solved = false
	_attempts = 0
	visible = true
	_build_question()


func close() -> void:
	_open = false
	visible = false


func _build_question() -> void:
	_attempts = 0
	_solved = false
	for button in _answer_buttons:
		button.disabled = false
	_set_feedback("Pilih jawaban yang benar.", COLOR_MUTED, Color(0.0627451, 0.0862745, 0.141176, 1), Color(0.14902, 0.188235, 0.290196, 1))

	match _rng.randi_range(0, 2):
		0:
			_build_multiplication()
		1:
			_build_addition()
		_:
			_build_change()

	_build_options()
	_show_receipt()
	for i in _answer_buttons.size():
		_answer_buttons[i].text = "%d  %d koin" % [i + 1, _options[i]]


func _build_multiplication() -> void:
	var item: Dictionary = ITEMS[_rng.randi_range(0, ITEMS.size() - 1)]
	var quantity := _rng.randi_range(2, 5)
	var price := _rng.randi_range(2, 6)
	_answer = quantity * price
	_reward = _answer
	_total_label = "Total"
	_rows = [
		{"label": String(item.name).capitalize(), "value": "%d %s" % [quantity, item.unit]},
		{"label": "Harga per %s" % String(item.unit), "value": "%d koin" % price},
	]
	_hint = "Kalikan jumlah barang dengan harga satuannya."
	var parts: Array[String] = []
	for i in quantity:
		parts.append(str(price))
	_steps = "%d × %d = %s = %d koin" % [
		quantity, price, " + ".join(PackedStringArray(parts)), _answer
	]
	_distractors = [quantity + price, _answer + quantity, _answer - 1, _answer + 1]


func _build_addition() -> void:
	var first_index := _rng.randi_range(0, ITEMS.size() - 1)
	var second_index := (first_index + _rng.randi_range(1, ITEMS.size() - 1)) % ITEMS.size()
	var first: Dictionary = ITEMS[first_index]
	var second: Dictionary = ITEMS[second_index]
	var first_price := _rng.randi_range(2, 9)
	var second_price := _rng.randi_range(2, 9)
	_answer = first_price + second_price
	_reward = _answer
	_total_label = "Total"
	_rows = [
		{"label": String(first.name).capitalize(), "value": "%d koin" % first_price},
		{"label": String(second.name).capitalize(), "value": "%d koin" % second_price},
	]
	_hint = "Jumlahkan kedua harga barang."
	_steps = "%d + %d = %d koin" % [first_price, second_price, _answer]
	_distractors = [
		first_price - second_price if first_price >= second_price else second_price - first_price,
		_answer + 1, _answer - 1, _answer + 10,
	]


func _build_change() -> void:
	var total := _rng.randi_range(8, 18)
	var paid_options := [20, 25, 50]
	var paid: int = paid_options[_rng.randi_range(0, paid_options.size() - 1)]
	while paid == total * 2:
		paid += 5
	_answer = paid - total
	_reward = total
	_total_label = "Kembalian"
	_rows = [
		{"label": "Total belanja", "value": "%d koin" % total},
		{"label": "Uang dibayar", "value": "%d koin" % paid},
	]
	_hint = "Kembalian = uang dibayar − total belanja."
	_steps = "%d − %d = %d koin" % [paid, total, _answer]
	_distractors = [total, paid, _answer + 1, _answer - 1]


func _show_receipt() -> void:
	for child in _order_rows.get_children():
		_order_rows.remove_child(child)
		child.queue_free()
	for row in _rows:
		_order_rows.add_child(_make_row(String(row["label"]), String(row["value"])))
	_total_name.text = _total_label
	_total_value.text = "? koin"


func _make_row(name_text: String, value_text: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)

	var name_label := Label.new()
	name_label.text = name_text
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.theme_type_variation = &"Muted"

	var value_label := Label.new()
	value_label.text = value_text
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	row.add_child(name_label)
	row.add_child(value_label)
	return row


func _build_options() -> void:
	var wrong: Array[int] = []
	for candidate in _distractors:
		if candidate != _answer and candidate > 0 and not wrong.has(candidate):
			wrong.append(candidate)

	var offset := 1
	while wrong.size() < 2 and offset <= 30:
		var candidate := _answer + offset
		if candidate != _answer and not wrong.has(candidate):
			wrong.append(candidate)
		offset += 1

	_options = [_answer, wrong[0], wrong[1]]
	_options.shuffle()
	_correct_index = _options.find(_answer)


func _on_answer_pressed(index: int) -> void:
	if not _open or _solved:
		return

	_attempts += 1
	if index == _correct_index:
		_resolve()
	else:
		_show_wrong_feedback()


func _show_wrong_feedback() -> void:
	if _attempts <= 1:
		_set_feedback(
			"Belum tepat. %s" % _hint,
			COLOR_WRONG,
			Color(0.203922, 0.137255, 0.0784314, 1),
			Color(0.788235, 0.541176, 0.227451, 1)
		)
	else:
		_set_feedback(
			"Belum tepat. %s" % _steps,
			COLOR_WRONG,
			Color(0.203922, 0.137255, 0.0784314, 1),
			Color(0.788235, 0.541176, 0.227451, 1)
		)


func _resolve() -> void:
	_solved = true
	for button in _answer_buttons:
		button.disabled = true
	_total_value.text = "%d koin" % _answer
	_set_feedback(
		"Benar! +%d koin" % _reward,
		COLOR_OK,
		Color(0.0784314, 0.188235, 0.121569, 1),
		Color(0.372549, 0.74902, 0.478431, 1)
	)
	await get_tree().create_timer(0.9).timeout
	if not is_inside_tree():
		return
	close()
	transaction_completed.emit(_reward)


func _set_feedback(text: String, text_color: Color, bg_color: Color, border_color: Color) -> void:
	_feedback_label.text = text
	_feedback_label.add_theme_color_override("font_color", text_color)
	var style := StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = border_color
	style.set_border_width_all(1)
	style.set_content_margin_all(4)
	_feedback_box.add_theme_stylebox_override("panel", style)


func _unhandled_input(event: InputEvent) -> void:
	if not _open or _solved:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_1:
				get_viewport().set_input_as_handled()
				_on_answer_pressed(0)
			KEY_2:
				get_viewport().set_input_as_handled()
				_on_answer_pressed(1)
			KEY_3:
				get_viewport().set_input_as_handled()
				_on_answer_pressed(2)
