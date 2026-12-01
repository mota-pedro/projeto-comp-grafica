extends Node2D

const CUP_POSITION := Vector2(384, 650)
const DROP_RADIUS := 125.0

var object_start_positions := {
	"cortica": Vector2(190, 650),
	"pedra": Vector2(578, 650),
}
var dragging_id := ""
var drag_offset := Vector2.ZERO
var pointer_index := -1
var active_video_id := ""

func _ready() -> void:
	BookAudio.enter_page(4, 1)
	BookAudio.bind_narration_button($"Button Narração")
	$"Button Anterior".pressed.connect(_on_previous_pressed)
	$"Button Proximo".pressed.connect(_on_next_pressed)
	$Cortica.input_event.connect(_on_draggable_input_event.bind("cortica"))
	$Pedra.input_event.connect(_on_draggable_input_event.bind("pedra"))
	$"Video Agua".finished.connect(_on_video_finished.bind("agua"))
	$"Video Cortica".finished.connect(_on_video_finished.bind("cortica"))

func _on_previous_pressed() -> void:
	BookAudio.play_button_sound("anterior")
	get_tree().change_scene_to_file("res://Pagina03/pagina03.tscn")

func _on_next_pressed() -> void:
	BookAudio.play_button_sound("proximo")
	get_tree().change_scene_to_file("res://Pagina05/pagina05.tscn")

func _on_draggable_input_event(_viewport: Node, event: InputEvent, _shape_index: int, object_id: String) -> void:
	if active_video_id != "" or dragging_id != "":
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_start_drag(object_id, event.position, -1)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch and event.pressed:
		_start_drag(object_id, event.position, event.index)
		get_viewport().set_input_as_handled()

func _start_drag(object_id: String, pointer_position: Vector2, touch_index: int) -> void:
	dragging_id = object_id
	pointer_index = touch_index
	var object := _get_object(object_id)
	drag_offset = object.position - pointer_position
	object.z_index = 10

func _input(event: InputEvent) -> void:
	if dragging_id == "":
		return
	if event is InputEventMouseMotion and pointer_index == -1:
		_get_object(dragging_id).position = event.position + drag_offset
	elif event is InputEventScreenDrag and event.index == pointer_index:
		_get_object(dragging_id).position = event.position + drag_offset
	elif event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT and pointer_index == -1:
		_finish_drag(event.position)
	elif event is InputEventScreenTouch and not event.pressed and event.index == pointer_index:
		_finish_drag(event.position)

func _finish_drag(pointer_position: Vector2) -> void:
	var object_id := dragging_id
	var object := _get_object(object_id)
	var drop_position := pointer_position + drag_offset
	dragging_id = ""
	pointer_index = -1
	if drop_position.distance_to(CUP_POSITION) <= DROP_RADIUS:
		object.position = CUP_POSITION
		var video_id := "cortica" if object_id == "cortica" else "agua"
		_play_video(video_id)
	else:
		_return_object(object_id)
	get_viewport().set_input_as_handled()

func _play_video(video_id: String) -> void:
	active_video_id = video_id
	var player: VideoStreamPlayer = $"Video Cortica" if video_id == "cortica" else $"Video Agua"
	player.visible = true
	player.stop()
	player.play()

func _on_video_finished(video_id: String) -> void:
	var player: VideoStreamPlayer = $"Video Cortica" if video_id == "cortica" else $"Video Agua"
	player.stop()
	player.visible = false
	var object_id := "cortica" if video_id == "cortica" else "pedra"
	_return_object(object_id)
	active_video_id = ""

func _return_object(object_id: String) -> void:
	var object := _get_object(object_id)
	object.z_index = 2
	var tween := create_tween()
	tween.tween_property(object, "position", object_start_positions[object_id], 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _get_object(object_id: String) -> Area2D:
	return $Cortica if object_id == "cortica" else $Pedra
