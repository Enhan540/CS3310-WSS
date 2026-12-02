extends Node

# SETTINGS
var map_size: Vector2i
var map_width: int
var map_height: int
var difficulty: int
var vision: int
var brain: int

# PLAYER STATS
var max_strength: int
var max_food: int
var max_water: int
var current_strength: int
var current_food: int
var current_water: int
var current_gold: int

func _ready() -> void:
	map_width = 10
	map_height = 10
	map_size = Vector2i(map_width, map_height)
	difficulty = 1
	vision = 0
	brain = 0
