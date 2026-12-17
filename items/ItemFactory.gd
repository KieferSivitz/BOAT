extends Node
class_name ItemFactory

static var _scenes_dict: Dictionary = {}

# Returns the registered .tres itself: shared, read-only. Never mutate the
# result; call instantiate() for anything that goes into an inventory, onto
# the ground, or into a power socket.
static func get_prototype(item_type) -> Item:
	var matching_items = null
	if item_type is float or item_type is int:
		matching_items = _scenes_dict.get(ItemsList.ITEMS_ENUM.keys()[item_type], null)
	elif item_type in ItemsList.ITEMS_ENUM:
		matching_items = _scenes_dict.get(item_type, null)
	if matching_items != null:
		return matching_items

	return null


static func instantiate(item_type) -> Item:
	var prototype := get_prototype(item_type)
	if prototype == null:
		return null
	return prototype.duplicate()

# Deprecated alias for get_prototype(): call sites that mutate the result must
# move to instantiate(); see Player/Loadout/Loadout.md.
static func generate_item(item_type) -> Item:
	return get_prototype(item_type)
	
static func generate_item_string(item_enum_name):
	var matching_items = null
	if item_enum_name is String:
		matching_items = _scenes_dict.get(ItemsList.ITEMS_ENUM.keys()[item_enum_name], null)
	elif item_enum_name in ItemsList.ITEMS_ENUM:
		matching_items = _scenes_dict.get(item_enum_name, null)
	if matching_items != null:
		return matching_items
		
	return null


static func init():
	var scenes_list = dir_contents("res://items/item_resources/")
	for scene in scenes_list:
		if (scene is Item):
			var key = ItemsList.ITEMS_ENUM.keys()[scene.item_type]
			_scenes_dict[key] = scene
	
static func dir_contents(path):
	var scene_loads = []
		
	var dir = DirAccess.open(path)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if !dir.current_is_dir():
				if file_name.get_extension() == "tres":
					var full_path = path.path_join(file_name)
					scene_loads.append(load(full_path))
				# Remap file handling is necessary for web builds. There may be a better way but this works
				elif (".tres" in file_name && file_name.get_extension() == "remap"):
					file_name = file_name.replace(".remap", "")
					var full_path = path.path_join(file_name)
					scene_loads.append(load(full_path))
			file_name = dir.get_next()
	else:
		print("An error occurred when trying to access the path.")

	return scene_loads
