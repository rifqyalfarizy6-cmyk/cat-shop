extends Node2D

@onready var _shop: Node2D = $Shop
@onready var _hud = $HUD
@onready var _title: CanvasLayer = $TitleScreen
@onready var _summary: CanvasLayer = $SummaryScreen


func _ready() -> void:
	_title.start_pressed.connect(_on_start_pressed)
	_summary.play_again.connect(_on_play_again_pressed)
	_shop.session_completed.connect(_on_session_completed)
	_hud.visible = false


func _on_start_pressed() -> void:
	_hud.visible = true
	_shop.start_session()


func _on_session_completed(coins_earned: int, customers_served: int) -> void:
	_hud.set_progress_visible(false)
	_summary.open(coins_earned, customers_served)


func _on_play_again_pressed() -> void:
	_summary.close()
	_hud.set_coins(0)
	_shop.start_session()
