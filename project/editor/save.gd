extends WiggleButton

@export var label: RichTextLabel = null


func _ready() -> void:
	super()
	pressed.connect(SaveManager.fast_save)
	SignalBus.fast_saved.connect(_update)


func _update() -> void:
	disabled = true
	await Tweens.create_backing(
		label,
		"text",
		"[center][color=#008000][wave amp=10 freq=40 connected=1]%s[/wave][/color][/center]" % label.text,
		0,
		0,
		1,
		1,
		0.35,
	).finished
	disabled = false


func _pressed() -> void:
	super()
	Audio.sound.save.play()
