extends PassiveFish

@export var follow_margin: float = 120.0
var follow_offset: Vector2 = Vector2.ZERO

var leader: Node2D
var school: Array = []
var is_acting_leader: bool = false

var anim_interval = randf()

func _ready():
	super()
	var angle = randf_range(0.0, TAU)
	var dist = randf_range(follow_margin * 0.5, follow_margin)
	follow_offset = Vector2.RIGHT.rotated(angle) * dist
	await get_tree().create_timer(anim_interval).timeout
	$AnimatedSprite2D.play("default")

func makepath() -> void:
	if (isInLOS or flee_timer > 0.0) and player:
		super()
		return

	if not is_instance_valid(leader) or leader.isdead:
		_pick_new_leader()
		if is_acting_leader or not is_instance_valid(leader) or leader.isdead:
			super()
			return

	if isdead or not is_inside_tree():
		return

	var map = nav_agent.get_navigation_map()
	if not map.is_valid() or not (map in NavigationServer2D.get_maps()) or NavigationServer2D.map_get_iteration_id(map) == 0:
		return

	var was_chasing = is_chasing
	is_chasing = false
	last_chase_pos = Vector2.INF
	speedFake = roam_speed

	var target = leader.global_position + follow_offset
	if global_position.distance_to(target) > follow_margin * 1.5:
		speedFake = SPEED
	else:
		speedFake = leader.speedFake
	if was_chasing or nav_agent.is_navigation_finished() or not nav_agent.is_target_reachable() or stuckFlag or target.distance_to(nav_agent.target_position) > 24.0:
		nav_agent.target_position = NavigationServer2D.map_get_closest_point(map, target)
		stuckFlag = false

func _pick_new_leader() -> void:
	for fish in school:
		if is_instance_valid(fish) and not fish.isdead:
			if fish == self:
				is_acting_leader = true
				leader = null
			else:
				leader = fish
			return
	is_acting_leader = true
	leader = null
