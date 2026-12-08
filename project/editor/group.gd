extends SpinnyButton


func _ready() -> void:
	super()
	pressed.connect(Editor.edit_groups_toggle)
	Editor.show_in(
		self,
		[Editor.Mode.PLACING_PARTS, Editor.Mode.CONNECTING_GROUPS],
		Editor.has_parts,
	)
