extends Area2D

@onready var box: CollisionShape2D = $CollisionShape2D

func get_random_point() -> Vector2:
	return box.to_global(Vector2(randf_range(-box.shape.size.x, box.shape.size.x), randf_range(-box.shape.size.y, box.shape.size.y)))

func clamp_point(pos: Vector2) -> Vector2:
	return box.to_global(box.to_local(pos).clamp(-box.shape.size, box.shape.size))

func _on_body_entered(body):
	if "roam_zone" in body and body.roam_zone == null:
		body.roam_zone = self
		body.makepath()
