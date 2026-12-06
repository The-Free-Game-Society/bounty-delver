extends RichTextLabel

@export var parent_container: Control = self
@export var value_var: StringName = ""


func _ready() -> void:
	Editor.show_in(
		parent_container,
		[Editor.Mode.PLACING_PARTS, Editor.Mode.CONNECTING_GROUPS, Editor.Mode.UPGRADING],
	)
	Editor.exited.connect(_on_mode_exited)
	G.buy_success.connect(_update_success)
	G.buy_failed.connect(_update_fail)
	_update_success()


func _on_mode_exited(mode: Editor.Mode) -> void:
	if mode == Editor.Mode.REPORTING:
		_update_success()


func _update_success() -> void:
	var temp: int = G.get(value_var)
	tooltip_text = str(temp)
	text = G.compact(temp)


func _update_fail() -> void:
	Tweens.create_backing(self, "text", G.text_shake, 0, 0, 1, 1, 0.35)
