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

#-------Ryans Additions----------------------------
# scenes for random spawn (or set one)
@export var doll_scenes: Array[PackedScene] = [
	preload("res://Visitors/Visitor Scenes/doll_1_godot.tscn"),
	preload("res://Visitors/Visitor Scenes/doll_2_godot.tscn")
]

@export var spawn_target: Node3D
@export var door_target: Node3D
@export var exit_target: Node3D
@onready var visitors_root: Node = $Visitors

# Adjustable YAW for visitor rotation (editable in inspector)
@export var spawn_yaw_degrees: float = 0.0
@export var door_yaw_degrees: float = 90.0
@export var leave_yaw_degrees: float = 180.0

var _active_visitor: Node = null
#------------------------------------------------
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
	
#Ryan - Changed delta to spawn visitor instead of playing knock.
func _process(_delta):
	if knock_timer.time_left <= 10.0 and not knock_triggered:
		_spawn_visitor_and_begin()

func _spawn_visitor_and_begin() -> void:
	knock_triggered = true   # prevents re-spawning on subsequent frames

	if doll_scenes.is_empty():
		push_error("No doll scenes assigned in Main.gd")
		return

	var scene: PackedScene = doll_scenes[randi() % doll_scenes.size()]
	var v = scene.instantiate()
	if visitors_root:
		visitors_root.add_child(v)
	else:
		add_child(v)

	# configure visitors path + facing
	v.configure(spawn_target, door_target, exit_target, spawn_yaw_degrees, door_yaw_degrees, leave_yaw_degrees)

	# listen for the "arrived at door" signal → call trigger_knock()
	v.reached_door.connect(_on_visitor_reached_door)
	_active_visitor = v

func _on_visitor_reached_door(_npc) -> void:
	trigger_knock()  # function plays SFX + shows label

#End Ryan Additions-----------------------
func trigger_knock():
	knock_triggered = true
	knock_label.visible = true
	audio_player.play()
	emit_signal("knock_occurred")

func _physics_process(_delta):
	if knock_label.visible:
		knock_label.rotation = randf_range(-0.05, 0.05)
		#Ryan - Changed _on_knock_timer_finished() to tell visitor to leave.
func _on_knock_timer_finished():
	knock_label.visible = false
	knock_triggered = false
	knock_timer.start()

	# tell the current visitor to leave
	if _active_visitor and _active_visitor.is_inside_tree():
		_active_visitor.leave_now()
		_active_visitor = null
	#-------------------------------------------
func _input(_event):
	if Input.is_action_just_pressed("pause"):
		get_tree().change_scene_to_file("res://scenes/Pause.tscn")
		
func _on_sanity_changed(new_sanity):
	sanity_display.value = new_sanity

func _on_candy_changed(new_count):
	candy_display.text = str(new_count)
