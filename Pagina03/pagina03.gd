extends Node2D

var last_tap_ms := {"agua": 0, "balanca": 0}
var preview_volume_db := {"agua": 0.0, "balanca": 0.0}

func _ready() -> void:
	BookAudio.enter_page(3)
	BookAudio.bind_narration_button($"Button Narração")
	$"Button Anterior".pressed.connect(_on_previous_pressed)
	$"Button Proximo".pressed.connect(_on_next_pressed)
	$"Video Agua".gui_input.connect(_on_video_gui_input.bind("agua"))
	$"Video Balanca".gui_input.connect(_on_video_gui_input.bind("balanca"))
	_prepare_video_preview($"Video Agua", "agua")
	_prepare_video_preview($"Video Balanca", "balanca")

func _on_previous_pressed() -> void:
	BookAudio.play_button_sound("anterior")
	get_tree().change_scene_to_file("res://Pagina02/pagina02.tscn")

func _on_next_pressed() -> void:
	BookAudio.play_button_sound("proximo")
	get_tree().change_scene_to_file("res://Pagina04/pagina04.tscn")

func _prepare_video_preview(player: VideoStreamPlayer, video_id: String) -> void:
	preview_volume_db[video_id] = player.volume_db
	player.volume_db = -80.0
	player.play()
	await get_tree().create_timer(0.08).timeout
	if not is_instance_valid(player):
		return
	player.paused = true
	player.volume_db = preview_volume_db[video_id]

func _on_video_gui_input(event: InputEvent, video_id: String) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if event.double_click:
			_play_video(video_id)
		else:
			_register_tap(video_id)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch and event.pressed:
		_register_tap(video_id)
		get_viewport().set_input_as_handled()

func _register_tap(video_id: String) -> void:
	var now := Time.get_ticks_msec()
	var previous: int = last_tap_ms[video_id]
	if previous != 0 and now - previous <= 450:
		last_tap_ms[video_id] = 0
		_play_video(video_id)
	else:
		last_tap_ms[video_id] = now

func _play_video(video_id: String) -> void:
	var player: VideoStreamPlayer = $"Video Agua" if video_id == "agua" else $"Video Balanca"
	player.paused = false
	player.stop()
	player.volume_db = preview_volume_db[video_id]
	player.play()
