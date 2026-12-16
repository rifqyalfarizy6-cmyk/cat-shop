extends CharacterBody2D

signal arrived
signal left
signal browsing_finished(customer: Node2D)
signal browsing_started

const WALK_SPEED := 64.0
const LEAVE_TARGET := Vector2(256, 336)
const AVOID_RADIUS := 24.0
const AVOID_STRENGTH := 1.6

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _bubble: Control = $Bubble
@onready var _bubble_label: Label = $Bubble/BubbleLabel
@onready var _love_emoji: Sprite2D = $LoveEmoji

var order_data: Dictionary = {}
var _target := Vector2.ZERO
var _state: String = "idle"
var _facing: String = "left"
var _blocker: Node2D = null
var _goal_offset := Vector2.ZERO
var _goal_chosen := false
var _route: Array[Vector2] = []
var _route_index: int = 0
var _browse_duration: float = 0.0
var _browse_elapsed: float = 0.0


func setup(order: Dictionary, frames: SpriteFrames, target: Vector2, blocker: Node2D = null) -> void:
	_configure(order, frames, blocker)
	_target = target
	_route.clear()
	_route_index = 0
	_state = "enter"
	_play_walk()


func start_browsing(
	order: Dictionary,
	frames: SpriteFrames,
	route: Array[Vector2],
	blocker: Node2D = null,
	duration: float = 3.0
) -> void:
	_configure(order, frames, blocker)
	_route = route.duplicate()
	_route_index = 0
	_target = _route.back() if not _route.is_empty() else position
	_browse_duration = duration
	_browse_elapsed = 0.0
	_state = "browse_move"
	_play_walk()


func set_queue_position(target: Vector2, route: Array[Vector2] = []) -> void:
	_love_emoji.visible = false
	_bubble.visible = false
	_target = target
	_route = route.duplicate()
	if _route.is_empty() or _route.back() != target:
		_route.append(target)
	_route_index = 0
	_state = "queue_move"
	_play_walk()


func promote_to_checkout(target: Vector2) -> void:
	_love_emoji.visible = false
	_bubble.visible = false
	_target = target
	_route = [target]
	_route_index = 0
	_goal_offset = Vector2.ZERO
	_goal_chosen = false
	_state = "checkout_move"
	_play_walk()


func leave() -> void:
	if _state == "leave" or _state == "done":
		return
	_bubble.visible = false
	_love_emoji.visible = false
	_target = LEAVE_TARGET
	_route.clear()
	_route_index = 0
	_state = "leave"
	_play_walk()


func _configure(order: Dictionary, frames: SpriteFrames, blocker: Node2D) -> void:
	order_data = order
	_bubble_label.text = String(order.get("speech", "Pesanan"))
	if frames != null:
		_sprite.sprite_frames = frames
	_sprite.modulate = Color.WHITE
	_blocker = blocker
	_goal_offset = Vector2.ZERO
	_goal_chosen = false
	_bubble.visible = false
	_love_emoji.visible = false


func _process(delta: float) -> void:
	if _state == "browse":
		_browse_elapsed += delta
		var pulse := 0.88 + 0.12 * sin(_browse_elapsed * 6.0)
		_love_emoji.scale = Vector2.ONE * pulse
		if _browse_elapsed >= _browse_duration:
			_love_emoji.visible = false
			_state = "queued_idle"
			_show_idle()
			browsing_finished.emit(self)
		return

	if _state not in ["enter", "browse_move", "queue_move", "checkout_move", "leave"]:
		return

	var goal := _current_goal()
	var to_goal := goal - position
	var step := WALK_SPEED * delta
	if to_goal.length() <= step:
		position = goal
		if _route_index < _route.size() - 1:
			_route_index += 1
			return
		_route.clear()
		_route_index = 0
		_match_goal_reached()
		return

	var direction := to_goal.normalized()
	if _state == "enter":
		direction = _avoid_blocker(direction, to_goal.length())
	position += direction * step
	_update_facing(direction)
	_play_walk()


func _current_goal() -> Vector2:
	if not _route.is_empty():
		return _route[_route_index]
	return _effective_goal()


func _match_goal_reached() -> void:
	match _state:
		"enter", "checkout_move":
			_arrive()
		"browse_move":
			_begin_browsing()
		"queue_move":
			_state = "queued_idle"
			_show_idle()
		"leave":
			_finish_leave()


func _begin_browsing() -> void:
	_state = "browse"
	_facing = "right" if position.x < 256.0 else "left"
	_show_idle()
	_love_emoji.scale = Vector2.ONE
	_love_emoji.visible = true
	_browse_elapsed = 0.0
	browsing_started.emit()


func _effective_goal() -> Vector2:
	if _state != "enter":
		return _target
	if _goal_chosen:
		return _target + _goal_offset
	if _blocker != null and is_instance_valid(_blocker):
		var blocker_pos := _blocker.global_position
		if position.distance_to(_target) < 56.0 and blocker_pos.distance_to(_target) < 16.0:
			_goal_offset = Vector2(-16.0 if blocker_pos.x >= _target.x else 16.0, 0.0)
			_goal_chosen = true
	return _target + _goal_offset


func _avoid_blocker(direction: Vector2, goal_distance: float) -> Vector2:
	if _blocker == null or not is_instance_valid(_blocker) or goal_distance < 10.0:
		return direction
	var to_blocker := _blocker.global_position - global_position
	var distance := to_blocker.length()
	if distance >= AVOID_RADIUS or distance <= 0.01:
		return direction
	var side := Vector2(-direction.y, direction.x)
	if to_blocker.dot(side) > 0.0:
		side = -side
	var weight := (1.0 - distance / AVOID_RADIUS) * AVOID_STRENGTH
	return (direction + side * weight).normalized()


func _arrive() -> void:
	_state = "wait"
	_facing = "up"
	_show_idle()
	_bubble.visible = true
	arrived.emit()


func _finish_leave() -> void:
	_state = "done"
	left.emit()
	queue_free()


func _update_facing(direction: Vector2) -> void:
	if absf(direction.x) > absf(direction.y):
		_facing = "right" if direction.x > 0.0 else "left"
	else:
		_facing = "down" if direction.y > 0.0 else "up"


func _animation_name() -> StringName:
	return StringName("walk_%s" % _facing)


func _play_walk() -> void:
	var animation := _animation_name()
	if _sprite.animation != animation or not _sprite.is_playing():
		_sprite.play(animation)


func _show_idle() -> void:
	var animation := _animation_name()
	if _sprite.animation != animation:
		_sprite.animation = animation
	_sprite.pause()
	_sprite.frame = 0
