extends Control

var speed_upgrade_costs = [10, 200, 800]
var speed_level = 0
var punch_upgrade_costs = [20, 30, 90, 400, 1500]
var punch_level = 0

func _ready():
	pass

func _process(delta):
	$money.text = "Money: " + str(global.money)

#	speed upgrades
	if speed_level == 1:
		global.speedaddon = 150
	elif speed_level == 2:
		global.speedaddon = 200
	else:
		global.speedaddon = 300

#	punch upgrades
	if punch_level == 1:
		global.punch_damage = 1
	elif punch_level == 2:
		global.punch_cooldown = 0.7
	elif punch_level == 3:
		global.punch_damage = 1.5
	elif punch_level == 4:
		global.punch_cooldown = 0.5
	else:
		global.punch_damage = 3

func _on_upgrade_speed_pressed():
	if speed_level < 3 and global.money > speed_upgrade_costs[speed_level]:
		global.money -= speed_upgrade_costs[speed_level]
		speed_level += 1

func _on_dive_button_pressed():
	global.resetgame()
	SceneTransition.change_scene("res://Scenes/main.tscn")

func _on_upgrade_punch_pressed():
	if punch_level < 5 and global.money > punch_upgrade_costs[punch_level]:
		global.money -= punch_upgrade_costs[punch_level]
		punch_level += 1
