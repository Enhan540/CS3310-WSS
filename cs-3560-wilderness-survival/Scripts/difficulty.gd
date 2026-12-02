class_name Difficulty
extends RefCounted

# DIFFICULTY VARIABLES
var multiplier: float
var max_strength: int
var max_water: int
var max_food: int

# INIT
#	sets multiplier, max strength, water, and food
#	dependent on difficulty level
func _init(id: int) -> void:
	match id:
		0:	# Easy
			multiplier = 0.6
			max_strength = 150
			max_water = 120
			max_food = 110
		1:	# Normal
			multiplier = 1.0
			max_strength = 120
			max_water = 90
			max_food = 90
		2:	# Medium
			multiplier = 1.3
			max_strength = 100
			max_water = 75
			max_food = 75
		3:	# Hard
			multiplier = 1.7
			max_strength = 80
			max_water = 60
			max_food = 60
	
