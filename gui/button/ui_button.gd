class_name UIButton
extends BaseButton

@export var _panel: CanvasItem = self
@export var override_pivot: bool = false

@onready var _orig_scale: Vector2 = _panel.scale

@export var scale_coeff: float = 1.1

@export var do_disable: bool = false:
	set(v):
		do_disable = v
		if v:
			disable()
		else:
			enable()


func _ready() -> void:
	pivot_offset_ratio = Vector2(0.5, 0.5)
	if override_pivot:
		_panel.pivot_offset_ratio = Vector2(0.5, 0.5)
	focus_mode = Control.FOCUS_NONE
	#button_mask = 1
	if button_pressed and toggle_mode:
		_toggled(true)
	if disabled:
		do_disable = true


func _toggled(toggled_on: bool) -> void:
	toggled(toggled_on)


func toggled(toggled_on: bool) -> void:
	if toggled_on:
		Tweens.create_simple(_panel, "modulate", Color(2, 2, 2, 1), 0.3)
	else:
		Tweens.create_simple(_panel, "modulate", Color(1, 1, 1, 1), 0.3)


func _pressed() -> void:
	Audio.sound.click.play()
	Tweens.create_backing(_panel, "scale", _orig_scale * scale_coeff, 0.3 * 0.33, 0.3)


func press() -> void:
	if not disabled:
		_pressed()
		pressed.emit()


func disable() -> void:
	disabled = true
	Tweens.create_simple(_panel, "modulate:a", 0.5, 0.3)


func enable() -> void:
	disabled = false
	Tweens.create_simple(_panel, "modulate:a", 1, 0.3)
