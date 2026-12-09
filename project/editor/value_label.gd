@abstract
class_name ValueLabel
extends RichTextLabel

@export var parent_container: Control = self


func _ready() -> void:
	Editor.show_in(
		parent_container,
		[Editor.Mode.PLACING_PARTS, Editor.Mode.CONNECTING_GROUPS, Editor.Mode.UPGRADING],
	)
	Editor.exited.connect(_on_mode_exited)
	SignalBus.buy_succeeded.connect(_update_success)
	SignalBus.buy_failed.connect(_update_fail)
	_update_success()


@abstract
func _get_value()-> int


func _on_mode_exited(mode: Editor.Mode) -> void:
	if mode == Editor.Mode.REPORTING:
		_update_success()


func _update_success() -> void:
	var temp: int = _get_value()
	tooltip_text = str(temp)
	text = Utils.compact(temp)


func _update_fail() -> void:
	Tweens.create_backing(self, "text", Utils.text_shake, 0, 0, 1, 1, 0.35)
