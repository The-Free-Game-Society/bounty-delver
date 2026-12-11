extends Wheel


func _apply_drive() -> void:
	vehicle.sticky_counter += 1
	super()


func _remove_drive() -> void:
	vehicle.sticky_counter -= 1
	super()
