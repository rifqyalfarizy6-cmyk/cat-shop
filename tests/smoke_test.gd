extends Node

const OrderFactory = preload("res://scripts/order_factory.gd")

var _fails: Array[String] = []


func _ready() -> void:
	await _run()
	if _fails.is_empty():
		print("SMOKE_OK")
	else:
		for failure in _fails:
			print("SMOKE_FAIL: %s" % failure)
	get_tree().quit(0 if _fails.is_empty() else 1)


func _check(condition: bool, label: String) -> void:
	if not condition:
		_fails.append(label)


func _wait_frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _wait_until(predicate: Callable, timeout_ms: int) -> bool:
	# Real-time timeout: headless frame rates vary, walking speed does not.
	var deadline := Time.get_ticks_msec() + timeout_ms
	while Time.get_ticks_msec() < deadline:
		if predicate.call():
			return true
		await get_tree().process_frame
	return false


func _press_interact() -> void:
	var press := InputEventAction.new()
	press.action = "interact"
	press.pressed = true
	Input.parse_input_event(press)


func _hold_until(predicate: Callable, action: StringName, timeout_ms: int) -> bool:
	Input.action_press(action)
	var deadline := Time.get_ticks_msec() + timeout_ms
	var done := false
	while Time.get_ticks_msec() < deadline:
		if predicate.call():
			done = true
			break
		await get_tree().process_frame
	Input.action_release(action)
	await get_tree().physics_frame
	await get_tree().physics_frame
	return done


