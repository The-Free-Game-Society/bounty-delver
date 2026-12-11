class_name Part
extends CollisionShape2D

const TOGGLE_LED_COLOR_1: Color = Color("ff4600")
const TOGGLE_LED_COLOR_2: Color = Color("6b1800")
const USE_LED_COLOR_1: Color = Color("00ff3c")
const USE_LED_COLOR_2: Color = Color("004d0a")

@export var id: StringName = ""
@export var size: Vector2i = Vector2i.ONE
@export var anchor: Vector2i = Vector2i.ZERO
@export var mass: float = 1
@export var fuel_coeff: float = 100
@export var is_toggleable: bool = false
@export var toggle_on_built: bool = true
@export var is_rotatable: bool = true
@export var is_removable: bool = true
@export var auto_place: bool = false
@export var hint: CanvasItem = null
@export var button: DragButton = null
# @export var _smoothing_speed: float = 0.2

var _hint_shown: bool = false
var _init_offset: Vector2 = Vector2.ZERO
var grid_part: VehicleGridPart
var vehicle: Vehicle
var offset: Vector2 = Vector2.ZERO
var toggled: bool = false
var block_size: float = 50
var block_size_v: Vector2 = Vector2(block_size, block_size)


func _ready() -> void:
	_init_offset = Vector2(size) * block_size / 2 - Vector2(anchor) * block_size - block_size_v / 2

	block_size = vehicle.BLOCK_SIZE
	block_size_v = Vector2(block_size, block_size)
	var utils_size: Vector2 = size * block_size

	button.size = utils_size
	button.position = -utils_size / 2
	button.pressed.connect(toggle)

	shape = RectangleShape2D.new()
	shape.size = utils_size
	if _make_shape_fit():
		shape.size -= Vector2.ONE # just HACK so part don't get stuck

	_setup()
	_post_setup.call_deferred()


func _setup():
	pass


func _post_setup():
	toggle(toggle_on_built)


func remove():
	pass


func init(_vehicle: Vehicle, _grid_part: VehicleGridPart):
	vehicle = _vehicle
	grid_part = _grid_part


func _process(_delta: float) -> void:
	if is_toggleable and toggled:
		if vehicle.fuel <= 0:
			vehicle.fuel = 0
			toggle(false)


func _input(_event: InputEvent) -> void:
	if shape.get_rect().has_point(get_local_mouse_position()):
		if _hint_shown:
			Tweens.create_simple(hint, "modulate:a", 0, 0.2)
			_hint_shown = false
		else:
			Tweens.create_simple(hint, "modulate:a", 0.35, 0.2)
			_hint_shown = true


func _make_shape_fit()-> bool:
	return true


func toggle(toggle_on: bool = not toggled) -> void:
	toggled = toggle_on


func get_adjacent_parts() -> Array[Part]:
	var result: Array[Part] = []
	result.assign(vehicle.grid.get_adjacent_parts(grid_part).map(
		func(_grid_part: VehicleGridPart):
			return vehicle.parts[_grid_part.pos]
	))
	return result


#func get_local_grid(cell: Vector2i) -> Array[Vector2i]:
	#var cells: Array[Vector2i] = []
	#for x in range(size.x):
		#for y in range(size.y):
			#var relative_cell: Vector2i = Vector2i(x, y) - anchor
			#var rotated_relative: Vector2i = _rotate_vector2i(relative_cell, target_rotation)
			#cells.push_back(cell + rotated_relative)
	#return cells


func _drain_fuel(test: bool = false, coeff_b: float = 1) -> bool:
	if vehicle.fuel - (fuel_coeff * coeff_b) >= 0:
		if not test:
			vehicle.fuel -= (fuel_coeff * coeff_b)
		return true
	toggle(false)
	return false


func _rotate_vector2i(v: Vector2i, angle: float) -> Vector2i:
	var steps = int(round(angle / (PI / 2))) % 4
	steps = wrapi(steps, 0, 4)
	match steps:
		0: return v
		1: return Vector2i(-v.y, v.x)
		2: return Vector2i(-v.x, -v.y)
		3: return Vector2i(v.y, -v.x)
	return v


func get_world_rotation()-> float:
	return deg_to_rad(grid_part.rotation * 90)
