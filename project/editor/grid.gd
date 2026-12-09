class_name Grid
extends CharacterBody2D

@export var rect: Rect2i = Rect2i(Vector2i.ONE, Vector2i(4, 4))
@export var draw_debug: bool = true
@export var groups: Dictionary[int, Array] = {}

var placed_parts: Dictionary[Vector2i, Part]

signal parts_updated

var parts: Array[Part] = []

signal grabbed

var currently_grabbed: Part = null:
	set(v):
		if v != currently_grabbed:
			currently_grabbed = v
			grabbed.emit()

@export var block_size: float = 50

@onready var block_size_v: Vector2 = Vector2(block_size, block_size)

const CELL_TEXTURE_SIZE: int = 80

var terrain: Terrain = null

@export var cells_hint: Sprite2D = null


func _ready() -> void:
	child_entered_tree.connect(_set_up_child)
	Editor.cells_hint = cells_hint
	Editor.grids.push_back(self)
	if not Editor.current_grid:
		Editor.set_current_grid(self)
	_setup.call_deferred()


func _setup() -> void:
	terrain = GlobalRefs.terrain


func _set_up_child(node: Node) -> void:
	if node is Part:
		node.grid = self


func clear() -> void:
	for i in get_children():
		if i is Part:
			i.remove()


func offset_parts(offset: Vector2i) -> void:
	if offset == Vector2i.ZERO:
		return
	var remapped: Dictionary[Vector2i, Part] = {}
	for cell in placed_parts:
		remapped[cell + offset] = placed_parts[cell]
	placed_parts = remapped

	for part in get_children():
		if part is Part:
			for i in part.occupied_cells.size():
				part.occupied_cells[i] += offset
			part.target_position += Vector2(offset) * block_size


var _is_fighting: bool = false


func toggle_parts(toggle_on: bool) -> void:
	_is_fighting = not toggle_on
	offset_parts(Vector2i(0, -int(round((-25 - global_position.y) / block_size))))
	global_position.y = -25
	for i in get_children():
		if i is Part:
			if i.occupied_cells.is_empty():
				continue
			var anchor_cell: Vector2i = i.occupied_cells[i.anchor.x + i.anchor.y * i.size.x]
			i.target_position = anchor_cell * block_size + i.offset + position
			i.being_built = toggle_on
	recalculate_mass()

	fuel = max_fuel
	queue_redraw()


var toggled_in_round: bool = false


func toggle_parts_in_round(toggle_on: bool) -> void:
	toggled_in_round = toggle_on
	for i in get_children():
		if i is Part:
			if i.toggle_on_built:
				i.toggle(not toggle_on)


func _get_selected_cell_position() -> Vector2i:
	return Vector2i(get_local_mouse_position().snapped(block_size_v) / block_size)


func world_rect() -> Rect2:
	return Rect2(
		global_position + Vector2(rect.position) * block_size - block_size_v * 0.5,
		Vector2(rect.size) * block_size
	)


signal part_placed(part_rotation: float)


func place_part(part: Part, new_block_cell: Vector2i = _get_selected_cell_position()) -> bool:
	var new_block_grid: Array[Vector2i] = part.get_local_grid(new_block_cell)
	if not _check_placement(new_block_grid, part):
		part.target_position = part.before_dragging_position
		part.target_rotation = part.before_dragging_rotation
		return false
	part.target_position = new_block_cell * block_size + part.offset + position
	_clean(part, false)
	parts.push_back(part)
	parts_updated.emit()
	part.occupied_cells.clear()
	for cell_pos in new_block_grid:
		placed_parts[cell_pos] = part
		part.occupied_cells.push_back(cell_pos)
	if not part.tree_exiting.is_connected(_clean):
		part.tree_exiting.connect(_clean.bind(part))
	queue_redraw()
	#recalculate_mass()
	part_placed.emit(part.target_rotation)
	return true


func _check_placement(block_grid: Array[Vector2i], part: Part) -> bool:
	for cell_pos in block_grid:
		if not rect.intersects(Rect2i(cell_pos, Vector2i.ONE)):
			return false
		if not _is_cell_free(cell_pos, part):
			return false
		if terrain.get_cell_tile_data(terrain.local_to_map(terrain.to_local(cell_pos * block_size + global_position))):
			return false
	return true


