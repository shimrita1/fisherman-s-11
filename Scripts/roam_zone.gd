extends Area2D

@export var fish_spawns: Array[FishSpawnEntry] = []
@export var spawn_interval: float = 2.0
@export var offscreen_margin: float = 80.0

var polys: Array[CollisionPolygon2D] = []
var _spawned_by_entry: Dictionary = {}

func _ready() -> void:
	for child in get_children():
		if child is CollisionPolygon2D:
			polys.append(child)

	for entry in fish_spawns:
		if entry:
			_spawned_by_entry[entry] = []

	if not fish_spawns.is_empty():
		var timer := Timer.new()
		timer.wait_time = spawn_interval
		timer.autostart = true
		timer.timeout.connect(_on_spawn_timer_timeout)
		add_child(timer)

func _on_spawn_timer_timeout() -> void:
	var map := get_world_2d().navigation_map
	if not map.is_valid() or not (map in NavigationServer2D.get_maps()) or NavigationServer2D.map_get_iteration_id(map) == 0:
		return

	var need_spawn: Array[FishSpawnEntry] = []
	for entry in fish_spawns:
		if entry == null or entry.fish_scene == null:
			continue

		var list: Array = _spawned_by_entry.get(entry, [])
		list = list.filter(func(group): return group.any(func(f): return is_instance_valid(f)))
		_spawned_by_entry[entry] = list

		if list.size() < entry.max_count:
			need_spawn.append(entry)

	if need_spawn.is_empty():
		return

	var chosen_entry: FishSpawnEntry = need_spawn.pick_random()

	var spawn_pos := _find_valid_offscreen_point(map)
	if spawn_pos == Vector2.INF:
		return

	var fish := chosen_entry.fish_scene.instantiate()
	var container := get_tree().current_scene.get_node_or_null("fishes")
	if container == null:
		container = get_tree().current_scene

	if container is Node2D:
		fish.position = container.to_local(spawn_pos)
	else:
		fish.position = spawn_pos

	if "roam_zone" in fish:
		fish.roam_zone = self

	container.add_child(fish)

	if fish.has_method("makepath"):
		fish.makepath()

	var group: Array = fish.school if "school" in fish else [fish]
	_spawned_by_entry[chosen_entry].append(group)

func _find_valid_offscreen_point(map: RID) -> Vector2:
	for i in range(15):
		var pt := get_random_point()
		var nav_pt := NavigationServer2D.map_get_closest_point(map, pt)
		if pt.distance_to(nav_pt) < 1.0 and _is_off_screen(nav_pt):
			var clear := true
			for dir in [Vector2(32, 0), Vector2(-32, 0), Vector2(0, 32), Vector2(0, -32)]:
				if NavigationServer2D.map_get_closest_point(map, nav_pt + dir).distance_to(nav_pt + dir) > 1.0:
					clear = false
					break
			if clear:
				return nav_pt
	return Vector2.INF

func _is_off_screen(world_pos: Vector2) -> bool:
	var inv := get_viewport().get_canvas_transform().affine_inverse()
	var screen_size := get_viewport().get_visible_rect().size
	var top_left := inv * Vector2.ZERO
	var bottom_right := inv * screen_size
	var visible_world := Rect2(top_left, bottom_right - top_left).grow(offscreen_margin)
	return not visible_world.has_point(world_pos)

func get_random_point() -> Vector2:
	if polys.is_empty():
		return global_position
	return _random_in_poly(polys.pick_random())

func clamp_point(pos: Vector2) -> Vector2:
	if polys.is_empty():
		return pos

	var best_point := pos
	var best_dist := INF
	for p in polys:
		var clamped = _clamp_in_poly(p, pos)
		var dist = pos.distance_squared_to(clamped)
		if dist < best_dist:
			best_dist = dist
			best_point = clamped
	return best_point

func _random_in_poly(p: CollisionPolygon2D) -> Vector2:
	var pts := p.polygon
	if pts.size() < 3:
		return p.global_position
	var tris := Geometry2D.triangulate_polygon(pts)
	if tris.is_empty():
		return p.global_position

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
	return p.to_global(p0 + u * (p1 - p0) + v * (p2 - p0))

func _clamp_in_poly(p: CollisionPolygon2D, pos: Vector2) -> Vector2:
	var pts := p.polygon
	if pts.size() < 3:
		return pos
	var local_pos := p.to_local(pos)
	if Geometry2D.is_point_in_polygon(local_pos, pts):
		return pos

	var best := local_pos
	var best_dist := INF
	for i in range(pts.size()):
		var a := pts[i]
		var b := pts[(i + 1) % pts.size()]
		var closest := Geometry2D.get_closest_point_to_segment(local_pos, a, b)
		var d := local_pos.distance_squared_to(closest)
		if d < best_dist:
			best_dist = d
			best = closest
	return p.to_global(best)

func _on_body_entered(body):
	if "roam_zone" in body and body.roam_zone == null:
		body.roam_zone = self
		body.makepath()
		for entry in fish_spawns:
			if entry and entry.fish_scene and body.scene_file_path == entry.fish_scene.resource_path:
				var list: Array = _spawned_by_entry.get(entry, [])
				if not list.any(func(group): return body in group):
					var group: Array = body.school if "school" in body else [body]
					list.append(group)
					_spawned_by_entry[entry] = list
				break
