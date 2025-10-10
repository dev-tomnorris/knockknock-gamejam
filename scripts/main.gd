extends Node3D

@onready var phone_scene: PackedScene = preload("res://scenes/phone.tscn")
@onready var table: Node3D = $Furniture/KitchenTable
@onready var sanity_display = $ResourceUI/SanityDisplay/MarginContainer/SanityBar
@onready var candy_display = $ResourceUI/CandyDisplay/MarginContainer/CandyCount

func _ready():
	var phone_instance = phone_scene.instantiate()
	table.add_child(phone_instance)
	phone_instance.transform.origin = Vector3(0,1,0)
	
	if GlobalEvents:
		GlobalEvents.candy_changed.connect(_on_candy_changed)
		GlobalEvents.sanity_changed.connect(_on_sanity_changed)
		sanity_display.value = GlobalEvents.get_sanity()
		candy_display.text = str(GlobalEvents.get_candy_count())

func _input(_event):
	if Input.is_action_just_pressed("pause"):
		get_tree().change_scene_to_file("res://scenes/Pause.tscn")
		
func _on_sanity_changed(new_sanity):
	sanity_display.value = new_sanity

func _on_candy_changed(new_count):
	candy_display.text = str(GlobalEvents.get_candy_count())
