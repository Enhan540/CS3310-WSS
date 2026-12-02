class_name Vision
extends RefCounted

var game_map: Map
var player: Player
var claimed_food: Dictionary = {}
var claimed_water: Dictionary = {}
var claimed_gold: Dictionary = {}

func _init(p_map: Map = null, p_player: Player = null) -> void:
	game_map = p_map
	player = p_player

func mark_claimed(pos: Vector2i, bonus_type: String) -> void:
	match bonus_type:
		"food":
			claimed_food[pos] = true
		"water":
			claimed_water[pos] = true
		"gold":
			claimed_gold[pos] = true

func closest_food() -> String:
	return "None"

func closest_water() -> String:
	return "None"

func closest_gold() -> String:
	return "None"

func closest_trader() -> String:
	return "None"

func easiest_path() -> String:
	return "None"

func second_closest_food() -> String:
	return "None"

func second_closest_water() -> String:
	return "None"

func second_closest_gold() -> String:
	return "None"

func second_closest_trader() -> String:
	return "None"


class Cautious extends Vision:
	# Each entry is { "data": TileData, "move": String, "pos": Vector2i }
	var field_vision: Array[Dictionary] = []

	func _init(p_map: Map = null, p_player: Player = null) -> void:
		super(p_map, p_player)

	func create_field_vision() -> void:
		reset_field_vision()
		if game_map == null or player == null:
			return

		var checks: Array[Dictionary] = [
			{ "offset": Vector2i(0, -1), "move": "North" },
			{ "offset": Vector2i(1, 0),  "move": "East" },
			{ "offset": Vector2i(0, 1),  "move": "South" },
		]

		for entry in checks:
			var pos: Vector2i = player.position + entry["offset"]
			var data: TileData = game_map.get_cell_data(pos)
			if data != null:
				field_vision.append({
					"data": data,
					"move": entry["move"],
					"pos": pos
				})

	func reset_field_vision() -> void:
		field_vision.clear()

	func _has_available_bonus(entry: Dictionary, kind: String) -> bool:
		var data: TileData = entry["data"]
		var pos: Vector2i = entry["pos"]

		match kind:
			"food":
				var amount := int(data.get_custom_data("food_bonus"))
				if amount <= 0:
					return false
				if bool(data.get_custom_data("food_repeat")):
					return true
				return not claimed_food.has(pos)
			"water":
				var amount := int(data.get_custom_data("water_bonus"))
				if amount <= 0:
					return false
				if bool(data.get_custom_data("water_repeat")):
					return true
				return not claimed_water.has(pos)
			"gold":
				var amount := int(data.get_custom_data("gold_bonus"))
				if amount <= 0:
					return false
				return not claimed_gold.has(pos)
			_:
				return false

	func _rest_if_too_weak(move: String) -> String:
		if move == "None" or move == "Rest":
			return move
		for entry in field_vision:
			if entry["move"] == move:
				var cost := int(entry["data"].get_custom_data("movement_cost"))
				if cost > player.current_strength:
					return "Rest"
		return move

	func _find_cheapest_bonus_move(kind: String) -> String:
		var smallest_cost := INF
		var best_move := "None"

		for entry in field_vision:
			if not _has_available_bonus(entry, kind):
				continue
			var cost := float(entry["data"].get_custom_data("movement_cost"))
			var move: String = entry["move"]
			if cost < smallest_cost or (is_equal_approx(cost, smallest_cost) and move == "East"):
				smallest_cost = cost
				best_move = move

		return _rest_if_too_weak(best_move)

	func _find_second_closest_bonus_move(kind: String) -> String:
		for entry in field_vision:
			if entry["move"] == "East" and _has_available_bonus(entry, kind):
				return _rest_if_too_weak("East")

		var smallest_cost := INF
		var best_move := "East"

		for entry in field_vision:
			if not _has_available_bonus(entry, kind):
				continue
			var cost := float(entry["data"].get_custom_data("movement_cost"))
			var move: String = entry["move"]
			if cost < smallest_cost or (is_equal_approx(cost, smallest_cost) and move == "East"):
				smallest_cost = cost
				best_move = move

		return _rest_if_too_weak(best_move)

	func closest_food() -> String:
		return _find_cheapest_bonus_move("food")

	func closest_water() -> String:
		return _find_cheapest_bonus_move("water")

	func closest_gold() -> String:
		return _find_cheapest_bonus_move("gold")

	func second_closest_food() -> String:
		return _find_second_closest_bonus_move("food")

	func second_closest_water() -> String:
		return _find_second_closest_bonus_move("water")

	func second_closest_gold() -> String:
		return _find_second_closest_bonus_move("gold")

	func easiest_path() -> String:
		var smallest_cost := INF
		var best_move := "None"

		for entry in field_vision:
			var cost := float(entry["data"].get_custom_data("movement_cost"))
			if cost < smallest_cost:
				smallest_cost = cost
				best_move = entry["move"]

		return _rest_if_too_weak(best_move)
