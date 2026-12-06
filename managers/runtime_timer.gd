class_name RuntimeTimer
extends RefCounted

var time: float
var elapsed: float
var running: bool = false
var paused: bool = false
var cycled: bool = false
var on_timeout: Callable


func _init(new_time: float, new_func: Callable, new_cycled: bool) -> void:
	time = max(new_time, 0.001)
	elapsed = 0
	on_timeout = new_func
	cycled = new_cycled


func start() -> RuntimeTimer:
	elapsed = 0
	running = true
	paused = false
	return self


func pause() -> RuntimeTimer:
	if running:
		paused = true
	return self


func resume() -> RuntimeTimer:
	if running:
		paused = false
	return self


func stop() -> RuntimeTimer:
	running = false
	paused = false
	return self


func update(delta: float) -> void:
	if not running or paused:
		return
	elapsed += delta
	if elapsed > time:
		if on_timeout.is_valid():
			on_timeout.call()
		if cycled:
			elapsed = 0
		else:
			running = false
