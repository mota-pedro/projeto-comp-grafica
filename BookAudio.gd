extends Node

const PAGE_AUDIO := {
	1: preload("res://Assets/pagina1.wav"),
	2: preload("res://Assets/pagina2.wav"),
	3: preload("res://Assets/pagina3.wav"),
	4: preload("res://Assets/pagina4.wav"),
	5: preload("res://Assets/pagina5.wav"),
	6: preload("res://Assets/pagina6.wav"),
	7: preload("res://Assets/pagina7.wav"),
}
const STATE_AUDIO := {
	2: [
		preload("res://Assets/pagina2text1.wav"),
		preload("res://Assets/pagina2text2.wav"),
		preload("res://Assets/pagina2text3.wav"),
	],
	4: [
		preload("res://Assets/pagina4text1.wav"),
	],
	5: [
		preload("res://Assets/pagina5text1.wav"),
		preload("res://Assets/pagina5text2.wav"),
		preload("res://Assets/pagina5text3.wav"),
	],
}
const BUTTON_AUDIO := {
	"anterior": preload("res://Assets/anterior.wav"),
	"proximo": preload("res://Assets/proximo.wav"),
	"inicio": preload("res://Assets/voltar_inicio.wav"),
	"desligar": preload("res://Assets/deslig_narracao.wav"),
}
const BUTTON_ICON_ON: Texture2D = preload("res://Assets/Botão Narração.png")
const BUTTON_ICON_OFF: Texture2D = preload("res://Assets/Botão Ligar Narração.png")

var narration_enabled := true
var current_page := 0
var state_count := 0
var current_state := 0
var narration_request_id := 0
var pending_segments: Array[AudioStream] = []
var narration_player: AudioStreamPlayer
var button_player: AudioStreamPlayer

func _ready() -> void:
	narration_player = AudioStreamPlayer.new()
	narration_player.name = "NarrationPlayer"
	narration_player.finished.connect(_on_narration_finished)
	add_child(narration_player)
	button_player = AudioStreamPlayer.new()
	button_player.name = "ButtonPlayer"
	add_child(button_player)

func enter_page(page_number: int, page_state_count: int = 0) -> void:
	current_page = page_number
	state_count = page_state_count
	current_state = 1 if state_count > 0 else 0
	_restart_current_page()

func set_page_state(state_number: int) -> void:
	if state_count == 0:
		return
	current_state = clampi(state_number, 1, state_count)
	_play_state_from_start()

func advance_page_state() -> void:
	if current_state >= state_count:
		return
	current_state += 1
	_play_state_from_start()

func toggle_narration() -> void:
	narration_enabled = not narration_enabled
	if narration_enabled:
		_restart_current_page()
	else:
		narration_request_id += 1
		pending_segments.clear()
		narration_player.stop()
		play_button_sound("desligar")

func bind_narration_button(button: Button) -> void:
	button.icon = BUTTON_ICON_ON if narration_enabled else BUTTON_ICON_OFF
	button.pressed.connect(_on_narration_button_pressed.bind(button))

func _on_narration_button_pressed(button: Button) -> void:
	toggle_narration()
	if is_instance_valid(button):
		button.icon = BUTTON_ICON_ON if narration_enabled else BUTTON_ICON_OFF

func play_button_sound(sound_name: String) -> void:
	var stream: AudioStream = BUTTON_AUDIO.get(sound_name)
	if stream == null:
		return
	button_player.stop()
	button_player.stream = stream
	button_player.play()

func _restart_current_page() -> void:
	narration_request_id += 1
	var request_id := narration_request_id
	pending_segments.clear()
	narration_player.stop()
	if not narration_enabled or current_page == 0:
		return
	var page_stream: AudioStream = PAGE_AUDIO.get(current_page)
	if state_count > 0:
		var states: Array = STATE_AUDIO.get(current_page, [])
		if current_state > 0 and current_state <= states.size():
			pending_segments.append(states[current_state - 1])
	if page_stream == null:
		_on_narration_finished()
		return
	narration_player.stream = page_stream
	await get_tree().create_timer(2.0).timeout
	if request_id != narration_request_id or not narration_enabled:
		return
	narration_player.play()

func _play_state_from_start() -> void:
	narration_request_id += 1
	pending_segments.clear()
	narration_player.stop()
	if not narration_enabled:
		return
	var states: Array = STATE_AUDIO.get(current_page, [])
	if current_state < 1 or current_state > states.size():
		return
	narration_player.stream = states[current_state - 1]
	narration_player.play()

func _on_narration_finished() -> void:
	if not narration_enabled or pending_segments.is_empty():
		return
	narration_player.stream = pending_segments.pop_front()
	narration_player.play()
