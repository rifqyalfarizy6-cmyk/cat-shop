extends Node2D

const CustomerScene = preload("res://scenes/customer.tscn")
const OrderFactory = preload("res://scripts/order_factory.gd")

const CUSTOMER_SPAWN := Vector2(276, 80)
const CUSTOMER_SPOT := Vector2(188, 72)
const CUSTOMER_TINTS: Array[Color] = [
	Color(1, 1, 1, 1),
	Color(1, 0.88, 0.9, 1),
	Color(0.86, 0.92, 1, 1),
	Color(0.9, 1, 0.88, 1),
	Color(1, 0.96, 0.82, 1),
]

@onready var _cat = $Cat
@onready var _interaction_area: Area2D = $InteractionArea
@onready var _customer_root: Node2D = $Customers

var _hud
var _panel
var _rng := RandomNumberGenerator.new()
var _customer: Node2D = null
var _order: Dictionary = {}
var _player_near: bool = false
var _waiting: bool = false
var _served: bool = false


func _ready() -> void:
	_rng.randomize()
	_hud = get_tree().get_first_node_in_group("hud")
	_panel = get_tree().get_first_node_in_group("transaction_panel")
	_panel.transaction_completed.connect(_on_transaction_completed)
	_interaction_area.body_entered.connect(_on_interaction_body_entered)
	_interaction_area.body_exited.connect(_on_interaction_body_exited)
	_update_prompt.call_deferred()
	_spawn_customer.call_deferred()


func _spawn_customer() -> void:
	if _customer != null:
		return
	_order = OrderFactory.create(_rng)
	_customer = CustomerScene.instantiate()
	_customer_root.add_child(_customer)
	_customer.position = CUSTOMER_SPAWN
	_customer.setup(
		_order,
		CUSTOMER_TINTS[_rng.randi_range(0, CUSTOMER_TINTS.size() - 1)],
		CUSTOMER_SPOT
	)
	_customer.arrived.connect(_on_customer_arrived)
	_customer.left.connect(_on_customer_left)
	_waiting = false
	_served = false
	_update_prompt()


func _update_prompt() -> void:
	_hud.set_prompt_visible(_player_near and _waiting and not _served and not _panel.is_open())


func _on_customer_arrived() -> void:
	_waiting = true
	_update_prompt()


func _on_customer_left() -> void:
	_customer = null
	_waiting = false
	_served = false
	_update_prompt()
	await get_tree().create_timer(0.5).timeout
	if is_inside_tree():
		_spawn_customer()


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
	if _player_near and _waiting and not _served and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_start_transaction()


func _start_transaction() -> void:
	_served = true
	_hud.set_prompt_visible(false)
	_cat.set_frozen(true)
	_panel.open(_order)


func _on_transaction_completed(amount: int) -> void:
	_hud.add_coins(amount)
	_cat.set_frozen(false)
	if _customer != null:
		_customer.leave()
	_update_prompt()
