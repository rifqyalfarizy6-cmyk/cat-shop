extends Node

const OrderFactory = preload("res://scripts/order_factory.gd")
const Records = preload("res://scripts/records.gd")

var _fails: Array[String] = []


func _ready() -> void:
	await _run()
	if _fails.is_empty():
		print("SMOKE_OK")
	else:
		for failure in _fails:
			push_error("SMOKE_FAIL: %s" % failure)
	get_tree().quit(0 if _fails.is_empty() else 1)


func _check(condition: bool, label: String) -> void:
	if not condition:
		_fails.append(label)


func _wait_frames(count: int) -> void:
	for _i in count:
		await get_tree().process_frame


func _wait_until(predicate: Callable, timeout_ms: int = 10000) -> bool:
	var deadline := Time.get_ticks_msec() + timeout_ms
	while Time.get_ticks_msec() < deadline:
		if predicate.call():
			return true
		await get_tree().process_frame
	return false


func _run() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	var expected_types := ["add", "multiply", "change", "add3", "change", "mul_add", "missing", "discount"]
	var orders_valid := true
	for level in 700:
		var order: Dictionary = OrderFactory.create(rng, level)
		var answer := int(order.get("answer", 0))
		var wrong_values: Array[int] = []
		for value in order.get("distractors", []):
			var candidate := int(value)
			if candidate > 0 and candidate != answer and not wrong_values.has(candidate):
				wrong_values.append(candidate)
		if answer <= 0 or int(order.get("reward", 0)) <= 0 or order.get("type") != expected_types[level % expected_types.size()] or Array(order.get("rows", [])).size() < 2 or String(order.get("speech", "")).is_empty() or wrong_values.size() < 2:
			orders_valid = false
		if order.get("type") == "mul_add":
			var rows: Array = order.get("rows", [])
			var factors: PackedStringArray = String(rows[0].get("value", "")).trim_suffix(" koin").split(" × ")
			var second_price := int(String(rows[1].get("value", "0 koin")).trim_suffix(" koin"))
			if factors.size() != 2 or int(factors[0]) * int(factors[1]) + second_price != answer:
				orders_valid = false
	_check(orders_valid, "700 orders across all skill slots and tiers are playable")
	_check(OrderFactory.create(rng, -1).get("answer", 0) > 0, "negative order index is clamped safely")

	var main: Node = load("res://scenes/main.tscn").instantiate()
	var record_path := "user://smoke_records.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(record_path))
	Records.path_override = record_path
	add_child(main)
	await _wait_frames(3)
	var shop: Node = main.get_node("Shop")
	var panel = main.get_node("TransactionPanel")
	var hud = main.get_node("HUD")
	var title = main.get_node("TitleScreen")
	var summary = main.get_node("SummaryScreen")
	var cat = shop.get_node("Cat")
	var customers: Node = shop.get_node("Customers")
	var music: AudioStreamPlayer = main.get_node("AudioManager/Music")
	_check(title.visible and not hud.visible, "title gates the game at startup")
	_check(music.stream != null and music.is_playing(), "background music loads and starts at the title screen")
	_check(title._video.is_playing(), "menu background video starts and loops")
	_check(cat._frozen and shop._customer == null, "player and customer are idle before starting")
	title._show_guide()
	_check(title._guide_center.visible and title._guide_dim.visible, "guide opens over the menu")
	title._hide_guide()
	_check(not title._guide_center.visible and not title._guide_dim.visible, "guide returns to the main menu")
	title._show_exit_confirm()
	_check(title._exit_confirm.visible and title._exit_no_button.has_focus(), "exit dialog opens with No selected")
	_check(title._exit_yes_button.text == "YA, KELUAR" and title._exit_no_button.text == "BATAL", "custom exit dialog shows both labeled choices")
	_check(title._exit_yes_button.pressed.is_connected(title._confirm_exit), "Yes button is wired to quit the game")
	title._exit_no_button.pressed.emit()
	_check(not title._exit_confirm.visible, "No button cancels exit and returns to the menu")
	var escape_event := InputEventKey.new()
	escape_event.pressed = true
	escape_event.physical_keycode = KEY_ESCAPE
	title._unhandled_input(escape_event)
	_check(title._exit_confirm.visible, "Escape opens exit confirmation from the title menu")
	title._exit_no_button.pressed.emit()
	_check(not title._exit_confirm.visible, "Escape dialog can be cancelled on the title menu")
	title._start()
	await _wait_frames(2)
	_check(shop._session_active and hud.visible and shop._customer != null, "starting begins an endless session")
	_check(not title._video.is_playing(), "menu background video stops when gameplay starts")
	main._unhandled_input(escape_event)
	_check(title.visible and title._exit_confirm.visible and title._exit_from_gameplay, "Escape opens exit confirmation during gameplay")
	_check(not title._video.visible, "gameplay exit confirmation hides the menu video")
	title._exit_no_button.pressed.emit()
	_check(not title.visible and shop._session_active, "No closes the dialog and resumes gameplay")
	_check(hud._progress_label.text == "Pelanggan 1", "HUD shows the first customer without a fixed cap")
	_check(await _wait_until(func() -> bool: return shop._waiting), "first customer reaches the checkout")
	_check(shop._customer._bubble.visible, "customer order bubble is visible")
	_check(
		await _wait_until(func() -> bool: return shop._customers.size() == shop.MAX_CUSTOMERS, 12000),
		"shop fills to five customers without exceeding the limit"
	)

	# One mistake should cost one heart, but a later correct answer still pays
	# the base order reward and records the correct accuracy score.
	shop._start_transaction()
	_check(panel.is_open() and cat._frozen, "transaction freezes the player")
	var first_reward: int = panel._reward
	var wrong_index: int = (panel._correct_index + 1) % panel._answer_buttons.size()
	panel._on_answer_pressed(wrong_index)
	_check(shop._hearts_left == 2, "one wrong answer removes one heart")
	_check(panel._bonus == 0, "mistake cancels the pending combo bonus")
	panel._on_answer_pressed(panel._correct_index)
	_check(await _wait_until(func() -> bool: return shop._served_count == 1), "correct answer completes the transaction")
	_check(shop._coins_earned == first_reward and hud._coins == first_reward, "correct answer pays the order reward")
	_check(shop._stars_earned == 2 and shop._perfect_count == 0, "one mistake earns two stars")
	_check(not cat._frozen, "player can move again after a completed transaction")
	_check(await _wait_until(func() -> bool: return shop._customer != null and shop._waiting), "next customer arrives")

	# Two additional mistakes consume the remaining hearts and end the session.
	shop._start_transaction()
	for mistake in 2:
		if not panel.is_open():
			break
		wrong_index = (panel._correct_index + 1) % panel._answer_buttons.size()
		panel._on_answer_pressed(wrong_index)
		_check(shop._hearts_left == 1 - mistake, "game over mistake %d removes one heart" % (mistake + 1))
	_check(await _wait_until(func() -> bool: return summary.visible, 5000), "losing the last heart opens the session summary")
	_check(not shop._session_active and shop._served_count == 1, "failed order is not counted as served")
	_check(customers.get_child_count() <= 5, "customer count stays within the five-person shop limit")
	_check(summary._customers_value.text == "1", "summary reports completed customers")

	summary._on_play_again()
	await _wait_frames(3)
	_check(shop._session_active and shop._served_count == 0, "replay starts a fresh session")
	_check(shop._hearts_left == 3 and hud._hearts == 3, "replay restores all hearts")
	_check(hud._coins == 0 and hud._stars == 0, "replay resets run currency and stars")
	_check(cat.global_position.distance_to(Vector2(256, 176)) < 0.5 and not cat._frozen, "replay resets and unfreezes Alfah")

	var record := Records.submit(12, 4, 9, 2, 3, record_path)
	_check(bool(record.get("new_customers")) and int(Records.load_records(record_path).get("best_customers", 0)) == 4, "records persist using the supplied test path")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(record_path))
	Records.path_override = ""
