class_name VehicleGridPart

var pos: Vector2i
var item: Item
var rotation: int
var occupied_cells: Array[Vector2i]


func _init(_pos: Vector2i, _item: Item, _rotation: int, extra_cells: Array[Vector2i] = []):
	pos = _pos
	item = _item
	rotation = _rotation
	occupied_cells.append(pos)
	occupied_cells.append_array(extra_cells)
