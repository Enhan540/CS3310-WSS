class_name Vision
extends RefCounted

var world_map: Map
var player: Player

func _init(p_map: Map = null, p_player: Player = null) -> void:
	world_map = p_map
	player = p_player

func create_field_vision() -> void:
	pass

func reset_field_vision() -> void:
	pass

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
	return "East"

func second_closest_water() -> String:
	return "East"

func second_closest_gold() -> String:
	return "East"

func second_closest_trader() -> String:
	return "East"

## VISION: CAUTIOUS ##
class Cautious extends Vision:
	# Each entry: { "coords": Vector2i, "move": String, "data": TileData, "state": Dictionary }
	var field_vision: Array[Dictionary] = []

	func _init(p_map: Map = null, p_player: Player = null) -> void:
		super(p_map, p_player)

	func create_field_vision() -> void:
		reset_field_vision()
		add_square(0, -1, "North")
		add_square(1, 0, "East")
		add_square(0, 1, "South")

	func add_square(dx: int, dy: int, move: String) -> void:
		if world_map == null or player == null:
			return

		var target := player.current_position + Vector2i(dx, dy)
		if not world_map.is_in_bounds(target):
			return

		var tile_data := world_map.get_cell_data(target)
		var tile_state := world_map.get_tile_state(target)
		if tile_data != null and not tile_state.is_empty():
			field_vision.append({
				"coords": target,
				"move": move,
				"data": tile_data,
				"state": tile_state,
			})

	func reset_field_vision() -> void:
		field_vision.clear()

	func _has_resource(state: Dictionary, prefix: String) -> bool:
		var amount := int(state.get(prefix + "_bonus", 0))
		if amount <= 0:
			return false
		var is_repeating: bool = bool(state.get(prefix + "_repeating", false))
		var available: bool = bool(state.get(prefix + "_available", true))
		return is_repeating or available

	func _movement_cost(entry: Dictionary) -> int:
		var data: TileData = entry["data"]
		return int(data.get_custom_data("movement_cost"))

	func _rest_if_too_weak(move: String) -> String:
		if move == "None" or player == null:
			return move
		for entry in field_vision:
			if entry["move"] == move and _movement_cost(entry) > player.current_strength:
				return "Rest"
		return move

	func _best_resource_move(prefix: String) -> String:
		var smallest_cost := INF
		var best_move := "None"

		for entry in field_vision:
			if not _has_resource(entry["state"], prefix):
				continue
			var cost := float(_movement_cost(entry))
			var move: String = entry["move"]
			if cost < smallest_cost or (cost == smallest_cost and move == "East"):
				smallest_cost = cost
				best_move = move

		return _rest_if_too_weak(best_move)

	func _second_best_resource_move(prefix: String) -> String:
		for entry in field_vision:
			if entry["move"] == "East" and _has_resource(entry["state"], prefix):
				return _rest_if_too_weak("East")
		return _best_resource_move(prefix)

	func closest_food() -> String:
		return _best_resource_move("food")

	func closest_water() -> String:
		return _best_resource_move("water")

	func closest_gold() -> String:
		return _best_resource_move("gold")

	func easiest_path() -> String:
		var smallest_cost := INF
		var best_move := "None"

		for entry in field_vision:
			var cost := float(_movement_cost(entry))
			var move: String = entry["move"]
			if cost < smallest_cost or (cost == smallest_cost and move == "East"):
				smallest_cost = cost
				best_move = move

		return _rest_if_too_weak(best_move)

	func second_closest_food() -> String:
		return _second_best_resource_move("food")

	func second_closest_water() -> String:
		return _second_best_resource_move("water")

	func second_closest_gold() -> String:
		return _second_best_resource_move("gold")

## VISION: FOCUSED ##
#	only sees North and South
class Focused extends Cautious:
	func _init(p_map: Map = null, p_player: Player = null) -> void:
		super(p_map, p_player)

	func create_field_vision() -> void:
		super.create_field_vision()
		field_vision = field_vision.filter(func(entry: Dictionary) -> bool:
			return entry["move"] != "East"
		)

## VISION: KEEN-EYED ##
#	Cautious + nearby diagonals and 2 tiles East
class KeenEyed extends Cautious:
	func _init(p_map: Map = null, p_player: Player = null) -> void:
		super(p_map, p_player)

	func create_field_vision() -> void:
		super.create_field_vision()
		add_square(1, -1, "NorthEast")
		add_square(1, 1, "SouthEast")
		add_square(2, 0, "East")

## VISION: FAR-SIGHT ##
#	KeenEyed + farther squares
class FarSight extends KeenEyed:
	func _init(p_map: Map = null, p_player: Player = null) -> void:
		super(p_map, p_player)

	func create_field_vision() -> void:
		super.create_field_vision()

		var extra_squares := [
			{ "dx": 0, "dy": -2, "move": "North" },
			{ "dx": 0, "dy": 2,  "move": "South" },
			{ "dx": 1, "dy": -2, "move": "NorthEast" },
			{ "dx": 1, "dy": 2,  "move": "SouthEast" },
			{ "dx": 2, "dy": -1, "move": "NorthEast" },
			{ "dx": 2, "dy": 1,  "move": "SouthEast" },
		]

		for sq in extra_squares:
			add_square(sq["dx"], sq["dy"], sq["move"])
