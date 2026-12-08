extends Area2D

@onready var box: CollisionShape2D = $CollisionShape2D

func get_random_point() -> Vector2:
	var half = box.shape.size / 2.0
	return box.to_global(Vector2(randf_range(-half.x, half.x), randf_range(-half.y, half.y)))

func clamp_point(pos: Vector2) -> Vector2:
	var half = box.shape.size / 2.0
	return box.to_global(box.to_local(pos).clamp(-half, half))

func _on_body_entered(body):
	if "roam_zone" in body and body.roam_zone == null:
		body.roam_zone = self
		body.makepath()
