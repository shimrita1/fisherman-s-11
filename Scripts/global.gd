extends Node

var sfx = true
var music = true

var health_beginning = 100.0
var oxygen_beginning = 120.0
var rage = 0.0
var ragelevel = 1
var swim_speed: float = 400.0
var speedaddon = 100
var is_raged = false
var ability = 1
var net_cooldown = 15
var net_cooldown_raged = 10
var net_gun_cooldownfr = 0.0
var money_this_round = 0
var money = 20000
var punch_damage = 0.9
var uzi_damaga = 0.8
var punch_cooldown = 0.8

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
