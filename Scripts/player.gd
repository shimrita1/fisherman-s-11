extends CharacterBody2D

@export var acceleration: float = 2.0
@export var deceleration: float = 4.0

var get_hit_cooldown = 0.0
var shoot_cooldown: float = 0.0
var is_punching = false
var punch_cooldown = 0.6
var is_dead: bool = false
var SPEED = global.swim_speed
var speedadded = false
var is_shooting = false
var is_aiming_net = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var shoot_anim: AnimatedSprite2D = $"animation shoot"
@onready var net_gun_anim: Sprite2D = $"net gun animation"
@onready var col: CollisionShape2D = $CollisionShape2D
@onready var punch_area: Area2D = $"puch area2d"
@onready var raycast: RayCast2D = $"animation shoot/RayCast2D"

@export var aim_line_offset: Vector2 = Vector2(0, -24)
@export var net_line_offset: Vector2 = Vector2(0, -10)
@export var aim_line_length: float = 700.0
@export var rage_drain_rate: float = 10.0 # 100 / 10 so its 10 seconds
@onready var punch_area_raged: Area2D = $"punch area raged"
@onready var net: Area2D = $net

var base_punch_raged_offset = Vector2.ZERO
var base_col_offset = Vector2.ZERO
var base_sprite_offset = Vector2.ZERO
var base_punch_offset = Vector2.ZERO
var base_bang_offset = Vector2.ZERO
var base_raycast_offset = Vector2.ZERO
var base_net_offset = Vector2.ZERO

@export var max_aim_angle_deg: float = 20.0
@export var shoulder_pivot: Vector2 = Vector2(-8, -2)
var base_shoot_offset = Vector2.ZERO
var base_shoot_img_offset = Vector2.ZERO
var fire_rate: float = global.uzi_fire_rate

@export var net_gun_sound_effect: AudioStream
@onready var net_gun_audio_player := AudioStreamPlayer.new()

@export var shoot_sound_effect: AudioStream
@onready var shoot_audio_player := AudioStreamPlayer.new()

@export var punch_sound_effect: AudioStream
@onready var punch_audio_player := AudioStreamPlayer.new()


func _ready() -> void:
	SPEED = global.swim_speed
	
	base_col_offset = col.position
	base_sprite_offset = sprite.position
	base_punch_offset = punch_area.position
	base_shoot_offset = shoot_anim.position
	base_shoot_img_offset = shoot_anim.offset
	base_raycast_offset = raycast.position
	base_net_offset = net_gun_anim.position
	base_bang_offset = $Bang.position
	base_punch_raged_offset = punch_area_raged.position
	punch_area_raged.process_mode = Node.PROCESS_MODE_DISABLED
	$"puch area2d".process_mode = $"puch area2d".PROCESS_MODE_DISABLED
	net.process_mode = Node.PROCESS_MODE_DISABLED
	shoot_anim.visible = false
	net_gun_anim.visible = false
	
	net_gun_audio_player.stream = net_gun_sound_effect
	add_child(net_gun_audio_player)
	shoot_audio_player.stream = shoot_sound_effect
	add_child(shoot_audio_player)
	punch_audio_player.stream = punch_sound_effect
	add_child(punch_audio_player)

