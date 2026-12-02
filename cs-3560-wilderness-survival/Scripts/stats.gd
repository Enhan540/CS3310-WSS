extends CanvasLayer

@onready var strength: Label = $VBoxContainer/Strength
@onready var water: Label = $VBoxContainer/Water
@onready var food: Label = $VBoxContainer/Food
@onready var gold: Label = $VBoxContainer/Gold
@onready var position_x: Label = $VBoxContainer/PositionX
@onready var position_y: Label = $VBoxContainer/PositionY

func _ready() -> void:
	pass

# ON PLAYER STATS CHANGED
#	updates stats labels
func _on_player_stats_changed() -> void:
	strength.text = "STRENGTH: %s" % GameManager.current_strength
	water.text = "WATER: %s" % GameManager.current_water
	food.text = "FOOD: %s" % GameManager.current_food
	gold.text = "GOLD: %s" % GameManager.current_gold
	position_x.text = "X: %s" % GameManager.current_position.x
	position_y.text = "Y: %s" % GameManager.current_position.y
