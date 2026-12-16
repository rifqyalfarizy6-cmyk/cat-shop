extends Node2D

const Records = preload("res://scripts/records.gd")
const GAMEPLAY_MUSIC: AudioStreamWAV = preload("res://assets/audio/gameplay_music.wav")
const UI_CLICK: AudioStreamWAV = preload("res://assets/audio/ui_click.wav")
const CUSTOMER_BELL: AudioStreamWAV = preload("res://assets/audio/customer_bell.wav")
const LOVE_CHIME: AudioStreamWAV = preload("res://assets/audio/love_chime.wav")
const ANSWER_CORRECT: AudioStreamWAV = preload("res://assets/audio/answer_correct.wav")
const ANSWER_WRONG: AudioStreamWAV = preload("res://assets/audio/answer_wrong.wav")
const COIN_REWARD: AudioStreamWAV = preload("res://assets/audio/coin_reward.wav")

@onready var _shop: Node2D = $Shop
@onready var _hud = $HUD
@onready var _title: CanvasLayer = $TitleScreen
@onready var _summary: CanvasLayer = $SummaryScreen
@onready var _music: AudioStreamPlayer = $AudioManager/Music
@onready var _sfx: Array[AudioStreamPlayer] = [
	$AudioManager/Sfx0,
	$AudioManager/Sfx1,
	$AudioManager/Sfx2,
	$AudioManager/Sfx3,
]
@onready var _transaction_panel: Node = $TransactionPanel

var _next_sfx: int = 0


func _ready() -> void:
	_title.start_pressed.connect(_on_start_pressed)
	_title.ui_action.connect(_play_ui_click)
	_summary.play_again.connect(_on_play_again_pressed)
	_shop.session_completed.connect(_on_session_completed)
	_shop.customer_arrived.connect(_play_customer_bell)
	_shop.customer_browsing.connect(_play_love_chime)
	_transaction_panel.answer_wrong.connect(_on_answer_wrong)
	_transaction_panel.transaction_completed.connect(_on_transaction_completed_sound)
	_transaction_panel.help_requested.connect(_play_ui_click)
	var music_stream := GAMEPLAY_MUSIC.duplicate() as AudioStreamWAV
	music_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	_music.stream = music_stream
	_music.play()
	_hud.visible = false
	_refresh_title_record(Records.load_records())


func _unhandled_input(event: InputEvent) -> void:
	if (
		not _title.visible
		and event is InputEventKey
		and event.pressed
		and not event.echo
		and event.physical_keycode == KEY_ESCAPE
	):
		get_viewport().set_input_as_handled()
		_title.show_exit_confirm(true)


func _refresh_title_record(record: Dictionary) -> void:
	_title.set_record_text("Rekor: %d pelanggan" % int(record.get("best_customers", 0)))


func _on_start_pressed() -> void:
	_music.play()
	_hud.visible = true
	_shop.start_session()


func _on_session_completed(coins_earned: int, customers_served: int, stars: int, perfect: int, best_combo: int = 0, _level: int = 1) -> void:
	_music.stop()
	_hud.set_progress_visible(false)
	var record := Records.submit(coins_earned, customers_served, stars, perfect, best_combo)
	_refresh_title_record(record)
	_summary.open(coins_earned, customers_served, stars, perfect, best_combo, record)


func _on_play_again_pressed() -> void:
	_summary.close()
	_music.play()
	_hud.set_coins(0)
	_hud.set_stars(0)
	_shop.start_session()


func _play_sfx(stream: AudioStream) -> void:
	var player := _sfx[_next_sfx]
	_next_sfx = (_next_sfx + 1) % _sfx.size()
	player.stream = stream
	player.play()


func _play_ui_click() -> void:
	_play_sfx(UI_CLICK)


func _play_customer_bell() -> void:
	_play_sfx(CUSTOMER_BELL)


func _play_love_chime() -> void:
	_play_sfx(LOVE_CHIME)


func _on_answer_wrong(_attempts: int) -> void:
	_play_sfx(ANSWER_WRONG)


func _on_transaction_completed_sound(_amount: int, _attempts: int = 1) -> void:
	_play_sfx(ANSWER_CORRECT)
	_play_sfx(COIN_REWARD)
