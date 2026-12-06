extends CharacterBody2D


@export var swim_speed: float = 250.0
@export var acceleration: float = 5.0
@export var deceleration: float = 5.0

func _physics_process(delta):

	var input_direction = Input.get_vector("swimLeft", "swimRight","swimUp","swimDown")
	if input_direction != Vector2.ZERO:
		velocity = velocity.lerp(input_direction * swim_speed, acceleration * delta)
	else:
		velocity = velocity.lerp(Vector2.ZERO, deceleration * delta)
		
	move_and_slide()
