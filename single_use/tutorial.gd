extends Control


func _ready() -> void:
	G.tutorial_changed.connect(_update)
	_update()


func _update() -> void:
	if G.tutorial:
		show()
	else:
		hide()
