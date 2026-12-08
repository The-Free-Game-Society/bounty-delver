class_name DragButton
extends UIButton


func _ready() -> void:
	super()
	button_mask = 0


func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("select"):
		press()
