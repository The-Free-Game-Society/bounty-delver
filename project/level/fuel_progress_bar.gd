extends ProgressBar

@export var parent_container: Control = self

@onready var label: Label = $Label


func _physics_process(_delta: float) -> void:
	var _max_val: float = GlobalRefs.vehicle.max_fuel
	var _val: float = GlobalRefs.vehicle.fuel
	max_value = _max_val
	value = _val
	label.text = Utils.compact(int(_val)) + "/" + Utils.compact(int(_max_val))
	parent_container.tooltip_text = label.text
