extends Node

const OrdersData = preload("res://scripts/orders_data.gd")
const OrderLogic = preload("res://scripts/order_logic.gd")
const SaveSystem = preload("res://scripts/save_system.gd")

const START_MONEY = 300
const START_REPUTATION = 10
const LAST_DAY = 14
const ORDERS_PER_DAY = 2
const STAGE_2_FIRST_DAY = 4
const RENT_STAGE_1 = 50
const RENT_STAGE_2 = 100
const REP_SUCCESS = 3
const REP_FAIL = -5
const WIN_MONEY = 3000
const WIN_REPUTATION = 50

var day = 1
var money = START_MONEY
var reputation = START_REPUTATION
var run_orders = []
var today = []
var day_closed = false
var day_report = {}
var day_start_reputation = START_REPUTATION


func _ready() -> void:
	load_game()



func new_game() -> void:
	day = 1
	money = START_MONEY
	reputation = START_REPUTATION
	run_orders = _pick_run_orders()
	_start_day()


func _pick_run_orders() -> Array:
	var stage_1 = OrdersData.STAGE_1.duplicate()
	var stage_2 = OrdersData.STAGE_2.duplicate()
	stage_1.shuffle()
	stage_2.shuffle()
	var first_stage_count = (STAGE_2_FIRST_DAY - 1) * ORDERS_PER_DAY
	var second_stage_count = LAST_DAY * ORDERS_PER_DAY - first_stage_count
	return stage_1.slice(0, first_stage_count) + stage_2.slice(0, second_stage_count)


func _start_day() -> void:
	today = []
	var first = (day - 1) * ORDERS_PER_DAY
	for i in ORDERS_PER_DAY:
		today.append(OrderLogic.create_order(run_orders[first + i]))
	day_closed = false
	day_report = {}
	day_start_reputation = reputation
	save_game()


func next_day() -> void:
	day += 1
	_start_day()



func get_rent() -> int:
	if day >= STAGE_2_FIRST_DAY:
		return RENT_STAGE_2
	return RENT_STAGE_1


func spend(amount: int) -> void:
	money -= amount
	save_game()


func finish_order(order: Dictionary) -> void:
	if OrderLogic.is_success(order):
		order["status"] = "success"
		money += order["pay"]
		reputation += REP_SUCCESS
	else:
		order["status"] = "fail"
		reputation = max(0, reputation + REP_FAIL)
	save_game()


func is_day_done() -> bool:
	for order in today:
		if order["status"] == "open":
			return false
	return true


func end_day() -> Dictionary:
	if day_closed:
		return day_report
	var earned = 0
	for order in today:
		if order["status"] == "success":
			earned += order["pay"]
	var rent = get_rent()
	money -= rent
	day_closed = true
	day_report = {
		"earned": earned,
		"rent": rent,
		"reputation_change": reputation - day_start_reputation,
	}
	save_game()
	return day_report



func get_final() -> String:
	if not day_closed:
		return ""
	if money < 0:
		return "mcdak"
	if day < LAST_DAY:
		return ""
	if money >= WIN_MONEY and reputation >= WIN_REPUTATION:
		return "ceo"
	return "teamlead"



func has_save() -> bool:
	return SaveSystem.has_save()


func save_game() -> void:
	SaveSystem.save_data({
		"day": day,
		"money": money,
		"reputation": reputation,
		"run_orders": run_orders,
		"today": today,
		"day_closed": day_closed,
		"day_report": day_report,
		"day_start_reputation": day_start_reputation,
	})


func load_game() -> void:
	var data = SaveSystem.load_data()
	if data.is_empty():
		return
	day = int(data["day"])
	money = int(data["money"])
	reputation = int(data["reputation"])
	run_orders = data["run_orders"]
	today = data["today"]
	day_closed = data["day_closed"]
	day_report = data["day_report"]
	day_start_reputation = int(data["day_start_reputation"])
	for order in run_orders:
		_fix_numbers(order)
	for order in today:
		_fix_numbers(order)
	_fix_numbers(day_report)
	_extend_saved_schedule()


func _extend_saved_schedule() -> void:
	var missing = LAST_DAY * ORDERS_PER_DAY - run_orders.size()
	if run_orders.is_empty() or missing <= 0:
		return
	var used_ids = []
	for order in run_orders:
		used_ids.append(order["id"])
	var available = []
	for template in OrdersData.STAGE_2:
		if template["id"] not in used_ids:
			available.append(template)
	available.shuffle()
	run_orders.append_array(available.slice(0, missing))
	save_game()


func _fix_numbers(dict: Dictionary) -> void:
	for key in dict:
		if dict[key] is float:
			dict[key] = int(dict[key])


func delete_save() -> void:
	SaveSystem.delete_save()
