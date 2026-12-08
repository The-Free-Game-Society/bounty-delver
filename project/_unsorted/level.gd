extends WiggleButton


func _ready() -> void:
	super()
	Editor.show_in(self, [Editor.Mode.UPGRADING])
	pressed.connect(Editor.back_to_building)
