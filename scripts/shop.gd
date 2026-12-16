extends Node2D

signal session_completed(coins_earned: int, customers_served: int)

const CustomerScene = preload("res://scenes/customer.tscn")
const OrderFactory = preload("res://scripts/order_factory.gd")

const CUSTOMERS_PER_SESSION := 5
const CAT_START := Vector2(256, 176)
const CUSTOMER_SPAWN := Vector2(256, 336)
# Directly in front of the checkout (checkout spans x 208..304, y 55..106),
# centered on it and just below its front edge so the customer stands at the till.
const CUSTOMER_SPOT := Vector2(256, 118)
const CUSTOMER_FRAMES: Array[SpriteFrames] = [
	preload("res://assets/characters/customers/anjing/anjing_frames.tres"),
	preload("res://assets/characters/customers/kapibara/kapibara_frames.tres"),
	preload("res://assets/characters/customers/pinguin/pinguin_frames.tres"),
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
var _session_seq: int = 0


func _ready() -> void:
	_rng.randomize()
	_hud = get_tree().get_first_node_in_group("hud")
	_panel = get_tree().get_first_node_in_group("transaction_panel")
	if _hud == null and get_parent() != null:
		_hud = get_parent().get_node_or_null("HUD")
	if _panel == null and get_parent() != null:
		_panel = get_parent().get_node_or_null("TransactionPanel")
	if _hud == null or _panel == null:
		_cat.set_frozen(true)
		push_warning("Shop needs HUD and TransactionPanel siblings/groups to run a session.")
		return
	_panel.transaction_completed.connect(_on_transaction_completed)
	_interaction_area.body_entered.connect(_on_interaction_body_entered)
	_interaction_area.body_exited.connect(_on_interaction_body_exited)
	_cat.set_frozen(true)
	_update_prompt.call_deferred()


func start_session() -> void:
	if _hud == null or _panel == null:
		push_warning("Cannot start a session without HUD and TransactionPanel.")
		return
	_clear_customer()
	_session_active = true
	_session_seq += 1
	_served_count = 0
	_coins_earned = 0
	_waiting = false
	_served = false
	_reset_cat()
	_cat.set_frozen(false)
	_hud.set_progress_visible(true)
	_spawn_customer()


func _reset_cat() -> void:
	# On replay Catie must walk to the back of the counter again, so start her
	# in front of it and drop any stale prompt state from the last session.
	_player_near = false
	_cat.position = CAT_START
	_cat.reset_state()
	_update_prompt()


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
		CUSTOMER_FRAMES[_rng.randi_range(0, CUSTOMER_FRAMES.size() - 1)],
		CUSTOMER_SPOT,
		_cat
	)
	_customer.arrived.connect(_on_customer_arrived)
	_customer.left.connect(_on_customer_left)
	_waiting = false
	_served = false
	_hud.set_progress(mini(_served_count + 1, CUSTOMERS_PER_SESSION), CUSTOMERS_PER_SESSION)
	_update_prompt()


func _update_prompt() -> void:
	if _hud == null or _panel == null:
		return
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
	var seq := _session_seq
	await get_tree().create_timer(0.5).timeout
	if is_inside_tree() and _session_active and seq == _session_seq:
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
	if _panel == null or _panel.is_open() or not _session_active:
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
	if not _session_active:
		return
	_hud.add_coins(amount)
	_coins_earned += amount
	_served_count += 1
	_cat.set_frozen(false)
	if _customer != null:
		_customer.leave()
	_update_prompt()
