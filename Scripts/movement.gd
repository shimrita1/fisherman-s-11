extends CharacterBody2D

@export var swim_speed: float = 400.0
@export var acceleration: float = 2.0
@export var deceleration: float = 4.0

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

	if input_direction != Vector2.ZERO:
		velocity = velocity.lerp(input_direction * swim_speed, acceleration * delta)
		sprite.play("swim")

		var old_flip = sprite.flip_h
		if input_direction.x < -0.1:
			sprite.flip_h = true
		elif input_direction.x > 0.1:
			sprite.flip_h = false

		if sprite.flip_h != old_flip:
			sprite.rotation = -sprite.rotation
			col.rotation = -col.rotation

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

	sprite.rotation = lerp_angle(sprite.rotation, target_sprite_rot, 15.0 * delta)
	col.rotation = lerp_angle(col.rotation, target_col_rot, 15.0 * delta)

	var s_offset = base_sprite_offset
	var c_offset = base_col_offset
	if sprite.flip_h:
		s_offset.x = -s_offset.x
		c_offset.x = -c_offset.x
	sprite.position = s_offset.rotated(sprite.rotation)
	col.position = c_offset.rotated(col.rotation)

	move_and_slide()

	if position.y > 5617:
		$Camera2D.limit_bottom = 11345
		$Camera2D.limit_top = 5617
	else:
		$Camera2D.limit_bottom = 5617
		$Camera2D.limit_top = 0
