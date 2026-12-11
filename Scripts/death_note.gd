extends Label

func _physics_process(delta):
	if global.hp <= 0.0:
		text = "you got killed by a bunch of fishes"
