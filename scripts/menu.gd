extends Control

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/MainScene.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()

#TODO Options menu
#Master Volume
#Fullscreen/windowed
#Brightness/gamma
#Mouse sensitivity
#Apply/Cancel buttons
