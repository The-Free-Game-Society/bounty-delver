extends RichTextLabel


func _ready() -> void:
	Editor.failed_fighting.connect(_fail)


func _fail() -> void:
	Tweens.create_backing(self, "text", Utils.text_shake, 0, 0, 1, 1, 0.35)
