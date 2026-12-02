class_name Map
extends Node2D

@onready var map: TileMapLayer = $TileMapLayer

# Dimensions
var width: int = 10
var height: int = 10

# Difficulty
var level := GameManager.difficulty
var difficulty := Difficulty.new(level)

var tile_states: Dictionary = {}

# READY
#	sets width and height of the map
#	calls generate map
func _ready() -> void:
	width = GameManager.map_width
	height = GameManager.map_height
	generate_map()

# GENERATE MAP
#	generates a randomized map width x height
func generate_map() -> void:
	for i in range (height):
		for j in range (width):
			# position in the map
			var coords = Vector2i(i, j)
			# tile source id
			var source_id = 0
			# atlas coordinates in tile map texture
			var atlas_coords = Vector2i(choose_terrain(difficulty.multiplier), 0)
			map.set_cell(coords, source_id, atlas_coords)

# CHOOSE TERRAIN
#	Random probability for the map
func choose_terrain(multiplier: float):
	var r := randf()
	if r > 0.55 * multiplier:
		return 1
	elif r > 0.50 * multiplier:
		return 2
	elif r > 0.45 * multiplier:
		return 5
	elif r > 0.40 * multiplier:
		return 4
	else:
		return 3

# IS IN BOUNDS
# Checks if coordinates are within bounds
func is_in_bounds(coords: Vector2i) -> bool:
	return coords.x >= 0 and coords.x < width and coords.y >= 0 and coords.y < height

# GET CELL DATA
# Reads TileData if in bounds
func get_cell_data(coords: Vector2i) -> TileData:
	if not is_in_bounds(coords):
		return null
	return map.get_cell_tile_data(coords)

# GET TILE STATE
# Reads the per-tile state dictionary (repeating rolls & one-time availability)
func get_tile_state(coords: Vector2i) -> Dictionary:
	if not is_in_bounds(coords):
		return {}
	return tile_states.get(coords, {})

# MAP TO LOCAL
# Exposes TileMapLayer local position conversion for world entities like Player
func map_to_local(coords: Vector2i) -> Vector2:
	return map.map_to_local(coords)

# CREATE TILE STATE
#	
func _create_tile_state(tile_data: TileData, diff: Difficulty) -> Dictionary:
	if tile_data == null or diff == null:
		return {}

	var food_chance := float(tile_data.get_custom_data("food_repeat")) / diff.multiplier
	var water_chance := float(tile_data.get_custom_data("water_repeat")) / diff.multiplier

	return {
		"terrain": str(tile_data.get_custom_data("terrain")),
		"food_bonus": int(tile_data.get_custom_data("food_bonus")),
		"water_bonus": int(tile_data.get_custom_data("water_bonus")),
		"gold_bonus": int(tile_data.get_custom_data("gold_bonus")),
		"food_repeating": randf() < food_chance,
		"water_repeating": randf() < water_chance,
		"gold_repeating": false,
		"food_available": true,
		"water_available": true,
		"gold_available": true,
	}
