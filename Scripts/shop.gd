extends Control

var speed_upgrade_costs = [10, 200, 800]
var punch_upgrade_costs = [50, 70, 300, 800, 2200]
var uzi_upgrade_costs = [40, 100, 250, 700, 2000]
var net_gun_upgrade_costs = [50, 400, 1500]
var oxygen_upgrade_costs = [30, 400, 1000]
var health_upgrade_costs = [30, 200, 300]

func _ready():
	pass

func _process(delta):
	$money.text = str(global.money) + "$"

	$"upgrade speed".disabled = global.speed_level >= speed_upgrade_costs.size() or global.money < speed_upgrade_costs[global.speed_level]
	$"upgrade punch".disabled = global.punch_level >= punch_upgrade_costs.size() or global.money < punch_upgrade_costs[global.punch_level]
	$"upgrade uzi".disabled = global.uzi_level >= uzi_upgrade_costs.size() or global.money < uzi_upgrade_costs[global.uzi_level]
	$"upgrade net gun".disabled = global.net_gun_level >= net_gun_upgrade_costs.size() or global.money < net_gun_upgrade_costs[global.net_gun_level]
	$"upgrade oxygen".disabled = global.oxygen_level >= oxygen_upgrade_costs.size() or global.money < oxygen_upgrade_costs[global.oxygen_level]
	$"upgrade health".disabled = global.health_level >= health_upgrade_costs.size() or global.money < health_upgrade_costs[global.health_level]

	$"speed cost".text = "MAX" if global.speed_level >= speed_upgrade_costs.size() else str(speed_upgrade_costs[global.speed_level]) + "$"
	$"punch cost".text = "MAX" if global.punch_level >= punch_upgrade_costs.size() else str(punch_upgrade_costs[global.punch_level]) + "$"
	$"uzi cost".text = "MAX" if global.uzi_level >= uzi_upgrade_costs.size() else str(uzi_upgrade_costs[global.uzi_level]) + "$"
	$"net gun cost".text = "MAX" if global.net_gun_level >= net_gun_upgrade_costs.size() else str(net_gun_upgrade_costs[global.net_gun_level]) + "$"
	$"oxygen cost".text = "MAX" if global.oxygen_level >= oxygen_upgrade_costs.size() else str(oxygen_upgrade_costs[global.oxygen_level]) + "$"
	$"health cost".text = "MAX" if global.health_level >= health_upgrade_costs.size() else str(health_upgrade_costs[global.health_level]) + "$"

#	speed upgrades
	if global.speed_level == 0:
		global.speedaddon = 100
	elif global.speed_level == 1:
		global.speedaddon = 150
	elif global.speed_level == 2:
		global.speedaddon = 200
	else:
		global.speedaddon = 300

#	punch upgrades
	if global.punch_level == 0:
		global.punch_damage = 0.9
		global.punch_cooldown = 0.8
	elif global.punch_level == 1:
		global.punch_damage = 1
	elif global.punch_level == 2:
		global.punch_cooldown = 0.7
	elif global.punch_level == 3:
		global.punch_damage = 1.5
	elif global.punch_level == 4:
		global.punch_cooldown = 0.5
	else:
		global.punch_damage = 3

#	uzi upgrades
	if global.uzi_level == 0:
		global.uzi_fire_rate = 0.3
		global.uzi_damaga = 0.6
	elif global.uzi_level == 1:
		global.uzi_fire_rate = 0.2
		global.uzi_damaga = 0.8
	elif global.uzi_level == 2:
		global.uzi_fire_rate = 0.2
		global.uzi_damaga = 1
	elif global.uzi_level == 3:
		global.uzi_damaga = 1.2
		global.uzi_fire_rate = 0.1
	elif global.uzi_level == 4:
		global.uzi_fire_rate = 0.1
		global.uzi_damaga = 1.5
	else:
		global.uzi_damaga = 2
		global.uzi_fire_rate = 0.1
	
#	net gun upgrades
	if global.net_gun_level == 0:
		global.net_cooldown = 15
		global.net_time_staying = 5.0
	elif global.net_gun_level == 1:
		global.net_time_staying = 7.5
	elif global.net_gun_level == 2:
		global.net_cooldown = 10
	else:
		global.net_time_staying = 10

#	oxygen upgrades
	if global.oxygen_level == 0:
		global.oxygen_beginning = 120.0
	elif global.oxygen_level == 1:
		global.oxygen_beginning = 160.0
	elif global.oxygen_level == 2:
		global.oxygen_beginning = 180.0
	else:
		global.oxygen_beginning = 300.0

#	health upgrades
	if global.health_level == 0:
		global.health_beginning = 30
	elif global.health_level == 1:
		global.health_beginning = 50
	elif global.health_level == 2:
		global.health_beginning = 70
	else:
		global.health_beginning = 100

func _on_dive_button_pressed():
	global.resetgame()
	SceneTransition.change_scene("res://Scenes/main.tscn")

func _on_upgrade_speed_pressed():
	if global.speed_level < 3 and global.money >= speed_upgrade_costs[global.speed_level]:
		global.money -= speed_upgrade_costs[global.speed_level]
		global.speed_level += 1

func _on_upgrade_punch_pressed():
	if global.punch_level < 5 and global.money >= punch_upgrade_costs[global.punch_level]:
		global.money -= punch_upgrade_costs[global.punch_level]
		global.punch_level += 1

func _on_upgrade_uzi_pressed():
	if global.uzi_level < 5 and global.money >= uzi_upgrade_costs[global.uzi_level]:
		global.money -= uzi_upgrade_costs[global.uzi_level]
		global.uzi_level += 1

func _on_upgrade_net_gun_pressed():
	if global.net_gun_level < 3 and global.money >= net_gun_upgrade_costs[global.net_gun_level]:
		global.money -= net_gun_upgrade_costs[global.net_gun_level]
		global.net_gun_level += 1

func _on_upgrade_oxygen_pressed():
	if global.oxygen_level < 3 and global.money >= oxygen_upgrade_costs[global.oxygen_level]:
		global.money -= oxygen_upgrade_costs[global.oxygen_level]
		global.oxygen_level += 1

func _on_upgrade_health_pressed():
	if global.health_level < 3 and global.money >= health_upgrade_costs[global.health_level]:
		global.money -= health_upgrade_costs[global.health_level]
		global.health_level += 1
