extends Node3D

signal knock_occurred()
@onready var phone_scene: PackedScene = preload("res://scenes/phone.tscn")
@onready var table: Node3D = $Furniture/KitchenTable
@onready var sanity_display = $ResourceUI/SanityDisplay/MarginContainer/SanityBar
@onready var candy_display = $ResourceUI/CandyDisplay/MarginContainer/CandyCount
@onready var knock_timer = $KnockTimer
@onready var knock_label = $KnockUI/KnockLabel
@onready var pause_menu = $PauseMenu
@onready var audio_player = AudioStreamPlayer.new()
@onready var option_menu_scene: PackedScene = preload("res://scenes/OptionMenu.tscn")
@onready var front_door = $Doors/FrontDoor
var options_menu: CanvasLayer
var knock_triggered: bool = false
var is_paused: bool = false

#for debugging
@onready var knock_timer_display = $KnockUI/TimerDisplay
@onready var game_timer_display = $ResourceUI/GameTimer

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
	#options menu instance
	options_menu = option_menu_scene.instantiate()
	add_child(options_menu)
	#pause menu invis
	pause_menu.visible = false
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
	#applying settings from options
	GlobalEvents.apply_brightness_to_lights($Lighting, GlobalEvents.brightness)
	AudioServer.set_bus_volume_db(0, GlobalEvents.master_volume)
	if GlobalEvents.is_fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
#Ryan - Changed delta to spawn visitor instead of playing knock.
func _process(_delta):
	if knock_timer.time_left <= 10.0 and not knock_triggered:
		_spawn_visitor_and_begin()
	#for debugging
	if game_timer_display:
		game_timer_display.text = "Game Time: " + GlobalTimeManager.get_current_game_time()
	if knock_timer_display:
		var knock_time_left = knock_timer.time_left
		knock_timer_display.text = "Knock Timer: %.1f s" % knock_time_left

func _spawn_visitor_and_begin() -> void:
	knock_triggered = true   # prevents re-spawning on subsequent frames

	if doll_scenes.is_empty():
		push_error("No doll scenes assigned in Main.gd")
		return
	
	var index = randi() % doll_scenes.size()
	var scene: PackedScene = doll_scenes[index]
	var v = scene.instantiate()
	
	v.is_monster = (index == 1)
	v.assigned_cues = GlobalCues.get_visitor_cues(v.is_monster) #array of cue dicts
	print("Visitor spawned during cue: ", v.assigned_cues, " | Is monster: ", v.is_monster)
	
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
	if _active_visitor and _active_visitor.assigned_cues:
		print("Applying ", _active_visitor.assigned_cues.size(), " cues")
		for cue in _active_visitor.assigned_cues:
			apply_cue(cue)
	else:
		print("No cues to apply or no active visitor")

#CUE FUNCTIONS NEEDED
func apply_cue(cue: Dictionary) -> void:
	match cue["type"]:
		"text":
			display_text_cue(cue)
		"audio":
			play_audio_cue(cue)

func display_text_cue(cue: Dictionary) -> void:
	# TODO: Display on a label somewhere
	print("[TEXT CUE: ", cue["cueName"], "]")
	for msg in cue["messages"]:
		print("  ", msg)

func play_audio_cue(cue: Dictionary) -> void:
	var player = AudioStreamPlayer.new()
	add_child(player)
	player.stream = cue["sound"]
	player.play()
	player.finished.connect(func(): player.queue_free())
	print("[AUDIO CUE: ", cue["cueName"], "] Playing sound")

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
		if not _active_visitor.is_monster:
			GlobalEvents.decrease_sanity(25.0)
		_active_visitor.leave_now()
		_active_visitor = null
	#-------------------------------------------
func _input(_event):
	if Input.is_action_just_pressed("pause"):
		toggle_pause()

func toggle_pause():
	is_paused = !is_paused
	GlobalEvents.is_game_paused = is_paused
	pause_menu.visible = is_paused
	
	if is_paused:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		$Player.set_physics_process(false)
		$Player.set_process_input(false)
		GlobalTimeManager.pause()
		knock_timer.paused = true
	else:
		# Only re-enable player if NOT in peephole
		var peephole = $Peephole
		if not peephole.is_viewing_peephole:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			$Player.set_physics_process(true)
			$Player.set_process_input(true)
		else:
			# Still in peephole, keep mouse visible
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		
		GlobalTimeManager.unpause()
		knock_timer.paused = false
		
func _on_sanity_changed(new_sanity):
	sanity_display.value = new_sanity

func _on_candy_changed(new_count):
	candy_display.text = str(new_count)

func _on_resume_pressed():
	toggle_pause()
	
func _on_quit_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/StartMenu.tscn")
	
func _on_options_pressed():
	pause_menu.visible = false
	options_menu.pause_menu = pause_menu
	options_menu.open_menu()
