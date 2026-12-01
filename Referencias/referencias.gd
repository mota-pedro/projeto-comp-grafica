extends Node2D

func _ready() -> void:
	BookAudio.enter_page(6)
	BookAudio.bind_narration_button($"Button Narração")
	$"Button Anterior".pressed.connect(_on_previous_pressed)
	$"Button Proximo".pressed.connect(_on_next_pressed)

func _on_previous_pressed() -> void:
	BookAudio.play_button_sound("anterior")
	get_tree().change_scene_to_file("res://Pagina05/pagina05.tscn")

func _on_next_pressed() -> void:
	BookAudio.play_button_sound("proximo")
	get_tree().change_scene_to_file("res://Contracapa/contracapa.tscn")
