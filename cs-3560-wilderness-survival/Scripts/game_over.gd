extends Control

# RETRY PRESSED
#	changes scene to main game
func _on_retry_pressed() -> void:
	$Click.play()
	get_tree().change_scene_to_file("res://Scenes/main_game.tscn")

# BACK PRESSED
#	changes scene to main menu
func _on_back_pressed() -> void:
	$Click.play()
	get_tree().change_scene_to_file("res://Scenes/Menus/mainMenu.tscn")

# QUIT PRESSED
#	quits game
func _on_quit_pressed() -> void:
	$Click.play()
	get_tree().quit()
