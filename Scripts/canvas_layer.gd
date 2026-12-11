extends CanvasLayer


func _process(delta):
	$hp.text = "hp: " + str(global.hp)
	$oxygen.text = "oxygen: " + str(int(global.oxygen))
