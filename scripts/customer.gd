extends Node2D
# Placeholder customer: walks in, waits with an order bubble, then leaves.
# The order dictionary is created by OrderFactory and passed in by the shop.

signal arrived
signal left

const WALK_SPEED := 42.0
const LEAVE_TARGET_X := 296.0

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _bubble: Control = $BubbleAnchor
@onready var _bubble_label: Label = $BubbleAnchor/Bubble/BubbleLabel

var _target := Vector2.ZERO
var _state: String = "idle"
var _facing: String = "left"


func setup(order: Dictionary, tint: Color, target: Vector2) -> void:
	_bubble_label.text = String(order.get("summary", "Pesanan"))
	_sprite.modulate = tint
	_target = target
	_bubble.visible = false
	_state = "enter"
	_play_walk()


func leave() -> void:
	if _state == "leave":
		return
	_bubble.visible = false
	_target = Vector2(LEAVE_TARGET_X, position.y)
	_state = "leave"
	_play_walk()


func _process(delta: float) -> void:
	if _state != "enter" and _state != "leave":
		return

	var to_target := _target - position
	var step := WALK_SPEED * delta
	if to_target.length() <= step:
		position = _target
		if _state == "enter":
			_arrive()
		else:
			_finish_leave()
		return

	position += to_target.normalized() * step
	_update_facing(to_target)
	_play_walk()


func _arrive() -> void:
	_state = "wait"
	_facing = "left"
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
