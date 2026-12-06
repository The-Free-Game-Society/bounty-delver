extends Node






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
