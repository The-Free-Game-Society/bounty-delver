class_name Vehicle
extends CharacterBody2D

const BLOCK_SIZE = 50
const BLOCK_SIZE_VEC = Vector2(50, 50)

var rect: Rect2i = Rect2i(Vector2i(1, 2), Vector2i(10, 10))
var _grav_velocity: Vector2 = Vector2.ZERO
var grid: VehicleGrid
var parts: Dictionary[Vector2i, Part]
var toggled_in_round: bool = false
var max_fuel: float = 1000
var fuel: float = 0
var total_mass: float = 1
var sticky_counter: int = 0
var base_velocity: Vector2 = Vector2.ZERO


func _ready() -> void:
	GlobalRefs.vehicle = self
	fuel = max_fuel


func _physics_process(delta: float) -> void:
	if not is_on_floor() and sticky_counter == 0:
		_grav_velocity += get_gravity() * delta
	else:
		_grav_velocity = Vector2.ZERO
	velocity = base_velocity / (total_mass / 2) + _grav_velocity
	move_and_slide()


func spawn(pos: Vector2, _grid: VehicleGrid):
	grid = _grid
	position = pos

	for grid_pos: Vector2i in grid.parts:
		var grid_part: VehicleGridPart = grid.parts[grid_pos]
		var vehicle_part: Part = grid_part.item.scene.instantiate()

		vehicle_part.init(self, grid_part)
		add_child(vehicle_part)

		vehicle_part.rotation_degrees = grid_part.rotation * 90
		vehicle_part.position = grid_pos * BLOCK_SIZE
		vehicle_part.position += vehicle_part._init_offset.rotated(vehicle_part.rotation)

		for cell in grid_part.occupied_cells:
			parts[cell] = vehicle_part


func toggle_parts_in_round(toggle_on: bool) -> void:
	toggled_in_round = toggle_on
	for part in parts.values():
		if part.toggle_on_built:
			part.toggle(not toggle_on)


func _get_selected_cell_position() -> Vector2i:
	return Vector2i(get_local_mouse_position().snapped(BLOCK_SIZE_VEC) / BLOCK_SIZE)


func world_rect() -> Rect2:
	return Rect2(
		global_position + Vector2(rect.position) * BLOCK_SIZE - BLOCK_SIZE_VEC * 0.5,
		Vector2(rect.size) * BLOCK_SIZE
	)
