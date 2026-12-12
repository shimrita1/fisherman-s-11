extends TextureButton

@export var normal_color: Color = Color.WHITE
@export var hover_color: Color = Color(0.569, 0.569, 0.569, 1.0)
@export var disabled_color: Color = Color(0.202, 0.202, 0.202, 1.0)

func _ready() -> void:
	mouse_entered.connect(_update_tint)
	mouse_exited.connect(_update_tint)
	button_down.connect(_update_tint)
	button_up.connect(_update_tint)
	_update_tint()

func _update_tint() -> void:
	if disabled:
		self_modulate = disabled_color
	elif is_hovered() or is_pressed():
		self_modulate = hover_color
	else:
		self_modulate = normal_color

func _on_back_to_shop_pressed():
	global.money += int(global.money_this_round / 2)
	global.resetgame()
	SceneTransition.change_scene("res://Scenes/shop.tscn")