func _run() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await _wait_frames(3)

	var shop: Node = main.get_node("Shop")
	var panel = main.get_node("TransactionPanel")
	var hud = main.get_node("HUD")
	var title = main.get_node("TitleScreen")
	var summary = main.get_node("SummaryScreen")
	var cat = shop.get_node("Cat")
	var customers: Node = shop.get_node("Customers")

	# Every generated order must be playable: positive answer/reward, two
	# receipt rows, a bubble sentence, and enough distinct wrong options.
	var factory_rng := RandomNumberGenerator.new()
	factory_rng.seed = 12345
	var seen_types := {}
	var orders_ok := true
	for i in 300:
		var generated: Dictionary = OrderFactory.create(factory_rng)
		seen_types[String(generated.get("type", ""))] = true
		var answer: int = int(generated.get("answer", 0))
		var distractors: Array = Array(generated.get("distractors", []))
		var wrong_set := {}
		for candidate in distractors:
			var value := int(candidate)
			if value > 0 and value != answer:
				wrong_set[value] = true
		var distinct_wrong: int = wrong_set.size()
		if answer <= 0 or int(generated.get("reward", 0)) <= 0 or Array(generated.get("rows", [])).size() != 2 or String(generated.get("speech", "")).is_empty() or distinct_wrong < 2:
			orders_ok = false
	_check(orders_ok, "300 generated orders are valid")
	_check(seen_types.size() == 3, "all three question types are generated")

	# Title screen gates the session.
	_check(title.visible, "title screen visible at start")
	_check(shop._customer == null, "no customer before start")
	_check(not hud._progress_panel.visible, "progress hidden before start")
	_check(not hud.visible, "hud hidden before start")
	_check(cat._frozen, "cat frozen before start")

	_press_interact()
	await _wait_frames(5)

	_check(not title.visible, "title hidden after start")
	_check(hud.visible, "hud visible after start")
	_check(shop._session_active, "session active after start")
	_check(shop._customer != null, "first customer spawned")
	_check(hud._progress_panel.visible, "progress visible in session")
	_check(hud._progress_label.text == "Pelanggan 1/5", "progress shows 1/5")
	_check(not cat._frozen, "cat unfrozen after start")
	_check(shop._order.has("speech"), "order created")

	# Catie starts in the customer's straight-line aisle. The customer must
	# steer around her and still arrive at the counter.
	var min_customer_cat_distance := 9999.0
	var arrival_deadline := Time.get_ticks_msec() + 20000
	while Time.get_ticks_msec() < arrival_deadline and not shop._waiting:
		if shop._customer != null:
			var distance: float = shop._customer.global_position.distance_to(cat.global_position)
			min_customer_cat_distance = minf(min_customer_cat_distance, distance)
		await get_tree().process_frame
	_check(shop._waiting, "first customer arrived")
	_check(min_customer_cat_distance > 10.0, "customer does not walk through the cat")
	_check(customers.get_child_count() == 1, "one customer on screen")
	_check(shop._customer._bubble.visible, "order bubble visible")
	_check(not shop._player_near, "player starts away from the counter")

	# The cat must walk around the checkout and behind it before serving:
	# left into the open lane, up beside the counter, then right behind it.
	var walked_left := await _hold_until(func() -> bool: return cat.global_position.x <= 196.0, "move_left", 5000)
	var walked_up := await _hold_until(func() -> bool: return cat.global_position.y <= 45.0, "move_up", 8000)
	var walked_behind := await _hold_until(func() -> bool: return shop._player_near, "move_right", 5000)
	_check(walked_left and walked_up and walked_behind, "cat walks behind the counter")
	_check(shop._player_near, "player near counter after walking behind it")
	_check(hud._prompt_panel.visible, "prompt shown while waiting")

	_press_interact()
	await _wait_frames(5)

	_check(panel.is_open(), "panel opened on E")
	_check(cat._frozen, "cat frozen while panel open")
	_check(panel._rows.size() == 2, "receipt has two rows")
	_check(panel._answer > 0, "order answer is positive")
	_check(panel._reward > 0, "order reward is positive")
	var labels_ok := true
	for button in panel._answer_buttons:
		var text: String = button.text
		if not text.ends_with(" koin") or text.contains("  "):
			labels_ok = false
	_check(labels_ok, "answer labels show only coin values")

	var order_speech: String = shop._order["speech"]
	var order_summary: String = shop._order["summary"]
	_check(shop._customer._bubble_label.text == order_speech, "bubble matches order speech")
	_check(order_speech.length() > order_summary.length(), "speech is conversational")

	var wrong_index: int = (panel._correct_index + 1) % 3
	panel._on_answer_pressed(wrong_index)
	_check(panel.is_open() and panel._attempts == 1, "first wrong answer keeps panel open")
	_check(panel._feedback_label.text.contains(String(panel._hint)), "first wrong answer shows hint")
	panel._on_answer_pressed(wrong_index)
	_check(panel._attempts == 2, "second wrong answer is counted")
	_check(panel._feedback_label.text.contains(String(panel._steps)), "second wrong answer shows steps")

	var expected_reward: int = panel._reward
	panel._on_answer_pressed(panel._correct_index)
	await get_tree().create_timer(1.2).timeout

	_check(not panel.is_open(), "panel closed after correct answer")
	_check(hud._coins == expected_reward, "coins added by reward")
	_check(not cat._frozen, "cat unfrozen after transaction")
	_check(shop._served_count == 1, "served count is 1")
	_check(shop._customer._state == "leave", "customer leaves after transaction")

	var second_customer := await _wait_until(
		func() -> bool: return shop._customer != null and shop._customer._state == "wait",
		20000
	)
	_check(second_customer, "second customer arrived")
	_check(hud._progress_label.text == "Pelanggan 2/5", "progress shows 2/5")

	# Serve the remaining customers quickly by simulating completed transactions.
	for i in 3:
		shop._on_transaction_completed(3)
		var next_ready := await _wait_until(
			func() -> bool: return shop._customer != null and shop._customer._state == "wait",
			20000
		)
		_check(next_ready, "customer %d arrived" % (i + 3))

	shop._on_transaction_completed(3)
	var summary_shown := await _wait_until(func() -> bool: return summary.visible, 20000)
	_check(summary_shown, "summary shown after fifth customer")
	_check(summary._customers_value.text == "5", "summary shows five customers")

	var expected_total: int = expected_reward + 12
	_check(shop._served_count == 5, "served count is 5")
	_check(hud._coins == expected_total, "hud coins match session total")
	_check(summary._coins_value.text == str(expected_total), "summary shows session coins")
	_check(cat._frozen, "cat frozen on summary")
	_check(not hud._progress_panel.visible, "progress hidden on summary")

	await _wait_frames(60)
	_check(customers.get_child_count() == 0, "no customer spawns on summary")

	_press_interact()
	await _wait_frames(5)

	_check(not summary.visible, "summary closed on replay")
	_check(hud._coins == 0, "coins reset on replay")
	_check(shop._session_active, "session restarted")
	_check(shop._served_count == 0, "served count reset")
	_check(shop._customer != null, "customer spawned after replay")
	_check(hud._progress_panel.visible, "progress visible again")
	_check(hud._progress_label.text == "Pelanggan 1/5", "progress reset to 1/5")
	_check(not cat._frozen, "cat unfrozen after replay")
	_check(cat.global_position.distance_to(Vector2(256, 176)) < 0.5, "cat reset to start position on replay")
	_check(cat._facing == "down", "cat faces down on replay")
	_check(not shop._player_near, "player not near counter after replay")
