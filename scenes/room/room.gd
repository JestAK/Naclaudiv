extends Control


func _ready() -> void:
	$MenuButton.texture_normal = Locale.texture("res://assets/ui/room/btn_menu.png")
	$RepPanel.texture = Locale.texture("res://assets/ui/room/panel_rep.png")
	$MoneyPanel.texture = Locale.texture("res://assets/ui/room/panel_money.png")
	$MonitorHint.text = Locale.t("monitor_hint")
	$EndDayButton.text = Locale.t("end_day")

	$MonitorButton.set_meta("no_scale", true)
	var mask = BitMap.new()
	mask.create_from_image_alpha($MonitorButton.texture_normal.get_image())
	$MonitorButton.texture_click_mask = mask

	$MenuButton.pressed.connect(_on_menu_pressed)
	$MonitorButton.pressed.connect(_on_monitor_pressed)
	$MonitorButton.mouse_entered.connect(_on_monitor_hover.bind(true))
	$MonitorButton.mouse_exited.connect(_on_monitor_hover.bind(false))
	$EndDayButton.pressed.connect(_on_end_day_pressed)
	update_hud()


func update_hud() -> void:
	$DayLabel.text = Locale.t("day") % [GameState.day, GameState.LAST_DAY]
	$RepPanel/Value.text = str(GameState.reputation)
	$MoneyPanel/Value.text = Locale.t("money_value") % GameState.money

	var rent = GameState.get_rent()
	$WarningLabel.text = Locale.t("rent_warning") % rent
	if GameState.money < rent:
		$WarningLabel.text += Locale.t("low_money")

	var note = Locale.t("today_orders") + "\n"
	for order in GameState.today:
		note += _status_mark(order) + " " + Locale.pick(order["client"]) + "\n"
	$Note/Label.text = note

	var day_done = GameState.is_day_done()
	$EndDayButton.visible = day_done
	$MonitorHint.visible = not day_done


func _status_mark(order: Dictionary) -> String:
	if order["status"] == "success":
		return "✓"
	if order["status"] == "fail":
		return "✗"
	return "•"


func _on_monitor_hover(is_inside: bool) -> void:
	var width = 5.0 if is_inside else 0.0
	$MonitorButton.material.set_shader_parameter("outline_width", width)


func _on_monitor_pressed() -> void:
	if GameState.is_day_done():
		SceneRouter.go_to("summary")
	else:
		SceneRouter.go_to("work")


func _on_end_day_pressed() -> void:
	SceneRouter.go_to("summary")


func _on_menu_pressed() -> void:
	SceneRouter.go_to("menu")
