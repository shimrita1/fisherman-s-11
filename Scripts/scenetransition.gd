extends CanvasLayer

@onready var color_rect: ColorRect = $ColorRect
var _is_transitioning: bool = false

func change_scene(target_path: String, duration: float = 0.5) -> void:
	if _is_transitioning:
		return
	_is_transitioning = true

	var tween := create_tween()
	tween.tween_property(color_rect, "color:a", 1.0, duration)
	await tween.finished

	get_tree().change_scene_to_file(target_path)

	var fade_in_tween := create_tween()
	fade_in_tween.tween_property(color_rect, "color:a", 0.0, duration)
	await fade_in_tween.finished

	_is_transitioning = false
