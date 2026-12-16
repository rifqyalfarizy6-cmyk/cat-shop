extends CanvasLayer

signal transaction_completed(amount: int, attempts: int)
signal answer_wrong(attempts: int)
signal transaction_failed
signal help_requested

const OrderFactory = preload("res://scripts/order_factory.gd")

# Light "shop counter" palette: cream paper, dark ink, green and orange accents.
const COLOR_INK := Color(0.227451, 0.180392, 0.156863, 1)
const COLOR_MUTED := Color(0.486275, 0.415686, 0.360784, 1)
const COLOR_WRONG := Color(0.603922, 0.290196, 0.0705882, 1)
const COLOR_OK := Color(0.184314, 0.478431, 0.227451, 1)
const BG_NEUTRAL := Color(0.94902, 0.909804, 0.843137, 1)
const BORDER_NEUTRAL := Color(0.788235, 0.717647, 0.611765, 1)
const BG_WRONG := Color(0.992157, 0.921569, 0.827451, 1)
const BORDER_WRONG := Color(0.878431, 0.545098, 0.176471, 1)
const BG_OK := Color(0.890196, 0.956863, 0.862745, 1)
const BORDER_OK := Color(0.419608, 0.72549, 0.309804, 1)

@onready var _order_rows: VBoxContainer = $Root/Center/Panel/Content/Receipt/ReceiptBox/OrderRows
@onready var _total_name: Label = $Root/Center/Panel/Content/Receipt/ReceiptBox/TotalRow/TotalName
@onready var _total_value: Label = $Root/Center/Panel/Content/Receipt/ReceiptBox/TotalRow/TotalValue
@onready var _feedback_box: PanelContainer = $Root/Center/Panel/Content/FeedbackBox
@onready var _feedback_label: Label = $Root/Center/Panel/Content/FeedbackBox/FeedbackLabel
@onready var _help_button: Button = $Root/Center/Panel/Content/BottomRow/HelpButton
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
var _rows: Array = []
var _hint: String = ""
var _steps: String = ""
var _distractors: Array = []
var _bonus: int = 0
var _help_cost: int = 5
var _help_used: bool = false


func _ready() -> void:
	_rng.randomize()
	for i in _answer_buttons.size():
		_answer_buttons[i].pressed.connect(_on_answer_pressed.bind(i))
	_help_button.pressed.connect(_request_help)


func is_open() -> bool:
	return _open


func is_solved() -> bool:
	return _solved


func is_help_used() -> bool:
	return _help_used


func open(order: Dictionary = {}, bonus: int = 0, help_cost: int = 5) -> void:
	_open = true
	_attempts = 0
	_help_cost = help_cost
	visible = true
	_build_question(order, bonus)


func close() -> void:
	_open = false
	visible = false


func _build_question(order: Dictionary, bonus: int = 0) -> void:
	_attempts = 0
	_solved = false
	_help_used = false
	_bonus = maxi(bonus, 0)
	_help_button.disabled = false
	_help_button.text = "Bantuan -%d" % _help_cost
	for button in _answer_buttons:
		button.disabled = false
	_set_feedback("Pilih jawaban yang benar.", COLOR_MUTED, BG_NEUTRAL, BORDER_NEUTRAL)

	_apply_order(order if not order.is_empty() else OrderFactory.create(_rng))
	_build_options()
	_show_receipt()
	for i in _answer_buttons.size():
		_answer_buttons[i].text = "%d koin" % _options[i]


func set_bonus(value: int) -> void:
	if not _open or _solved:
		return
	_bonus = maxi(value, 0)


func apply_help() -> bool:
	# Called by the shop after the coin cost is checked. Removes one wrong
	# answer and locks the help button for the rest of the transaction.
	if not _open or _solved or _help_used:
		return false
	var candidates: Array[int] = []
	for i in _answer_buttons.size():
		if i != _correct_index and not _answer_buttons[i].disabled:
			candidates.append(i)
	if candidates.is_empty():
		return false
	var pick: int = candidates[_rng.randi_range(0, candidates.size() - 1)]
	_answer_buttons[pick].disabled = true
	_help_used = true
	_help_button.disabled = true
	_set_feedback("Satu jawaban salah disingkirkan.", COLOR_MUTED, BG_NEUTRAL, BORDER_NEUTRAL)
	return true


