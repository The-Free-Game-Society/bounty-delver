class_name Inventory
extends Control

const ITEM_SCENE: PackedScene = preload("res://gui/inventory/inventory_item.tscn")
const ITEMS_TEXTURES: Dictionary[StringName, Texture2D] = {
	"part": preload("res://art/zombie.png"),
	"engine": preload("res://art/engine.png"),
	"riveted_hull": preload("res://art/riveted_hull.png"),
	"cannon": preload("res://art/cannon.png"),
	"structure": preload("res://art/structure.png"),
	"drill": preload("res://art/drill.png"),
	"magnet": preload("res://art/magnet.png"),
	"tracked_treads": preload("res://art/tracked_treads.png"),
	"wheel": preload("res://art/wheel.png"),
	"construction": preload("res://art/construction.png"),
	"piston": preload("res://art/piston2.png"),
	"sticky_wheel": preload("res://art/sticky_wheel.png"),
	"big_drill": preload("res://art/big_drill.png"),
	"wide_drill": preload("res://art/drill_t2.png"),
	"fuel_tank_t1": preload("res://art/fuel_tank.png"),
	"fuel_tank_t2": preload("res://art/fuel_tank2.png"),
	"bumper": preload("res://art/button.png"),
	"inverter": preload("res://art/cage.png"),
	"latch": preload("res://art/latch.png"),
}
const ITEMS_TOOLTIPS: Dictionary[StringName, String] = {
	"part": "PLACEHOLDER",
	"engine": "Engine",
	"riveted_hull": "Riveted Hull",
	"cannon": "Cannon",
	"structure": "Structural Block — light filler",
	"drill": "Hand Drill — 1×1, fast",
	"magnet": "Magnet — auto-collects nearby ore",
	"tracked_treads": "tracked treads",
	"wheel": "Wheel — basic locomotion",
	"construction": "Reinforced Frame — bigger, lighter",
	"piston": "Piston — pushes vehicle & parts",
	"sticky_wheel": "Sticky Wheel — grips walls & ceilings",
	"big_drill": "Excavator — 3×3, slow & devastating",
	"wide_drill": "Wide Drill — 1×3, covers more ground",
	"fuel_tank_t1": "+800 fuel capacity",
	"fuel_tank_t2": "+2000 fuel capacity",
	"bumper": "",
	"inverter": "",
	"latch": "",
}
const PARTS: Dictionary[StringName, PackedScene] = {
	"part": preload("res://parts/part.tscn"),
	"engine": preload("res://parts/engine.tscn"),
	"riveted_hull": preload("res://parts/riveted_hull.tscn"),
	"cannon": preload("res://parts/cannon.tscn"),
	"structure": preload("res://parts/structure.tscn"),
	"drill": preload("res://parts/drill.tscn"),
	"magnet": preload("res://parts/magnet.tscn"),
	"tracked_treads": preload("res://parts/tracked_treads.tscn"),
	"wheel": preload("res://parts/wheel.tscn"),
	"construction": preload("res://parts/construction.tscn"),
	"piston": preload("res://parts/piston.tscn"),
	"sticky_wheel": preload("res://parts/sticky_wheel.tscn"),
	"wide_drill": preload("res://parts/wide_drill.tscn"),
	"big_drill": preload("res://parts/big_drill.tscn"),
	"fuel_tank_t1": preload("res://parts/fuel_tank_t1.tscn"),
	"fuel_tank_t2": preload("res://parts/fuel_tank_t2.tscn"),
	"bumper": preload("res://parts/bumper.tscn"),
	"inverter": preload("res://parts/inverter.tscn"),
	"latch": preload("res://parts/latch.tscn"),
}

@export var grid_container: GridContainer = null
@export var rows: int = 2
@export var do_wrap: bool = false
@export var button_left: UIButton = null
@export var button_right: UIButton = null

var items_amounts: Dictionary[StringName, int] = {}

var page: int = 0:
	set(v):
		v = _wrap_or_clamp(v, _max_page())
		if v != page:
			page = v
			_apply_page()

var last_part_rotation: float = 0
var last_selected_item: InventoryItem = null


#var max_items_amounts: Dictionary[StringName, int] = {}


