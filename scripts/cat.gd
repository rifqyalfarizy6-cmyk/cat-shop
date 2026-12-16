extends CharacterBody2D

@export var move_speed: float = 68.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var _facing: String = "down"
var _frozen: bool = false


func _ready() -> void:
	_show_idle()


func set_frozen(value: bool) -> void:
	# Used while a UI panel is open so input does not leak into movement.
	if _frozen == value:
		return
	_frozen = value
	if _frozen:
		velocity = Vector2.ZERO
		_show_idle()


func reset_state() -> void:
	# Put Catie back to her idle pose facing the customer aisle. Position is
	# set by the shop because the starting point belongs to the layout.
	_facing = "down"
	velocity = Vector2.ZERO
	_show_idle()


func _physics_process(_delta: float) -> void:
	if _frozen:
		return

	var input_direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")

	if input_direction == Vector2.ZERO:
		velocity = Vector2.ZERO
		_show_idle()
		return

	velocity = input_direction * move_speed
	_update_facing(input_direction)
	_play_walk()
	move_and_slide()


func _update_facing(direction: Vector2) -> void:
	# Only four directions are available. On an exact diagonal, vertical wins.
	if absf(direction.x) > absf(direction.y):
		_facing = "right" if direction.x > 0.0 else "left"
	else:
		_facing = "down" if direction.y > 0.0 else "up"


func _animation_name() -> StringName:
	return StringName("walk_%s" % _facing)


func _play_walk() -> void:
	var animation := _animation_name()
	if animated_sprite.animation != animation or not animated_sprite.is_playing():
		animated_sprite.play(animation)


func _show_idle() -> void:
	var animation := _animation_name()
	if animated_sprite.animation != animation:
		animated_sprite.animation = animation
	animated_sprite.pause()
	animated_sprite.frame = 0
