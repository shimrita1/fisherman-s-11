extends Control

var defult_modulation = Color(0.243, 0.243, 0.243, 0.902)
var picked_modulation = Color(0.839, 0.839, 0.839, 1.0)
var locked_modulation = Color(0.09, 0.09, 0.09, 0.902)

@onready var punch_segment: TextureRect = $"Panel/ability wheel/punch sagment"
@onready var uzi_segment: TextureRect = $"Panel/ability wheel/uzi sagment"
@onready var speed_segment: TextureRect = $"Panel/ability wheel/speed sagment"
@onready var net_gun_segment: TextureRect = $"Panel/ability wheel/net gun sagment"

@onready var uzi_icon: TextureRect = $"Panel/ability wheel/uzi icon"
@onready var speed_icon: TextureRect = $"Panel/ability wheel/speed icon"
@onready var net_gun_icon: TextureRect = $"Panel/ability wheel/net gun icon"

@onready var uzi_lock: TextureRect = $"Panel/ability wheel/lock uzi"
@onready var speed_lock: TextureRect = $"Panel/ability wheel/lock speed"
@onready var net_gun_lock: TextureRect = $"Panel/ability wheel/lock net gun"

@onready var sfx_hover = 0


@export var hover_sound_effect: AudioStream
@onready var hover_audio_player := AudioStreamPlayer.new()

@export var press_sound_effect: AudioStream
@onready var press_audio_player := AudioStreamPlayer.new()

func _ready():
	visible = false
	punch_segment.modulate = defult_modulation
	uzi_segment.modulate = defult_modulation
	speed_segment.modulate = defult_modulation
	net_gun_segment.modulate = defult_modulation
	add_child(hover_audio_player)
	add_child(press_audio_player)
	hover_audio_player.stream = hover_sound_effect
	press_audio_player.stream = press_sound_effect




func _process(delta):
	var screen_center = size / 2
	var mouse_pos_centered = get_local_mouse_position() - screen_center

	if Input.is_action_pressed("ability wheel"):
		visible = true

		punch_segment.modulate = defult_modulation
		uzi_segment.modulate = defult_modulation
		speed_segment.modulate = defult_modulation
		net_gun_segment.modulate = defult_modulation
		speed_icon.visible = true
		uzi_icon.visible = true
		net_gun_icon.visible = true
		speed_lock.visible = false
		uzi_lock.visible = false
		net_gun_lock.visible = false

		if global.ragelevel == 1:
			uzi_segment.modulate = locked_modulation
			speed_segment.modulate = locked_modulation
			net_gun_segment.modulate = locked_modulation
			speed_icon.visible = false
			uzi_icon.visible = false
			net_gun_icon.visible = false
			speed_lock.visible = true
			uzi_lock.visible = true
			net_gun_lock.visible = true
		elif global.ragelevel == 2:
			uzi_segment.modulate = locked_modulation
			net_gun_segment.modulate = locked_modulation
			uzi_icon.visible = false
			net_gun_icon.visible = false
			uzi_lock.visible = true
			net_gun_lock.visible = true
		elif global.ragelevel == 3:
			net_gun_segment.modulate = locked_modulation
			net_gun_icon.visible = false
			net_gun_lock.visible = true
		else:
			pass
		if mouse_pos_centered.x < 0 and mouse_pos_centered.y < 0:
			punch_segment.modulate = picked_modulation
			if sfx_hover != 1: 
				if global.sfx:
					hover_audio_player.play()
				sfx_hover = 1
		elif mouse_pos_centered.x >= 0 and mouse_pos_centered.y < 0 and global.ragelevel >= 3:
			uzi_segment.modulate = picked_modulation
			if sfx_hover != 2: 
				if global.sfx:
					hover_audio_player.play()
				sfx_hover = 2
		elif mouse_pos_centered.x < 0 and mouse_pos_centered.y >= 0 and global.ragelevel >= 2:
			speed_segment.modulate = picked_modulation
			if sfx_hover != 3: 
				if global.sfx:
					press_audio_player.play()
				sfx_hover = 3
		else:
			if global.ragelevel >= 4:
				net_gun_segment.modulate = picked_modulation
			if sfx_hover != 4: 
				if global.sfx:
					press_audio_player.play()
				sfx_hover = 4
				

	if Input.is_action_just_released("ability wheel"):
		if global.sfx:
			press_audio_player.play()
		visible = false
		if mouse_pos_centered.x < 0 and mouse_pos_centered.y < 0:
			global.ability = 1
		elif mouse_pos_centered.x >= 0 and mouse_pos_centered.y < 0 and global.ragelevel >= 3:
			global.ability = 2
		elif mouse_pos_centered.x < 0 and mouse_pos_centered.y >= 0 and global.ragelevel >= 2:
			global.ability = 3
		else:
			if global.ragelevel >= 4:
				global.ability = 4
