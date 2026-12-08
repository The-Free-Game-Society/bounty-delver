extends HSlider

@export var bus_name: StringName = ""

var _bus_idx: int = -1


func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	_bus_idx = AudioServer.get_bus_index(bus_name)
	set_bus_volume(100)
	value_changed.connect(_on_value_changed)


func _on_value_changed(new_value: float) -> void:
	set_bus_volume(new_value)


func set_bus_volume(linear_value: float) -> void:
	AudioServer.set_bus_volume_db(_bus_idx, linear_to_db(linear_value / 100))
	AudioServer.set_bus_mute(_bus_idx, linear_value == 0.0)


func _on_mouse_entered() -> void:
	Audio.sound.select.play()
