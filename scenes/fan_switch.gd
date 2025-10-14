extends Node3D

@export var fan: NodePath
@export var prompt_text := "fan switch"
@onready var _fan: Node = get_node(fan)

func interact(_interactor: Node) -> void:
	if _fan and _fan.has_method("toggle"):
		_fan.toggle()
func get_interact_prompt() -> String:
	return "Fan Switch"
