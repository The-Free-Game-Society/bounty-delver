class_name OccluderPolygon
extends LightOccluder2D


func _ready() -> void:
	#occluder_light_mask = 2
	var parent: Variant = get_parent()
	occluder = OccluderPolygon2D.new()
	if parent is CollisionPolygon2D:
		occluder.polygon = parent.polygon
	elif parent is CollisionShape2D:
		if parent.shape:
			var shape: Shape2D = parent.shape
			if shape is CapsuleShape2D:
				occluder.polygon = _get_capsule_points(shape.height, shape.radius)
			elif shape is CircleShape2D:
				occluder.polygon = _get_circle_points(shape.radius)
			elif shape is RectangleShape2D:
				occluder.polygon = _get_rectangle_points(shape.size)
			elif shape is ConvexPolygonShape2D:
				occluder.polygon = shape.points
			elif shape is ConcavePolygonShape2D:
				occluder.polygon = shape.segments
	else:
		occluder = null


func _get_capsule_points(height: float, radius: float) -> PackedVector2Array:
	var points: PackedVector2Array
	var turn_step: float = TAU / 24.0
	for i in range(24):
		var ofs: Vector2 = Vector2(
			0.0,
			(-height * 0.5 + radius)
			if (i > 6 and i <= 18)
			else (height * 0.5 - radius)
		)
		points.push_back(
			Vector2(
				sin(i * turn_step),
				cos(i * turn_step)
			) * radius + ofs
		)
		if i == 6 or i == 18:
			points.push_back(
				Vector2(
					sin(i * turn_step),
					cos(i * turn_step)
				) * radius - ofs
			)
	return points


func _get_circle_points(radius: float) -> PackedVector2Array:
	var points: PackedVector2Array
	var turn_step: float = TAU / 24.0
	for i in range(24):
		points.push_back(Vector2(cos(i * turn_step), sin(i * turn_step)) * radius)
	return points


func _get_rectangle_points(size: Vector2) -> PackedVector2Array:
	var points: PackedVector2Array
	points.resize(5)
	points[0] = -size * 0.5
	points[1] = Vector2(size.x, -size.y) * 0.5
	points[2] = size * 0.5
	points[3] = Vector2(-size.x, size.y) * 0.5
	points[4] = -size * 0.5
	return points
