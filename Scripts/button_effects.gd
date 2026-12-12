extends Node
class_name ButtonEffects

@export var press_sound_effect: AudioStream
@export var hover_sound_effect: AudioStream


@onready var press_audio_player := AudioStreamPlayer.new()
@onready var hover_audio_player := AudioStreamPlayer.new()
@onready var button: TextureButton = get_parent()

var tween: Tween

func _ready() -> void:
	button.mouse_entered.connect(_on_mouse_hovered.bind(true))
	button.mouse_exited.connect(_on_mouse_hovered.bind(false))
	button.pressed.connect(_on_button_pressed)
	add_child(press_audio_player)
	add_child(hover_audio_player)

func _on_button_pressed() -> void:
	if button.disabled or not global.sfx:
		return
		
	press_audio_player.stream = press_sound_effect
	press_audio_player.play()

func _on_mouse_hovered(hovered: bool) -> void:
	if button.disabled or not global.sfx:
		return
		
	if hovered:
		hover_audio_player.stream = hover_sound_effect
		hover_audio_player.play()
