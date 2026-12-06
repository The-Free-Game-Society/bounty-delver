class_name SpinnyButton
extends JuicyButton


func _pressed() -> void:
	Audio.sound.click.play()
	Tweens.create_simple(_panel, "rotation", wrapf(_panel.rotation + TAU, 0, 2 * TAU), 0.7, 6, 1)
