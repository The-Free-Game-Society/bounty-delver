extends JuicyButton

@export var tutorial_control: Control = null
@export var time: float = 3
@export var progress: TextureProgressBar = null

var _elapsed: float = 0
var _used: bool = false


func _ready() -> void:
	super()
	GlobalRefs.level.picked_up_ore.connect(_update)


func _process(delta: float) -> void:
	if not _used:
		if Input.is_action_pressed("e"):
			_elapsed += delta
			if _elapsed >= time:
				_update()
				_elapsed = 0
		else:
			_elapsed = 0
		progress.value = (_elapsed / time) * 100


func _update() -> void:
	_used = true
	disable()
	await Tweens.create_simple(tutorial_control, "modulate:a", 0, 0.7,).finished
	PersistentData.tutorial = false
	tutorial_control.hide()
