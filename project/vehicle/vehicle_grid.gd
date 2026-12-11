class_name VehicleGrid

var parts: Dictionary[Vector2i, VehicleGridPart]
var total_mass: float = 1


func place_part(pos: Vector2i, item: Item, rotation: int):
	parts[pos] = VehicleGridPart.new(pos, item, rotation)


func is_fully_connected() -> bool:
	var all_cells: Array[Vector2i]
	for cell in parts:
		all_cells.append(cell)
	if all_cells.is_empty():
		return false
	var start: Vector2i = all_cells[0]
	var visited: Array[Vector2i]
	var queue: Array[Vector2i] = [start]
	visited.append(start)
	while not queue.is_empty():
		var current: Vector2i = queue.pop_front()
		for dir in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var neighbour_pos: Vector2i = current + dir
			if not neighbour_pos in visited and neighbour_pos in all_cells:
				visited.append(neighbour_pos)
				queue.append(neighbour_pos)
	return visited.size() == all_cells.size()


func get_adjacent_parts(grid_part: VehicleGridPart) -> Array[VehicleGridPart]:
	var result: Array[VehicleGridPart]
	var seen: Array[VehicleGridPart]

	for cell in grid_part.occupied_cells:
		for dir in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var neighbour_pos: Vector2i = cell + dir
			var neighbour_part: VehicleGridPart = get_part_at(neighbour_pos)
			if neighbour_part and not neighbour_part in seen:
				seen.append(neighbour_part)
				result.append(neighbour_part)
	return result


func get_part_at(pos: Vector2i)-> VehicleGridPart:
	if parts.has(pos):
		return parts[pos]
	return null


func recalculate_mass() -> void:
	total_mass = 0
	for part: VehicleGridPart in parts.values():
		total_mass += part.item.mass
	if total_mass == 0:
		total_mass = 1


func serialize()-> Array:
	var data: Array
	for grid_part: VehicleGridPart in parts.values():
		var new_part: Dictionary[String, Variant] = {
			"id": grid_part.item.resource_path,
			"rot": grid_part.rotation,
		}
		new_part["pos"] = grid_part.pos
		data.append(new_part)
	return data


static func deserialize(data: Array):
	var new_vehicle_grid := VehicleGrid.new()
	PersistentData.vehicle_grid = new_vehicle_grid
	for part in data:
		var item = load(part["id"])
		var pos: Vector2 = part["pos"]
		var rot: int = part["rot"]
		# HACK remove when save game has been refactored
		rot = 0
		new_vehicle_grid.place_part(pos, item, rot)
