class_name Breaker
extends Area2D

signal request_used

@export var size: Vector2i = Vector2i.ONE
@export var anchor: Vector2i = Vector2i.ZERO
@export var cooldown: float = 1
@export var damage: float = 25
@export var can_use: bool = false
@export var needs_approval: bool = true
@export var effect_prefab: PackedScene

var _elapsed: float = 0
var _tilemaps: Array[Terrain] = []


func _ready() -> void:
	monitorable = true
	monitoring = true
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _physics_process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= cooldown:
		_elapsed = cooldown
	if can_use and _elapsed >= cooldown and not _tilemaps.is_empty():
		if needs_approval:
			request_used.emit()
		else:
			use()


func _on_body_entered(body: Node2D) -> void:
	if body is Terrain:
		_tilemaps.push_back(body)


func _on_body_exited(body: Node2D) -> void:
	if body is Terrain and body in _tilemaps:
		_tilemaps.erase(body)


func use() -> void:
	_elapsed = 0
	_hit()


func _hit() -> void:
	for tilemap in _tilemaps:
		var center_cell: Vector2i = tilemap.local_to_map(tilemap.to_local(global_position))
		var check: bool = false
		for cell in get_local_grid(center_cell):
			if tilemap.hit(cell, damage):
				check = true
		if check and effect_prefab:
			Utils.spawn(effect_prefab, global_position, global_rotation)
			Audio.sound.pickaxing.play()


func get_local_grid(cell: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for x in range(size.x):
		for y in range(size.y):
			var relative_cell: Vector2i = Vector2i(x, y) - anchor
			var rotated_relative: Vector2i = _rotate_vector2i(relative_cell, global_rotation)
			cells.push_back(cell + rotated_relative)
	return cells


func _rotate_vector2i(v: Vector2i, angle: float) -> Vector2i:
	var steps = int(round(angle / (PI / 2))) % 4
	steps = wrapi(steps, 0, 4)
	match steps:
		0: return v
		1: return Vector2i(-v.y, v.x)
		2: return Vector2i(-v.x, -v.y)
		3: return Vector2i(v.y, -v.x)
	return v


func toggle(toggle_on: bool = not can_use) -> void:
	can_use = toggle_on
