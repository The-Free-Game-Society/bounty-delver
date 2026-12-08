@tool
class_name VectorRendererPro
extends Node2D

enum ShapeType {
	RECTANGLE,
	CIRCLE,
}

@export_tool_button("Update", "ConvexPolygonShape2D") var btn_update: Callable = update

@export var shape_type: ShapeType = ShapeType.RECTANGLE:
	set(v):
		if v != shape_type:
			shape_type = v
			update()

@export var size: Vector2 = Vector2(100, 100):
	set(v):
		if v != size:
			size = v
			update()

@export var side_count: int = 12:
	set(v):
		if v != side_count:
			side_count = v
			update()

@export var enable_vector_rendering: bool = true:
	set(v):
		if v != enable_vector_rendering:
			enable_vector_rendering = v
			update()

@export var enable_fill: bool = true:
	set(v):
		if v != enable_fill:
			enable_fill = v
			update()

@export var fill_color: Color = Color.WHITE:
	set(v):
		if v != fill_color:
			fill_color = v
			update()

@export var enable_stroke: bool = true:
	set(v):
		if v != enable_stroke:
			enable_stroke = v
			update()

@export var stroke_color: Color = Color.BLACK:
	set(v):
		if v != stroke_color:
			stroke_color = v
			update()

@export var stroke_width: float = 1.0:
	set(v):
		if v != stroke_width:
			stroke_width = v
			update()

@export var stroke_offset: float = 0.0:
	set(v):
		if v != stroke_offset:
			stroke_offset = v
			update()

@export var stroke_trim_enabled: bool = false:
	set(v):
		if v != stroke_trim_enabled:
			stroke_trim_enabled = v
			update()

@export_range(0, TAU, 0.0001) var stroke_start_angle: float = 0.0:
	set(v):
		if v != stroke_start_angle:
			stroke_start_angle = v
			update()

@export_range(0, TAU, 0.0001) var stroke_end_angle: float = TAU:
	set(v):
		if v != stroke_end_angle:
			stroke_end_angle = v
			update()

@export var enable_curved_corners: bool = false:
	set(v):
		if v != enable_curved_corners:
			enable_curved_corners = v
			update()

@export var corner_curve_length: float = 10.0:
	set(v):
		if v != corner_curve_length:
			corner_curve_length = v
			update()

@export var enable_antialiasing: bool = true:
	set(v):
		if v != enable_antialiasing:
			enable_antialiasing = v
			update()

@export var enable_particle_rendering: bool = false:
	set(v):
		if v != enable_particle_rendering:
			enable_particle_rendering = v
			update()

@export var particle_radius: float = 5.0:
	set(v):
		if v != particle_radius:
			particle_radius = v
			update()

@export var width_curve: Curve:
	set(v):
		if v and width_curve != v:
				width_curve = v
				update()
				if not width_curve.changed.is_connected(update):
					width_curve.changed.connect(update)

@export var height_curve: Curve:
	set(v):
		if v and height_curve != v:
				height_curve = v
				update()
				if not height_curve.changed.is_connected(update):
					height_curve.changed.connect(update)

var particle_positions: PackedVector2Array = []
var polygon_vertex_indices: PackedInt32Array = []


func _draw() -> void:
	if not enable_vector_rendering:
		return

	if polygon_vertex_indices.size() > 2:
		var polygon_vertices: PackedVector2Array = PackedVector2Array()

		for vertex_index in polygon_vertex_indices:
			if vertex_index < particle_positions.size():
				polygon_vertices.push_back(particle_positions[vertex_index])

		if enable_fill:
			draw_polygon(polygon_vertices, [fill_color])

		if enable_stroke:
			var stroke_points: PackedVector2Array = generate_stroke_points(polygon_vertices)

			if stroke_trim_enabled and stroke_points.size() > 2:
				stroke_points = trim_stroke_by_angle(stroke_points)

			if stroke_points.size() > 2:
				draw_polyline(
					stroke_points,
					stroke_color,
					stroke_width,
					enable_antialiasing
				)

	if enable_particle_rendering:
		for particle_position in particle_positions:
			if enable_fill:
				draw_circle(particle_position, particle_radius, fill_color)
			if enable_stroke:
				var circle_points: PackedVector2Array = generate_circle_points(
					particle_position,
					particle_radius + stroke_offset,
				)
				draw_polyline(
					circle_points,
					stroke_color,
					stroke_width,
					enable_antialiasing
				)


func update():
	generate_shape()


