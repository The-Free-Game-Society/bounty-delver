extends CollisionShape2D

@export var color: Color = Color.SLATE_GRAY


func _draw() -> void:
	if shape:
		if shape is CapsuleShape2D:
			pass
		elif shape is CircleShape2D:
			draw_circle(position, shape.radius, color, true, -1, true)
		elif shape is RectangleShape2D:
			draw_rect(Rect2(-shape.size / 2, shape.size), color, true, -1, true)
		elif shape is ConvexPolygonShape2D:
			draw_colored_polygon(shape.points, color)
		elif shape is ConcavePolygonShape2D:
			draw_colored_polygon(shape.segments, color)
