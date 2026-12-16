extends Control

const OrdersData = preload("res://scripts/orders_data.gd")

const ART_COLORS = {
	"ceo": Color(0.25, 0.45, 0.3),
	"teamlead": Color(0.3, 0.3, 0.55),
	"mcdak": Color(0.6, 0.2, 0.2),
}
const ART_PATHS = {
	"ceo": "res://assets/ui/final/ceo.tres",
	"teamlead": "res://assets/ui/final/teamlead.png",
	"mcdak": "res://assets/ui/final/mcdak.png",
}


func _ready() -> void:
	var final_id = GameState.get_final()
	if final_id == "":
		final_id = "teamlead"
	var final_data = OrdersData.FINALS[final_id]

	$Title.text = Locale.pick(final_data["title"])
	$Text.text = Locale.pick(final_data["text"])
	$Stats.text = Locale.t("final_stats") % [GameState.money, GameState.reputation]
	$NewGameButton.text = Locale.t("new_game")
	$MenuButton.text = Locale.t("main_menu")
	_show_art(final_id)

	if final_id == "mcdak":
		AudioManager.play("error")
	else:
		AudioManager.play("success")

	$NewGameButton.pressed.connect(_on_new_game_pressed)
	$MenuButton.pressed.connect(_on_menu_pressed)


func _show_art(final_id: String) -> void:
	var path = ART_PATHS[final_id]
	if ResourceLoader.exists(path):
		var art = TextureRect.new()
		art.texture = load(path)
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.set_anchors_preset(Control.PRESET_FULL_RECT)
		$Art.add_child(art)
		$Art.color = Color.TRANSPARENT
		$Art/Label.hide()
	else:
		$Art.color = ART_COLORS[final_id]
		$Art/Label.text = Locale.t("final_art_stub")


func _on_new_game_pressed() -> void:
	if SceneRouter.busy:
		return
	GameState.new_game()
	SceneRouter.go_to("room")


func _on_menu_pressed() -> void:
	SceneRouter.go_to("menu")
