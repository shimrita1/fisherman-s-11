extends CanvasLayer


func _process(delta):
	$hp.text = "hp: " + str(global.hp)
