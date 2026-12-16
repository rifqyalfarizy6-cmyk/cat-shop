extends Node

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


func _wait_until(predicate: Callable, max_frames: int) -> bool:
	for i in max_frames:
		if predicate.call():
			return true
		await get_tree().process_frame
	return false


func _run() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await _wait_frames(3)

	var shop: Node = main.get_node("Shop")
	var panel = main.get_node("TransactionPanel")
	var hud = main.get_node("HUD")
	var cat = shop.get_node("Cat")
	var customers: Node = shop.get_node("Customers")

	_check(shop._customer != null, "customer spawned")
	_check(shop._order.has("summary"), "order created")

	var arrived := await _wait_until(func() -> bool: return shop._waiting, 600)
	_check(arrived, "customer arrived")
	_check(customers.get_child_count() == 1, "one customer on screen")
	_check(shop._customer._bubble.visible, "order bubble visible")

	# Cat starts inside the interaction area; wait for physics overlap.
	await _wait_frames(10)
	_check(shop._player_near, "player near counter")
	_check(hud._prompt_panel.visible, "prompt shown while waiting")

	var press := InputEventAction.new()
	press.action = "interact"
	press.pressed = true
	Input.parse_input_event(press)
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

	var expected_reward: int = panel._reward
	var order_speech: String = shop._order["speech"]
	var order_summary: String = shop._order["summary"]
	_check(shop._customer._bubble_label.text == order_speech, "bubble matches order speech")
	_check(order_speech.length() > order_summary.length(), "speech is conversational")

	panel._on_answer_pressed(panel._correct_index)
	await get_tree().create_timer(1.2).timeout

	_check(not panel.is_open(), "panel closed after correct answer")
	_check(hud._coins == expected_reward, "coins added by reward")
	_check(not cat._frozen, "cat unfrozen after transaction")
	_check(shop._customer._state == "leave", "customer leaves after transaction")

	var next_customer := await _wait_until(
		func() -> bool: return shop._customer != null and shop._customer._state == "enter",
		900
	)
	_check(next_customer, "next customer spawned")
	_check(shop._served == false, "served flag reset for next customer")
	_check(hud._coins == expected_reward, "coins unchanged while new customer walks in")
