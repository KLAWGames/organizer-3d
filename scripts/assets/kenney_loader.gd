class_name KenneyLoader
extends RefCounted

const PACK_ROOTS := {
	"furniture": "res://assets/kenney/furniture-kit",
	"building": "res://assets/kenney/building-kit",
	"nature": "res://assets/kenney/nature-kit",
	"pets": "res://assets/kenney/cube-pets",
	"cars": "res://assets/kenney/car-kit",
	"characters": "res://assets/kenney/mini-characters",
	"food": "res://assets/kenney/food-kit",
}

const MODEL_FOLDERS := [
	"Models/GLTF format",
	"Models/GLB format",
	"gltf",
	"glb",
	"Models",
]


static func list_models(pack: String) -> PackedStringArray:
	var names := PackedStringArray()
	var root: String = PACK_ROOTS.get(pack, "")
	if root == "":
		return names
	for folder in MODEL_FOLDERS:
		var folder_path := root.path_join(folder)
		var dir := DirAccess.open(folder_path)
		if dir == null:
			continue
		dir.list_dir_begin()
		var file := dir.get_next()
		while file != "":
			if file.ends_with(".glb") or file.ends_with(".gltf"):
				names.append(file.get_basename())
			file = dir.get_next()
		dir.list_dir_end()
		if not names.is_empty():
			break
	return names


static func instantiate(pack: String, model_name: String) -> Node3D:
	var path := find_model_path(pack, model_name)
	if path == "":
		return null
	var packed := load(path)
	if packed is PackedScene:
		return (packed as PackedScene).instantiate() as Node3D
	return null


static func find_model_path(pack: String, model_name: String) -> String:
	var root: String = PACK_ROOTS.get(pack, "")
	if root == "" or not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(root)):
		return _scan_for_model(model_name)
	var names := _name_candidates(model_name)
	for folder in MODEL_FOLDERS:
		var folder_path := root.path_join(folder)
		for candidate in names:
			for ext in [".glb", ".gltf"]:
				var full := folder_path.path_join(candidate + ext)
				if ResourceLoader.exists(full):
					return full
	return _scan_under(root, names)


static func _scan_for_model(model_name: String) -> String:
	var names := _name_candidates(model_name)
	for pack_root in PACK_ROOTS.values():
		var found := _scan_under(pack_root, names)
		if found != "":
			return found
	return ""


static func _scan_under(root: String, names: Array[String]) -> String:
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(root)):
		return ""
	var stack: Array[String] = [root]
	while not stack.is_empty():
		var current: String = stack.pop_back()
		var dir := DirAccess.open(current)
		if dir == null:
			continue
		dir.list_dir_begin()
		var file := dir.get_next()
		while file != "":
			if file.begins_with("."):
				file = dir.get_next()
				continue
			var full := current.path_join(file)
			if dir.current_is_dir():
				stack.append(full)
			else:
				var stem := file.get_basename()
				if names.has(stem) and (file.ends_with(".glb") or file.ends_with(".gltf")):
					return full
			file = dir.get_next()
		dir.list_dir_end()
	return ""


static func _name_candidates(model_name: String) -> Array[String]:
	var pascal := _to_pascal(model_name)
	var camel := pascal.substr(0, 1).to_lower() + pascal.substr(1)
	return [
		model_name,
		pascal,
		camel,
		model_name.to_lower(),
		model_name.replace(" ", ""),
		model_name.replace("_", ""),
	]


static func _to_pascal(text: String) -> String:
	var parts := text.replace("-", "_").split("_")
	var out := ""
	for part in parts:
		if part == "":
			continue
		out += part.substr(0, 1).to_upper() + part.substr(1)
	return out