func _ready() -> void:
	G.inventory = self
	Editor.show_in(self, [Editor.Mode.PLACING_PARTS, Editor.Mode.CONNECTING_GROUPS])
	for i in grid_container.get_children():
		if i is InventoryItem:
			_set_up_item(i, i.id, i.amount)
	Editor.current_grid.part_placed.connect(_on_part_placed)
	button_left.pressed.connect(scroll_page.bind(-1))
	button_right.pressed.connect(scroll_page.bind(1))
	_setup.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_released("select"):
		return
	if not last_selected_item:
		return
	if Editor.current_mode != Editor.Mode.PLACING_PARTS:
		return
	if Editor.current_grid.currently_grabbed:
		return
	var new_part: Part = PARTS[last_selected_item.id].instantiate()
	new_part.auto_place = true
	Editor.current_grid.add_child(new_part, true)
	new_part.global_position = new_part.get_global_mouse_position()
	new_part.removing.connect(add_item.bind(last_selected_item.id))
	if new_part.is_rotatable:
		new_part.target_rotation = wrapf(last_part_rotation, 0, TAU)
		new_part.global_rotation = new_part.target_rotation
	_update_item(last_selected_item)


func _input(event: InputEvent) -> void:
	if not get_rect().has_point(get_global_mouse_position()):
		return
	if event.is_action_released("select"):
		_remove()
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			scroll_page(1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			scroll_page(-1)


func _setup() -> void:
	_apply_page()


func scroll_page(amount: int) -> void:
	page += amount


func _wrap_or_clamp(v: int, max_v: int) -> int:
	max_v = maxi(max_v, 0)
	if do_wrap:
		return wrapi(v, 0, max_v + 1)
	return clampi(v, 0, max_v)


func _page_size() -> int:
	return grid_container.columns * rows


func _max_page() -> int:
	return maxi(ceili(float(grid_container.get_child_count()) / _page_size()) - 1, 0)


func can_page_left() -> bool:
	return page > 0 or (do_wrap and _max_page() > 0)


func can_page_right() -> bool:
	return page < _max_page() or (do_wrap and _max_page() > 0)


func _apply_page() -> void:
	var start: int = page * _page_size()
	var end: int = start + _page_size()
	for i in grid_container.get_child_count():
		grid_container.get_child(i).visible = i >= start and i < end
	if button_left:
		button_left.do_disable = not can_page_left()
	if button_right:
		button_right.do_disable = not can_page_right()


func _on_part_placed(part_rotation: float) -> void:
	last_part_rotation = part_rotation


func _remove() -> void:
	if Editor.current_grid:
		var temp: Part = Editor.current_grid.currently_grabbed
		if temp:
			temp.remove()


func set_item(id: StringName, amount: int = 0) -> void:
	if id in items_amounts:
		var old_item: InventoryItem = grid_container.get_node_or_null(NodePath(id))
		if not old_item:
			push_warning("trying to update nonexistent inv item!")
			return
		items_amounts[id] = amount
		#max_items_amounts[id] = amount
		old_item.set_amount(items_amounts[id])
	else:
		var new_item: InventoryItem = ITEM_SCENE.instantiate()
		grid_container.add_child(new_item)
		_set_up_item(new_item, id, amount)


func add_item(id: StringName, amount: int = 1) -> void:
	if id in items_amounts:
		var old_item: InventoryItem = grid_container.get_node_or_null(NodePath(id))
		if not old_item:
			push_warning("trying to update nonexistent inv item!")
			return
		items_amounts[id] += amount
		#max_items_amounts[id] += amount
		old_item.set_amount(items_amounts[id])
	else:
		var new_item: InventoryItem = ITEM_SCENE.instantiate()
		grid_container.add_child(new_item)
		_set_up_item(new_item, id, amount)


func _set_up_item(item: InventoryItem, id: StringName, amount: int = 1) -> void:
	item.id = id
	item.set_icon(ITEMS_TEXTURES[id])
	item.name = id
	item.selected.connect(_on_item_selected)
	items_amounts[id] = amount
	#max_items_amounts[id] = amount
	item.set_amount(amount)
	item.tooltip_text = ITEMS_TOOLTIPS[id]
	_apply_page()


func _update_item(i: InventoryItem) -> void:
	items_amounts[i.id] -= 1
	if items_amounts[i.id] <= 0:
		items_amounts.erase(i.id)
		if last_selected_item == i:
			last_selected_item = null
		i.name = i.id + "_removed" # semi-hack: frees the name for a part returned in the same frame
		i.queue_free()
		_apply_page()
	else:
		i.set_amount(items_amounts[i.id])


func _on_item_selected(item: InventoryItem) -> void:
	if Editor.current_mode != Editor.Mode.PLACING_PARTS:
		return
	if last_selected_item:
		last_selected_item.toggled(false)
	last_selected_item = item
	item.toggled(true)
	var new_part: Part = PARTS[item.id].instantiate()
	Editor.current_grid.add_child(new_part, true)
	new_part.global_position = new_part.get_global_mouse_position()
	new_part.removing.connect(add_item.bind(item.id))
	_update_item(item)
	new_part.reparent(G.utils)
	new_part.reset_physics_interpolation()
