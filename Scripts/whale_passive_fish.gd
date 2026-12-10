extends PassiveFish

func _physics_process(delta: float) -> void:
	super(delta)
	if isdead or hit_cooldown > 0.0:
		return

	var space := get_world_2d().direct_space_state
	var exclude: Array[RID] = [get_rid()]
	for angle in [0.0, PI / 4.0, -PI / 4.0, PI / 2.0, -PI / 2.0]:
		var dir := Vector2.LEFT.rotated(rotation + angle)
		var query := PhysicsRayQueryParameters2D.create(global_position, global_position + dir * 90.0, collision_mask, exclude)
		var hit := space.intersect_ray(query)
		if hit:
			velocity += hit.normal * 120.0
			move_and_slide()
			break
