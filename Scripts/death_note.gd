extends Label

func _physics_process(delta):
	if global.health <= 0.0:
		text = "you got killed by a bunch of fishes"
	elif global.oxygen <= 0.0:
		text = "you ran out of oxygen"
