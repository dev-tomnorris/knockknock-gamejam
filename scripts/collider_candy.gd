extends StaticBody3D

@export var target: NodePath = ^".."

func get_interact_prompt() -> String:
	var t := get_node_or_null(target)
	return t.get_interact_prompt() if t and t.has_method("get_interact_prompt") else ""

func is_interaction_available() -> bool:
	var t := get_node_or_null(target)
	return t.is_interaction_available() if t and t.has_method("is_interaction_available") else false

func interact(interactor: Node) -> void:
	var t := get_node_or_null(target)
	if t and t.has_method("interact"):
		t.interact(interactor)
