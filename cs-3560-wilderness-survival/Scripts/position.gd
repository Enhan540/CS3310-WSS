class_name Position
extends RefCounted

var x: int
var y: int

func _init(p_x: int = 0, p_y: int = 0) -> void:
	x = p_x
	y = p_y

func to_vector2i() -> Vector2i:
	return Vector2i(x, y)
