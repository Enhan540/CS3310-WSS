extends Node

# SETTINGS
var map_size: Vector2i = Vector2i(10, 10)
var map_width: int = 10
var map_height: int = 10
var difficulty: int = 1
var vision: int = 0
var brain: int = 0

# PLAYER STATS
# 	Max
var max_strength: int
var max_food: int
var max_water: int
#	Current
var current_strength: int
var current_food: int
var current_water: int
var current_gold: int
var current_position: Vector2i
