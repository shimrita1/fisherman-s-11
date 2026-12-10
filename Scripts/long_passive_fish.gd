extends PassiveFish

@export var dash_speed: float = 500.0
@export var dash_cooldown_time: float = 0.6
@export var dash_decceleration: float = 600.0

var dash_cooldown: float = 0.0

func _physics_process(delta: float) -> void:
	if dash_cooldown > 0.0:
		dash_cooldown -= delta

	if isdead or hit_cooldown > 0.0 or not isInLOS or not player:
		super(delta)
		return

	is_chasing = true

	if dash_cooldown <= 0.0:
		var dash_dir := _pick_dash_dir()
		velocity = dash_dir * dash_speed
		dash_cooldown = dash_cooldown_time
		rotation = wrapf(dash_dir.angle() - PI, -PI, PI)

	# Glide to a stop between dashes
	velocity = velocity.move_toward(Vector2.ZERO, dash_decceleration * delta)
	move_and_slide()

	$AnimatedSprite2D.flip_v = abs(wrapf(rotation, -PI, PI)) > PI / 2.0
	detection_zone.global_rotation = 0.0

func makepath() -> void:
	if isInLOS:
		return
	super()

func _pick_dash_dir() -> Vector2:
	var away_dir := (global_position - player.global_position).normalized()
	if away_dir == Vector2.ZERO:
		away_dir = Vector2.RIGHT

	var space := get_world_2d().direct_space_state
	var exclude_rids: Array[RID] = [get_rid()]
	if player is CollisionObject2D:
		exclude_rids.append(player.get_rid())

	for angle in [0.0, PI / 4.0, -PI / 4.0, PI / 2.0, -PI / 2.0, PI * 0.75, -PI * 0.75]:
		var dir := away_dir.rotated(angle)
		var query := PhysicsRayQueryParameters2D.create(global_position, global_position + dir * 150.0, collision_mask, exclude_rids)
		var hit := space.intersect_ray(query)
		if not hit:
			return dir

	return away_dir
