extends JuicyButton


func _ready() -> void:
	super()
	Editor.show_in(self, [Editor.Mode.PLACING_PARTS, Editor.Mode.CONNECTING_GROUPS])
	pressed.connect(Editor.start_run)
