extends Node2D

func _ready() -> void:
	BookAudio.enter_page(1)
	BookAudio.bind_narration_button($"Button Narração")
	$"Button Proximo".pressed.connect(_on_next_pressed)

func _on_next_pressed() -> void:
	BookAudio.play_button_sound("proximo")
	get_tree().change_scene_to_file("res://Pagina02/pagina02.tscn")
