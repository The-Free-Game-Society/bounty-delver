extends Node2D


func _ready() -> void:
	GlobalRefs.mouse = self
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _process(_delta: float) -> void:
	global_position = get_global_mouse_position()
