extends Area2D

@onready var poly: CollisionPolygon2D = $CollisionPolygon2D

func get_random_point() -> Vector2:
	var pts := poly.polygon
	if pts.size() < 3:
		return global_position

	var tris := Geometry2D.triangulate_polygon(pts)
	if tris.is_empty():
		return global_position

	var areas: Array[float] = []
	var total := 0.0
	for i in range(0, tris.size(), 3):
		var a := pts[tris[i]]
		var b := pts[tris[i + 1]]
		var c := pts[tris[i + 2]]
		var area := absf((b - a).cross(c - a)) * 0.5
		areas.append(area)
		total += area

	var r := randf_range(0.0, total)
	var idx := 0
	for i in range(areas.size()):
		r -= areas[i]
		if r <= 0.0:
			idx = i * 3
			break

	var p0 := pts[tris[idx]]
	var p1 := pts[tris[idx + 1]]
	var p2 := pts[tris[idx + 2]]
	var u := randf()
	var v := randf()
	if u + v > 1.0:
		u = 1.0 - u
		v = 1.0 - v
	return poly.to_global(p0 + u * (p1 - p0) + v * (p2 - p0))

func clamp_point(pos: Vector2) -> Vector2:
	var pts := poly.polygon
	if pts.size() < 3:
		return pos

	var local_pos := poly.to_local(pos)
	if Geometry2D.is_point_in_polygon(local_pos, pts):
		return pos

	var best := local_pos
	var best_dist := INF
	for i in range(pts.size()):
		var a := pts[i]
		var b := pts[(i + 1) % pts.size()]
		var p := Geometry2D.get_closest_point_to_segment(local_pos, a, b)
		var d := local_pos.distance_squared_to(p)
		if d < best_dist:
			best_dist = d
			best = p
	return poly.to_global(best)

func _on_body_entered(body):
	if "roam_zone" in body and body.roam_zone == null:
		body.roam_zone = self
		body.makepath()
