extends CharacterBody2D

const SPEED = 200
var speedFake = 20
var isInLOS = false
var roam_zone = null
@export var player : Node2D
@onready var nav_agent := $NavigationAgent2D as NavigationAgent2D

func _ready():
	if not player: player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	if velocity.x != 0:
		$Fishtemp.flip_h = velocity.x > 0
	var dir = to_local(nav_agent.get_next_path_position()).normalized()
	velocity = dir * speedFake
	move_and_slide()
	if roam_zone:
		global_position = roam_zone.clamp_point(global_position)

func makepath() -> void:
	if isInLOS:
		speedFake = SPEED
		nav_agent.target_position = roam_zone.clamp_point(player.global_position) if roam_zone else player.global_position
	else:
		speedFake = 100
		if roam_zone and (nav_agent.is_navigation_finished() or not nav_agent.is_target_reachable()):
			var target = roam_zone.get_random_point()
			nav_agent.target_position = NavigationServer2D.map_get_closest_point(nav_agent.get_navigation_map(), target)

func _on_timer_timeout():
	makepath()

func _on_detection_zone_body_entered(body):
	if body.is_in_group("player"):
		isInLOS = true

func _on_detection_zone_body_exited(body):
	if body.is_in_group("player"):
		isInLOS = false

func _on_bite_hitbox_body_entered(body):
	if body.is_in_group("player"):
		global.playerHP -= 1
