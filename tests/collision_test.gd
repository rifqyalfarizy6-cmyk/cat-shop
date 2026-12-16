extends Node

# Permanent regression test for the reference layout geometry.
# Checkout spans x224..288, y48..106. Gondolas are 44x43, fridges 30x37,
# and the bread shelf is 52x57. Run:
# Godot --headless --path . tests/collision_test.tscn

var _fails: Array[String] = []


func _check(cond: bool, label: String) -> void:
	print(("PASS " if cond else "FAIL ") + label)
	if not cond:
		_fails.append(label)


func _drive(cat: CharacterBody2D, from_pos: Vector2, action: StringName, seconds: float) -> Vector2:
	cat.global_position = from_pos
	cat.velocity = Vector2.ZERO
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_press(action)
	await get_tree().create_timer(seconds).timeout
	Input.action_release(action)
	await get_tree().physics_frame
	await get_tree().physics_frame
	return cat.global_position


func _near(shop: Node, pos: Vector2) -> bool:
	var cat: CharacterBody2D = shop.get_node("Cat")
	cat.global_position = pos
	cat.velocity = Vector2.ZERO
	var deadline := Time.get_ticks_msec() + 3000
	while Time.get_ticks_msec() < deadline:
		if shop._player_near:
			return true
		await get_tree().process_frame
	return false


func _ready() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	main.get_node("TitleScreen").close()
	main.get_node("HUD").visible = true
	var shop: Node = main.get_node("Shop")
	shop.start_session()
	await get_tree().process_frame
	await get_tree().process_frame

	var cat: CharacterBody2D = shop.get_node("Cat")

	# If Catie stands exactly on the customer's waiting spot, the customer
	# must stop beside her rather than overlap her.
	cat.global_position = Vector2(256, 118)
	cat.velocity = Vector2.ZERO
	var deadline := Time.get_ticks_msec() + 20000
	while Time.get_ticks_msec() < deadline and not shop._waiting:
		await get_tree().process_frame
	_check(shop._waiting, "customer arrives while cat blocks waiting spot")
	if shop._customer != null:
		var offset: float = shop._customer.global_position.distance_to(cat.global_position)
		_check(offset > 10.0, "customer stops beside cat (distance=%s)" % offset)
		_check(absf(shop._customer.global_position.x - 256.0) >= 14.0, "customer uses side offset spot")

	var p := await _drive(cat, Vector2(256, 150), "move_up", 1.2)
	_check(p.y > 108.0 and p.y < 124.0, "checkout front stops cat at y=%s (bottom 106)" % p.y)

	p = await _drive(cat, Vector2(246, 26), "move_down", 1.2)
	_check(p.y > 32.0 and p.y < 48.0, "checkout back block stops cat at y=%s (top 47)" % p.y)

	p = await _drive(cat, Vector2(278, 30), "move_down", 1.2)
	_check(p.y > 62.0 and p.y < 78.0, "checkout back-right stops cat at y=%s (top 78)" % p.y)
	_check(await _near(shop, p), "prompt triggers at back-right stop")

	p = await _drive(cat, Vector2(180, 92), "move_right", 1.2)
	_check(p.x > 205.0 and p.x < 224.0, "checkout west stops cat at x=%s (left 224)" % p.x)

	p = await _drive(cat, Vector2(190, 60), "move_right", 1.2)
	_check(p.x > 212.0 and p.x < 229.0, "checkout back-block west stops cat at x=%s (left 229)" % p.x)

	p = await _drive(cat, Vector2(330, 92), "move_left", 1.2)
	_check(p.x > 288.0 and p.x < 305.0, "checkout east stops cat at x=%s (right 288)" % p.x)

	p = await _drive(cat, Vector2(144, 205), "move_up", 1.2)
	_check(p.y > 182.0 and p.y < 198.0, "mid-left gondola stops cat at y=%s (bottom 181)" % p.y)

	p = await _drive(cat, Vector2(368, 285), "move_up", 1.2)
	_check(p.y > 260.0 and p.y < 272.0, "lower-right gondola stops cat at y=%s (bottom 257)" % p.y)

	p = await _drive(cat, Vector2(90, 176), "move_left", 1.2)
	_check(p.x > 48.0 and p.x < 62.0, "left fridge stops cat at x=%s (right 47)" % p.x)

	p = await _drive(cat, Vector2(430, 176), "move_right", 1.2)
	_check(p.x > 452.0 and p.x < 466.0, "right fridge stops cat at x=%s (left 465)" % p.x)

	p = await _drive(cat, Vector2(448, 95), "move_up", 1.2)
	_check(p.y > 54.0 and p.y < 66.0, "top fridge stops cat at y=%s (bottom 53)" % p.y)

	p = await _drive(cat, Vector2(56, 105), "move_up", 1.2)
	_check(p.y > 73.0 and p.y < 88.0, "bread shelf stops cat at y=%s (bottom 72)" % p.y)

	_check(await _near(shop, Vector2(246, 39)), "prompt triggers behind monitor")

	if _fails.is_empty():
		print("COLLISION_OK")
	else:
		print("COLLISION_FAIL count=", _fails.size())
	get_tree().quit(0 if _fails.is_empty() else 1)
