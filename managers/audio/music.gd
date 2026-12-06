class_name Music
extends Node

signal play_requested(player: AudioStreamPlayer, orig_db: float)

var _player: AudioStreamPlayer = null
var _orig_db: float = 0


func _ready() -> void:
	if get_child_count() == 0:
		return
	_player = get_child(0)
	_orig_db = _player.volume_db


func play() -> void:
	if not _player:
		return
	play_requested.emit(_player, _orig_db)
