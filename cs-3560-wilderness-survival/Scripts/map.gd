class_name Map
extends Node2D

@onready var map: TileMapLayer = $TileMapLayer

var width: int = 10
var height: int = 10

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
			var atlas_coords = Vector2i(randi_range(1, 5), 0)
			map.set_cell(coords, source_id, atlas_coords)

# IS IN BOUNDS
#	checks if coordinates are within bounds
#	true if in bounds | false if out of bounds
func is_in_bounds(coords: Vector2i) -> bool:
	return coords.x >= 0 and coords.x < width and coords.y >= 0 and coords.y < height

# GET CELL DATA
#	reads tile data if in bounds
func get_cell_data(coords: Vector2i) -> TileData:
	if not is_in_bounds(coords):
		return null
	return map.get_cell_tile_data(coords)
