extends Control


func _ready() -> void:
	Editor.show_in(self, [Editor.Mode.CONNECTING_GROUPS])
