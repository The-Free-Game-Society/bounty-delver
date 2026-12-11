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

	# TODO (de)serialize the inventory internally
	var serialized_inventory: Dictionary[String, int]
	for item: Item in PersistentData.inventory.item_amounts:
		var amount: int = PersistentData.inventory.item_amounts[item]
		# WARNING save game compatibility will break when item files are renamed/moved
		serialized_inventory[item.resource_path] = amount
	save["inventory"] = serialized_inventory
	save["contraption"] = PersistentData.vehicle_grid.serialize()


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
	for item_file_name in saved_inv:
		PersistentData.inventory.add_item(load(item_file_name), saved_inv[item_file_name])
	var saved_contraption: Array = save.get("contraption", [])
	VehicleGrid.deserialize(saved_contraption)


static func fast_save() -> void:
	_build_save()
	if save_game():
		SignalBus.fast_saved.emit()
