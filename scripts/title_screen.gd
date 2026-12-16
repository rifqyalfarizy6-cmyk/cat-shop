extends CanvasLayer

signal start_pressed

@onready var _button: Button = $Root/Center/Panel/Content/StartButton

var _open: bool = false


func _ready() -> void:
	_button.pressed.connect(_start)
	open()


func open() -> void:
	_open = true
	visible = true


func close() -> void:
	_open = false
	visible = false


func _start() -> void:
	if not _open:
		return
	_open = false
	visible = false
	start_pressed.emit()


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
		_start()
