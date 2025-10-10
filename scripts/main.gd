extends Node3D

@onready var phone_scene: PackedScene = preload("res://scenes/phone.tscn")
@onready var table: Node3D = $Furniture/KitchenTable

func _ready():
	var phone_instance = phone_scene.instantiate()
	table.add_child(phone_instance)
	phone_instance.transform.origin = Vector3(0,1,0)
	GlobalTimeManager.start_timer()
