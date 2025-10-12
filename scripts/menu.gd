extends Control

@onready var option_menu_scene: PackedScene = preload("res://scenes/OptionMenu.tscn")
var options_menu: CanvasLayer
@onready var main_menu_buttons = $RebelContainer/MenuContainer

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	#instantiate options menu
	options_menu = option_menu_scene.instantiate()
	add_child(options_menu)
	options_menu.pause_menu = null

func _on_start_pressed() -> void:
	GlobalTimeManager.start_timer()
	GlobalEvents.reset_sanity()
	GlobalEvents.reset_candy_count()
	get_tree().change_scene_to_file("res://scenes/MainScene.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
	
func _on_options_pressed() -> void:
	main_menu_buttons.visible = false
	options_menu.main_menu_buttons = main_menu_buttons
	options_menu.open_menu()
	
#TODO Options menu
#Master Volume
#Fullscreen/windowed
#Brightness/gamma
#Mouse sensitivity
#Apply/Cancel buttons
