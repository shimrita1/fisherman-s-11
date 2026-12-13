extends Node

var sfx = true
var music = true

var health_beginning = 30.0
var oxygen_beginning = 60.0
var rage = 0.0
var ragelevel = 1
var swim_speed: float = 400.0
var speedaddon = 100
var is_raged = false
var ability = 1
var net_cooldown = 15
var net_time_staying = 5.0
var net_gun_cooldownfr = 0.0
var money_this_round = 0
var money = 0
var punch_damage = 0.9
var uzi_damaga = 0.8
var punch_cooldown = 0.8
var uzi_fire_rate = 0.4
var speed_level = 0
var punch_level = 0
var uzi_level = 0
var net_gun_level = 0
var health_level = 0
var oxygen_level = 0
var rage_requiermentlvl1 = 50
var rage_requiermentother = 100

var health = health_beginning
var oxygen = oxygen_beginning

func resetgame():
	health = health_beginning
	oxygen = oxygen_beginning
	ragelevel = 1
	rage = 0.0
	is_raged = false
	money_this_round = 0
	ability = 1