func _physics_process(delta):
	if is_dead:
		return
	var target_rot = 0.0
	var target_col_rot = 0.0
	var input_direction = Input.get_vector("swimLeft", "swimRight", "swimUp", "swimDown")

	if get_hit_cooldown > 0.0:
		get_hit_cooldown -= delta

	if punch_cooldown > 0.0:
		punch_cooldown -= delta

	if shoot_cooldown > 0.0:
		shoot_cooldown -= delta
	
	if global.net_gun_cooldownfr > 0.0:
		global.net_gun_cooldownfr -= delta

	if global.oxygen >= 0.0:
		global.oxygen -= delta
	deadcheck()
	ragemode(delta)
	
	if global.ability == 1:
		if Input.is_action_just_released("punch") and not is_punching and punch_cooldown <= 0:
			punch()

	if global.ability == 3 and not speedadded:
		SPEED += global.speedaddon
		speedadded = true
		sprite.sprite_frames.set_animation_speed("swim", 15.0 if global.is_raged else 11.0)
	if global.ability != 3:
		SPEED = global.swim_speed
		speedadded = false
		sprite.sprite_frames.set_animation_speed("swim", 11.0 if global.is_raged else 7.0)

	if global.ability == 2:
		if Input.is_action_pressed("punch"):
			is_shooting = true
			shoot()
		else:
			is_shooting = false
			shoot_anim.visible = false
	
	if global.ability == 4 and global.net_gun_cooldownfr <= 0.0:
		if Input.is_action_pressed("punch"):
			is_aiming_net = true
			aimnet()
		if Input.is_action_just_released("punch"):
			is_aiming_net = false
			shootnet()

	queue_redraw()

	if is_punching or is_shooting or is_aiming_net:
		velocity = velocity.lerp(Vector2.ZERO, deceleration * delta)
		target_rot = 0.0
		target_col_rot = 0.0
	elif input_direction != Vector2.ZERO:
		var current_speed = SPEED * (1.4 if global.is_raged else 1.0)
		velocity = velocity.lerp(input_direction * current_speed, acceleration * delta)
		if not global.is_raged:
			sprite.play("swim")
		else:
			sprite.play("swim rage")

		if input_direction.x < -0.1:
			sprite.flip_h = true
		elif input_direction.x > 0.1:
			sprite.flip_h = false

		if sprite.flip_h:
			target_rot = wrapf(input_direction.angle() - PI, -PI, PI)
			target_col_rot = -PI / 2.0
		else:
			target_rot = input_direction.angle()
			target_col_rot = PI / 2.0
	else:
		velocity = velocity.lerp(Vector2.ZERO, deceleration * delta)
		if not global.is_raged:
			sprite.play("idle")
		else:
			sprite.play("idle rage")
		target_rot = 0.0
		target_col_rot = 0.0

	rotation = target_rot
	col.rotation = target_col_rot

	var s_offset = base_sprite_offset
	var c_offset = base_col_offset
	var p_offset = base_punch_offset
	var pr_offset = base_punch_raged_offset
	if sprite.flip_h:
		s_offset.x = -s_offset.x
		c_offset.x = -c_offset.x
		p_offset.x = -p_offset.x
		pr_offset.x = -pr_offset.x
	sprite.position = s_offset
	col.position = c_offset.rotated(col.rotation)
	punch_area.position = p_offset
	punch_area_raged.position = pr_offset

	move_and_slide()

	if position.y > 4444.0:
		$Camera2D.limit_bottom = 11345
		$Camera2D.limit_top = 4444.0
	else:
		$Camera2D.limit_bottom = 4444.0
		$Camera2D.limit_top = 0

func punch() -> void:
	is_punching = true
	punch_cooldown = 0.3 if global.is_raged else global.punch_cooldown
	var mousex = get_viewport().get_mouse_position().x
	var screencenterx = get_viewport_rect().size.x / 2.0
	sprite.flip_h = mousex < screencenterx
	$Bang.visible = true
	$Bang.flip_h = mousex < screencenterx
	$Bang.position.x = -base_bang_offset.x if mousex < screencenterx else base_bang_offset.x

	if global.sfx:
		punch_audio_player.play()

	var active_area = punch_area_raged if global.is_raged else punch_area
	active_area.process_mode = Node.PROCESS_MODE_INHERIT
	sprite.play("punch rage" if global.is_raged else "punch")
	await get_tree().create_timer(0.05).timeout
	punch_area.process_mode = Node.PROCESS_MODE_DISABLED
	punch_area_raged.process_mode = Node.PROCESS_MODE_DISABLED
	await get_tree().create_timer(0.25).timeout
	$Bang.visible = false

	is_punching = false

func shoot() -> void:
	rotation = 0.0
	var current_fire_rate = 0.05 if global.is_raged else fire_rate

	# animations
	var mouse_pos = get_global_mouse_position()
	var aim_dir = mouse_pos - global_position
	var facing_left = aim_dir.x < 0.0
	var max_rad = deg_to_rad(max_aim_angle_deg)
	var raw_angle = wrapf(aim_dir.angle() - PI, -PI, PI) if facing_left else aim_dir.angle()
	var aim_rot = clamp(raw_angle, -max_rad, max_rad)

	if sprite.flip_h != facing_left:
		sprite.flip_h = facing_left
		sprite.reset_physics_interpolation()

	var flipped_or_hidden = shoot_anim.flip_h != facing_left or not shoot_anim.visible
	var pivot = Vector2(-shoulder_pivot.x if facing_left else shoulder_pivot.x, shoulder_pivot.y)
	var arm_offset = base_shoot_offset - shoulder_pivot
	if facing_left:
		arm_offset.x = -arm_offset.x
	shoot_anim.flip_h = facing_left
	shoot_anim.position = pivot + arm_offset.rotated(aim_rot)
	shoot_anim.rotation = aim_rot
	shoot_anim.sprite_frames.set_animation_speed("default", 3 / fire_rate)
	shoot_anim.visible = true
	if flipped_or_hidden:
		shoot_anim.reset_physics_interpolation()
	sprite.play("shoot rage" if global.is_raged else "shoot")

