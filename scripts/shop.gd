extends Node2D

signal session_completed(coins_earned: int, customers_served: int, stars: int, perfect: int, best_combo: int, level: int)
signal customer_arrived
signal customer_browsing

const CustomerScene = preload("res://scenes/customer.tscn")
const OrderFactory = preload("res://scripts/order_factory.gd")

const MAX_HEARTS := 3
# Endless progression: every 5 served customers raises the shop level.
const LEVEL_SIZE := 5
const LEVEL_BONUS_PER_LEVEL := 5
const LEVEL_BONUS_CAP := 30
# Perfect answers (first try) build a combo. The bonus grows per combo step.
const COMBO_BONUS_STEP := 2
const COMBO_BONUS_CAP := 12
# Coins the player pays to remove one wrong answer in the transaction panel.
const HELP_COST := 5
const CAT_START := Vector2(256, 176)
const CUSTOMER_SPAWN := Vector2(256, 336)
# Directly in front of the checkout (checkout spans x 208..304, y 55..106),
# centered on it and just below its front edge so the customer stands at the till.
const CUSTOMER_SPOT := Vector2(256, 118)
const MAX_CUSTOMERS := 5
const SPAWN_INTERVAL := 1.6
const BROWSE_DURATION := 3.0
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
var _customers: Array[Node2D] = []
var _order: Dictionary = {}
var _player_near: bool = false
var _waiting: bool = false
var _served: bool = false
var _session_active: bool = false
var _served_count: int = 0
var _coins_earned: int = 0
var _stars_earned: int = 0
var _perfect_count: int = 0
var _hearts_left: int = MAX_HEARTS
var _level: int = 1
var _combo: int = 0
var _best_combo: int = 0
var _help_used_count: int = 0
var _spawn_timer: float = 0.0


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
	_panel.answer_wrong.connect(_on_answer_wrong)
	_panel.transaction_failed.connect(_on_transaction_failed)
	_panel.help_requested.connect(_on_help_requested)
	_interaction_area.body_entered.connect(_on_interaction_body_entered)
	_interaction_area.body_exited.connect(_on_interaction_body_exited)
	_cat.set_frozen(true)
	_update_prompt.call_deferred()


func _process(delta: float) -> void:
	if not _session_active or _customers.size() >= MAX_CUSTOMERS:
		return
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_customer()
		_spawn_timer = SPAWN_INTERVAL


func start_session() -> void:
	if _hud == null or _panel == null:
		push_warning("Cannot start a session without HUD and TransactionPanel.")
		return
	_clear_customer()
	_session_active = true
	_spawn_timer = SPAWN_INTERVAL
	_served_count = 0
	_coins_earned = 0
	_stars_earned = 0
	_perfect_count = 0
	_hearts_left = MAX_HEARTS
	_level = 1
	_combo = 0
	_best_combo = 0
	_help_used_count = 0
	_waiting = false
	_served = false
	_reset_cat()
	_cat.set_frozen(false)
	_hud.set_stars(0)
	_hud.set_hearts(_hearts_left)
	_hud.set_level(_level)
	_hud.set_combo(_combo)
	_hud.hide_banner()
	_hud.set_progress_visible(true)
	_spawn_customer()
	_show_tutorial()


func _show_tutorial() -> void:
	# Shown until the player starts the first transaction of the session, so
	# new players (and judges) know they must go behind the counter.
	if _hud == null:
		return
	_hud.set_tutorial("Ke belakang kasir lewat lorong kiri.\nTekan E untuk melayani pelanggan.")
	_hud.set_tutorial_visible(true)


static func _stars_for_attempts(attempts: int) -> int:
	# 3 bintang: benar sekali coba. 2 bintang: satu kali salah. 1 bintang: lebih.
	if attempts <= 1:
		return 3
	if attempts == 2:
		return 2
	return 1


static func _combo_bonus_for(combo_after: int) -> int:
	# Combo pertama tidak memberi bonus. Setiap kombo tambahan menambah 2 koin,
	# sampai maksimal 12 koin per transaksi.
	return mini(maxi(combo_after - 1, 0) * COMBO_BONUS_STEP, COMBO_BONUS_CAP)


