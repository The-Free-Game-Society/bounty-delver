extends Node

@export var level_scene: PackedScene
@export var editor_scene: PackedScene
@export var skill_tree_scene: PackedScene


func change_scene(scene: PackedScene):
	assert(scene != get_tree().current_scene)
	get_tree().change_scene_to_packed(scene)
