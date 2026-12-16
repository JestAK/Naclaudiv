extends Control


func _ready() -> void:
	_apply_texts()

	$VolumeSlider.value = Settings.volume
	$FullscreenCheck.button_pressed = Settings.fullscreen
	$LanguageOption.add_item(Locale.t("lang_uk"))
	$LanguageOption.add_item(Locale.t("lang_en"))
	$LanguageOption.selected = Locale.LANGUAGES.find(Settings.language)
	$ResetButton.disabled = not GameState.has_save()

	$VolumeSlider.value_changed.connect(_on_volume_changed)
	$FullscreenCheck.toggled.connect(_on_fullscreen_toggled)
	$LanguageOption.item_selected.connect(_on_language_selected)
	$ResetButton.pressed.connect(_on_reset_pressed)
	$BackButton.pressed.connect(_on_back_pressed)


func _apply_texts() -> void:
	$Title.text = Locale.t("settings_title")
	$VolumeLabel.text = Locale.t("settings_volume")
	$FullscreenCheck.text = Locale.t("settings_fullscreen")
	$LanguageLabel.text = Locale.t("settings_language")
	$ResetButton.text = Locale.t("settings_reset")
	$BackButton.texture_normal = Locale.texture("res://assets/ui/pc/btn_back.png")


func _on_volume_changed(value: float) -> void:
	Settings.volume = value
	Settings.apply()
	Settings.save_settings()
	AudioManager.play("click")


func _on_fullscreen_toggled(pressed: bool) -> void:
	Settings.fullscreen = pressed
	Settings.apply()
	Settings.save_settings()


func _on_language_selected(index: int) -> void:
	Settings.language = Locale.LANGUAGES[index]
	Settings.save_settings()
	get_tree().reload_current_scene()


func _on_reset_pressed() -> void:
	GameState.delete_save()
	$ResetButton.disabled = true
	$ResetInfo.text = Locale.t("settings_reset_done")


func _on_back_pressed() -> void:
	SceneRouter.go_to("menu")
