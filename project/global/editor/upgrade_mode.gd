extends EditorMode


func _init() -> void:
	is_editing = true


func enter() -> void:
	Audio.music.upgrading.play()
	Editor.show_skill_tree()
	GlobalRefs.skill_tree_camera.zoom = Vector2(0.488, 0.488)
