extends CharacterBody2D

@export var swim_speed = 400.0
@export var acceleration = 2.0
@export var deceleration = 4.0
@export var knockbackforce = 500.0

var hit_cooldown = 0.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var col: CollisionShape2D = $CollisionShape2D

var base_col_offset = Vector2.ZERO
var base_sprite_offset = Vector2.ZERO

func _ready() -> void:
	base_col_offset = col.position
	base_sprite_offset = sprite.position

func _physics_process(delta):
	var target_sprite_rot = 0.0
	var target_col_rot = 0.0
	var input_direction = Input.get_vector("swimLeft", "swimRight", "swimUp", "swimDown")

	if hit_cooldown > 0.0:
		hit_cooldown -= delta

	if input_direction != Vector2.ZERO:
		velocity = velocity.lerp(input_direction * swim_speed, acceleration * delta)
		sprite.play("swim")

		if input_direction.x < -0.1:
			sprite.flip_h = true
		elif input_direction.x > 0.1:
			sprite.flip_h = false

		if sprite.flip_h:
			target_sprite_rot = wrapf(input_direction.angle() - PI, -PI, PI)
			target_col_rot = target_sprite_rot - PI / 2.0
		else:
			target_sprite_rot = input_direction.angle()
			target_col_rot = target_sprite_rot + PI / 2.0
	else:
		velocity = velocity.lerp(Vector2.ZERO, deceleration * delta)
		sprite.play("idle")
		target_sprite_rot = 0.0
		target_col_rot = 0.0

	sprite.rotation = target_sprite_rot
	col.rotation = target_col_rot

	var s_offset = base_sprite_offset
	var c_offset = base_col_offset
	if sprite.flip_h:
		s_offset.x = -s_offset.x
		c_offset.x = -c_offset.x
	sprite.position = s_offset.rotated(sprite.rotation)
	col.position = c_offset.rotated(col.rotation)

	move_and_slide()

	if position.y > 5640:
		$Camera2D.limit_bottom = 11345
		$Camera2D.limit_top = 5640
	else:
		$Camera2D.limit_bottom = 5640
		$Camera2D.limit_top = 0

func takebite(from_position: Vector2):
	if hit_cooldown > 0.0:
		return
	hit_cooldown = 0.4

	var knockbackdir = (global_position - from_position).normalized()
	if knockbackdir == Vector2.ZERO:
		knockbackdir = Vector2.UP
	velocity = knockbackdir * knockbackforce
	
	$AnimatedSprite2D.modulate = Color("ff4d3c")
	await get_tree().create_timer(0.15).timeout
	$AnimatedSprite2D.modulate = Color.WHITE
