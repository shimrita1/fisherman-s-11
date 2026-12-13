extends Control

var has_triggered = false
var can_press = false

func _ready():
	await get_tree().create_timer(1.5).timeout
	can_press = true

func _input(event: InputEvent) -> void:
	if has_triggered or not can_press:
		return

	if event is InputEventKey or event is InputEventMouseButton:
		if event.is_pressed() and not event.is_echo():
			has_triggered = true
			SceneTransition.change_scene("res://Scenes/main.tscn")
