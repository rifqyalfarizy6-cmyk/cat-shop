extends CanvasLayer

@onready var _coin_label: Label = $Root/CoinPanel/CoinRow/CoinLabel
@onready var _prompt_panel: PanelContainer = $Root/PromptCenter/PromptPanel
@onready var _progress_panel: PanelContainer = $Root/ProgressPanel
@onready var _progress_label: Label = $Root/ProgressPanel/ProgressLabel
@onready var _level_label: Label = $Root/LevelPanel/LevelLabel
@onready var _star_label: Label = $Root/StarPanel/StarRow/StarLabel
@onready var _combo_label: Label = $Root/ComboPanel/ComboLabel
@onready var _banner_panel: PanelContainer = $Root/BannerPanel
@onready var _banner_label: Label = $Root/BannerPanel/BannerLabel
@onready var _heart_icons: Array[TextureRect] = [
	$Root/HeartPanel/HeartRow/Heart1,
	$Root/HeartPanel/HeartRow/Heart2,
	$Root/HeartPanel/HeartRow/Heart3,
]
@onready var _tutorial_panel: PanelContainer = $Root/TutorialPanel
@onready var _tutorial_label: Label = $Root/TutorialPanel/TutorialLabel

var _coins: int = 0
var _stars: int = 0
var _hearts: int = 3
var _combo: int = 0
var _level: int = 1
var _banner_seq: int = 0


func _ready() -> void:
	set_coins(0)
	set_stars(0)
	set_hearts(3)
	set_combo(0)
	set_level(1)
	set_progress_visible(false)
	set_tutorial_visible(false)
	_banner_panel.visible = false


func set_coins(value: int) -> void:
	_coins = value
	_coin_label.text = str(_coins)


func add_coins(amount: int) -> void:
	set_coins(_coins + amount)


func set_stars(value: int) -> void:
	_stars = value
	_star_label.text = str(_stars)


func add_stars(amount: int) -> void:
	set_stars(_stars + amount)


func set_hearts(value: int) -> void:
	_hearts = value
	for i in _heart_icons.size():
		_heart_icons[i].visible = i < _hearts


func set_combo(value: int) -> void:
	_combo = value
	_combo_label.text = "Kombo %d" % _combo


func set_level(value: int) -> void:
	_level = value
	_level_label.text = "Lv %d" % _level


func show_banner(text: String, seconds: float = 2.0) -> void:
	_banner_seq += 1
	var seq := _banner_seq
	_banner_label.text = text
	_banner_panel.visible = true
	if seconds <= 0.0:
		return
	await get_tree().create_timer(seconds).timeout
	if is_inside_tree() and seq == _banner_seq:
		_banner_panel.visible = false


func hide_banner() -> void:
	_banner_seq += 1
	_banner_panel.visible = false


func set_tutorial(text: String) -> void:
	_tutorial_label.text = text


func set_tutorial_visible(value: bool) -> void:
	_tutorial_panel.visible = value


func set_prompt_visible(value: bool) -> void:
	_prompt_panel.visible = value


func set_progress(current: int) -> void:
	_progress_label.text = "Pelanggan %d" % current


func set_progress_visible(value: bool) -> void:
	_progress_panel.visible = value
