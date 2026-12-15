extends CanvasLayer

@onready var _coin_label: Label = $Root/CoinPanel/CoinRow/CoinLabel
@onready var _prompt_panel: PanelContainer = $Root/PromptCenter/PromptPanel

var _coins: int = 0


func _ready() -> void:
	set_coins(0)


func set_coins(value: int) -> void:
	_coins = value
	_coin_label.text = str(_coins)


func add_coins(amount: int) -> void:
	set_coins(_coins + amount)


func set_prompt_visible(value: bool) -> void:
	_prompt_panel.visible = value
