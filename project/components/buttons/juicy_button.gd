class_name JuicyButton
extends UIButton


func _ready() -> void:
	super()
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)


func _on_mouse_entered() -> void:
	Audio.sound.select.play()
	Tweens.create_simple(_panel, "scale", _orig_scale * scale_coeff, 0.3 * 0.33)


func _on_mouse_exited() -> void:
	Tweens.create_simple(_panel, "scale", _orig_scale, 0.3)


func _pressed() -> void:
	Audio.sound.click.play()
	Tweens.create_backing(_panel, "scale", _orig_scale, 0.3 * 0.33, 0.3)
