class_name SaveManager

const SAVE_PATH: String = "user://save.data"

static var save: Dictionary[StringName, Variant] = {
	"money": 0,
	"tutorial": true,
	"upgrades": {},
	"inventory": {},
	"contraption": [],
}


static func save_game() -> bool:
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error(str(FileAccess.get_open_error()))
		return false
	file.store_var(save)
	file.close()
	return true


static func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error(str(FileAccess.get_open_error()))
		return false
	save = file.get_var()
	_apply_save()
	return true


static func _build_save() -> void:
	save["money"] = PersistentData.money
	save["tutorial"] = PersistentData.tutorial
	#save["upgrades"] = skill_tree.upgrades_levels
	var serialized_inventory: Dictionary[String, int]
	for item: Item in PersistentData.inventory.items_amounts:
		var amount := PersistentData.inventory.items_amounts[item]
		# WARNING save game compatibility will break when item files are renamed/moved
		serialized_inventory[item.resource_path] = amount
	save["inventory"] = serialized_inventory
	var parts_to_store: Array[Dictionary] = []
	for i in Editor.current_grid.get_children():
		if i is Part:
			var part: Part = i
			var new_part: Dictionary[String, Variant] = {
				"id": part.item.resource_path,
				"rot": part.target_rotation,
			}
			if part.being_built:
				if part.grabbed:
					new_part["pos"] = Editor.current_grid.to_local(part.before_dragging_position)
				else:
					new_part["pos"] = Editor.current_grid.to_local(part.target_position)
			else:
				new_part["pos"] = Editor.current_grid.to_local(part.global_position)
			parts_to_store.append(new_part)
	save["contraption"] = parts_to_store


static func _apply_save() -> void:
	PersistentData.money = save["money"]
	PersistentData.tutorial = save["tutorial"]
	#var saved_upg: Dictionary[StringName, int] = save.get("upgrades", {})
	#for i in saved_upg:
		#skill_tree.set_skill(i, saved_upg[i])
		#var upg: SkillNode = skill_tree.get_node_or_null(NodePath(i))
		#if upg:
			#if upg.upgrade_variable:
				#set(upg.upgrade_variable, get(upg.upgrade_variable)+upg.level*upg.rate)
	var saved_inv: Dictionary[String, int] = save.get("inventory", {})
	print(saved_inv)
	for item_file_name in saved_inv:
		PersistentData.inventory.set_item(load(item_file_name), saved_inv[item_file_name])
	var saved_contraption: Array = save.get("contraption", [])
	for part in saved_contraption:
		var item = load(part["id"])
		var new_pos: Vector2 = part["pos"]
		var new_rot: float = part["rot"]
		var new_part: Part = item.scene.instantiate()
		new_part.item = item
		new_part.position = new_pos
		new_part.global_rotation = new_rot
		new_part.grid = Editor.current_grid
		new_part.auto_place = true
		Editor.current_grid.add_child.call_deferred(new_part, true)
		new_part.removing.connect(PersistentData.inventory.add_item.bind(item))


static func fast_save() -> void:
	_build_save()
	if save_game():
		SignalBus.fast_saved.emit()
