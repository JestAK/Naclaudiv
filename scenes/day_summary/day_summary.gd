extends Control

const COLOR_OK = Color(0.45, 1.0, 0.45)
const COLOR_BAD = Color(1.0, 0.4, 0.45)


func _ready() -> void:
	var report = GameState.end_day()

	$Summary.texture = Locale.texture("res://assets/ui/day_end/summary.png")
	$RoomButton.texture_normal = Locale.texture("res://assets/ui/day_end/btn_room.png")
	$NextButton.texture_normal = Locale.texture("res://assets/ui/day_end/btn_next.png")
	$FinalButton.text = Locale.t("to_final")
	$Banner/Label.text = Locale.t("day_done") % GameState.day

	var order_labels = [$Summary/Order1, $Summary/Order2]
	var result_labels = [$Summary/Order1Result, $Summary/Order2Result]
	var note = ""
	for i in GameState.today.size():
		var order = GameState.today[i]
		var success = order["status"] == "success"
		order_labels[i].text = Locale.t("order_line") % [i + 1, Locale.pick(order["title"])]
		if success:
			result_labels[i].text = "+%d ¥" % order["pay"]
		else:
			result_labels[i].text = Locale.t("order_failed")
		result_labels[i].add_theme_color_override("font_color", COLOR_OK if success else COLOR_BAD)
		note += "#%d %s\n" % [i + 1, "✓" if success else "✗"]
	$Note/Label.text = note

	$EarnedBig.text = "+%d ¥" % report["earned"]
	$Summary/Earned.text = "+%d ¥" % report["earned"]
	$Summary/Rent.text = "-%d ¥" % report["rent"]
	$Summary/Balance.text = "%d ¥" % GameState.money
	$Summary/Reputation.text = "%d (%+d)" % [GameState.reputation, report["reputation_change"]]

	var has_final = GameState.get_final() != ""
	$RoomButton.visible = not has_final
	$NextButton.visible = not has_final
	$FinalButton.visible = has_final

	$RoomButton.pressed.connect(_on_room_pressed)
	$NextButton.pressed.connect(_on_next_pressed)
	$FinalButton.pressed.connect(_on_final_pressed)


func _on_room_pressed() -> void:
	if SceneRouter.busy:
		return
	GameState.next_day()
	SceneRouter.go_to("room")


func _on_next_pressed() -> void:
	if SceneRouter.busy:
		return
	GameState.next_day()
	SceneRouter.go_to("work")


func _on_final_pressed() -> void:
	SceneRouter.go_to("final")