#	shooting
	raycast.position.x = -base_raycast_offset.x if facing_left else base_raycast_offset.x

	var gun_to_mouse = mouse_pos - raycast.global_position
	var gun_raw_angle = wrapf(gun_to_mouse.angle() - PI, -PI, PI) if facing_left else gun_to_mouse.angle()
	var gun_clamped_angle = clamp(gun_raw_angle, -max_rad, max_rad)
	var ray_dir = Vector2.LEFT.rotated(gun_clamped_angle) if facing_left else Vector2.RIGHT.rotated(gun_clamped_angle)

	var target_world = raycast.global_position + ray_dir * gun_to_mouse.length()
	raycast.target_position = raycast.to_local(target_world)

	if shoot_cooldown <= 0.0:
		shoot_cooldown = current_fire_rate
		if global.sfx:
			shoot_audio_player.play()
		raycast.force_raycast_update()

		var end_pos = target_world
		if raycast.is_colliding():
			var collider = raycast.get_collider()
			end_pos = raycast.get_collision_point()

			if collider and collider.is_in_group("fish"):
				collider.takehit(global_position, "gun")

		spawn_bullet_tracer(raycast.global_position, end_pos)

func aimnet():
	rotation = 0.0
	var mouse_pos = get_global_mouse_position()
	var aim_dir = mouse_pos - global_position
	var facing_left = aim_dir.x < 0.0
	var max_rad = deg_to_rad(max_aim_angle_deg)
	var raw_angle = wrapf(aim_dir.angle() - PI, -PI, PI) if facing_left else aim_dir.angle()
	var aim_rot = clamp(raw_angle, -max_rad, max_rad)

	if sprite.flip_h != facing_left:
		sprite.flip_h = facing_left
		sprite.reset_physics_interpolation()

	var flipped_or_hidden = net_gun_anim.flip_h != facing_left or not net_gun_anim.visible
	var pivot = Vector2(-shoulder_pivot.x if facing_left else shoulder_pivot.x, shoulder_pivot.y)
	var arm_offset = base_net_offset - shoulder_pivot
	if facing_left:
		arm_offset.x = -arm_offset.x
	net_gun_anim.flip_h = facing_left
	net_gun_anim.position = pivot + arm_offset.rotated(aim_rot)
	net_gun_anim.rotation = aim_rot
	net_gun_anim.visible = true
	if flipped_or_hidden:
		net_gun_anim.reset_physics_interpolation()
	sprite.play("shoot rage" if global.is_raged else "shoot")

func shootnet() -> void:
	net_gun_anim.visible = false
	rotation = 0.0

	var mouse_pos = get_global_mouse_position()
	var facing_left = mouse_pos.x < global_position.x
	var max_rad = deg_to_rad(max_aim_angle_deg)

	var start_local = Vector2(
		(-shoulder_pivot.x - net_line_offset.x) if facing_left else (shoulder_pivot.x + net_line_offset.x),
		shoulder_pivot.y + net_line_offset.y
	)
	var start_world = to_global(start_local)

	var gun_to_mouse = mouse_pos - start_world
	var raw_angle = wrapf(gun_to_mouse.angle() - PI, -PI, PI) if facing_left else gun_to_mouse.angle()
	var clamped_angle = clamp(raw_angle, -max_rad, max_rad)
	var ray_dir = Vector2.LEFT.rotated(clamped_angle) if facing_left else Vector2.RIGHT.rotated(clamped_angle)

	var desired_dist = min(gun_to_mouse.length(), aim_line_length)
	var ray_end = start_world + ray_dir * desired_dist

	var space = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(start_world, ray_end, raycast.collision_mask, [get_rid()])
	var hit = space.intersect_ray(query)

	var target_pos = hit.position if hit else ray_end

	var travel_time = start_world.distance_to(target_pos) / 900.0
	global.net_gun_cooldownfr = travel_time + ((global.net_cooldown - 5) if global.is_raged else global.net_cooldown)

	net.top_level = true
	net.global_position = start_world
	net.rotation = ray_dir.angle()
	net.process_mode = Node.PROCESS_MODE_INHERIT
	net.visible = true
	net.reset_physics_interpolation()
	if global.sfx:
		net_gun_audio_player.play()

	var spin_speed = -12.0 if facing_left else 12.0
	var tween = create_tween().set_parallel(true)
	tween.tween_property(net, "global_position", target_pos, travel_time)
	tween.tween_property(net, "rotation", net.rotation + travel_time * spin_speed, travel_time)
	await tween.finished

	await get_tree().create_timer((global.net_time_staying + 5) if global.is_raged else global.net_time_staying).timeout
	for body in net.get_overlapping_bodies():
		_on_net_body_exited(body)

	net.process_mode = Node.PROCESS_MODE_DISABLED
	net.visible = false
	net.top_level = false

