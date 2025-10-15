extends Node3D

@export var door_mesh: NodePath
@export var open_angle: float = -90.0  # Degrees to rotate when open
@export var animation_time: float = 0.5

var is_open: bool = false
var door: Node3D

func _ready():
	if door_mesh:
		door = get_node(door_mesh)

func interact(_interactor: Node) -> void:
	if is_open:
		close_door()
	else:
		open_door()

func open_door():
	if not door:
		return
	
	is_open = true
	var tween = create_tween()
	tween.tween_property(door, "rotation_degrees:z", open_angle, animation_time)

func close_door():
	if not door:
		return
	
	is_open = false
	var tween = create_tween()
	tween.tween_property(door, "rotation_degrees:z", 0.0, animation_time)

func get_interact_prompt() -> String:
	if is_open:
		return "Close"
	else:
		return "Open"
