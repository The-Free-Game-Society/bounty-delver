extends WiggleButton

@export var settings_control: Control = null


func _ready() -> void:
	super()
	settings_control.hide()


func _pressed() -> void:
	super()
	settings_control.visible = not settings_control.visible
	get_tree().paused = not get_tree().paused
