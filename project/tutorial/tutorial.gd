extends Control


func _ready() -> void:
	SignalBus.tutorial_changed.connect(_update)
	_update()


func _update() -> void:
	if PersistentData.tutorial:
		show()
	else:
		hide()