func trim_stroke_by_angle(points: PackedVector2Array) -> PackedVector2Array:
	if points.size() < 3 or (stroke_start_angle == 0.0 and stroke_end_angle == TAU):
		return points

	var center: Vector2 = Vector2.ZERO
	for point in points:
		center += point
	center /= points.size()

	var trimmed_points: PackedVector2Array = PackedVector2Array()
	var start_angle: float = stroke_start_angle
	var end_angle: float = stroke_end_angle

	if end_angle < start_angle:
		end_angle += TAU

	for i in range(points.size()):
		var point: Vector2 = points[i]
		var relative_pos: Vector2 = point - center
		var angle: float = atan2(relative_pos.y, relative_pos.x)

		var normalized_angle: float = angle
		if angle < start_angle:
			normalized_angle += TAU

		if start_angle <= normalized_angle and normalized_angle <= end_angle:
			if trimmed_points.size() == 0 and normalized_angle > start_angle:
				var prev_index = (i - 1 + points.size()) % points.size()
				var prev_point: Vector2 = points[prev_index]
				var intersection: Vector2 = find_angle_intersection(
					prev_point,
					point,
					center,
					start_angle,
				)
				if intersection != Vector2.INF:
					trimmed_points.push_back(intersection)

			trimmed_points.push_back(point)

			var next_index = (i + 1) % points.size()
			if next_index != 0:
				var next_point: Vector2 = points[next_index]
				var next_relative_pos: Vector2 = next_point - center
				var next_angle: float = atan2(next_relative_pos.y, next_relative_pos.x)
				var next_normalized_angle: float = next_angle
				if next_angle < start_angle:
					next_normalized_angle += TAU

				if next_normalized_angle > end_angle:
					var intersection: Vector2 = find_angle_intersection(
						point,
						next_point,
						center,
						end_angle,
					)
					if intersection != Vector2.INF:
						trimmed_points.push_back(intersection)

	return trimmed_points


func find_angle_intersection(
	point1: Vector2,
	point2: Vector2,
	center: Vector2,
	angle_rad: float,
) -> Vector2:
	var ray_direction: Vector2 = Vector2(cos(angle_rad), sin(angle_rad))
	var ray_origin: Vector2 = center

	var segment_dir: Vector2 = point2 - point1
	var cross: float = ray_direction.x * segment_dir.y - ray_direction.y * segment_dir.x

	if abs(cross) < 0.0001:
		return Vector2.INF

	var t: float = ((ray_origin.x - point1.x) * ray_direction.y - (ray_origin.y - point1.y) * ray_direction.x) / cross
	var s: float = ((ray_origin.x - point1.x) * segment_dir.y - (ray_origin.y - point1.y) * segment_dir.x) / cross

	if 0 <= t and t <= 1 and s >= 0:
		return point1 + t * segment_dir

	return Vector2.INF


func generate_shape() -> void:
	particle_positions.clear()
	polygon_vertex_indices.clear()

	match shape_type:
		ShapeType.RECTANGLE:
			generate_rectangle_shape()
		ShapeType.CIRCLE:
			generate_circle_shape()

	apply_shape_deformation_from_curves()

	queue_redraw()


func generate_rectangle_shape() -> void:
	var half_size: Vector2 = size / 2
	particle_positions.clear()
	polygon_vertex_indices.clear()

	var point_count: int = max(side_count, 3)
	var corner_points: Array[Vector2] = [
		Vector2(-half_size.x, -half_size.y),
		Vector2(half_size.x, -half_size.y),
		Vector2(half_size.x, half_size.y),
		Vector2(-half_size.x, half_size.y),
	]

	for point_index in point_count:
		var interpolation_factor: float = float(point_index) / point_count
		var side_index: int = int(interpolation_factor * 4) % 4
		var side_progress: float = (interpolation_factor * 4) - side_index

		var start_point: Vector2 = corner_points[side_index]
		var end_point: Vector2 = corner_points[(side_index + 1) % 4]
		var point: Vector2 = start_point.lerp(end_point, side_progress)

		particle_positions.push_back(point)
		polygon_vertex_indices.push_back(point_index)


func generate_circle_shape() -> void:
	var point_count: int = max(side_count, 3)
	var angle_step: float = TAU / point_count

	for point_index in point_count:
		var angle: float = angle_step * point_index
		var particle_position: Vector2 = Vector2(cos(angle) * size.x / 2, sin(angle) * size.y / 2)
		particle_positions.push_back(particle_position)
		polygon_vertex_indices.push_back(point_index)


