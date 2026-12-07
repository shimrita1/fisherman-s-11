extends CharacterBody2D

#chasing and roaming stuff
const SPEED = 200
var speedFake = 20
var isInLOS = false
var is_chasing = false
var last_chase_pos = Vector2.INF

#stuck checking stuff
var stuck_timer = 0.0
var last_pos = Vector2.ZERO
var stuckFlag = false

#everything else
var roam_zone = null
var base_sprite_offset = Vector2.ZERO
var base_col_offset = Vector2.ZERO
var base_col_rot = 0.0

@export var player : Node2D
@onready var nav_agent := $NavigationAgent2D as NavigationAgent2D
@onready var col := $CollisionShape2D as CollisionShape2D

func _ready():
	if not player: player = get_tree().get_first_node_in_group("player")

	last_pos = global_position
	base_sprite_offset = $Fishtemp.position
	base_col_offset = col.position
	base_col_rot = col.rotation

	if has_node("Timer"):
		$Timer.wait_time = max($Timer.wait_time, 0.25) + randf_range(0.0, 0.1)

func _physics_process(delta: float) -> void:
	if NavigationServer2D.map_get_iteration_id(nav_agent.get_navigation_map()) == 0:
		return

	# resetting path if path is leading to 0, 0
	if nav_agent.target_position == Vector2.ZERO:
		nav_agent.target_position = global_position

	if nav_agent.is_navigation_finished():
		velocity = Vector2.ZERO
		stuck_timer = 0.0
		last_pos = global_position
		$Fishtemp.rotation = lerp_angle($Fishtemp.rotation, 0.0, 10.0 * delta)
		_sync_collision()
		return

	var was_inside_zone = roam_zone and roam_zone.clamp_point(global_position).is_equal_approx(global_position)

	var dir = to_local(nav_agent.get_next_path_position()).normalized()
	velocity = dir * speedFake
	if roam_zone and not is_chasing and was_inside_zone:
		global_position = roam_zone.clamp_point(global_position)

	move_and_slide()

	_update_sprite_and_collision(delta)

	# stuck handling
	stuck_timer += delta
	if stuck_timer >= 1.0:
		if global_position.distance_to(last_pos) < 10.0:
			stuckFlag = true
			makepath()
		last_pos = global_position
		stuck_timer = 0.0

# sprite and collision box ---------------------------------------------------------
func _update_sprite_and_collision(delta: float) -> void:
	if velocity.length() > 5.0:
		var old_flip = $Fishtemp.flip_h
		if velocity.x > 5.0:
			$Fishtemp.flip_h = true
		elif velocity.x < -5.0:
			$Fishtemp.flip_h = false

		if $Fishtemp.flip_h != old_flip:
			$Fishtemp.rotation = -$Fishtemp.rotation
		var target_rot = velocity.angle() if $Fishtemp.flip_h else wrapf(velocity.angle() - PI, -PI, PI)
		$Fishtemp.rotation = lerp_angle($Fishtemp.rotation, target_rot, 12.0 * delta)
	_sync_collision()

func _sync_collision() -> void:
	var s_offset = base_sprite_offset
	var c_offset = base_col_offset
	if $Fishtemp.flip_h:
		s_offset.x = -s_offset.x
		c_offset.x = -c_offset.x

	$Fishtemp.position = s_offset.rotated($Fishtemp.rotation)
	col.position = c_offset.rotated($Fishtemp.rotation)
	col.rotation = base_col_rot + $Fishtemp.rotation
# -----------------------------------------------------------------------------------

func makepath() -> void:
	# check if map loaded yet
	var map = nav_agent.get_navigation_map()
	if NavigationServer2D.map_get_iteration_id(map) == 0:
		return

	# check whether to chase the player or to roam and making the path
	if isInLOS:
		speedFake = SPEED
		var target = player.global_position
		if not is_chasing or stuckFlag or target.distance_to(last_chase_pos) > 16.0:
			is_chasing = true
			last_chase_pos = target
			nav_agent.target_position = target
		stuckFlag = false
	else:
		var was_chasing = is_chasing
		is_chasing = false
		last_chase_pos = Vector2.INF
		speedFake = 100
		if roam_zone and (was_chasing or nav_agent.is_navigation_finished() or not nav_agent.is_target_reachable() or stuckFlag):
			var target = roam_zone.get_random_point()
			nav_agent.target_position = NavigationServer2D.map_get_closest_point(map, target)
			stuckFlag = false

func _on_bite_hitbox_body_entered(body):
	if body.is_in_group("player"):
		global.playerishit = true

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
