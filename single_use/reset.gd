extends TextureButton


func _ready() -> void:
	Editor.show_in(self, [Editor.Mode.PLACING_PARTS, Editor.Mode.CONNECTING_GROUPS])
	pressed.connect(_grid_pos_reset)


func _grid_pos_reset() -> void:
	Editor.current_grid.global_position.y = -25
	Editor.current_grid.clear()
