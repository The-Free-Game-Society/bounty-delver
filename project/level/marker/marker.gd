@tool
extends Control

@export var min_value: float = 0.0:
	set(v):
		min_value = v
		_update_marker()

@export var max_value: float = 100.0:
	set(v):
		max_value = v
		_update_marker()

@export var value: float = 50.0:
	set(v):
		value = v
		_update_marker()

@export var marker: Control = null
@export var parent_container: Control = null


func _ready() -> void:
	_update_marker()
	if not Engine.is_editor_hint():
		Editor.show_in(parent_container, [Editor.Mode.RUNNING])
		max_value = 1400
		_update_value()
		GlobalRefs.terrain.block_broken.connect(_update_value)
		Editor.entered.connect(_on_mode_entered)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_update_marker()


func _on_mode_entered(mode: Editor.Mode) -> void:
	if mode == Editor.Mode.RUNNING:
		_update_value()


func _update_value() -> void:
	value = GlobalRefs.terrain.world_to_tile(Editor.current_grid.global_position + Vector2(250, 0)).x


func _update_marker() -> void:
	if not is_instance_valid(marker):
		return

	var t: float = clampf((value - min_value) / (max_value - min_value), 0.0, 1.0)

	marker.position.x = t * size.x - marker.size.x * 0.5
	marker.position.y = size.y * 0.5 - marker.size.y * 0.5
