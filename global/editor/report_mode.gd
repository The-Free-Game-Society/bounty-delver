extends EditorMode


func _init() -> void:
	is_editing = true


func enter() -> void:
	Editor.show_level()
	G.start_reporting()
