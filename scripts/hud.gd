extends CanvasLayer

@onready var _coin_label: Label = $Root/CoinPanel/CoinRow/CoinLabel
@onready var _prompt_panel: PanelContainer = $Root/PromptCenter/PromptPanel
@onready var _progress_panel: PanelContainer = $Root/ProgressPanel
@onready var _progress_label: Label = $Root/ProgressPanel/ProgressLabel

var _coins: int = 0


func _ready() -> void:
	set_coins(0)
	set_progress_visible(false)


func set_coins(value: int) -> void:
	_coins = value
	_coin_label.text = str(_coins)


func add_coins(amount: int) -> void:
	set_coins(_coins + amount)


func set_prompt_visible(value: bool) -> void:
	_prompt_panel.visible = value


func set_progress(current: int, total: int) -> void:
	_progress_label.text = "Pelanggan %d/%d" % [current, total]


func set_progress_visible(value: bool) -> void:
	_progress_panel.visible = value
