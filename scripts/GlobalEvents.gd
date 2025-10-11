extends Node
#SANITY RESOURCES
signal sanity_changed(new_sanity)
var sanity = 100.0
var max_sanity = 100.0
#CANDY RESOURCES
signal candy_changed(new_count)
var candy_count = 20
var max_candy = 20
var is_game_paused: bool = false

#SANITY LOGIC
func get_sanity():
	return sanity
	
func reset_sanity():
	sanity = max_sanity
	sanity_changed.emit(sanity)
	
func increase_sanity(amount):
	sanity = max(0, sanity + amount)
	sanity_changed.emit(sanity)

func decrease_sanity(amount):
	sanity = max(0, sanity - amount)
	sanity_changed.emit(sanity)
	
	if sanity <= 0:
		game_over()
		
func game_over():
	get_tree().change_scene_to_file("res://scenes/Gameover.tscn")

#CANDY LOGIC
func give_candy(amount):
	if candy_count >= amount:
		candy_count -= amount
		candy_changed.emit(candy_count)
		
		if candy_count == 0:
			get_tree().change_scene_to_file("res://scenes/WinScreen.tscn")
		return true
	return false

func get_candy_count():
	return candy_count
	
func reset_candy_count():
	candy_count = max_candy
