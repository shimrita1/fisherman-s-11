extends Label

func _physics_process(delta):
	if global.health <= 0.0:
		text = "you got killed by
 a bunch of fishes
 and lost " + str(global.money_this_round / 2) +"$"
	elif global.oxygen <= 0.0:
		text = "you ran out of oxygen 
and lost " + str(global.money_this_round / 2) +"$"
