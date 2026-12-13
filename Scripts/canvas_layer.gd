extends CanvasLayer

@onready var rage_bar: TextureProgressBar = $"bottom right staff/rage bar"
@onready var oxygen_bar: TextureProgressBar = $"botoom left staff/oxygen bar"
@onready var health_bar: TextureProgressBar = $"botoom left staff/health bar"
@onready var net_cooldown_bar: TextureProgressBar = $"bottom right staff/net cooldown"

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

@onready var portrait: AnimatedSprite2D = $"botoom left staff/portrait"
var fifth: float = 0.0

func _ready():
	fifth = global.oxygen_beginning / 5.0
	oxygen_bar.max_value = global.oxygen_beginning
	health_bar.max_value = global.health_beginning

func _process(delta):
	$"money this round".text = str(global.money_this_round) + "$"

	var target_anim: String
	if global.oxygen > fifth * 4.0:
		target_anim = "nervous 1"
	elif global.oxygen > fifth * 3.0:
		target_anim = "nervous 2"
	elif global.oxygen > fifth * 2.0:
		target_anim = "nervous 3"
	elif global.oxygen > fifth:
		target_anim = "nervous 4"
	else:
		target_anim = "nervous 5"
	if portrait.animation != target_anim:
		portrait.play(target_anim)

	var requirement = global.rage_requiermentlvl1 if global.ragelevel == 1 else global.rage_requiermentother
	rage_bar.max_value = requirement
	net_cooldown_bar.max_value = global.net_cooldown_raged if global.is_raged else global.net_cooldown

	health_bar.value = global.health
	oxygen_bar.value = global.oxygen
	rage_bar.value = global.rage
	net_cooldown_bar.value = global.net_gun_cooldownfr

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
