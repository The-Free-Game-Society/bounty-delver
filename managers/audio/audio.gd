extends Node

@export var music: Dictionary[StringName, Music] = {}
@export var crossfade_duration: float = 1.5
@export var sound: Dictionary[StringName, Sound] = {}
var _current_player: AudioStreamPlayer = null
var _fade_tween: Tween = null
var _fading_player: AudioStreamPlayer = null

func _ready() -> void:
	for key in music:
		var m: Music = music[key]
		if m and not m.play_requested.is_connected(_on_music_play_requested):
			m.play_requested.connect(_on_music_play_requested)

# killing the tween drops its pending stop callback, leaving the old player audible at -80 db
func _kill_fade() -> void:
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()
	if _fading_player and _fading_player.playing:
		_fading_player.stop()
	_fading_player = null

func stop_music(fade: bool = true) -> void:
	if not _current_player or not _current_player.playing:
		return

	_kill_fade()

	if fade:
		_fade_tween = create_tween()
		_fade_tween.tween_property(_current_player, "volume_db", -80.0, crossfade_duration)
		_fade_tween.tween_callback(_current_player.stop)
		_fading_player = _current_player
	else:
		_current_player.stop()

	_current_player = null

func _on_music_play_requested(new_player: AudioStreamPlayer, orig_db: float) -> void:
	if new_player == _current_player and new_player.playing:
		return
	
	_kill_fade()
 	
	var old_player: AudioStreamPlayer = _current_player
	_current_player = new_player
 	
	_fade_tween = create_tween().set_parallel(true)
	
	if old_player and old_player.playing:
		_fade_tween.tween_property(old_player, "volume_db", -80.0, crossfade_duration)
		_fade_tween.tween_callback(old_player.stop).set_delay(crossfade_duration)
		_fading_player = old_player
	
	new_player.volume_db = -80.0
	print(new_player.pitch_scale)
	new_player.play(randf_range(0, new_player.stream.get_length()))
	_fade_tween.tween_property(new_player, "volume_db", orig_db, crossfade_duration)
