extends Control

var speed_upgrade_costs = [100, 300, 500]
var speed_level = 0
var punch_upgrade_costs = [100, 300, 500, 700, 900]
var punch_level = 0

func _ready():
	pass

func _process(delta):
	$Label.text = "money: " + str(global.money)
	
#	speed upgrades
	if speed_level == 0:
		global.speedaddon = 100
	elif speed_level == 1:
		global.speedaddon = 150
	elif speed_level == 2:
		global.speedaddon = 200
	else:
		global.speedaddon = 300

#	punch upgrades
	if punch_level == 0:
		global.speedaddon = 100
	elif punch_level == 1:
		global.speedaddon = 150
	elif punch_level == 2:
		global.speedaddon = 200
	elif punch_level == 3:
		global.speedaddon = 200
	elif punch_level == 4:
		global.speedaddon = 200
	else:
		global.speedaddon = 300

func _on_upgrade_speed_pressed():
	if speed_level < 3 and global.money > speed_upgrade_costs[speed_level]:
		global.money -= speed_upgrade_costs[speed_level]
		speed_level += 1

func _on_dive_button_pressed():
	SceneTransition.change_scene("res://Scenes/main.tscn")
	global.resetgame()

func _on_upgrade_punch_pressed():
	if punch_level < 5 and global.money > punch_upgrade_costs[punch_level]:
		global.money -= punch_upgrade_costs[punch_level]
		punch_level += 1