func takebite(from_position: Vector2, knockback: float = 520.0, damage: float = 5):
	if global.is_raged:
		return
	if is_dead or get_hit_cooldown > 0.0:
		return
	get_hit_cooldown = 0.4

	global.health -= damage

	var knockbackdir = (global_position - from_position).normalized()
	if knockbackdir == Vector2.ZERO:
		knockbackdir = Vector2.UP
	velocity = knockbackdir * knockback

	deadcheck()

	$AnimatedSprite2D.modulate = Color("ff4d3c")
	await get_tree().create_timer(0.15).timeout
	$AnimatedSprite2D.modulate = Color.WHITE

func deadcheck():
	if is_dead:
		return

	if global.health <= 0.0 or global.oxygen <= 0.0:
		is_dead = true
		SceneTransition.change_scene("res://Scenes/death_screen.tscn")

func ragemode(delta: float) -> void:
	var requirement = global.rage_requiermentlvl1 if global.ragelevel == 1 else global.rage_requiermentother
	if not global.is_raged and global.rage >= requirement:
		global.is_raged = true
		global.rage = 100.0
		global.ragelevel += 1

	if global.is_raged:
		global.rage -= rage_drain_rate * delta
		if global.rage <= 0.0:
			global.rage = 0.0
			global.is_raged = false

func _draw() -> void:
	if not is_shooting and not is_aiming_net:
		return

	var mouse_pos = get_global_mouse_position()
	var facing_left = mouse_pos.x < global_position.x
	var max_rad = deg_to_rad(max_aim_angle_deg)

	var line_off = aim_line_offset if is_shooting else net_line_offset
	var start_local = Vector2((-shoulder_pivot.x - line_off.x) if facing_left else (shoulder_pivot.x + line_off.x),shoulder_pivot.y + line_off.y)
	var start_world = to_global(start_local)

	var aim_origin = raycast.global_position if is_shooting else start_world
	var gun_to_mouse = mouse_pos - aim_origin
	var gun_raw_angle = wrapf(gun_to_mouse.angle() - PI, -PI, PI) if facing_left else gun_to_mouse.angle()

	var base_dir = Vector2.LEFT if facing_left else Vector2.RIGHT
	var top_dir = base_dir.rotated(max_rad if facing_left else -max_rad)
	var bot_dir = base_dir.rotated(-max_rad if facing_left else max_rad)

	var at_top_limit = (gun_raw_angle >= max_rad) if facing_left else (gun_raw_angle <= -max_rad)
	var at_bot_limit = (gun_raw_angle <= -max_rad) if facing_left else (gun_raw_angle >= max_rad)

	var normal_color = Color(1, 1, 1, 0.35)
	var limit_color = Color(1, 0.35, 0.25, 0.85)

	var top_end = to_local(start_world + top_dir * aim_line_length)
	var bot_end = to_local(start_world + bot_dir * aim_line_length)

	draw_dashed_line(start_local, top_end, limit_color if at_top_limit else normal_color, 1.0, 6.0)
	draw_dashed_line(start_local, bot_end, limit_color if at_bot_limit else normal_color, 1.0, 6.0)

func spawn_bullet_tracer(from_pos: Vector2, to_pos: Vector2) -> void:
	var dist := from_pos.distance_to(to_pos)
	if dist < 2.0:
		return

	var bullet := Line2D.new()
	bullet.width = 4.0
	bullet.default_color = Color(1.0, 0.85, 0.3, 1.0) # bright yellow-orange bullet
	bullet.begin_cap_mode = Line2D.LINE_CAP_ROUND
	bullet.end_cap_mode = Line2D.LINE_CAP_ROUND

	var dir := (to_pos - from_pos).normalized()
	var streak_len := minf(35.0, dist)
	bullet.points = PackedVector2Array([Vector2.ZERO, dir * streak_len])
	bullet.global_position = from_pos

	get_tree().current_scene.add_child(bullet)

	var travel_time := dist / 1800.0
	var tween := bullet.create_tween()
	tween.tween_property(bullet, "global_position", to_pos - dir * streak_len, travel_time)
	tween.tween_callback(bullet.queue_free)

func _on_puch_area_2d_body_entered(body):
	if body.is_in_group("fish"):
		body.takehit(global_position, "hand")

func _on_punch_area_raged_body_entered(body):
	if body.is_in_group("fish"):
		body.takehit(global_position, "hand")

func _on_net_body_entered(body):
	if body.is_in_group("fish"):
		body.is_stuck_in_net = true

func _on_net_body_exited(body):
	if body.is_in_group("fish"):
		body.is_stuck_in_net = false
