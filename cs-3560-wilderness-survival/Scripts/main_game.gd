extends Node2D

# ONREADY VARIABLES
@onready var player: Node2D = $Player
@onready var map: TileMapLayer = $Map/TileMapLayer

# Difficulty
var level := GameManager.difficulty
var difficulty := Difficulty.new(level)

# Player position
var current_position: Vector2i

# READY
func _ready() -> void:
	# Player position
	var middle = floor(GameManager.map_height/2)
	current_position = Vector2i(0, middle)
	player.position = map.map_to_local(current_position)
	
	# Set max strength, food, and water
	player.max_strength = difficulty.max_strength
	player.max_food = difficulty.max_food
	player.max_water = difficulty.max_water
