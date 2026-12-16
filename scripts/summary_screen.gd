extends CanvasLayer

signal play_again

@onready var _coins_value: Label = $Root/Center/Panel/Content/Stats/StatsBox/CoinsRow/CoinsValue
@onready var _customers_value: Label = $Root/Center/Panel/Content/Stats/StatsBox/CustomersRow/CustomersValue
@onready var _button: Button = $Root/Center/Panel/Content/AgainButton

var _open: bool = false


func _ready() -> void:
	_button.pressed.connect(_on_play_again)
	close()


func open(coins: int, customers: int) -> void:
	_open = true
	visible = true
	_coins_value.text = str(coins)
	_customers_value.text = str(customers)


func close() -> void:
	_open = false
	visible = false


func _on_play_again() -> void:
	if not _open:
		return
	_open = false
	play_again.emit()


func _is_confirm(event: InputEvent) -> bool:
	return (
		event is InputEventKey
		and event.pressed
		and not event.echo
		and event.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]
	)


func _unhandled_input(event: InputEvent) -> void:
	if not _open:
		return
	if event.is_action_pressed("interact") or _is_confirm(event):
		get_viewport().set_input_as_handled()
		_on_play_again()
