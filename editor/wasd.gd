extends RichTextLabel

@export var parent_control: Control = self


func _ready() -> void:
	parent_control.show()
	G.level_camera.moved_first_time.connect(_hide)


func _hide() -> void:
	if G.tutorial:
		Audio.sound.click.play()
	text += "[img]res://gui/textures/check_mark.png[/img]"
	await Tweens.create_simple(parent_control, "modulate:a", 0, 0.7, 10, 1, 0.4).finished
	parent_control.hide()
