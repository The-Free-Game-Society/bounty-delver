extends Part

@export var fuel: float = 500


func _setup() -> void:
	super()
	vehicle.max_fuel += fuel


func remove() -> bool:
	if not super():
		return false
	vehicle.max_fuel -= fuel
	return true

#func trigger(toggle_on: bool) -> void:
	#super(toggle_on)
	#if toggle_on:
		#grid.tank_fuel += fuel
	#else:
		#grid.tank_fuel -= fuel
