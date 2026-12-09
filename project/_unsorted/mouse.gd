class_name Mouse
extends AnimatedSprite2D


func _process(_delta: float) -> void:
	global_position = get_global_mouse_position()


func _ready() -> void:
	GlobalRefs.mouse = self
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("select"):
		Audio.sound.press.play()
		frame = 1
	elif event.is_action_released("select"):
		Audio.sound.release.play()
		frame = 0
