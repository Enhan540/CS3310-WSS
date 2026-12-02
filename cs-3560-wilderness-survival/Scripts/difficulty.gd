class_name Difficulty
extends RefCounted

var multiplier: float
var max_strength: int
var max_water: int
var max_food: int

func _init() -> void:
	match GameManager.difficulty:
		0:
			multiplier = 0.6
			max_strength = 150
			max_water = 120
			max_food = 110
		1:
			multiplier = 1.0
			max_strength = 120
			max_water = 90
			max_food = 90
		2:
			multiplier = 1.3
			max_strength = 100
			max_water = 75
			max_food = 75
		3:
			multiplier = 1.7
			max_strength = 80
			max_water = 60
			max_food = 60
	
	GameManager.max_strength = max_strength
	GameManager.max_water = max_water
	GameManager.max_food = max_food
