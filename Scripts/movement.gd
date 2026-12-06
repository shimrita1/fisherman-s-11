extends CharacterBody2D


@export var swim_speed: float = 400.0
@export var acceleration: float = 2.0
@export var deceleration: float = 4.0

func _physics_process(delta):

	var input_direction = Input.get_vector("swimLeft", "swimRight","swimUp","swimDown")
	if input_direction != Vector2.ZERO:
		velocity = velocity.lerp(input_direction * swim_speed, acceleration * delta)
	else:
		velocity = velocity.lerp(Vector2.ZERO, deceleration * delta)
		
	move_and_slide()
	
	if position.y > 6037:
		$Camera2D.limit_bottom = 11345
		$Camera2D.limit_top = 6037
	else:
		$Camera2D.limit_bottom = 6037
		$Camera2D.limit_top = 0
