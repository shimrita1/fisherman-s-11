class_name PassiveFish
extends CharacterBody2D

@export var hearts = 3.0
var isdead = false

#chasing and roaming stuff
@export var SPEED = 200
@export var roam_speed: float = 100.0
@export var flee_duration: float = 1.5
@export var ragegain = 5.0
@export var moneygain = 5.0
var speedFake = 100
var isInLOS = false
var is_chasing = false
var last_chase_pos = Vector2.INF
var flee_timer := 0.0

#stuck checking stuff
var stuck_timer = 0.0
var last_pos = Vector2.ZERO
var stuckFlag = false

#everything else
var roam_zone = null
var hit_cooldown = 0.0
@export var knockbackforce: float = 500.0
@export var player : Node2D
@onready var nav_agent := $NavigationAgent2D as NavigationAgent2D
@onready var detection_zone := $"detection zone" as Area2D
var is_stuck_in_net = false

func _ready():
	if not player: player = get_tree().get_first_node_in_group("player")
	last_pos = global_position

	if has_node("Timer"):
		$Timer.wait_time = max($Timer.wait_time, 0.25) + randf_range(0.0, 0.1)

func _physics_process(delta: float) -> void:
	if isdead:
		move_and_slide()
		return

	if NavigationServer2D.map_get_iteration_id(nav_agent.get_navigation_map()) == 0:
		return

	if hit_cooldown > 0.0:
		hit_cooldown -= delta
		move_and_slide()
		velocity = velocity.move_toward(Vector2.ZERO, 1500.0 * delta)
		return

	if isInLOS:
		flee_timer = flee_duration
	elif flee_timer > 0.0:
		flee_timer -= delta
	
	# resetting path if path is leading to 0, 0
	if nav_agent.target_position == Vector2.ZERO:
		nav_agent.target_position = global_position

	if nav_agent.is_navigation_finished():
		velocity = Vector2.ZERO
		stuck_timer = 0.0
		last_pos = global_position
		var level_rot = PI if abs(wrapf(rotation, -PI, PI)) > PI / 2.0 else 0.0
		rotation = lerp_angle(rotation, level_rot, 10.0 * delta)
		var angle_abs = abs(wrapf(rotation, -PI, PI))
		if angle_abs > PI / 2.0 + 0.15:
			$AnimatedSprite2D.flip_v = true
		elif angle_abs < PI / 2.0 - 0.15:
			$AnimatedSprite2D.flip_v = false
		detection_zone.global_rotation = 0.0
		return

	var was_inside_zone = roam_zone and roam_zone.clamp_point(global_position).is_equal_approx(global_position)

	var dir = global_position.direction_to(nav_agent.get_next_path_position())
	velocity = dir * speedFake
	if roam_zone and not is_chasing and was_inside_zone:
		global_position = roam_zone.clamp_point(global_position)

	if not is_stuck_in_net:
		move_and_slide()

	if velocity.length() > 5.0:
		var target_rot = wrapf(velocity.angle() - PI, -PI, PI) # -PI because sprite faces left by default
		rotation = lerp_angle(rotation, target_rot, 12.0 * delta)
	var angle_abs = abs(wrapf(rotation, -PI, PI))
	if angle_abs > PI / 2.0 + 0.15:
		$AnimatedSprite2D.flip_v = true
	elif angle_abs < PI / 2.0 - 0.15:
		$AnimatedSprite2D.flip_v = false
	detection_zone.global_rotation = 0.0

	# stuck handling
	stuck_timer += delta
	if stuck_timer >= 1.0:
		if global_position.distance_to(last_pos) < 10.0:
			stuckFlag = true
			makepath()
		last_pos = global_position
		stuck_timer = 0.0

func makepath() -> void:
#	check if map loaded yet
	if isdead or not is_inside_tree():
		return
	var map = nav_agent.get_navigation_map()
	if not map.is_valid() or not (map in NavigationServer2D.get_maps()) or NavigationServer2D.map_get_iteration_id(map) == 0:
		return

#	check whether to run from the player or roam and the pathmaking
	if (isInLOS or flee_timer > 0.0) and player:
		speedFake = SPEED
		if not is_chasing or stuckFlag or nav_agent.is_navigation_finished() or player.global_position.distance_to(last_chase_pos) > 64.0:
			is_chasing = true
			last_chase_pos = player.global_position

			var flee_dist = 400.0
			var away_dir = (global_position - player.global_position).normalized()
			if away_dir == Vector2.ZERO:
				away_dir = Vector2.RIGHT

			var space = get_world_2d().direct_space_state
			var exclude_rids: Array[RID] = [get_rid()]
			if player is CollisionObject2D:
				exclude_rids.append(player.get_rid())

			var best_target = NavigationServer2D.map_get_closest_point(map, global_position + away_dir * flee_dist)
			var best_score = -INF

			for angle in [0.0, PI / 4.0, -PI / 4.0, PI / 2.0, -PI / 2.0, PI * 0.75, -PI * 0.75]:
				var dir = away_dir.rotated(angle)
				var candidate = global_position + dir * flee_dist

				# Raycast ahead so we notice walls early
				var query = PhysicsRayQueryParameters2D.create(global_position, candidate, collision_mask, exclude_rids)
				var hit = space.intersect_ray(query)
				if hit:
					candidate = hit.position - dir * 48.0

				var nav_point = NavigationServer2D.map_get_closest_point(map, candidate)
				var dist_from_self = nav_point.distance_to(global_position)
				var dist_from_player = nav_point.distance_to(player.global_position)

				if dist_from_self > 60.0:
					var score = dist_from_player + (0.0 if hit else 200.0)
					if score > best_score:
						best_score = score
						best_target = nav_point

			nav_agent.target_position = best_target
		stuckFlag = false

	else:
		var was_chasing = is_chasing
		is_chasing = false
		last_chase_pos = Vector2.INF
		speedFake = roam_speed
		if roam_zone and (was_chasing or nav_agent.is_navigation_finished() or not nav_agent.is_target_reachable() or stuckFlag):
			var target = roam_zone.get_random_point()
			nav_agent.target_position = NavigationServer2D.map_get_closest_point(map, target)
			stuckFlag = false

func takehit(from_position: Vector2, weapon: String):
	if hit_cooldown > 0.0:
		return
	hit_cooldown = 0.15
	if weapon == "hand":
		hearts -= global.punch_damage * 1.5 if global.is_raged else global.punch_damage
	if weapon == "gun":
		hearts -= global.uzi_damaga * 1.5 if global.is_raged else global.uzi_damaga

	var knockbackdir = (global_position - from_position).normalized()
	if knockbackdir == Vector2.ZERO:
		knockbackdir = Vector2.UP
	velocity = (knockbackdir * knockbackforce) if weapon == "hand" else (knockbackdir * (knockbackforce - 90))
	
	if hearts <= 0:
		die()
		return
	
	$AnimatedSprite2D.modulate = Color("ff4d3c")
	await get_tree().create_timer(0.15).timeout
	$AnimatedSprite2D.modulate = Color.WHITE

func die():
	collision_layer = 0
	isdead = true
	if not global.is_raged:
		global.rage += ragegain
	global.money_this_round += moneygain

	$AnimatedSprite2D.play("death")
	$AnimatedSprite2D.modulate = Color("434343")
	
	var tween = create_tween().set_parallel(true)
	tween.tween_property(self, "velocity", Vector2(0, -50), 0.4)
	tween.tween_property($AnimatedSprite2D, "modulate:a", 0.0, 1.5)

	await tween.finished
	queue_free()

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
