class_name Vision
extends RefCounted

var ter_list
var player: Player

func _init(p_terrain_list = null, p_player: Player = null) -> void:
	ter_list = p_terrain_list
	player = p_player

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

#######################################################################
#######################################################################

## VISION: CAUTIOUS ##
class Cautious extends Vision:
	var field_vision: Array = []

	func _init(p_terrain_list = null) -> void:
		super(p_terrain_list, null)

	func create_field_vision() -> void:
		var px: int = player.position.x
		var py: int = player.position.y
		var height: int = ter_list.size()

		# North (y - 1)
		if py - 1 >= 0:
			var row_n: Array = ter_list[py - 1]
			if px >= 0 and px < row_n.size():
				field_vision.append([row_n[px], "North"])

		# East (x + 1)
		if py >= 0 and py < height:
			var row_e: Array = ter_list[py]
			if px + 1 >= 0 and px + 1 < row_e.size():
				field_vision.append([row_e[px + 1], "East"])

		# South (y + 1)
		if py + 1 < height:
			var row_s: Array = ter_list[py + 1]
			if px >= 0 and px < row_s.size():
				field_vision.append([row_s[px], "South"])

	func reset_field_vision() -> void:
		field_vision = []

	func _best_by_bonus(bonus_idx: int) -> String:
		var smallest_cost := INF
		var best_move := "None"

		for entry in field_vision:
			var terrain: Terrain = entry[0]
			var move: String = entry[1]
			var bonus = terrain.item_bonus[bonus_idx]

			if bonus.repeating or bonus.one_time:
				if terrain.movement_cost < smallest_cost:
					smallest_cost = terrain.movement_cost
					best_move = move
				elif terrain.movement_cost == smallest_cost and move == "East":
					best_move = move

		for entry in field_vision:
			var terrain: Terrain = entry[0]
			var move: String = entry[1]
			if move == best_move and terrain.movement_cost > player.current_strength:
				return "Rest"

		return best_move

	func _second_best_by_bonus(bonus_idx: int) -> String:
		var best_move := "East"
		var smallest_cost := INF

		for entry in field_vision:
			var terrain: Terrain = entry[0]
			var move: String = entry[1]
			if move == "East":
				var bonus = terrain.item_bonus[bonus_idx]
				if bonus.repeating or bonus.one_time:
					return "East"

		for entry in field_vision:
			var terrain: Terrain = entry[0]
			var move: String = entry[1]
			var bonus = terrain.item_bonus[bonus_idx]

			if bonus.repeating or bonus.one_time:
				if terrain.movement_cost < smallest_cost:
					smallest_cost = terrain.movement_cost
					best_move = move
				elif terrain.movement_cost == smallest_cost and move == "East":
					best_move = move

		for entry in field_vision:
			var terrain: Terrain = entry[0]
			var move: String = entry[1]
			if move == best_move and terrain.movement_cost > player.current_strength:
				return "Rest"

		return best_move

	func closest_food() -> String:
		return _best_by_bonus(0)

	func closest_water() -> String:
		return _best_by_bonus(1)

	func closest_gold() -> String:
		return _best_by_bonus(2)

	func easiest_path() -> String:
		var smallest_cost := INF
		var best_move := "None"

		for entry in field_vision:
			var terrain: Terrain = entry[0]
			var move: String = entry[1]
			if terrain.movement_cost < smallest_cost:
				smallest_cost = terrain.movement_cost
				best_move = move

		for entry in field_vision:
			var terrain: Terrain = entry[0]
			var move: String = entry[1]
			if move == best_move and terrain.movement_cost > player.current_strength:
				return "Rest"

		return best_move

	func second_closest_food() -> String:
		return _second_best_by_bonus(0)

	func second_closest_water() -> String:
		return _second_best_by_bonus(1)

	func second_closest_gold() -> String:
		return _second_best_by_bonus(2)
