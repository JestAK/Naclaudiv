extends Control

const Agents = preload("res://scripts/agents.gd")
const OrderLogic = preload("res://scripts/order_logic.gd")

const STAR_FULL = preload("res://assets/ui/pc/star_full.png")
const STAR_EMPTY = preload("res://assets/ui/pc/star_empty.png")
const ROW_NORMAL = preload("res://assets/ui/pc/stat_row.png")
const ROW_SELECTED = preload("res://assets/ui/pc/stat_row_selected.png")
const SLOT_NORMAL = preload("res://assets/ui/pc/order_slot.png")
const SLOT_ACTIVE = preload("res://assets/ui/pc/order_slot_active.png")
const RESULT_SUCCESS = preload("res://assets/ui/pc/result_success.png")
const RESULT_FAIL = preload("res://assets/ui/pc/result_fail.png")
const ICON_ON = {
	"code": preload("res://assets/ui/pc/icon_code_on.png"),
	"design": preload("res://assets/ui/pc/icon_design_on.png"),
}
const ICON_OFF = {
	"code": preload("res://assets/ui/pc/icon_code_off.png"),
	"design": preload("res://assets/ui/pc/icon_design_off.png"),
}
const AGENT_SPRITES = [
	"res://assets/ui/pc/agent_cheap.png",
	"res://assets/ui/pc/agent_mid.png",
	"res://assets/ui/pc/agent_premium.png",
]
const COLOR_OK = Color(0.5, 1.0, 0.6)
const COLOR_BAD = Color(1.0, 0.55, 0.6)

var current = 0
var selected_stat = "code"
var selected_agent = -1

@onready var order_buttons = [$OrderButton1, $OrderButton2]
@onready var agent_buttons = [$Agent1, $Agent2, $Agent3]
@onready var stat_rows = {"code": $CodeRow, "design": $DesignRow}


func _ready() -> void:
	_apply_texts()

	for i in order_buttons.size():
		order_buttons[i].pressed.connect(_on_order_pressed.bind(i))

	for i in agent_buttons.size():
		var price_label = agent_buttons[i].get_node("Price")
		price_label.text = "%d ¥" % Agents.LIST[i]["price"]
		price_label.add_theme_color_override("font_color", Agents.LIST[i]["price_color"])
		agent_buttons[i].pressed.connect(_on_agent_pressed.bind(i))

	for stat in stat_rows:
		_create_stars(stat_rows[stat].get_node("Stars"))
		stat_rows[stat].pressed.connect(_on_stat_pressed.bind(stat))

	$ConfirmRow/ApplyButton.pressed.connect(_on_apply_pressed)
	$ConfirmRow/CancelButton.pressed.connect(_on_cancel_pressed)
	$BackButton.pressed.connect(_on_back_pressed)
	$SubmitButton.pressed.connect(_submit_order)
	$ResultLayer/Popup/OkButton.pressed.connect(_on_result_ok)

	current = _first_open_order()
	refresh()


func _apply_texts() -> void:
	$Background.texture = Locale.texture("res://assets/ui/pc/bg.png")
	$OrdersHeader.texture = Locale.texture("res://assets/ui/pc/orders_header.png")
	$OrderCard.texture = Locale.texture("res://assets/ui/pc/order_card.png")
	$BackButton.texture_normal = Locale.texture("res://assets/ui/pc/btn_back.png")
	$SubmitButton.texture_normal = Locale.texture("res://assets/ui/pc/btn_submit_on.png")
	$SubmitButton.texture_disabled = Locale.texture("res://assets/ui/pc/btn_submit_off.png")
	for i in agent_buttons.size():
		agent_buttons[i].texture_normal = Locale.texture(AGENT_SPRITES[i])
	$CodeRow/Name.text = Locale.t("stat_code")
	$DesignRow/Name.text = Locale.t("stat_design")
	$AgentsTitle.text = Locale.t("choose_agent")
	$ConfirmRow/ApplyButton.text = Locale.t("btn_apply")
	$ConfirmRow/CancelButton.text = Locale.t("btn_cancel")
	if Settings.language == "uk":
		_use_button_art($ConfirmRow/ApplyButton, "res://assets/ui/pc/btn_apply.png")
		_use_button_art($ConfirmRow/CancelButton, "res://assets/ui/pc/btn_cancel.png")
		$ConfirmRow/ApplyButton.text = ""
		$ConfirmRow/CancelButton.text = ""
	_use_button_art($ResultLayer/Popup/OkButton, "res://assets/ui/pc/btn_result.png")
	$Message.text = Locale.t("hint_start")


