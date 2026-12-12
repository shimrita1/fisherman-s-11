extends Label

func _physics_process(delta):
	if global.health <= 0.0:
		text = "you got killed by
 a bunch of fishes
 and lost half your money"
	elif global.oxygen <= 0.0:
		text = "you ran out of oxygen 
and lost half your money"
