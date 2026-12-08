extends Node

var timers: Dictionary[String, RuntimeTimer] = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	if timers.is_empty():
		return
	for timer in timers.values():
		timer.update(delta)


func create_timer(
	new_name: String,
	new_time: float,
	on_timeout: Callable,
	cycled: bool = false,
	autostart: bool = true,
) -> RuntimeTimer:
	var timer: RuntimeTimer = RuntimeTimer.new(new_time, on_timeout, cycled)
	timers.set(new_name, timer)
	if autostart:
		timer.start()
	return timer


func remove_timer(new_name: String) -> void:
	if new_name not in timers:
		return
	timers[new_name].stop()
	timers.erase(new_name)
