extends Node3D

@onready var interaction_area: Area3D = $doorway_door_mp_1/door_mp_1/DoorInteractionArea
@onready var door: MeshInstance3D = $doorway_door_mp_1/door_mp_1
@onready var crack_prompt: Label = get_node("../../DoorUI/DoorPrompts/BoxContainer/CrackDoorPrompt")
@onready var sendaway_prompt: Label = get_node("../../DoorUI/DoorPrompts/BoxContainer/SendAwayPrompt")

var player_in_range: bool = false
var knock_has_occurred: bool = false
var main_scene: Node3D

func _ready():
	if interaction_area:
		interaction_area.body_entered.connect(_on_player_entered_area)
		interaction_area.body_exited.connect(_on_player_exited_area)
		
	main_scene = get_node("../..")
	if main_scene:
		main_scene.knock_occurred.connect(_on_knock_occurred)
		
	_hide_prompts()
	
func _process(_delta):
	if player_in_range and main_scene._active_visitor:
		_show_prompts()
	else:
		_hide_prompts()
		
func _input(_event):
	if player_in_range and knock_has_occurred:
		if Input.is_action_just_pressed("crack_door"):
			crack_door()
		elif Input.is_action_just_pressed("send_away"):
			send_away()
			
func _on_knock_occurred():
	knock_has_occurred = true
	
func crack_door():
	knock_has_occurred = false
	_hide_prompts()
	
	var tween = create_tween()
	tween.tween_property(door, "rotation_degrees:z", -12.7, 0.5)
	if main_scene and main_scene._active_visitor:
		var visitor = main_scene._active_visitor
		
		print("=== CRACK DOOR ===")
		print("Visitor is monster: ", visitor.is_monster)
		print("Current sanity before: ", GlobalEvents.get_sanity())
		
		match visitor.is_monster:
			true:
				GlobalEvents.game_over()
				return
			false:
				GlobalEvents.give_candy(1)
				print("Increasing sanity by 25...")
				GlobalEvents.increase_sanity(25)
				print("Current sanity after: ", GlobalEvents.get_sanity())
				tween.tween_interval(1.4)
				tween.tween_property(door, "rotation_degrees:z", 0.0, 0.1)
				#TODO slam door shut noise
				var player = AudioStreamPlayer.new()
				add_child(player)
				player.stream = preload("res://audio/doorslam.mp3")
				await get_tree().create_timer(1.4).timeout
				player.play()
				
	
	if main_scene:
		main_scene._on_knock_timer_finished(false)
	
func send_away():
	knock_has_occurred = false
	_hide_prompts()
	
	if main_scene and main_scene._active_visitor:
		var visitor = main_scene._active_visitor
		
		match visitor.is_monster:
			true:
				print("Monster sent away test")
			false:
				GlobalEvents.decrease_sanity(25.0)
	
	if main_scene:
		main_scene._on_knock_timer_finished(false)
	
func _show_prompts():
	if crack_prompt:
		crack_prompt.visible = true
	if sendaway_prompt:
		sendaway_prompt.visible = true

func _hide_prompts():
	if crack_prompt:
		crack_prompt.visible = false
	if sendaway_prompt:
		sendaway_prompt.visible = false
		
func _on_player_entered_area(body):
	if body.is_in_group("player"):
		player_in_range = true
	
func _on_player_exited_area(body):
	if body.is_in_group("player"):
		player_in_range = false
