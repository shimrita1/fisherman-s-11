extends CharacterBody2D

const SPEED = 200
var speedFake = 20
var isInLOS = false
var roam_zone = null
var lastposition
@export var player : Node2D
@onready var nav_agent := $NavigationAgent2D as NavigationAgent2D

func _ready():
	if not player: player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	if velocity.x != 0:
		$Fishtemp.flip_h = velocity.x > 0

	if nav_agent.is_navigation_finished():
		velocity = Vector2.ZERO
		return

	var dir = to_local(nav_agent.get_next_path_position()).normalized()
	velocity = dir * speedFake
	move_and_slide()

	if roam_zone:
		var clamped = roam_zone.clamp_point(global_position)
		if global_position != clamped:
			global_position = clamped
			isInLOS = false
			nav_agent.target_position = global_position

func makepath() -> void:
	var map := nav_agent.get_navigation_map()
	if NavigationServer2D.map_get_iteration_id(map) == 0:
		return

	var player_in_zone = not roam_zone or roam_zone.clamp_point(player.global_position).is_equal_approx(player.global_position)
	if isInLOS and player_in_zone:
		speedFake = SPEED
		nav_agent.target_position = player.global_position
	else:
		speedFake = 100
		if roam_zone and (nav_agent.is_navigation_finished() or not nav_agent.is_target_reachable() or nav_agent.target_position == Vector2.ZERO):
			var target = roam_zone.get_random_point()
			nav_agent.target_position = NavigationServer2D.map_get_closest_point(map, target)

func _on_timer_timeout():
	if position == lastposition:
		nav_agent.target_position = player.global_position
	lastposition = position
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
