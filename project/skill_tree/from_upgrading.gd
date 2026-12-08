extends RichTextLabel

@export var parent_control: Control = self

var was_shown: bool = false
var was_hidden: bool = false


func _ready() -> void:
	parent_control.hide()
	Editor.entered.connect(_on_mode_entered)
	Editor.exited.connect(_on_mode_exited)


func _on_mode_entered(mode: Editor.Mode) -> void:
	if mode == Editor.Mode.UPGRADING:
		_show()


func _on_mode_exited(mode: Editor.Mode) -> void:
	if mode == Editor.Mode.UPGRADING:
		_hide()


func _show() -> void:
	if not was_shown:
		was_shown = true
		parent_control.modulate.a = 0
		parent_control.show()
		Tweens.create_simple(parent_control, "modulate:a", 1, 1, 10, 1, 0.7)


func _hide() -> void:
	if not was_hidden:
		was_hidden = true
		text += "[img]%s[/img]" % ResourceLibrary.check_mark_texture.resource_path
		await Tweens.create_simple(parent_control, "modulate:a", 0, 0.7, 10, 1, 0.4).finished
		parent_control.hide()
