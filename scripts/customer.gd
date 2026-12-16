extends Node2D
# Customer (anjing, kapibara, atau pinguin): walks in, waits with an order bubble, then leaves.
# The order dictionary is created by OrderFactory and passed in by the shop.

signal arrived
signal left

const WALK_SPEED := 64.0
const LEAVE_TARGET := Vector2(256, 336)
const AVOID_RADIUS := 24.0
const AVOID_STRENGTH := 1.6

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _bubble: Control = $Bubble
@onready var _bubble_label: Label = $Bubble/BubbleLabel

var _target := Vector2.ZERO
var _state: String = "idle"
var _facing: String = "left"
var _blocker: Node2D = null
var _goal_offset := Vector2.ZERO
var _goal_chosen := false


func setup(order: Dictionary, frames: SpriteFrames, target: Vector2, blocker: Node2D = null) -> void:
	_bubble_label.text = String(order.get("speech", "Pesanan"))
	if frames != null:
		_sprite.sprite_frames = frames
	_sprite.modulate = Color.WHITE
	_target = target
	_blocker = blocker
	_goal_offset = Vector2.ZERO
	_goal_chosen = false
	_bubble.visible = false
	_state = "enter"
	_play_walk()


func leave() -> void:
	if _state == "leave":
		return
	_bubble.visible = false
	_target = LEAVE_TARGET
	_state = "leave"
	_play_walk()


func _process(delta: float) -> void:
	if _state != "enter" and _state != "leave":
		return

	var goal := _effective_goal()
	var to_goal := goal - position
	var step := WALK_SPEED * delta
	if to_goal.length() <= step:
		position = goal
		if _state == "enter":
			_arrive()
		else:
			_finish_leave()
		return

	var direction := to_goal.normalized()
	direction = _avoid_blocker(direction, to_goal.length())
	position += direction * step
	_update_facing(direction)
	_play_walk()


func _effective_goal() -> Vector2:
	if _state != "enter":
		return _target
	if _goal_chosen:
		return _target + _goal_offset
	if _blocker != null and is_instance_valid(_blocker):
		var blocker_pos := _blocker.global_position
		# If Catie is standing on the waiting spot, wait beside her instead
		# of walking into the same point.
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
