extends Node3D

@export var prompt_text := "Candy Corn [E]"
@export var collider: CollisionObject3D
@export var pickup_sfx: AudioStream = null

func get_interact_prompt() -> String:
	return prompt_text

func is_interaction_available() -> bool:
	return true

func interact(_interactor: Node) -> void:
	if Engine.has_singleton("GlobalEvents") and GlobalEvents.has_method("give_candy"):
		GlobalEvents.give_candy(-1)
	if pickup_sfx:
		var p := AudioStreamPlayer3D.new()
		p.stream = pickup_sfx
		p.global_transform = global_transform
		get_tree().current_scene.add_child(p)
		p.finished.connect(func(): p.queue_free())
		p.play()
	if collider:
		collider.collision_layer = 0
		collider.collision_mask  = 0
	visible = false
	queue_free()
