extends Node2D

@export var lerp_coeff: float = 5

@onready var inside: NinePatchRect = $NinePatchRect
@onready var outside: Polygon2D = $Polygon2D


func _process(delta: float) -> void:
	global_position.x = lerp(
		global_position.x,
		Editor.current_grid.global_position.x,
		lerp_coeff * delta,
	)


func _ready() -> void:
	inside.global_position = Vector2(-25, 0)
	inside.size = Vector2(1000, 600)
	var rect: Rect2 = inside.get_rect()
	outside.polygon = [
		rect.position,
		Vector2(rect.end.x, 0),
		rect.end,
		rect.position + Vector2(0, rect.end.y),
	]
