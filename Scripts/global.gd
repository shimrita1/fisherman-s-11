extends Node

var sfx = true

var music = true:
	set(value):
		music = value
		if is_node_ready():
			if music:
				if not music_player.playing:
					music_player.play()
				music_player.stream_paused = false
			else:
				music_player.stream_paused = true

var music_player := AudioStreamPlayer.new()
var bg_music = preload("res://sounds/music/music off the hook.mp3")

var health_beginning = 30.0
var oxygen_beginning = 120.0
var rage = 0.0
var ragelevel = 1
var swim_speed: float = 400.0
var speedaddon = 100
var is_raged = false:
	set(value):
		is_raged = value
		if is_node_ready():
			var bus_idx = AudioServer.get_bus_index("Music")
			var pitch_effect = AudioServer.get_bus_effect(bus_idx, 0) as AudioEffectPitchShift
			if is_raged:
				music_player.pitch_scale = 5.0
				pitch_effect.pitch_scale = 0.5
			else:
				music_player.pitch_scale = 1.0
				pitch_effect.pitch_scale = 1.0

var ability = 1
var net_cooldown = 15
var net_time_staying = 5.0
var net_gun_cooldownfr = 0.0
var money_this_round = 0
var money = 0
var punch_damage = 0.9
var uzi_damaga = 0.6
var punch_cooldown = 0.8
var uzi_fire_rate = 0.3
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

func _ready():
	music_player.bus = "Music"
	music_player.stream = bg_music
	music_player.volume_db = -11.0
	music_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(music_player)
	if music:
		music_player.play()

func resetgame():
	health = health_beginning
	oxygen = oxygen_beginning
	ragelevel = 1
	rage = 0.0
	is_raged = false
	money_this_round = 0
	ability = 1