func _reset_cat() -> void:
	# On replay Alfah must walk to the back of the counter again, so start her
	# in front of it and drop any stale prompt state from the last session.
	_player_near = false
	_cat.position = CAT_START
	_cat.reset_state()
	_update_prompt()


func _clear_customer() -> void:
	for customer in _customers:
		if is_instance_valid(customer):
			customer.queue_free()
	_customers.clear()
	_customer = null


func _spawn_customer() -> void:
	if not _session_active or _customers.size() >= MAX_CUSTOMERS:
		return
	var place_in_line := _customers.size()
	var order: Dictionary = OrderFactory.create(_rng, _served_count + place_in_line)
	var customer: Node2D = CustomerScene.instantiate()
	_customer_root.add_child(customer)
	customer.position = CUSTOMER_SPAWN
	_customers.append(customer)
	var frames: SpriteFrames = CUSTOMER_FRAMES[_rng.randi_range(0, CUSTOMER_FRAMES.size() - 1)]
	customer.arrived.connect(_on_customer_arrived.bind(customer))
	customer.left.connect(_on_customer_left.bind(customer))
	customer.browsing_finished.connect(_on_customer_browsing_finished)
	customer.browsing_started.connect(_on_customer_browsing_started)
	if place_in_line == 0:
		_customer = customer
		_order = order
		_served = false
		_waiting = false
		customer.setup(order, frames, CUSTOMER_SPOT, _cat)
		_hud.set_progress(_served_count + 1)
	else:
		customer.start_browsing(order, frames, _browse_route(place_in_line - 1), _cat, BROWSE_DURATION)
	_update_prompt()


func _update_prompt() -> void:
	if _hud == null or _panel == null:
		return
	_hud.set_prompt_visible(
		_session_active and _player_near and _waiting and not _served and not _panel.is_open()
	)


func _browse_route(index: int) -> Array[Vector2]:
	match posmod(index, 4):
		0:
			return [Vector2(256, 300), Vector2(112, 300), Vector2(112, 132)]
		1:
			return [Vector2(256, 300), Vector2(400, 300), Vector2(400, 132)]
		2:
			return [Vector2(256, 300), Vector2(112, 300), Vector2(112, 270)]
		_:
			return [Vector2(256, 300), Vector2(400, 300), Vector2(400, 270)]


func _queue_position(index: int) -> Vector2:
	return Vector2(256, 142 + 24 * index)


func _queue_route_for(customer: Node2D, target: Vector2) -> Array[Vector2]:
	var route: Array[Vector2] = []
	if absf(customer.position.x - 256.0) < 12.0:
		route.append(target)
		return route
	if customer.position.y >= 236.0:
		route.append(Vector2(customer.position.x, 200))
		route.append(Vector2(200 if customer.position.x < 256.0 else 312, 200))
	else:
		route.append(Vector2(200 if customer.position.x < 256.0 else 312, 132))
		route.append(Vector2(200 if customer.position.x < 256.0 else 312, 200))
	route.append(Vector2(256, 200))
	route.append(target)
	return route


func _on_customer_browsing_finished(customer: Node2D) -> void:
	if not _session_active or not is_instance_valid(customer) or customer == _customer:
		return
	var place_in_line := _customers.find(customer)
	if place_in_line < 1:
		return
	var queue_target := _queue_position(place_in_line - 1)
	customer.set_queue_position(queue_target, _queue_route_for(customer, queue_target))


func _on_customer_arrived(customer: Node2D) -> void:
	if customer != _customer:
		return
	customer_arrived.emit()
	_waiting = true
	_update_prompt()


func _on_customer_browsing_started() -> void:
	customer_browsing.emit()


