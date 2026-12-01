extends Node2D

func _ready() -> void:
	BookAudio.enter_page(7)
	BookAudio.bind_narration_button($"Button Narração")
	$"Button Anterior".pressed.connect(_on_previous_pressed)
	$"Button Inicio".pressed.connect(_on_home_pressed)

func _on_previous_pressed() -> void:
	BookAudio.play_button_sound("anterior")
	get_tree().change_scene_to_file("res://Referencias/referencias.tscn")

func _on_home_pressed() -> void:
	BookAudio.play_button_sound("inicio")
	get_tree().change_scene_to_file("res://Capa/capa.tscn")
