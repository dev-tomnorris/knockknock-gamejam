extends Node3D

@onready var phone_scene: PackedScene = preload("res://scenes/phone.tscn")
@onready var table: Node3D = $Furniture/KitchenTable

func _ready():
	var phone_instance = phone_scene.instantiate()
	table.add_child(phone_instance)
	phone_instance.transform.origin = Vector3(0,1,0)

func _input(_event):
	if Input.is_action_just_pressed("pause"):
		get_tree().change_scene_to_file("res://scenes/Pause.tscn")