func _on_customer_left(customer: Node2D) -> void:
	var was_checkout_customer := customer == _customer
	_customers.erase(customer)
	if not was_checkout_customer:
		return
	_customer = null
	_waiting = false
	_served = false
	if not _session_active:
		_order.clear()
		_update_prompt()
		return
	if _customers.is_empty():
		_order.clear()
		_spawn_timer = minf(_spawn_timer, 0.4)
		_update_prompt()
		return
	_customer = _customers[0]
	_order = _customer.order_data
	_customer.promote_to_checkout(CUSTOMER_SPOT)
	for index in range(1, _customers.size()):
		var queued_customer := _customers[index]
		var target := _queue_position(index - 1)
		queued_customer.set_queue_position(target, _queue_route_for(queued_customer, target))
	_spawn_timer = minf(_spawn_timer, 0.8)
	_hud.set_progress(_served_count + 1)
	_update_prompt()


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
	_hud.set_tutorial_visible(false)
	_cat.set_frozen(true)
	# The combo bonus assumes a first-try answer; if the player misses, the
	# shop zeroes it again so only the base reward is paid.
	var expected_bonus := _combo_bonus_for(_combo + 1)
	_panel.open(_order, expected_bonus, HELP_COST)


func _on_transaction_completed(amount: int, attempts: int = 1) -> void:
	if not _session_active:
		return
	var base_reward := int(_order.get("reward", amount))
	var combo_bonus := maxi(amount - base_reward, 0)
	_hud.add_coins(amount)
	_coins_earned += amount
	_served_count += 1
	var stars := _stars_for_attempts(attempts)
	_stars_earned += stars
	if attempts <= 1:
		_perfect_count += 1
		_combo += 1
		_best_combo = maxi(_best_combo, _combo)
		_hud.set_combo(_combo)
		if combo_bonus > 0:
			_hud.show_banner("Kombo x%d! Bonus +%d koin" % [_combo, combo_bonus])
	else:
		_combo = 0
		_hud.set_combo(0)
	_hud.add_stars(stars)
	_cat.set_frozen(false)
	if _customer != null:
		_customer.leave()
	_check_level_up()
	_update_prompt()


func _check_level_up() -> void:
	var new_level := floori(float(_served_count) / LEVEL_SIZE) + 1
	if new_level <= _level:
		return
	_level = new_level
	_hud.set_level(_level)
	var bonus := mini(LEVEL_BONUS_PER_LEVEL * (_level - 1), LEVEL_BONUS_CAP)
	_coins_earned += bonus
	_hud.add_coins(bonus)
	var healed := false
	if _hearts_left < MAX_HEARTS:
		_hearts_left += 1
		_hud.set_hearts(_hearts_left)
		healed = true
	var text := "Naik Level %d! Bonus +%d koin" % [_level, bonus]
	if healed:
		text += " +1 hati"
	_hud.show_banner(text)


func _on_answer_wrong(_attempts: int) -> void:
	# Endless mode: every wrong answer costs one heart and resets the combo.
	# At zero hearts the session is over after the panel shows the final steps.
	if not _session_active or _hearts_left <= 0 or not _panel.is_open() or _panel.is_solved():
		return
	_combo = 0
	_hud.set_combo(0)
	_panel.set_bonus(0)
	_hearts_left -= 1
	_hud.set_hearts(_hearts_left)
	if _hearts_left <= 0:
		_cat.set_frozen(true)
		_panel.fail()


func _on_help_requested() -> void:
	if not _session_active or _panel == null or not _panel.is_open() or _panel.is_help_used():
		return
	if _coins_earned < HELP_COST:
		_panel.show_notice("Koin belum cukup untuk bantuan.")
		return
	if not _panel.apply_help():
		return
	_coins_earned -= HELP_COST
	_help_used_count += 1
	_hud.add_coins(-HELP_COST)


func _on_transaction_failed() -> void:
	if not _session_active:
		return
	_session_active = false
	_waiting = false
	_served = false
	_cat.set_frozen(true)
	_hud.set_prompt_visible(false)
	_hud.set_tutorial_visible(false)
	_hud.hide_banner()
	_update_prompt()
	for customer in _customers:
		if is_instance_valid(customer):
			customer.leave()
	session_completed.emit(_coins_earned, _served_count, _stars_earned, _perfect_count, _best_combo, _level)
