# player_data.gd - Save/load player progress
extends Node
class_name PlayerData

static func save(username: String, data: Dictionary) -> void:
	var dir_path = "user://saves/"
	var dir = DirAccess.open(dir_path)
	if not dir:
		DirAccess.make_dir_recursive_absolute(dir_path)
	var path = dir_path + username + ".json"
	var file = FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))

static func load_save(username: String) -> Dictionary:
	var path = "user://saves/" + username + ".json"
	if not FileAccess.file_exists(path):
		return {}
	var file = FileAccess.open(path, FileAccess.READ)
	if file:
		var text = file.get_as_text()
		var parsed = JSON.parse_string(text)
		if parsed is Dictionary:
			return parsed
	return {}
