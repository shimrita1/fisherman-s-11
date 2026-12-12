class_name AggressiveFish
extends CharacterBody2D

@export var hearts = 3.0
@export var bite_damage: float = 5
@export var bite_knockback: float = 520.0
@export var ragegain = 10
@export var moneygain = 5
var isdead = false

#chasing and roaming stuff
@export var SPEED = 200
@export var roam_speed: float = 100.0
var speedFake = 100
var isInLOS = false
var is_chasing = false
var last_chase_pos = Vector2.INF

#stuck checking stuff
var stuck_timer = 0.0
var last_pos = Vector2.ZERO
var stuckFlag = false

#everything else
var roam_zone = null
var hit_cooldown = 0.0
@export var knockback_taken: float = 500.0
@export var player : Node2D
@onready var nav_agent := $NavigationAgent2D as NavigationAgent2D
@onready var detection_zone := $"detection zone" as Area2D
@onready var body_shape := $CollisionShape2D as CollisionShape2D
@onready var bite_hitbox := $"bite hitbox" as Area2D
@onready var bite_hitbox_shape := $"bite hitbox/CollisionShape2D" as CollisionShape2D
var is_stuck_in_net = false

var sprite_pivot_y: float = 0.0
var body_shape_base_y: float = 0.0
var body_shape_base_rot: float = 0.0
var bite_hitbox_base_y: float = 0.0
var bite_hitbox_base_rot: float = 0.0
var bite_shape_base_y: float = 0.0
var bite_shape_base_rot: float = 0.0

@export var bite_sound_effect: AudioStream
@onready var bite_audio_player := AudioStreamPlayer.new()

func _ready():
	if not player: player = get_tree().get_first_node_in_group("player")
	last_pos = global_position

	sprite_pivot_y = $AnimatedSprite2D.position.y + ($AnimatedSprite2D.offset.y * $AnimatedSprite2D.scale.y if $AnimatedSprite2D.centered else 0.0)
	body_shape_base_y = body_shape.position.y
	body_shape_base_rot = body_shape.rotation
	bite_hitbox_base_y = bite_hitbox.position.y
	bite_hitbox_base_rot = bite_hitbox.rotation
	bite_shape_base_y = bite_hitbox_shape.position.y
	bite_shape_base_rot = bite_hitbox_shape.rotation
	
	add_child(bite_audio_player)
	bite_audio_player.stream = bite_sound_effect

	_update_flip_and_zones()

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

	# resetting path if path is leading to 0, 0
	if nav_agent.target_position == Vector2.ZERO:
		nav_agent.target_position = global_position

	if nav_agent.is_navigation_finished():
		velocity = Vector2.ZERO
		stuck_timer = 0.0
		last_pos = global_position
		var level_rot = PI if abs(wrapf(rotation, -PI, PI)) > PI / 2.0 else 0.0
		rotation = lerp_angle(rotation, level_rot, 10.0 * delta)
		_update_flip_and_zones()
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
	_update_flip_and_zones()

	# stuck handling
	stuck_timer += delta
	if stuck_timer >= 1.0:
		if global_position.distance_to(last_pos) < 10.0:
			stuckFlag = true
			makepath()
		last_pos = global_position
		stuck_timer = 0.0

func _update_flip_and_zones() -> void:
	var angle_abs = abs(wrapf(rotation, -PI, PI))
	if angle_abs > PI / 2.0 + 0.15:
		$AnimatedSprite2D.flip_v = true
	elif angle_abs < PI / 2.0 - 0.15:
		$AnimatedSprite2D.flip_v = false

	var flip_sign = -1.0 if $AnimatedSprite2D.flip_v else 1.0
	body_shape.position.y = sprite_pivot_y + (body_shape_base_y - sprite_pivot_y) * flip_sign
	body_shape.rotation = body_shape_base_rot * flip_sign
	bite_hitbox.position.y = sprite_pivot_y + (bite_hitbox_base_y - sprite_pivot_y) * flip_sign
	bite_hitbox.rotation = bite_hitbox_base_rot * flip_sign
	bite_hitbox_shape.position.y = bite_shape_base_y * flip_sign
	bite_hitbox_shape.rotation = bite_shape_base_rot * flip_sign

	detection_zone.global_rotation = 0.0

func makepath() -> void:
	# check if map loaded yet
	if isdead or not is_inside_tree():
		return
	var map = nav_agent.get_navigation_map()
	if not map.is_valid() or not (map in NavigationServer2D.get_maps()) or NavigationServer2D.map_get_iteration_id(map) == 0:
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
	velocity = (knockbackdir * knockback_taken) if weapon == "hand" else (knockbackdir * (knockback_taken - 90))
	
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

func _on_bite_hitbox_body_entered(body):
	if isdead:
		return

	if body.is_in_group("player"):
		$AnimatedSprite2D.play("bite")
		if global.sfx:
			if not bite_audio_player.is_playing():
				bite_audio_player.play()
		body.takebite(global_position, bite_knockback, bite_damage)
		await get_tree().create_timer(0.15).timeout
		$AnimatedSprite2D.play("default")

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