func apply_shape_deformation_from_curves() -> void:
	if width_curve == null and height_curve == null:
		return

	var center_point: Vector2 = Vector2.ZERO
	for point in particle_positions:
		center_point += point
	center_point /= particle_positions.size()

	var max_x_distance: float = 0.0
	var max_y_distance: float = 0.0

	for point in particle_positions:
		var x_distance: float = abs(point.x - center_point.x)
		var y_distance: float = abs(point.y - center_point.y)
		max_x_distance = max(max_x_distance, x_distance)
		max_y_distance = max(max_y_distance, y_distance)

	for point_index in particle_positions.size():
		var point: Vector2 = particle_positions[point_index]
		var relative_position: Vector2 = point - center_point

		var normalized_x: float = relative_position.x / max_x_distance if max_x_distance > 0 else 0.0
		var normalized_y: float = relative_position.y / max_y_distance if max_y_distance > 0 else 0.0

		if width_curve != null:
			var curve_factor: float = (normalized_y + 1.0) / 2.0
			var scale_factor: float = width_curve.sample(curve_factor)
			relative_position.x *= scale_factor

		if height_curve != null:
			var curve_factor: float = (normalized_x + 1.0) / 2.0
			var scale_factor: float = height_curve.sample(curve_factor)
			relative_position.y *= scale_factor

		particle_positions[point_index] = center_point + relative_position


func generate_stroke_points(polygon_vertices: PackedVector2Array) -> PackedVector2Array:
	var stroke_points: PackedVector2Array = PackedVector2Array()

	if enable_curved_corners:
		stroke_points = generate_curved_stroke_points(
			polygon_vertices,
			corner_curve_length,
			stroke_offset,
		)
	else:
		if stroke_offset == 0.0:
			stroke_points = polygon_vertices
			if stroke_points.size() > 0:
				stroke_points.push_back(stroke_points[0])
		else:
			var vertex_count: int = polygon_vertices.size()
			for vertex_index in vertex_count:
				var previous_point: Vector2 = polygon_vertices[(vertex_index - 1 + vertex_count) % vertex_count]
				var current_point: Vector2 = polygon_vertices[vertex_index]
				var next_point: Vector2 = polygon_vertices[(vertex_index + 1) % vertex_count]

				var tangent_vector: Vector2 = (next_point - previous_point).normalized()
				var normal_vector: Vector2 = tangent_vector.orthogonal()

				var offset_point: Vector2 = current_point - normal_vector * stroke_offset
				stroke_points.push_back(offset_point)

			if stroke_points.size() > 0:
				stroke_points.push_back(stroke_points[0])

	return stroke_points


func generate_circle_points(center_position: Vector2, radius: float) -> PackedVector2Array:
	var circle_points: PackedVector2Array = PackedVector2Array()
	var point_count: int = 120
	var angle_step: float = TAU / point_count

	for point_index in point_count:
		var angle: float = angle_step * point_index
		circle_points.push_back(center_position + Vector2(cos(angle), sin(angle)) * radius)

	circle_points.push_back(circle_points[0])
	return circle_points


func generate_curved_stroke_points(
	polygon_vertices: PackedVector2Array,
	curve_amount: float,
	margin: float = 0.0,
) -> PackedVector2Array:
	var curved_points: PackedVector2Array = PackedVector2Array()
	var vertex_count: int = polygon_vertices.size()

	if vertex_count < 3:
		return curved_points

	var points: PackedVector2Array = []
	var inbound_vectors: PackedVector2Array = []
	var outbound_vectors: PackedVector2Array = []

	for vertex_index in vertex_count:
		var previous_point: Vector2 = polygon_vertices[(vertex_index - 1 + vertex_count) % vertex_count]
		var current_point: Vector2 = polygon_vertices[vertex_index]
		var next_point: Vector2 = polygon_vertices[(vertex_index + 1) % vertex_count]

		var tangent_vector: Vector2 = (next_point - previous_point).normalized()
		var normal_vector: Vector2 = tangent_vector.orthogonal()
		var curve_vector: Vector2 = tangent_vector * curve_amount

		var margin_point: Vector2 = current_point - normal_vector * margin
		points.push_back(margin_point)
		outbound_vectors.push_back(curve_vector)
		inbound_vectors.push_back(-curve_vector)

	for vertex_index in vertex_count:
		var current_point: Vector2 = points[vertex_index]
		var next_point: Vector2 = points[(vertex_index + 1) % vertex_count]
		var outbound_vector: Vector2 = outbound_vectors[vertex_index]
		var inbound_vector: Vector2 = inbound_vectors[(vertex_index + 1) % vertex_count]

		curved_points.push_back(current_point)

		var segment_step_count: int = int(max(1, current_point.distance_to(next_point) / 2.0))
		for step_index in range(1, segment_step_count):
			var interpolation_factor: float = step_index / float(segment_step_count)

			var interpolated_outbound: Vector2 = current_point + outbound_vector * interpolation_factor
			var interpolated_inbound: Vector2 = next_point + inbound_vector * (1.0 - interpolation_factor)
			var curved_point: Vector2 = current_point.lerp(
				interpolated_outbound,
				interpolation_factor,
			).lerp(
				interpolated_inbound.lerp(next_point, interpolation_factor),
				interpolation_factor,
			)

			curved_points.push_back(curved_point)

		curved_points.push_back(next_point)

	return curved_points
