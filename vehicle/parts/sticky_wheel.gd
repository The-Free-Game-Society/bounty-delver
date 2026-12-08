extends Wheel


func _apply_drive() -> void:
	grid.sticky_counter += 1
	super()


func _remove_drive() -> void:
	grid.sticky_counter -= 1
	super()
