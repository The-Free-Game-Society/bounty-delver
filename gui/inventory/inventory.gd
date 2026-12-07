class_name Inventory
extends Control

const ITEM_SCENE: PackedScene = preload("res://gui/inventory/inventory_item.tscn")

@export var grid_container: GridContainer = null
@export var rows: int = 2
@export var do_wrap: bool = false
@export var button_left: UIButton = null
@export var button_right: UIButton = null

var items_amounts: Dictionary[Item, int] = {}

var page: int = 0:
	set(v):
		v = _wrap_or_clamp(v, _max_page())
		if v != page:
			page = v
			_apply_page()

var last_part_rotation: float = 0
var last_selected_inv_item: InventoryItem = null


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
	if not last_selected_inv_item:
		return
	if Editor.current_mode != Editor.Mode.PLACING_PARTS:
		return
	if Editor.current_grid.currently_grabbed:
		return
	var new_part: Part = last_selected_inv_item.scene.instantiate()
	new_part.item = last_selected_inv_item.item
	new_part.auto_place = true
	Editor.current_grid.add_child(new_part, true)
	new_part.global_position = new_part.get_global_mouse_position()
	new_part.removing.connect(add_item.bind(last_selected_inv_item.id))
	if new_part.is_rotatable:
		new_part.target_rotation = wrapf(last_part_rotation, 0, TAU)
		new_part.global_rotation = new_part.target_rotation
	_update_item(last_selected_inv_item)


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


func set_item(item: Item, amount: int = 0) -> void:
	if item in items_amounts:
		var old_inv_item: InventoryItem = _get_inv_item_in_grid_container(item)

		if not old_inv_item:
			push_warning("trying to update nonexistent inv item!")
			return
		items_amounts[item] = amount
		#max_items_amounts[id] = amount
		old_inv_item.set_amount(items_amounts[item])
	else:
		var new_inv_item: InventoryItem = ITEM_SCENE.instantiate()
		grid_container.add_child(new_inv_item)
		_set_up_item(new_inv_item, item, amount)


func add_item(item: Item, amount: int = 1) -> void:
	if item in items_amounts:
		var old_inv_item: InventoryItem = _get_inv_item_in_grid_container(item)
		if not old_inv_item:
			push_warning("trying to update nonexistent inv item!")
			return
		items_amounts[item] += amount
		#max_items_amounts[id] += amount
		old_inv_item.set_amount(items_amounts[item])
	else:
		var new_item: InventoryItem = ITEM_SCENE.instantiate()
		grid_container.add_child(new_item)
		_set_up_item(new_item, item, amount)


# TODO this isn't clean yet, but I don't want to break anything in the first pass
func _get_inv_item_in_grid_container(item: Item)-> InventoryItem:
	for inv_item: InventoryItem in grid_container.get_children():
		if inv_item.item == item:
			return inv_item
	return null


func _set_up_item(inv_item: InventoryItem, item: Item, amount: int = 1) -> void:
	inv_item.init(item, amount)
	inv_item.selected.connect(_on_item_selected)
	items_amounts[item] = amount
	#max_items_amounts[id] = amount
	_apply_page()


func _update_item(inv_item: InventoryItem) -> void:
	var item := inv_item.item
	items_amounts[item] -= 1
	if items_amounts[item] <= 0:
		items_amounts.erase(item)
		if last_selected_inv_item == inv_item:
			last_selected_inv_item = null
		grid_container.remove_child(inv_item)
		inv_item.queue_free()
		_apply_page()
	else:
		inv_item.set_amount(items_amounts[item])


func _on_item_selected(inv_item: InventoryItem) -> void:
	if Editor.current_mode != Editor.Mode.PLACING_PARTS:
		return
	if last_selected_inv_item:
		last_selected_inv_item.toggled(false)
	last_selected_inv_item = inv_item
	var item := inv_item.item
	inv_item.toggled(true)
	var new_part: Part = item.scene.instantiate()
	new_part.item = item
	Editor.current_grid.add_child(new_part, true)
	new_part.global_position = new_part.get_global_mouse_position()
	new_part.removing.connect(add_item.bind(item))
	_update_item(inv_item)
	new_part.reparent(G.utils)
	new_part.reset_physics_interpolation()
