extends Node

const PATH = "user://settings.json"

var volume = 0.8
var fullscreen = false
var language = "uk"


func _ready() -> void:
	load_settings()
	apply()


func apply() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(volume))
	AudioServer.set_bus_mute(0, volume <= 0.01)
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


func save_settings() -> void:
	var file = FileAccess.open(PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({
			"volume": volume,
			"fullscreen": fullscreen,
			"language": language,
		}))


func load_settings() -> void:
	if not FileAccess.file_exists(PATH):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if data is Dictionary:
		volume = float(data.get("volume", volume))
		fullscreen = bool(data.get("fullscreen", fullscreen))
		language = str(data.get("language", language))
