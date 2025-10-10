extends Node3D

signal knock_occurred()
@onready var phone_scene: PackedScene = preload("res://scenes/phone.tscn")
@onready var table: Node3D = $Furniture/KitchenTable
@onready var sanity_display = $ResourceUI/SanityDisplay/MarginContainer/SanityBar
@onready var candy_display = $ResourceUI/CandyDisplay/MarginContainer/CandyCount
@onready var knock_timer = $KnockTimer
@onready var knock_label = $KnockUI/KnockLabel
@onready var audio_player = AudioStreamPlayer.new()
var knock_triggered: bool = false

func _ready():
	#audio setup
	add_child(audio_player)
	var audio_stream = load("res://audio/knock1.ogg")
	audio_player.stream = audio_stream
	#phone setup
	var phone_instance = phone_scene.instantiate()
	table.add_child(phone_instance)
	phone_instance.transform.origin = Vector3(0,1,0)
	#UI setup
	if GlobalEvents:
		GlobalEvents.candy_changed.connect(_on_candy_changed)
		GlobalEvents.sanity_changed.connect(_on_sanity_changed)
		sanity_display.value = GlobalEvents.get_sanity()
		candy_display.text = str(GlobalEvents.get_candy_count())
	#Knock setup
	knock_label.visible = false
	knock_timer.wait_time = 20.0
	knock_timer.timeout.connect(_on_knock_timer_finished)
	knock_timer.start()
	
func _process(_delta):
	if knock_timer.time_left <= 10.0 and not knock_triggered:
		trigger_knock()
		
func trigger_knock():
	knock_triggered = true
	knock_label.visible = true
	audio_player.play()
	emit_signal("knock_occurred")
	
func _physics_process(_delta):
	if knock_label.visible:
		knock_label.rotation = randf_range(-0.05, 0.05)
	
func _on_knock_timer_finished():
	knock_label.visible = false
	knock_triggered = false
	knock_timer.start() 
	
func _input(_event):
	if Input.is_action_just_pressed("pause"):
		get_tree().change_scene_to_file("res://scenes/Pause.tscn")
		
func _on_sanity_changed(new_sanity):
	sanity_display.value = new_sanity

func _on_candy_changed(new_count):
	candy_display.text = str(new_count)
