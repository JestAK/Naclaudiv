extends RefCounted


const MAX_ACTIONS = 4
const MIN_STARS = 1
const MAX_STARS = 5
const STATS = ["code", "design"]


static func create_order(template: Dictionary) -> Dictionary:
	var order = template.duplicate(true)
	order["code"] = template["start_code"]
	order["design"] = template["start_design"]
	order["actions"] = 0
	order["status"] = "open"
	return order


static func other_stat(stat: String) -> String:
	if stat == "code":
		return "design"
	return "code"


static func can_apply(order: Dictionary, stat: String, agent: Dictionary, money: int) -> bool:
	if order["status"] != "open":
		return false
	if order["actions"] >= MAX_ACTIONS:
		return false
	if order[stat] >= MAX_STARS:
		return false
	return money >= agent["price"]


static func has_any_action(order: Dictionary, agents: Array, money: int) -> bool:
	for agent in agents:
		for stat in STATS:
			if can_apply(order, stat, agent, money):
				return true
	return false


static func apply_agent(order: Dictionary, stat: String, agent: Dictionary) -> bool:
	order[stat] += 1
	order["actions"] += 1
	var hallucination = randf() < agent["risk"]
	if hallucination:
		var other = other_stat(stat)
		order[other] = max(MIN_STARS, order[other] - 1)
	return hallucination


static func is_success(order: Dictionary) -> bool:
	return order["code"] >= order["need_code"] and order["design"] >= order["need_design"]


static func is_out_of_actions(order: Dictionary) -> bool:
	return order["actions"] >= MAX_ACTIONS
