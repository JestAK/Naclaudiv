extends RefCounted


const PATH = "user://save.json"


static func has_save() -> bool:
	return FileAccess.file_exists(PATH)


static func save_data(data: Dictionary) -> void:
	var file = FileAccess.open(PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Cannot write " + PATH)
		return
	file.store_string(JSON.stringify(data, "\t"))


static func load_data() -> Dictionary:
	if not has_save():
		return {}
	var data = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if data is Dictionary:
		return data
	return {}


static func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(PATH)