func _use_button_art(button: Button, path: String) -> void:
	var style = StyleBoxTexture.new()
	style.texture = Locale.texture(path)
	for state in ["normal", "hover", "pressed"]:
		button.add_theme_stylebox_override(state, style)


func _create_stars(box: HBoxContainer) -> void:
	for i in OrderLogic.MAX_STARS:
		var star = TextureRect.new()
		star.texture = STAR_EMPTY
		star.custom_minimum_size = Vector2(37, 37)
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(star)


func _first_open_order() -> int:
	for i in GameState.today.size():
		if GameState.today[i]["status"] == "open":
			return i
	return 0


func get_order() -> Dictionary:
	return GameState.today[current]


func _stat_name(stat: String) -> String:
	return Locale.t("stat_" + stat)



func refresh() -> void:
	var order = get_order()

	if selected_agent >= 0 and not OrderLogic.can_apply(order, selected_stat, Agents.LIST[selected_agent], GameState.money):
		selected_agent = -1

	$DayLabel.text = Locale.t("day") % [GameState.day, GameState.LAST_DAY]
	$RepLabel.text = str(GameState.reputation)
	$MoneyLabel.text = "%d ¥" % GameState.money

	for i in order_buttons.size():
		var item = GameState.today[i]
		var button = order_buttons[i]
		button.texture_normal = SLOT_ACTIVE if i == current else SLOT_NORMAL
		button.get_node("Name").text = Locale.pick(item["client"])
		button.get_node("Status").text = Locale.t("status_" + item["status"])

	var client = Locale.pick(order["client"])
	$OrderCard/Title.text = Locale.pick(order["title"])
	$OrderCard/Description.text = Locale.pick(order["description"])
	$OrderCard/Client.text = "%s · %s" % [client, Locale.pick(order["client_type"])]
	$OrderCard/Pay.text = "%d ¥" % order["pay"]

	for stat in stat_rows:
		_update_stat_row(stat, order)

	for i in agent_buttons.size():
		var can_use = OrderLogic.can_apply(order, selected_stat, Agents.LIST[i], GameState.money)
		agent_buttons[i].disabled = not can_use
		agent_buttons[i].self_modulate = Color.WHITE if can_use else Color(0.45, 0.45, 0.45)
		agent_buttons[i].material.set_shader_parameter("outline_width", 5.0 if i == selected_agent else 0.0)

	$ConfirmRow.visible = selected_agent >= 0

	var dots = ""
	for i in OrderLogic.MAX_ACTIONS:
		dots += " ●" if i < order["actions"] else " ○"
	$ActionsPanel/Label.text = Locale.t("actions") % [order["actions"], OrderLogic.MAX_ACTIONS, dots]

	$SubmitButton.disabled = order["status"] != "open"


func _update_stat_row(stat: String, order: Dictionary) -> void:
	var row = stat_rows[stat]
	var is_selected = stat == selected_stat
	row.texture_normal = ROW_SELECTED if is_selected else ROW_NORMAL
	row.get_node("Icon").texture = ICON_ON[stat] if is_selected else ICON_OFF[stat]

	var stars = row.get_node("Stars")
	for i in stars.get_child_count():
		stars.get_child(i).texture = STAR_FULL if i < order[stat] else STAR_EMPTY

	var need = order["need_" + stat]
	row.get_node("Value").text = "%d/%d" % [order[stat], OrderLogic.MAX_STARS]
	var need_label = row.get_node("Need")
	need_label.text = Locale.t("need") % need
	need_label.add_theme_color_override("font_color", COLOR_OK if order[stat] >= need else COLOR_BAD)



func _on_order_pressed(index: int) -> void:
	current = index
	selected_stat = "code"
	selected_agent = -1
	$Message.text = ""
	refresh()


