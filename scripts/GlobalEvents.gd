extends Node
#SANITY RESOURCES
signal sanity_changed(new_sanity)
var sanity = 100.0
var max_sanity = 100.0
#CANDY RESOURCES
signal candy_changed(new_count)
var candy_count = 10
var max_candy = 10
var is_game_paused: bool = false
#Option setting needed
var mouse_sensitivity: float = 1.0
var master_volume: float = 0.0
var brightness: float = 1.0
var is_fullscreen: bool = true
#phone global bool to help fix pause issue
var phone_call_active: bool = false

#LIGHTING
func get_all_lights(node: Node) -> Array:
	var lights = []
	for child in node.get_children():
		if child is OmniLight3D:
			lights.append(child)
		lights.append_array(get_all_lights(child))
	return lights
	
func add_candy(amount: int) -> void:
	var before: int = candy_count
	candy_count = min(max_candy, candy_count + amount)
	if candy_count != before:
		candy_changed.emit(candy_count)
		
func apply_brightness_to_lights(lighting_node: Node, brightness_value: float):
	if lighting_node:
		var lights = get_all_lights(lighting_node)
		for light in lights:
			light.light_energy = 4.0 * brightness_value

#SANITY LOGIC
func get_sanity():
	return sanity
	
func reset_sanity():
	sanity = max_sanity
	sanity_changed.emit(sanity)
	
func increase_sanity(amount):
	var old_sanity = sanity
	sanity = min(max_sanity, sanity + amount)
	print("Sanity increased from ", old_sanity, " to ", sanity)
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

# --- FLASHLIGHT STATE ---
var flashlight_owned: bool = false
var flashlight_on: bool = false

func reset_flashlight() -> void:
	flashlight_owned = false
	flashlight_on = false
