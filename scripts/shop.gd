extends Node2D

@onready var _cat = $Cat
@onready var _interaction_area: Area2D = $InteractionArea

var _hud
var _panel
var _player_near: bool = false


func _ready() -> void:
	_hud = get_tree().get_first_node_in_group("hud")
	_panel = get_tree().get_first_node_in_group("transaction_panel")
	_panel.transaction_completed.connect(_on_transaction_completed)
	_interaction_area.body_entered.connect(_on_interaction_body_entered)
	_interaction_area.body_exited.connect(_on_interaction_body_exited)
	call_deferred("_update_prompt")


func _update_prompt() -> void:
	_hud.set_prompt_visible(_player_near and not _panel.is_open())


func _on_interaction_body_entered(body: Node2D) -> void:
	if body == _cat:
		_player_near = true
		_update_prompt()


func _on_interaction_body_exited(body: Node2D) -> void:
	if body == _cat:
		_player_near = false
		_update_prompt()


func _unhandled_input(event: InputEvent) -> void:
	if _panel.is_open():
		return
	if _player_near and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_start_transaction()


func _start_transaction() -> void:
	_hud.set_prompt_visible(false)
	_cat.set_frozen(true)
	_panel.open()


func _on_transaction_completed(amount: int) -> void:
	_hud.add_coins(amount)
	_cat.set_frozen(false)
	_update_prompt()