func _is_cell_free(cell_pos: Vector2i, part: Part) -> bool:
	var block_occupant: Part = placed_parts.get(cell_pos)
	if block_occupant and block_occupant != part:
		return false
	return true


func _clean(part: Part, notify: bool = true) -> void:
	for cell in part.occupied_cells:
		placed_parts.erase(cell)
	_last_pushable_parts.erase(part)
	parts.erase(part)
	if notify:
		parts_updated.emit()
	queue_redraw()
	recalculate_mass()


func is_fully_connected() -> bool:
	var all_cells: Dictionary[Vector2i, bool] = {}
	for cell in placed_parts:
		all_cells[cell] = true
	if all_cells.is_empty():
		return false
	var start: Vector2i = all_cells.keys()[0]
	var visited: Dictionary[Vector2i, bool] = {}
	var queue: Array[Vector2i] = [start]
	visited[start] = true
	while not queue.is_empty():
		var current: Vector2i = queue.pop_front()
		for dir in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var neighbour: Vector2i = current + dir
			if not visited.has(neighbour) and all_cells.has(neighbour):
				visited[neighbour] = true
				queue.push_back(neighbour)
	return visited.size() == all_cells.size()


func get_pushable_parts(source_part: Part, direction: Vector2i) -> Array[Part]:
	var pushable: Array[Part] = []
	var visited: Dictionary[Part, bool] = { source_part: true }
	var frontier: Array[Part] = [source_part]
	while not frontier.is_empty():
		var current: Part = frontier.pop_front()
		for cell in current.occupied_cells:
			var neighbour_cell: Vector2i = cell + direction
			var neighbour_part: Part = placed_parts.get(neighbour_cell)
			if neighbour_part == null or visited.has(neighbour_part):
				continue
			visited[neighbour_part] = true
			pushable.append(neighbour_part)
			frontier.push_back(neighbour_part)
	_last_pushable_parts = pushable
	_last_push_direction = direction
	queue_redraw()
	return pushable


var _last_pushable_parts: Array[Part] = []
var _last_push_direction: Vector2i = Vector2i.ZERO

signal rotated


func on_part_rotated() -> void:
	Audio.sound.select.play()
	rotated.emit()


signal triggered


func on_part_triggered() -> void:
	triggered.emit()


func _draw() -> void:
	if draw_debug:
		for i in placed_parts.keys():
			draw_circle(i * block_size, 10, Color.RED)

		for part in _last_pushable_parts:
			for cell in (part as Part).occupied_cells:
				var rect_pos: Vector2 = Vector2(cell) * block_size - block_size_v * 0.5
				draw_rect(Rect2(rect_pos, block_size_v), Color(1, 0.5, 0, 0.5), true)
				draw_rect(Rect2(rect_pos, block_size_v), Color.ORANGE, false)
		if not _last_pushable_parts.is_empty() and _last_push_direction != Vector2i.ZERO:
			for part in _last_pushable_parts:
				for cell in (part as Part).occupied_cells:
					var center: Vector2 = Vector2(cell) * block_size
					var tip: Vector2 = center + Vector2(_last_push_direction) * block_size * 0.4
					draw_line(center, tip, Color.YELLOW, 2.0)


var fuel: float = 0

@export var max_fuel: float = 1000

var total_mass: float = 1


func recalculate_mass() -> void:
	total_mass = 0
	for part in get_children():
		if part is Part:
			total_mass += part.mass
	if total_mass == 0:
		total_mass = 1


var sticky_counter: int = 0
var base_velocity: Vector2 = Vector2.ZERO
var _grav_velocity: Vector2 = Vector2.ZERO


func _physics_process(delta: float) -> void:
	if _is_fighting:
		if not is_on_floor() and sticky_counter == 0:
			_grav_velocity += get_gravity() * delta
		else:
			_grav_velocity = Vector2.ZERO
		velocity = base_velocity / (total_mass / 2) + _grav_velocity
		move_and_slide()
