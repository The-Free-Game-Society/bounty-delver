extends EditorMode


func _init() -> void:
	is_editing = true


func enter() -> void:
	Editor.show_level()


func on_part_pressed(part: Part) -> void:
	if part.grid != Editor.current_grid:
		return
	print(part.id)
