extends PassiveFish

var is_camo := false
var camo_tween: Tween

func _physics_process(delta: float) -> void:
	super(delta)

	if isdead:
		if camo_tween:
			camo_tween.kill()
		return

	var should_hide := isInLOS or flee_timer > 0.0
	if should_hide != is_camo:
		is_camo = should_hide
		_fade_to(0.02 if is_camo else 1.0)

func takehit(from_position: Vector2, weapon: String):
	if hit_cooldown > 0.0 or isdead:
		return
	if camo_tween:
		camo_tween.kill()
	await super(from_position, weapon)
	if not isdead and is_camo:
		_fade_to(0.02)

func _fade_to(alpha: float) -> void:
	if camo_tween:
		camo_tween.kill()
	camo_tween = create_tween()
	camo_tween.tween_property($AnimatedSprite2D, "modulate:a", alpha, 0.3)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)
