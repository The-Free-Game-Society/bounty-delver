class_name Utils

const THRESHOLDS: Dictionary[int, String] = {
	1_000_000_000_000: "T",
	1_000_000_000: "B",
	1_000_000: "M",
	1_000: "K",
}
const SPAWN_RECT: Rect2 = Rect2(
	Vector2(960, 95),
	Vector2(400, 350)
)
const DIAGONAL: float = 551
const CENTER: Vector2 = Vector2(480, 270)
const SCREEN: Rect2 = Rect2(
	Vector2.ZERO,
	Vector2(960, 540)
)


static func text_shake(original_text: String) -> String:
	return "[right][color=#ff3b3b][shake rate=25 level=20]%s[/shake][/color][/right]" % original_text


static func compact(number: int, symbol_limit: int = 4) -> String:
	if str(number).length() <= symbol_limit:
		return str(number)
	for threshold in THRESHOLDS:
		if number < threshold:
			continue
		var value: float = float(number) / float(threshold)
		var suffix: String = THRESHOLDS[threshold]
		for decimal_places in range(3, -1, -1):
			var formatted: String
			if decimal_places == 0:
				formatted = str(int(floor(value))) + suffix
			else:
				var factor: float = pow(10.0, decimal_places)
				var truncated: float = floor(value * factor) / factor
				formatted = (("%." + str(decimal_places) + "f") % truncated).rstrip("0").rstrip(".") + suffix
			if formatted.length() <= symbol_limit:
				return formatted
	return str(number).left(symbol_limit)


static func with_separators(number: int, separator: String = ",") -> String:
	var digits: String = str(number)
	var result: String = ""
	var count: int = 0

	for i in range(digits.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			result = separator + result
		result = digits[i] + result
		count += 1

	return result


static func spawn1(
	scene: PackedScene,
	new_position: Vector2 = random_rect_point(),
	new_rotation: float = 0,
	parent: Node = GlobalRefs.level,
) -> Node2D:
	var instance: Node2D = scene.instantiate()
	instance.global_position = new_position
	instance.global_rotation = new_rotation
	parent.add_child.call_deferred(instance, true)
	return instance


static func spawn(
	prefab: PackedScene,
	new_position: Vector2 = random_rect_point(),
	new_rotation: float = 0,
	parent: Node = GlobalRefs.level,
) -> Node2D:
	return spawn1(prefab, new_position, new_rotation, parent)


static func is_in_any_group(node: Node, groups: Array[StringName]) -> bool:
	if node == null:
		return false
	if groups.is_empty():
		return false
	for group_name in groups:
		if node.is_in_group(group_name):
			return true
	return false


static func random_circle_point(
	radius: float = DIAGONAL,
	max_radius: float = radius,
	position: Vector2 = CENTER,
) -> Vector2:
	var angle: float = randf_range(0.0, TAU)
	var distance: float = sqrt(randf_range(
		radius * radius,
		max_radius * max_radius
	))
	return position + Vector2(
		cos(angle) * distance,
		sin(angle) * distance
	)


static func random_rect_point(rect: Rect2 = SCREEN, position = Vector2.ZERO) -> Vector2:
	return position + Vector2(
		randf_range(rect.position.x, rect.end.x),
		randf_range(rect.position.y, rect.end.y)
	)
