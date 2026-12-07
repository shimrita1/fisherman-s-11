extends CharacterBody2D

#chasing and roaming stuff
const SPEED = 200
var speedFake = 20
var isInLOS = false

#stuck checking stuff
var stuck_timer = 0.0
var last_pos = Vector2.ZERO
var stuckFlag = false

#everything else
var roam_zone = null
@export var player : Node2D
@onready var nav_agent := $NavigationAgent2D as NavigationAgent2D

func _ready():
	if not player: player = get_tree().get_first_node_in_group("player")
	last_pos = global_position

func _physics_process(delta: float) -> void:
#	fliping the sprite
	if velocity.x != 0:
		$Fishtemp.flip_h = velocity.x > 0


	var dir = to_local(nav_agent.get_next_path_position()).normalized()
	velocity = dir * speedFake
	move_and_slide()
	if roam_zone:
		global_position = roam_zone.clamp_point(global_position)

#	reseting path if path is leading to 0, 0
	if nav_agent.target_position == Vector2.ZERO:
		nav_agent.target_position = global_position

#	stuck handling
	if nav_agent.is_navigation_finished():
		stuck_timer = 0.0
		last_pos = global_position
	else:
		stuck_timer += delta
		if stuck_timer >= 1.0:
			if global_position.distance_to(last_pos) < 10.0:
				stuckFlag = true
				makepath()
			last_pos = global_position
			stuck_timer = 0.0

func makepath() -> void:
#	chack if map loaded yet
	var map = nav_agent.get_navigation_map()
	if NavigationServer2D.map_get_iteration_id(map) == 0:
		return

#	check whether to chase the player or to roam and making the path
	var player_in_zone = not roam_zone or roam_zone.overlaps_body(player)
	if isInLOS and player_in_zone:
		speedFake = SPEED
		nav_agent.target_position = roam_zone.clamp_point(player.global_position) if roam_zone else player.global_position
	else:
		speedFake = 100
		if roam_zone and (nav_agent.is_navigation_finished() or not nav_agent.is_target_reachable()) or stuckFlag:
			var target = roam_zone.get_random_point()
			nav_agent.target_position = NavigationServer2D.map_get_closest_point(nav_agent.get_navigation_map(), target)
			stuckFlag = false

func _on_timer_timeout():
	makepath()

func _on_detection_zone_body_entered(body):
	if body.is_in_group("player"):
		isInLOS = true
		makepath()

func _on_detection_zone_body_exited(body):
	if body.is_in_group("player"):
		isInLOS = false
		makepath()
