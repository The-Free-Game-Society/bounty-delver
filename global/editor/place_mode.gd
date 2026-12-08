extends EditorMode


func _init() -> void:
	is_editing = true


func enter() -> void:
	Audio.music.building.play()
	Editor.show_level()
	G.level_camera.zoom = Vector2(0.91, 0.91)
