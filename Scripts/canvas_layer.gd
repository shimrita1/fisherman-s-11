extends CanvasLayer

@onready var rage_bar: TextureProgressBar = $"bottom right staff/rage bar"

@onready var ability_picked_1: AnimatedSprite2D = $"bottom right staff/ability 1 pick"
@onready var ability_picked_2: AnimatedSprite2D = $"bottom right staff/ability 2 pick"
@onready var ability_picked_3: AnimatedSprite2D = $"bottom right staff/ability 3 pick"
@onready var ability_picked_4: AnimatedSprite2D = $"bottom right staff/ability 4 pick"

@onready var speed_icon: TextureRect = $"bottom right staff/speed icon"
@onready var uzi_icon: TextureRect = $"bottom right staff/uzi icon"
@onready var net_gun_icon: TextureRect = $"bottom right staff/net gun icon"

@onready var speed_lock: TextureRect = $"bottom right staff/speed lock"
@onready var uzi_lock: TextureRect = $"bottom right staff/uzi lock"
@onready var net_gun_lock: TextureRect = $"bottom right staff/net gun lock"

func _process(delta):
	$hp.text = "hp: " + str(global.health)
	$oxygen.text = "oxygen: " + str(int(global.oxygen))
	rage_bar.value = global.rage

	ability_picked_1.visible = false
	ability_picked_2.visible = false
	ability_picked_3.visible = false
	ability_picked_4.visible = false
	speed_icon.visible = true
	uzi_icon.visible = true
	net_gun_icon.visible = true
	speed_lock.visible = false
	uzi_lock.visible = false
	net_gun_lock.visible = false

	if global.ragelevel == 1:
		speed_icon.visible = false
		uzi_icon.visible = false
		net_gun_icon.visible = false
		speed_lock.visible = true
		uzi_lock.visible = true
		net_gun_lock.visible = true
	elif global.ragelevel == 2:
		uzi_icon.visible = false
		net_gun_icon.visible = false
		uzi_lock.visible = true
		net_gun_lock.visible = true
	elif global.ragelevel == 3:
		net_gun_icon.visible = false
		net_gun_lock.visible = true
	else:
		pass
	
	if global.ability == 1:
		ability_picked_1.visible = true
	if global.ability == 2:
		ability_picked_2.visible = true
	if global.ability == 3:
		ability_picked_3.visible = true
	if global.ability == 4:
		ability_picked_4.visible = true
