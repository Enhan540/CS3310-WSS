class_name Terrain
extends RefCounted

var water_cost: int
var movement_cost: int
var food_cost: int
var difficulty: Difficulty
var position
var item_bonus: Array = []

func _init(
	p_difficulty: Difficulty,
	p_movement_cost: int,
	p_water_cost: int,
	p_food_cost: int,
	p_position = null
) -> void:
	difficulty = p_difficulty
	movement_cost = p_movement_cost
	water_cost = p_water_cost
	food_cost = p_food_cost
	position = p_position

func render() -> void:
	pass

class Plains extends Terrain:
	func _init(p_difficulty: Difficulty, p_movement_cost: int = 1, p_water_cost: int = 1, p_food_cost: int = 1) -> void:
		super(p_difficulty, p_movement_cost, p_water_cost, p_food_cost)
		var food_bool := randf() < (0.85 / difficulty.multiplier)
		var water_bool := randf() < (0.55 / difficulty.multiplier)
		item_bonus = [
			Item.Food.new(difficulty, 4.0, food_bool),
			Item.Water.new(difficulty, 2.0, water_bool),
			Item.Gold.new(difficulty, 1.0)
		]

	func render() -> void:
		push_warning("Use print_char() instead of render() in GDScript because 'render' is reserved on RefCounted/Object.")

	func print_char() -> void:
		printraw("P")

class Mountain extends Terrain:
	func _init(p_difficulty: Difficulty, p_movement_cost: int = 4, p_water_cost: int = 2, p_food_cost: int = 3) -> void:
		super(p_difficulty, p_movement_cost, p_water_cost, p_food_cost)
		var food_bool := randf() < (0.20 / difficulty.multiplier)
		var water_bool := randf() < (0.45 / difficulty.multiplier)
		item_bonus = [
			Item.Food.new(difficulty, 1.0, food_bool),
			Item.Water.new(difficulty, 2.0, water_bool),
			Item.Gold.new(difficulty, 4.0)
		]

	func print_char() -> void:
		printraw("M")

class Desert extends Terrain:
	func _init(p_difficulty: Difficulty, p_movement_cost: int = 2, p_water_cost: int = 4, p_food_cost: int = 2) -> void:
		super(p_difficulty, p_movement_cost, p_water_cost, p_food_cost)
		var food_bool := randf() < (0.05 / difficulty.multiplier)
		var water_bool := randf() < (0.10 / difficulty.multiplier)
		item_bonus = [
			Item.Food.new(difficulty, 1.0, food_bool),
			Item.Water.new(difficulty, 1.0, water_bool),
			Item.Gold.new(difficulty, 3.0)
		]

	func print_char() -> void:
		printraw("D")

class Swamp extends Terrain:
	func _init(p_difficulty: Difficulty, p_movement_cost: int = 3, p_water_cost: int = 3, p_food_cost: int = 2) -> void:
		super(p_difficulty, p_movement_cost, p_water_cost, p_food_cost)
		var food_bool := randf() < (0.65 / difficulty.multiplier)
		var water_bool := randf() < (0.90 / difficulty.multiplier)
		item_bonus = [
			Item.Food.new(difficulty, 2.0, food_bool),
			Item.Water.new(difficulty, 4.0, water_bool),
			Item.Gold.new(difficulty, 1.0)
		]

	func print_char() -> void:
		printraw("S")

class Forest extends Terrain:
	func _init(p_difficulty: Difficulty, p_movement_cost: int = 2, p_water_cost: int = 2, p_food_cost: int = 1) -> void:
		super(p_difficulty, p_movement_cost, p_water_cost, p_food_cost)
		var food_bool := randf() < (0.80 / difficulty.multiplier)
		var water_bool := randf() < (0.70 / difficulty.multiplier)
		item_bonus = [
			Item.Food.new(difficulty, 3.0, food_bool),
			Item.Water.new(difficulty, 3.0, water_bool),
			Item.Gold.new(difficulty, 2.0)
		]

	func print_char() -> void:
		printraw("F")
