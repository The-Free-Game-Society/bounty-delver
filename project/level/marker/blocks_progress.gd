@tool
extends HBoxContainer

@export var textures: Dictionary[Terrain.Block, Control] = {}
@export_tool_button("Update", "AnimationAutoFit") var update_button: Callable = _update


func _ready() -> void:
	# HACK
	return
	_update()


func _update() -> void:
	for i in textures:
		textures[i].size_flags_stretch_ratio = Terrain.get_zone_length(i)
