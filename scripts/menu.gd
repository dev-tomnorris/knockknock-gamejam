extends Control

@onready var option_menu_scene: PackedScene = preload("res://scenes/OptionMenu.tscn")
var options_menu: CanvasLayer
@export var main_menu_buttons: Control   # ← drag your menu button container here


func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	# instantiate options menu
	options_menu = option_menu_scene.instantiate()
	add_child(options_menu)
	options_menu.pause_menu = null

	# Warn if you forgot to assign the buttons container
	if not main_menu_buttons:
		# Try the old path
		var fallback := get_node_or_null("RebelContainer/MenuContainer") as Control
		if fallback:
			main_menu_buttons = fallback
		else:
			push_warning("menu.gd: 'main_menu_buttons' not assigned. Options menu will still open, but buttons won't be hidden.")


#Commented out old block
#func _on_start_pressed() -> void:
	#GlobalTimeManager.start_timer()
	#GlobalEvents.reset_sanity()
	#GlobalEvents.reset_candy_count()
	#get_tree().change_scene_to_file("res://scenes/MainScene.tscn")

#Replacement below.

func _on_start_pressed() -> void:
	# Fully reset session-wide before loading gameplay
	if GlobalTimeManager.has_method("reset"):
		GlobalTimeManager.reset()      # clears elapsed time, last_emitted_minute, stops clock
	if GlobalCues.has_method("reset"):
		GlobalCues.reset()             # resets current_period_index

	# Resets here for fresh run after "Game over"
	GlobalEvents.reset_sanity()
	GlobalEvents.reset_candy_count()

	# Clear any lingering pause flags
	GlobalEvents.is_game_paused = false
	get_tree().paused = false

	# IMPORTANT: start the clock for the new run
	GlobalTimeManager.start_timer()

	# Load gameplay
	get_tree().change_scene_to_file("res://scenes/MainScene.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
	
func _on_options_pressed() -> void:
	if main_menu_buttons:
		main_menu_buttons.visible = false
	options_menu.main_menu_buttons = main_menu_buttons
	options_menu.open_menu()
	
#TODO Options menu
#Master Volume
#Fullscreen/windowed
#Brightness/gamma
#Mouse sensitivity
#Apply/Cancel buttons