func show_notice(text: String) -> void:
	if not _open or _solved:
		return
	_set_feedback(text, COLOR_WRONG, BG_WRONG, BORDER_WRONG)


func _request_help() -> void:
	if not _open or _solved or _help_used:
		return
	help_requested.emit()


func _apply_order(order: Dictionary) -> void:
	_answer = int(order["answer"])
	_reward = int(order["reward"])
	_total_label = String(order["total_label"])
	_rows = Array(order["rows"])
	_hint = String(order["hint"])
	_steps = String(order["steps"])
	_distractors = Array(order["distractors"])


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
	name_label.add_theme_color_override("font_color", COLOR_MUTED)

	var value_label := Label.new()
	value_label.text = value_text
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.add_theme_color_override("font_color", COLOR_INK)

	row.add_child(name_label)
	row.add_child(value_label)
	return row


func _build_options() -> void:
	var wrong: Array[int] = []
	for candidate in _distractors:
		if candidate != _answer and candidate > 0 and not wrong.has(candidate):
			wrong.append(candidate)

	var candidate_offset := 1
	while wrong.size() < 2 and candidate_offset <= 30:
		var candidate := _answer + candidate_offset
		if candidate != _answer and not wrong.has(candidate):
			wrong.append(candidate)
		candidate_offset += 1

	_options = [_answer, wrong[0], wrong[1]]
	_options.shuffle()
	_correct_index = _options.find(_answer)


func _on_answer_pressed(index: int) -> void:
	if not _open or _solved:
		return
	if index < 0 or index >= _answer_buttons.size() or _answer_buttons[index].disabled:
		return

	_attempts += 1
	if index == _correct_index:
		_resolve()
	else:
		_show_wrong_feedback()
		answer_wrong.emit(_attempts)


func _show_wrong_feedback() -> void:
	if _attempts <= 1:
		_set_feedback(
			"Belum tepat. %s" % _hint,
			COLOR_WRONG,
			BG_WRONG,
			BORDER_WRONG
		)
	else:
		_set_feedback(
			"Belum tepat. %s" % _steps,
			COLOR_WRONG,
			BG_WRONG,
			BORDER_WRONG
		)


func _resolve() -> void:
	_solved = true
	for button in _answer_buttons:
		button.disabled = true
	_help_button.disabled = true
	_total_value.text = "%d koin" % _answer
	var total_reward := _reward + _bonus
	if _bonus > 0:
		_set_feedback(
			"Benar! +%d koin (kombo +%d)" % [total_reward, _bonus],
			COLOR_OK,
			BG_OK,
			BORDER_OK
		)
	else:
		_set_feedback(
			"Benar! +%d koin" % total_reward,
			COLOR_OK,
			BG_OK,
			BORDER_OK
		)
	await get_tree().create_timer(0.9).timeout
	if not is_inside_tree():
		return
	close()
	transaction_completed.emit(total_reward, _attempts)


func fail() -> void:
	# Called by the shop when the last heart is lost. Shows the worked steps
	# for a moment so the player still sees the explanation.
	if not _open or _solved:
		return
	_solved = true
	for button in _answer_buttons:
		button.disabled = true
	_help_button.disabled = true
	_total_value.text = "Habis"
	_set_feedback(
		"Kesempatan habis. %s" % _steps,
		COLOR_WRONG,
		BG_WRONG,
		BORDER_WRONG
	)
	await get_tree().create_timer(1.4).timeout
	if not is_inside_tree():
		return
	close()
	transaction_failed.emit()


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
			KEY_H:
				get_viewport().set_input_as_handled()
				_request_help()
