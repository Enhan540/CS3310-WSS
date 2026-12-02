class_name Brain
extends RefCounted

var game_map: Map
var difficulty: Difficulty
var vision: Vision
var player: Player

func _init(p_map: Map, p_difficulty: Difficulty, p_vision: Vision, p_player: Player = null) -> void:
	game_map = p_map
	difficulty = p_difficulty
	vision = p_vision
	player = p_player

func _get_grid_pos(pos: Vector2) -> Vector2i:
	return Vector2i(int(pos.x), int(pos.y))

func _direction_offset(move: String) -> Vector2i:
	match move:
		"East":
			return Vector2i(1, 0)
		"North":
			return Vector2i(0, -1)
		"South":
			return Vector2i(0, 1)
		_:
			return Vector2i.ZERO

func move_check(move: String) -> bool:
	var offset := _direction_offset(move)
	if offset == Vector2i.ZERO or game_map == null or player == null:
		return false

	var current_grid := _get_grid_pos(player.position)
	var target: Vector2i = current_grid + offset
	var data: TileData = game_map.get_cell_data(target)
	if data == null:
		return false

	return (
		player.current_strength >= int(data.get_custom_data("movement_cost"))
		and player.current_food >= int(data.get_custom_data("food_cost"))
		and player.current_water >= int(data.get_custom_data("water_cost"))
	)

func move_player(move: String) -> void:
	var offset := _direction_offset(move)
	if offset == Vector2i.ZERO or game_map == null or player == null:
		return

	var new_grid: Vector2i = _get_grid_pos(player.position) + offset
	player.position = Vector2(new_grid)

	var data: TileData = game_map.get_cell_data(new_grid)
	if data == null:
		return

	player.current_strength = max(0, player.current_strength - int(data.get_custom_data("movement_cost")))
	player.current_water = max(0, player.current_water - int(data.get_custom_data("water_cost")))
	player.current_food = max(0, player.current_food - int(data.get_custom_data("food_cost")))

	_apply_bonuses(new_grid, data)

func _apply_bonuses(pos: Vector2i, data: TileData) -> void:
	var mult := difficulty.multiplier
	var food_bonus := int(data.get_custom_data("food_bonus"))
	var water_bonus := int(data.get_custom_data("water_bonus"))
	var gold_bonus := int(data.get_custom_data("gold_bonus"))

	if food_bonus > 0:
		var repeats := bool(data.get_custom_data("food_repeat"))
		if repeats or (vision != null and not vision.claimed_food.has(pos)):
			if not repeats and vision != null:
				vision.mark_claimed(pos, "food")
			player.current_food = min(player.max_food, player.current_food + _scale_bonus(food_bonus, mult))

	if water_bonus > 0:
		var repeats := bool(data.get_custom_data("water_repeat"))
		if repeats or (vision != null and not vision.claimed_water.has(pos)):
			if not repeats and vision != null:
				vision.mark_claimed(pos, "water")
			player.current_water = min(player.max_water, player.current_water + _scale_bonus(water_bonus, mult))

	if gold_bonus > 0:
		if vision == null or not vision.claimed_gold.has(pos):
			if vision != null:
				vision.mark_claimed(pos, "gold")
			player.current_gold += _scale_bonus(gold_bonus, mult)

func _scale_bonus(base_amount: int, mult: float) -> int:
	var scaled := float(base_amount) / mult
	var frac := fmod(scaled, 1.0)
	return int(ceil(scaled)) if frac >= 0.5 else int(floor(scaled))


class Survival extends Brain:
	func _init(p_map: Map, p_difficulty: Difficulty, p_vision: Vision, p_player: Player = null) -> void:
		super(p_map, p_difficulty, p_vision, p_player)

	func make_move() -> void:
		if vision == null or player == null or game_map == null:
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
			var cur_data: TileData = game_map.get_cell_data(player.position)
			if cur_data != null:
				var food_drop := maxi(1, int(cur_data.get_custom_data("food_cost")) / 2)
				var water_drop := maxi(1, int(cur_data.get_custom_data("water_cost")) / 2)
				player.current_food = max(0, player.current_food - food_drop)
				player.current_water = max(0, player.current_water - water_drop)

			player.current_strength = min(player.max_strength, player.current_strength + 6)
			return

		move_player(best_move)
