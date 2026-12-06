extends CharacterBody2D

@export var SPEED = 200
var isInLOS = false
@export var player : Node2D
@onready var nav_agent := $NavigationAgent2D as NavigationAgent2D

func _ready():
	if not player: player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	if isInLOS:
		var dir = to_local(nav_agent.get_next_path_position()).normalized()
		velocity = dir * SPEED
		move_and_slide()

func makepath() -> void:
	nav_agent.target_position = player.global_position
	print("Player: ", player.global_position, " | Reachable: ", nav_agent.is_target_reachable())

func _on_timer_timeout():
	makepath()

func _on_detection_zone_body_entered(body):
	if body.is_in_group("player"):
		isInLOS = true

func _on_detection_zone_body_exited(body):
	if body.is_in_group("player"):
		isInLOS = false
