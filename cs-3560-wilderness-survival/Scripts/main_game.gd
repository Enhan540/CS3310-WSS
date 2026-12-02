extends Node2D

@onready var player: Node2D = $Player
@onready var map: TileMapLayer = $Map/TileMapLayer

var current_position: Vector2i

func _ready() -> void:
	var middle = floor(GameManager.map_height/2)
	current_position = Vector2i(0, middle)
	player.position = map.map_to_local(current_position)
