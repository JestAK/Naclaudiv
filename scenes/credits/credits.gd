extends Control


func _ready() -> void:
	if Settings.language == "uk":
		$Background.texture = preload("res://assets/ui/credits/bg.png")
		$Background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		$Title.hide()
		$TeamLabel.hide()
		$BackButton.position.y = 812.0
	$Title.text = Locale.t("credits_title")
	$TeamLabel.text = Locale.t("credits_team")
	$BackButton.texture_normal = Locale.texture("res://assets/ui/pc/btn_back.png")
	$BackButton.pressed.connect(_on_back_pressed)


func _on_back_pressed() -> void:
	SceneRouter.go_to("menu")