func _on_stat_pressed(stat: String) -> void:
	selected_stat = stat
	if selected_agent >= 0:
		_show_agent_preview()
	refresh()


func _on_agent_pressed(index: int) -> void:
	var order = get_order()
	var agent = Agents.LIST[index]
	if not OrderLogic.can_apply(order, selected_stat, agent, GameState.money):
		AudioManager.play("error")
		return

	if selected_agent == index:
		selected_agent = -1
		$Message.text = Locale.t("hint_start")
	else:
		selected_agent = index
		_show_agent_preview()
	refresh()


func _show_agent_preview() -> void:
	var agent = Agents.LIST[selected_agent]
	$Message.text = Locale.t("agent_selected") % [
		Locale.pick(agent["name"]),
		agent["price"],
		int(round(agent["risk"] * 100)),
		_stat_name(selected_stat),
	]


func _on_cancel_pressed() -> void:
	selected_agent = -1
	$Message.text = Locale.t("hint_start")
	refresh()


func _on_apply_pressed() -> void:
	if selected_agent < 0:
		return
	var order = get_order()
	var agent = Agents.LIST[selected_agent]
	selected_agent = -1
	if not OrderLogic.can_apply(order, selected_stat, agent, GameState.money):
		AudioManager.play("error")
		refresh()
		return

	GameState.spend(agent["price"])
	var agent_name = Locale.pick(agent["name"])
	var stat_name = _stat_name(selected_stat)
	if OrderLogic.apply_agent(order, selected_stat, agent):
		var other_name = _stat_name(OrderLogic.other_stat(selected_stat))
		$Message.text = Locale.t("agent_hallucination") % [agent_name, stat_name, other_name]
		AudioManager.play("notify")
	else:
		$Message.text = Locale.t("agent_ok") % [agent_name, stat_name]
	GameState.save_game()

	if OrderLogic.is_out_of_actions(order):
		_submit_order()
		return
	if not OrderLogic.has_any_action(order, Agents.LIST, GameState.money):
		$Message.text += Locale.t("no_actions")
	refresh()


func _submit_order() -> void:
	var order = get_order()
	if order["status"] != "open":
		return
	selected_agent = -1
	GameState.finish_order(order)
	refresh()
	_show_result(order)


func _show_result(order: Dictionary) -> void:
	var popup = $ResultLayer/Popup
	var client = Locale.pick(order["client"])
	var art = $ResultLayer/Popup/ResultArt
	art.visible = Settings.language == "uk"
	art.texture = RESULT_SUCCESS if order["status"] == "success" else RESULT_FAIL
	$ResultLayer/Popup/ResultTitle.visible = not art.visible
	if order["status"] == "success":
		popup.get_node("ResultTitle").text = Locale.t("result_success")
		popup.get_node("ResultTitle").add_theme_color_override("font_color", COLOR_OK)
		popup.get_node("ResultInfo").text = Locale.t("result_info") % [order["pay"], GameState.REP_SUCCESS]
		popup.get_node("ClientQuote").text = "%s: «%s»" % [client, Locale.pick(order["reaction_success"])]
		AudioManager.play("success")
	else:
		popup.get_node("ResultTitle").text = Locale.t("result_fail")
		popup.get_node("ResultTitle").add_theme_color_override("font_color", COLOR_BAD)
		popup.get_node("ResultInfo").text = Locale.t("result_info") % [0, GameState.REP_FAIL]
		popup.get_node("ClientQuote").text = "%s: «%s»" % [client, Locale.pick(order["reaction_fail"])]
		AudioManager.play("error")

	if GameState.is_day_done():
		popup.get_node("OkButton").text = Locale.t("btn_summary")
	else:
		popup.get_node("OkButton").text = Locale.t("btn_next")
	$ResultLayer.show()

	get_tree().create_timer(0.5).timeout.connect(AudioManager.play.bind("blip"))


func _on_result_ok() -> void:
	$ResultLayer.hide()
	if GameState.is_day_done():
		SceneRouter.go_to("summary")
		return
	current = _first_open_order()
	selected_stat = "code"
	selected_agent = -1
	$Message.text = Locale.t("next_order")
	refresh()


func _on_back_pressed() -> void:
	SceneRouter.go_to("room")
