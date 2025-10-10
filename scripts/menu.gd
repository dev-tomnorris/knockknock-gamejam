extends Control

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _on_start_pressed() -> void:
	GlobalTimeManager.start_timer()
	GlobalEvents.reset_sanity()
	get_tree().change_scene_to_file("res://scenes/MainScene.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()

func _pause() -> void:
	GlobalTimeManager.pause()
	
func _unpause() -> void:
	GlobalTimeManager.unpause()
	get_tree().change_scene_to_file("res://scenes/MainScene.tscn")
	
#TODO Options menu
#Master Volume
#Fullscreen/windowed
#Brightness/gamma
#Mouse sensitivity
#Apply/Cancel buttons
