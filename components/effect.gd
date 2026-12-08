class_name Effect
extends Node2D

@export var particles: Dictionary[CPUParticles2D, float] = {}

var _max_finished_count: int = 0
var _finished_count: int = 0
var elapsed: float = 0


func _ready() -> void:
	for i in particles.keys():
		_max_finished_count += 1
		i.finished.connect(_on_finished)


func _process(delta: float) -> void:
	elapsed += delta
	for particle in particles.keys():
		if elapsed >= particles[particle]:
			particle.restart()
			particles.erase(particle)


func _on_finished() -> void:
	_finished_count += 1
	if _finished_count >= _max_finished_count:
		queue_free()
