extends JuicyButton


func _ready() -> void:
	super()
	Editor.show_in(self, [Editor.Mode.REPORTING])
	pressed.connect(Editor.back_to_building)
