extends Control


func _ready() -> void:
	$Background.texture = Locale.texture("res://assets/ui/menu/bg.png")
	$PlayButton.texture_normal = Locale.texture("res://assets/ui/menu/btn_play.png")
	$CreditsButton.texture_normal = Locale.texture("res://assets/ui/menu/btn_credits.png")
	$SettingsButton.texture_normal = Locale.texture("res://assets/ui/menu/btn_settings.png")
	$ExitButton.texture_normal = Locale.texture("res://assets/ui/menu/btn_exit.png")

	$PlayButton.pressed.connect(_on_play_pressed)
	$CreditsButton.pressed.connect(_on_credits_pressed)
	$SettingsButton.pressed.connect(_on_settings_pressed)
	$ExitButton.pressed.connect(_on_exit_pressed)

	$SaveLabel.visible = GameState.has_save()
	$SaveLabel.text = Locale.t("menu_continue") % [GameState.day, GameState.LAST_DAY]


func _on_play_pressed() -> void:
	if SceneRouter.busy:
		return
	if GameState.has_save():
		SceneRouter.continue_game()
	else:
		GameState.new_game()
		SceneRouter.go_to("room")


func _on_credits_pressed() -> void:
	SceneRouter.go_to("credits")


func _on_settings_pressed() -> void:
	SceneRouter.go_to("settings")


func _on_exit_pressed() -> void:
	get_tree().quit()
