extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_play_pressed() -> void:
	SceneTransition.change_scene("res://Scenes/cut_scene.tscn")

func _on_exit_pressed() -> void:
	get_tree().quit()

func _on_sfx_pressed():
	global.sfx = false if global.sfx else true

func _on_music_pressed():
	global.music = false if global.music else true

func _on_credits_pressed():
	SceneTransition.change_scene("res://Scenes/credits.tscn")
