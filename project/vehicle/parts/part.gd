class_name Part
#extends StaticBody2D
extends CollisionShape2D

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

const TOGGLE_LED_COLOR_1: Color = Color("ff4600")
const TOGGLE_LED_COLOR_2: Color = Color("6b1800")
const USE_LED_COLOR_1: Color = Color("00ff3c")
const USE_LED_COLOR_2: Color = Color("004d0a")

var _hint_shown: bool = false
var item: Item

signal being_built_changed

var being_built: bool = true:
	set(val):
		if val != being_built:
			being_built_changed.emit()
			being_built = val
			if toggle_on_built:
				toggle(not being_built)
		if val:
			disabled = true
			button.disabled = false
		else:
			disabled = false
			if not is_toggleable:
				button.disabled = true

var grid: Grid = null
#var _parent: Node = null
var _init_offset: Vector2 = Vector2.ZERO
var offset: Vector2 = Vector2.ZERO
var occupied_cells: Array[Vector2i] = []

signal removing

var being_removed: bool = false

@export var button: DragButton = null

var grabbed: bool = false
var before_dragging_position: Vector2 = Vector2.ZERO
var target_position: Vector2 = Vector2.ZERO
var before_dragging_rotation: float = 0

var target_rotation: float = 0:
	set(val):
		var steps = int(round(val / (PI / 2))) % 4
		steps = wrapi(steps, 0, 4)
		target_rotation = steps * (PI / 2)
		offset = _init_offset.rotated(target_rotation)

@export var _smoothing_speed: float = 0.2

var block_size: float = 50
var block_size_v: Vector2 = Vector2(block_size, block_size)

# @export var hitbox_collider: CollisionShape2D = null


func _ready() -> void:
	disabled = true
	_init_offset = Vector2(size) * block_size / 2 - Vector2(anchor) * block_size - block_size_v / 2
	before_dragging_position = global_position
	target_position = global_position
	before_dragging_rotation = global_rotation
	target_rotation = global_rotation

	button.pressed.connect(_on_button_pressed)

	block_size = grid.block_size
	block_size_v = Vector2(block_size, block_size)
	var utils_size: Vector2 = size * block_size
	button.size = utils_size
	button.position = -utils_size / 2
	#hitbox_collider.shape = RectangleShape2D.new()
	#hitbox_collider.shape.size = utils_size
	shape = RectangleShape2D.new()
	shape.size = utils_size - Vector2.ONE # just hack so part don't get stuck

	if not auto_place:
		grabbed = true
		grid.currently_grabbed = self
		before_dragging_position = target_position
		before_dragging_rotation = target_rotation
	_setup.call_deferred()
	#modulate.a = 0
	#Tweens.create_simple(self, "modulate:a", 1, 0.1, 5, 0)


func _setup() -> void:
	#_parent = get_parent()
	if auto_place:
		if not grid.place_part(
			self,
			Vector2i((position - offset).snapped(block_size_v) / block_size),
		) and occupied_cells.is_empty():
			remove()


func _process(delta: float) -> void:
	if grabbed:
		target_position = get_global_mouse_position() + offset
	if being_built:
		var t: float = 1.0 - exp(-_smoothing_speed * 60.0 * delta)
		global_position = lerp(global_position, target_position, t)
		global_rotation = lerp_angle(global_rotation, target_rotation, t)
	if is_toggleable and toggled:
		if grid.fuel <= 0:
			grid.fuel = 0
			toggle(false)


func _input(event: InputEvent) -> void:
	if grabbed:
		if event.is_action_released("select"):
			self.reparent(grid)
			self.reset_physics_interpolation()
			set.call_deferred("grabbed", false)
			grid.set.call_deferred("currently_grabbed", null)
			if not grid.place_part(self) and occupied_cells.is_empty():
				remove()
		if event.is_action_released("more") or event.is_action_released("r"):
			if is_rotatable:
				grid.on_part_rotated()
				target_rotation = wrapf(target_rotation + PI / 2, 0, TAU)
	elif event.is_action_released("more"):
		if shape.get_rect().has_point(get_local_mouse_position()):
			if _hint_shown:
				Tweens.create_simple(hint, "modulate:a", 0, 0.2)
				_hint_shown = false
			else:
				Tweens.create_simple(hint, "modulate:a", 0.35, 0.2)
				_hint_shown = true


func _on_button_pressed() -> void:
	if being_built:
		if not grabbed:
			grabbed = true
			grid.currently_grabbed = self
			self.reparent(GlobalRefs.level_utils)
			self.reset_physics_interpolation()
			#_parent.move_child(self, -1)
			before_dragging_position = target_position
			before_dragging_rotation = target_rotation
	else:
		grid.on_part_triggered()
		toggle()


var toggled: bool = false


func toggle(toggle_on: bool = not toggled) -> void:
	toggled = toggle_on


func remove() -> bool:
	if not is_removable or being_removed:
		return false
	being_removed = true
	button.disable()
	removing.emit()
	grid._clean(self)
	occupied_cells.clear() # the deferred clean on tree_exiting must not touch whoever takes these cells next
	#await Tweens.create_simple(self, "modulate:a", 0, 0.5, 10, 2).finished
	queue_free()
	return true


func add_group(i: int) -> void:
	if grid.groups.has(i):
		if not grid.groups[i].has(self):
			grid.groups[i].push_back(self)
	else:
		grid.groups[i] = [self]


func remove_group(i: int) -> void:
	if not grid.groups.has(i):
		return
	if not grid.groups[i].has(self):
		return
	grid.groups[i].erase(self)
	if grid.groups[i].is_empty():
		grid.groups.erase(i)


func get_adjacent_parts() -> Array[Part]:
	var result: Array[Part] = []
	var seen: Dictionary[Part, bool] = { self: true }
	for cell in occupied_cells:
		for dir in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var neighbour: Vector2i = cell + dir
			var neighbour_part: Part = grid.placed_parts.get(neighbour)
			if neighbour_part and not seen.has(neighbour_part):
				seen[neighbour_part] = true
				result.push_back(neighbour_part)
	return result


func get_local_grid(cell: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for x in range(size.x):
		for y in range(size.y):
			var relative_cell: Vector2i = Vector2i(x, y) - anchor
			var rotated_relative: Vector2i = _rotate_vector2i(relative_cell, target_rotation)
			cells.push_back(cell + rotated_relative)
	return cells


func _drain_fuel(test: bool = false, coeff_b: float = 1) -> bool:
	if grid.fuel - (fuel_coeff * coeff_b) >= 0:
		if not test:
			grid.fuel -= (fuel_coeff * coeff_b)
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
