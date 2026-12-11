extends PassiveFish

@export var sub_fish_scene: PackedScene
@export var sub_fish_count: int = 20
var spawn_margin = 150

var school: Array = []

func _ready():
	super()
	school.append(self)
	call_deferred("spawn_followers")

func spawn_followers():
	if sub_fish_scene == null or isdead or not is_inside_tree():
		return
	for i in sub_fish_count:
		var follower = sub_fish_scene.instantiate()
		var spawn_location = position + Vector2(randf_range(-spawn_margin, spawn_margin), randf_range(-spawn_margin, spawn_margin))
		follower.position = spawn_location
		follower.roam_zone = self.roam_zone
		follower.leader = self
		follower.school = school
		school.append(follower)
		get_parent().add_child(follower)
