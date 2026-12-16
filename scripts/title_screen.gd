extends CanvasLayer

signal start_pressed
signal ui_action

@onready var _button: Button = $Root/Center/Panel/Content/StartButton
@onready var _guide_button: Button = $Root/Center/Panel/Content/GuideButton
@onready var _quit_button: Button = $Root/Center/Panel/Content/QuitButton
@onready var _guide_back_button: Button = $Root/GuideCenter/GuidePanel/GuideContent/GuideBackButton
@onready var _guide_dim: ColorRect = $Root/GuideDim
@onready var _guide_center: CenterContainer = $Root/GuideCenter
@onready var _menu_center: CenterContainer = $Root/Center
@onready var _menu_dim: ColorRect = $Root/Dim
@onready var _menu_shade: ColorRect = $Root/MenuShade
@onready var _exit_confirm: Control = $Root/ExitConfirm
@onready var _exit_yes_button: Button = $Root/ExitConfirm/ExitCenter/ExitPanel/ExitContent/ExitActions/YesButton
@onready var _exit_no_button: Button = $Root/ExitConfirm/ExitCenter/ExitPanel/ExitContent/ExitActions/NoButton
@onready var _video: VideoStreamPlayer = $Root/BackgroundVideo
@onready var _record_label: Label = $Root/Center/Panel/Content/Record

var _open: bool = false
var _exit_from_gameplay: bool = false


func _ready() -> void:
	_button.pressed.connect(_start)
	_guide_button.pressed.connect(_show_guide)
	_quit_button.pressed.connect(_show_exit_confirm)
	_guide_back_button.pressed.connect(_hide_guide)
	_exit_yes_button.pressed.connect(_confirm_exit)
	_exit_no_button.pressed.connect(_cancel_exit)
	_exit_yes_button.focus_neighbor_right = _exit_yes_button.get_path_to(_exit_no_button)
	_exit_no_button.focus_neighbor_left = _exit_no_button.get_path_to(_exit_yes_button)
	open()


func open() -> void:
	_open = true
	visible = true
	_guide_dim.visible = false
	_guide_center.visible = false
	_exit_confirm.visible = false
	_video.visible = true
	_menu_center.visible = true
	_menu_dim.visible = true
	_menu_shade.visible = true
	_exit_from_gameplay = false
	_video.stream_position = 0.0
	_video.play()
	_button.grab_focus()


func close() -> void:
	_open = false
	visible = false
	_video.stop()


func set_record_text(text: String) -> void:
	_record_label.text = text


func _show_guide() -> void:
	if not _open:
		return
	ui_action.emit()
	_guide_dim.visible = true
	_guide_center.visible = true
	_guide_back_button.grab_focus()


func _hide_guide() -> void:
	ui_action.emit()
	_guide_dim.visible = false
	_guide_center.visible = false
	_guide_button.grab_focus()


func show_exit_confirm(from_gameplay: bool = false) -> void:
	if not _open and not from_gameplay:
		return
	ui_action.emit()
	_exit_from_gameplay = from_gameplay
	if from_gameplay:
		_open = true
		visible = true
		_video.stop()
		_video.visible = false
		_menu_center.visible = false
		_menu_dim.visible = false
		_menu_shade.visible = false
		_guide_dim.visible = false
		_guide_center.visible = false
	_exit_confirm.visible = true
	_exit_no_button.grab_focus()


func _show_exit_confirm() -> void:
	show_exit_confirm()


func _cancel_exit() -> void:
	ui_action.emit()
	_exit_confirm.visible = false
	if _exit_from_gameplay:
		_guide_dim.visible = false
		_exit_from_gameplay = false
		_open = false
		visible = false
		return
	_quit_button.grab_focus()


func _confirm_exit() -> void:
	if _open and _exit_confirm.visible:
		get_tree().quit()


func _start() -> void:
	if not _open:
		return
	if _exit_confirm.visible or _guide_center.visible:
		return
	_open = false
	visible = false
	_video.stop()
	ui_action.emit()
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
	if _exit_confirm.visible:
		if event is InputEventKey and event.pressed and not event.echo:
			match event.physical_keycode:
				KEY_ESCAPE, KEY_N:
					get_viewport().set_input_as_handled()
					_cancel_exit()
				KEY_Y:
					get_viewport().set_input_as_handled()
					_confirm_exit()
		return
	if _guide_center.visible:
		if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_hide_guide()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		show_exit_confirm()
		return
	if event.is_action_pressed("interact") or _is_confirm(event):
		get_viewport().set_input_as_handled()
		_start()
