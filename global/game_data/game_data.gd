extends Node

@export var preset_inventory: PresetInventory
@export_category("Directories")
@export_dir var _ore_data_directory: String
@export_dir var _item_data_directory: String

var ores: Array[Ore]
var ore_atlas_lookup: Dictionary[Vector2i, Ore]
var items: Array[Item]


func _ready() -> void:
	# TODO obsolete once we include the Godot Doctor addon
	assert(_ore_data_directory)
	_load_resources_into_array(ores, _ore_data_directory)
	_load_resources_into_array(items, _item_data_directory)
#	_build_ids()
	_build_lookup_dictionaries()


func get_ore_from_atlas_coords(atlas_coords: Vector2i)-> Ore:
	if ore_atlas_lookup.has(atlas_coords):
		return ore_atlas_lookup[atlas_coords]
	return null


func get_item_resource(file_name: StringName)-> Item:
	return load(_item_data_directory.path_join(file_name + ".tres"))


# This function will likely be obsolete once the custom resources are enforced everywhere
#func _build_ids():
	#for i in ores.size():
		#ores[i].id = i


func _build_lookup_dictionaries():
	for ore in ores:
		ore_atlas_lookup[ore.atlas_coords] = ore


static func _load_resources_into_array(arr: Array, dir: String):
	for res in _load_resources_from_dir(dir):
		arr.append(res)


static func _load_resources_from_dir(dir: String)-> Array[Resource]:
	var result: Array[Resource]
	for res in ResourceLoader.list_directory(dir):
		var path := dir.path_join(res)
		if res.ends_with("/"):
			result.append_array(_load_resources_from_dir(path))
		else:
			result.append(load(path))
	return result
