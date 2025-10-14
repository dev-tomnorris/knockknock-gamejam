extends Node3D

@export var minigame_scene: PackedScene = preload("res://scenes/FlappyGame.tscn")
@export var prompt_text := "Candy MiniGame"
var minigame_instance: CanvasLayer = null

func interact(_interactor: Node) -> void:
	if minigame_instance:
		close_minigame()
	else:
		open_minigame()

func open_minigame():
	if minigame_instance:
		return
	
	print("Opening TV minigame...")
	minigame_instance = minigame_scene.instantiate()
	get_tree().root.add_child(minigame_instance)
	
	# Pause game and show cursor
	GlobalEvents.is_game_paused = true
	GlobalTimeManager.pause()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	# Connect close signal
	if minigame_instance.has_signal("game_closed"):
		minigame_instance.game_closed.connect(close_minigame)

func close_minigame():
	if not minigame_instance:
		return
	
	print("Closing TV minigame...")
	minigame_instance.queue_free()
	minigame_instance = null
	
	# Unpause game
	GlobalEvents.is_game_paused = false
	GlobalTimeManager.unpause()
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func get_interact_prompt() -> String:
	return "Play TV Game"
