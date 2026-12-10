extends PassiveFish

@export var gas_cooldown_time: float = 0.5

var gas_cooldown: float = 0.0

func _physics_process(delta: float) -> void:
	if gas_cooldown > 0.0:
		gas_cooldown -= delta
	
	if isdead or hit_cooldown > 0.0 or not isInLOS or not player:
		super(delta)
		return

	is_chasing = true
	
	if gas_cooldown <= 0.0:
		gas_cooldown = gas_cooldown_time
	
	
