extends JuicyButton


func _ready() -> void:
	super()
	Editor.show_in(self, [Editor.Mode.RUNNING])
	pressed.connect(SignalBus.finished_run.emit)
