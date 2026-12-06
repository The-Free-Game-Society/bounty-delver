extends WiggleButton

@export var settings_control: Control = null


func _ready() -> void:
	super()
	settings_control.hide()


func _pressed() -> void:
	super()
	settings_control.visible = not settings_control.visible
	G.tree.paused = not G.tree.paused
