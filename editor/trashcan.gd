extends TextureButton


func _ready() -> void:
	Editor.show_in(self, [Editor.Mode.PLACING_PARTS, Editor.Mode.CONNECTING_GROUPS])
	pressed.connect(_remove)


func _input(event: InputEvent) -> void:
	if event.is_action_released("select"):
		if get_rect().has_point(get_global_mouse_position()):
			_remove()


func _remove() -> void:
	var temp: Part = Editor.current_grid.currently_grabbed
	if temp:
		temp.remove()
