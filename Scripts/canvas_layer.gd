extends CanvasLayer

@onready var rage_bar: TextureProgressBar = $"rage bar"

func _process(delta):
	$hp.text = "hp: " + str(global.health)
	$oxygen.text = "oxygen: " + str(int(global.oxygen))
	rage_bar.value = global.rage
