class_name Brain
extends RefCounted

var vision: Vision
var player: Player
var world_map: Map

# INIT
#	sets vision, player, and map
func _init(p_vision: Vision = null, p_player: Player = null, p_map: Map = null) -> void:
	vision = p_vision
	player = p_player
	world_map = p_map

# MOVE CHECK
#	Checks if selected move is in bounds and affordable based on player stats
func move_check(move: String) -> bool:
	if move == "" or player == null or world_map == null:
		return false

	var offset := _move_offset(move)
	if offset == Vector2i.ZERO:
		return false

	var target := player.current_position + offset
	if not world_map.is_in_bounds(target):
		return false

	var tile_data := world_map.get_cell_data(target)
	if tile_data == null:
		return false

	return (
		player.current_strength >= int(tile_data.get_custom_data("movement_cost"))
		and player.current_food >= int(tile_data.get_custom_data("food_cost"))
		and player.current_water >= int(tile_data.get_custom_data("water_cost"))
	)

# MOVE PLAYER
#	Moves player to target tile, deducts costs, and applies tile bonuses
func move_player(move: String) -> void:
	if not move_check(move):
		return

	var target := player.current_position + _move_offset(move)
	player.set_grid_position(target)

	var tile_data := world_map.get_cell_data(target)
	player.deduct_cost(tile_data)

	var tile_state := world_map.get_tile_state(target)
	player.apply_tile_bonuses(tile_state, world_map.difficulty)

# REST
#	Recovers +2 strength and deducts rounded-up half food/water costs of current tile
func rest() -> void:
	if player == null or world_map == null:
		return

	var terrain := world_map.get_cell_data(player.current_position)
	if terrain != null:
		@warning_ignore("integer_division")
		var food_cost := (int(terrain.get_custom_data("food_cost")) + 1) / 2
		@warning_ignore("integer_division")
		var water_cost := (int(terrain.get_custom_data("water_cost")) + 1) / 2

		player.current_food = max(0, player.current_food - food_cost)
		player.current_water = max(0, player.current_water - water_cost)

	player.current_strength = min(player.max_strength, player.current_strength + 2)
	player._sync_and_notify()
	print("Player rested!")

# NORMAL MOVE
#	Tries East first, then easiest_path(), then any affordable move in field_vision
func normal_move() -> String:
	if move_check("East"):
		return "East"

	if vision != null:
		var path_move := vision.easiest_path()
		if move_check(path_move):
			return path_move

		for entry in vision.field_vision:
			var candidate: String = str(entry.get("move", ""))
			if move_check(candidate):
				return candidate

	return ""

# MOVE OFFSET
#	sets Vector2i offset for each direction
func _move_offset(move: String) -> Vector2i:
	match move:
		"East":
			return Vector2i(1, 0)
		"North":
			return Vector2i(0, -1)
		"South":
			return Vector2i(0, 1)
		"NorthEast":
			return Vector2i(1, -1)
		"SouthEast":
			return Vector2i(1, 1)
		_:
			return Vector2i.ZERO

## BRAIN: SURVIVAL ##
class Survival extends Brain:
	func _init(p_vision: Vision = null, p_player: Player = null, p_map: Map = null) -> void:
		super(p_vision, p_player, p_map)

	func make_move() -> void:
		if player == null or vision == null or world_map == null:
			return

		var low_stat := 15
		var best_move := ""

		# Look for water if water is low and at or below food
		if player.current_water < low_stat and player.current_water <= player.current_food:
			best_move = vision.closest_water()
			if not move_check(best_move):
				best_move = vision.second_closest_water()

		# Look for food if food is running low
		elif player.current_food < low_stat:
			best_move = vision.closest_food()
			if not move_check(best_move):
				best_move = vision.second_closest_food()

		# Otherwise fall back to normal_move()
		if not move_check(best_move):
			best_move = normal_move()

		# Rest if strength < 5 and player has enough food/water to cover rest cost
		var terrain := world_map.get_cell_data(player.current_position)
		@warning_ignore("integer_division")
		var food_cost := (int(terrain.get_custom_data("food_cost")) + 1) / 2 if terrain != null else 0
		@warning_ignore("integer_division")
		var water_cost := (int(terrain.get_custom_data("water_cost")) + 1) / 2 if terrain != null else 0

		if (
			player.current_strength < 5
			and player.current_food > food_cost
			and player.current_water > water_cost
		):
			rest()
		elif move_check(best_move):
			move_player(best_move)
		else:
			rest()

## BRAIN: GREEDY ##
class Greedy extends Brain:
	func _init(p_vision: Vision = null, p_player: Player = null, p_map: Map = null) -> void:
		super(p_vision, p_player, p_map)

	func make_move() -> void:
		if player == null or vision == null:
			return

		var move := vision.closest_gold()
		if not move_check(move):
			move = normal_move()

		if move_check(move):
			move_player(move)
		else:
			rest()

## BRAIN: RANDOM ##
class RandomBrain extends Brain:
	func _init(p_vision: Vision = null, p_player: Player = null, p_map: Map = null) -> void:
		super(p_vision, p_player, p_map)

	func make_move() -> void:
		if player == null or vision == null:
			return

		var moves: Array[String] = []

		for entry in vision.field_vision:
			var candidate: String = str(entry.get("move", ""))
			if candidate != "" and not moves.has(candidate) and move_check(candidate):
				moves.append(candidate)

		if move_check("East") and not moves.has("East"):
			moves.append("East")

		if not moves.is_empty():
			var idx := randi() % moves.size()
			move_player(moves[idx])
		else:
			rest()
