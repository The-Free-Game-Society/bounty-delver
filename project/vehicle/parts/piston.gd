extends Part

const PUSH_DIST: int = 1

@export var push_direction_local: Vector2i = Vector2i.DOWN
@export var extendable: Sprite2D = null

var _extended: bool = false
var _pushed_parts: Array[Part] = []


#var _extended_cells: Array[Vector2i] = []


func _ready() -> void:
	super()
	extendable.position.y = -20


func _reset() -> void:
	#if _extended:
		#var dir: Vector2i = _get_world_push_dir()
		#for cell in occupied_cells:
			#var ext_cell: Vector2i = cell + dir * PUSH_DIST
			#if grid.placed_parts.get(ext_cell) == self:
				#grid.placed_parts.erase(ext_cell)
	_extended = false
	_pushed_parts.clear()
	#_extended_cells.clear()
	toggled = false
	#sprite1.show()
	#sprite2.hide()
	extendable.position.y = -20


#func toggle(toggle_on: bool = not toggled) -> void:
	#super(toggle_on)
	#if toggle_on and not _extended:
		#_extend()
	#elif not toggle_on and _extended:
		#_retract()


func _get_world_push_dir() -> Vector2i:
	return _rotate_vector2i(push_direction_local, get_world_rotation())


#func _extend() -> void:
	#if not _drain_fuel():
		#return
	#var dir: Vector2i = _get_world_push_dir()
#
	#var parts_to_push: Array[Part] = grid.get_pushable_parts(self, dir)
#
	#for part in parts_to_push:
		#for cell in part.occupied_cells:
			#var dest: Vector2i = cell + dir * PUSH_DIST
			#var occupant: Part = grid.placed_parts.get(dest)
			#if occupant and not parts_to_push.has(occupant):
				#return
#
	#for part in parts_to_push:
		#for cell in part.occupied_cells:
			#grid.placed_parts.erase(cell)
#
	#for part in parts_to_push:
		#var new_cells: Array[Vector2i] = []
		#for cell in part.occupied_cells:
			#var dest: Vector2i = cell + dir * PUSH_DIST
			#grid.placed_parts[dest] = part
			#new_cells.push_back(dest)
		#part.occupied_cells = new_cells


		## part.target_position += Vector2(dir) * grid.block_size * push_distance
		#part.global_position += Vector2(dir) * grid.block_size * PUSH_DIST
	## _extended_cells.clear()
	## for cell in occupied_cells:
		## var ext_cell: Vector2i = cell + dir * PUSH_DIST
		## if not grid.placed_parts.has(ext_cell):
			## grid.placed_parts[ext_cell] = self
			## _extended_cells.push_back(ext_cell)
	#_pushed_parts = parts_to_push
	#_extended = true
	## sprite1.hide()
	## sprite2.show()
	#extendable.position.y = -20
	#Tweens.create_simple(extendable, "position:y", 20, 0.3, 2, 1)
	#grid.queue_redraw()


#func _retract() -> void:
	#var dir: Vector2i = _get_world_push_dir()
	#var retract_dir: Vector2i = -dir
#
	#for part in _pushed_parts:
		#for cell in part.occupied_cells:
			#var dest: Vector2i = cell + retract_dir * PUSH_DIST
			#var occupant: Part = grid.placed_parts.get(dest)
			#if occupant and not _pushed_parts.has(occupant):
				#return
#
	#for part in _pushed_parts:
		#for cell in part.occupied_cells:
			#grid.placed_parts.erase(cell)
#
	#for part in _pushed_parts:
		#var new_cells: Array[Vector2i] = []
		#for cell in part.occupied_cells:
			#var dest: Vector2i = cell + retract_dir * PUSH_DIST
			#grid.placed_parts[dest] = part
			#new_cells.push_back(dest)
		#part.occupied_cells = new_cells
		## part.target_position += Vector2(retract_dir) * grid.block_size * push_distance
		#part.global_position += Vector2(retract_dir) * grid.block_size * PUSH_DIST
#
	## for cell in _extended_cells:
		## grid.placed_parts.erase(cell)
	## _extended_cells.clear()
	#_pushed_parts = []
	#_extended = false
	## sprite1.show()
	## sprite2.hide()
	#extendable.position.y = 20
	#Tweens.create_simple(extendable, "position:y", -20, 0.3, 2, 1)
	#grid.queue_redraw()
