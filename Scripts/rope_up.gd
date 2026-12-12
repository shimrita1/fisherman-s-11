extends Node2D

var is_in_hitbox = false

func _process(delta):
	if is_in_hitbox:
		if Input.is_action_just_pressed("rope_up"):
			global.money += global.money_this_round
			SceneTransition.change_scene("res://Scenes/shop.tscn")

func _on_collision_rope_body_entered(body):
	if body.is_in_group("player"):
		is_in_hitbox = true

func _on_collision_rope_body_exited(body):
	if body.is_in_group("player"):
		is_in_hitbox = false
