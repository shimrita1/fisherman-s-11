extends TextureButton

func _on_back_to_shop_pressed():
	global.money += int((global.money_this_round / 2))
	global.resetgame()
	SceneTransition.change_scene("res://Scenes/shop.tscn")
