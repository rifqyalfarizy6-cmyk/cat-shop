extends Node2D

signal session_completed(coins_earned: int, customers_served: int)

const CustomerScene = preload("res://scenes/customer.tscn")
const OrderFactory = preload("res://scripts/order_factory.gd")

const CUSTOMERS_PER_SESSION := 5
const CUSTOMER_SPAWN := Vector2(256, 336)
# Directly in front of the checkout (checkout spans x 224..288, y 48..106),
# centered on it and just below its front edge so the customer stands at the till.
const CUSTOMER_SPOT := Vector2(256, 118)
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
var _session_active: bool = false
var _served_count: int = 0
var _coins_earned: int = 0


func _ready() -> void:
	_rng.randomize()
	_hud = get_tree().get_first_node_in_group("hud")
	_panel = get_tree().get_first_node_in_group("transaction_panel")
	_panel.transaction_completed.connect(_on_transaction_completed)
	_interaction_area.body_entered.connect(_on_interaction_body_entered)
	_interaction_area.body_exited.connect(_on_interaction_body_exited)
	_cat.set_frozen(true)
	_update_prompt.call_deferred()


func start_session() -> void:
	_clear_customer()
	_session_active = true
	_served_count = 0
	_coins_earned = 0
	_waiting = false
	_served = false
	_cat.set_frozen(false)
	_hud.set_progress_visible(true)
	_spawn_customer()


func _clear_customer() -> void:
	if _customer != null:
		_customer.queue_free()
		_customer = null


func _spawn_customer() -> void:
	if not _session_active or _customer != null:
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
	_hud.set_progress(mini(_served_count + 1, CUSTOMERS_PER_SESSION), CUSTOMERS_PER_SESSION)
	_update_prompt()


func _update_prompt() -> void:
	_hud.set_prompt_visible(
		_session_active and _player_near and _waiting and not _served and not _panel.is_open()
	)


func _on_customer_arrived() -> void:
	_waiting = true
	_update_prompt()


func _on_customer_left() -> void:
	_customer = null
	_waiting = false
	_served = false
	_update_prompt()
	if _served_count >= CUSTOMERS_PER_SESSION:
		_session_active = false
		_cat.set_frozen(true)
		session_completed.emit(_coins_earned, _served_count)
		return
	await get_tree().create_timer(0.5).timeout
	if is_inside_tree() and _session_active:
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
	if _panel.is_open() or not _session_active:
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
	_coins_earned += amount
	_served_count += 1
	_cat.set_frozen(false)
	if _customer != null:
		_customer.leave()
	_update_prompt()
