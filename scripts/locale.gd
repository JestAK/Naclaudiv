extends Node

const Texts = preload("res://scripts/texts.gd")

const LANGUAGES = ["uk", "en"]


func t(key: String) -> String:
	if not Texts.UI.has(key):
		push_warning("Missing text key: " + key)
		return key
	return Texts.UI[key][Settings.language]


func pick(value: Dictionary) -> String:
	return value[Settings.language]


func texture(path: String) -> Texture2D:
	if Settings.language == "en":
		var en_path = path.replace(".png", "_en.png")
		if ResourceLoader.exists(en_path):
			return load(en_path)
	return load(path)
