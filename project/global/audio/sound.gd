class_name Sound
extends Node

@export var min_pitch: float = 1.0
@export var max_pitch: float = 1.0

@onready var _players: Array[Node] = get_children()


func play() -> void:
	var player: AudioStreamPlayer = _players.pick_random() as AudioStreamPlayer
	if not player:
		return
	player.pitch_scale = randf_range(min_pitch, max_pitch)
	player.play()
