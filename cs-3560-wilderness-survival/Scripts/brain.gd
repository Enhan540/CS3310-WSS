class_name Brain
extends RefCounted

var vision: Vision
var player: Player
var world_map: Map

func _init(p_vision: Vision = null, p_player: Player = null, p_map: Map = null) -> void:
	vision = p_vision
	player = p_player
	world_map = p_map

# Checks if the selected move lands in bounds and whether the player
# has enough strength, food, and water to pay the tile's costs.
func move_check(move: String) -> bool:
	if player == null or world_map == null:
		return false

	var target := _target_position(player.current_position, move)
	if target == Vector2i(-1, -1) or not world_map.is_in_bounds(target):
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
# Moves the player to the target grid tile, deducts tile costs,
# and applies any available food, water, or gold bonuses.
func move_player(move: String) -> void:
	if player == null or world_map == null:
		return

	var target := _target_position(player.current_position, move)
	if target == Vector2i(-1, -1) or not world_map.is_in_bounds(target):
		return

	player.set_grid_position(target)

	var tile_data := world_map.get_cell_data(target)
	player.deduct_cost(tile_data)

	var tile_state := world_map.get_tile_state(target)
	player.apply_tile_bonuses(tile_state, world_map.difficulty)

# TARGET POSITION
func _target_position(origin: Vector2i, move: String) -> Vector2i:
	match move:
		"East":
			return origin + Vector2i(1, 0)
		"North":
			return origin + Vector2i(0, -1)
		"South":
			return origin + Vector2i(0, 1)
		_:
			return Vector2i(-1, -1)

## BRAIN: SURVIVAL ##
class Survival extends Brain:
	func _init(p_vision: Vision = null, p_player: Player = null, p_map: Map = null) -> void:
		super(p_vision, p_player, p_map)

	func make_move() -> void:
		if player == null or vision == null or world_map == null:
			return

		var best_move: String = vision.easiest_path()
		print(best_move)

		var low_stat := 15

		if player.current_food < low_stat:
			best_move = vision.closest_food()
			if best_move == "None":
				best_move = vision.second_closest_food()
			if best_move == "None":
				best_move = "East"

		if player.current_water < low_stat and player.current_water < player.current_food:
			best_move = vision.closest_water()
			if best_move == "None":
				best_move = vision.second_closest_water()
			if best_move == "None":
				best_move = "East"

		if player.current_strength < low_stat or best_move == "Rest" or not move_check(best_move):
			print("Player rested!")
			var current_tile_data := world_map.get_cell_data(player.current_position)
			player.rest(current_tile_data)
			return

		move_player(best_move)
