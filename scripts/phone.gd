extends Node3D

# Phone states
enum PhoneState {
	IDLE,
	RINGING,
	ANSWERED,
	CALL_ENDED
}

# Signals
signal phone_answered()
signal phone_call_ended()
signal phone_started_ringing()

# Configuration
@export var interaction_distance: float = 3.0
@export var shake_intensity: float = 0.02
@export var shake_frequency: float = 25.0
@export var ring_duration: float = 15.0

# Phone state
var current_state: PhoneState = PhoneState.IDLE
var player_in_range: bool = false
var shake_time: float = 0.0
var ring_timer: float = 0.0
var original_position: Vector3
var original_rotation: Vector3

# Multi-message system
var current_caller_name: String = ""
var current_messages: Array = []  # Changed from Array[String] to Array
var current_message_index: int = 0
var displayed_text: String = ""
var target_text: String = ""
var char_index: int = 0
var typewriter_speed: float = 0.03
var typewriter_timer: float = 0.0
var message_pause: float = 1.5  # Pause between messages
var message_pause_timer: float = 0.0
var is_typing: bool = false
var is_pausing: bool = false

# UI References
@onready var interaction_prompt: Label = get_node("../PhoneUI/InteractionPrompt")
@onready var message_display: Panel = get_node("../PhoneUI/MessageDisplay")
@onready var call_text: Label = get_node("../PhoneUI/MessageDisplay/CallText")
@onready var hangup_text: Label = get_node("../PhoneUI/MessageDisplay/HangupText")

# 3D Node references
@onready var audio_player: AudioStreamPlayer3D = $AudioStreamPlayer3D
@onready var interaction_area: Area3D = $InteractionArea
var player: Node3D = null

var calls_received: Array[bool] = []

func _ready():
	original_position = position
	original_rotation = rotation
	current_state = PhoneState.IDLE
	
	print("Phone initialized")
	
	# Initialize call tracking based on external calls data
	calls_received.resize(PhoneCalls.get_all_calls().size())
	calls_received.fill(false)
	
	if interaction_area:
		interaction_area.body_entered.connect(_on_player_entered_area)
		interaction_area.body_exited.connect(_on_player_exited_area)
	
	if GlobalTimeManager:
		GlobalTimeManager.clock_updated.connect(_on_time_updated)
	
	call_deferred("find_player")
	
	# Hide UI initially
	if interaction_prompt:
		interaction_prompt.visible = false
	if message_display:
		message_display.visible = false

func find_player():
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0]
		print("Player found: ", player.name)

func _process(delta):
	match current_state:
		PhoneState.RINGING:
			_handle_ringing(delta)
			if interaction_prompt:
				interaction_prompt.visible = player_in_range
		PhoneState.ANSWERED:
			_handle_answered_state()
			_handle_message_display(delta)
		PhoneState.IDLE, PhoneState.CALL_ENDED:
			if interaction_prompt:
				interaction_prompt.visible = false
			if message_display:
				message_display.visible = false

func _handle_message_display(delta):
	if is_pausing:
		message_pause_timer += delta
		if message_pause_timer >= message_pause:
			is_pausing = false
			next_message()
	elif is_typing:
		typewriter_timer += delta
		if typewriter_timer >= typewriter_speed:
			if char_index < target_text.length():
				char_index += 1
				displayed_text = target_text.substr(0, char_index)
				if call_text:
					call_text.text = "📞 " + current_caller_name + "\n\n" + displayed_text
				typewriter_timer = 0.0
			else:
				# Finished typing current message
				is_typing = false
				if current_message_index < current_messages.size() - 1:
					# More messages to come
					is_pausing = true
					message_pause_timer = 0.0
					if hangup_text:
						hangup_text.text = "Press E to continue"
				else:
					# Last message - call will end automatically
					if hangup_text:
						hangup_text.text = "Call ending..."
					# Auto-end call after a brief pause
					get_tree().create_timer(2.0).timeout.connect(end_call)

func next_message():
	current_message_index += 1
	print("Advancing to message ", current_message_index, " of ", current_messages.size())
	
	if current_message_index < current_messages.size():
		target_text = current_messages[current_message_index]
		displayed_text = ""
		char_index = 0
		is_typing = true
		is_pausing = false  # Make sure we're not stuck in pause state
		typewriter_timer = 0.0
		message_pause_timer = 0.0  # Reset pause timer
		print("Starting message: ", target_text)
	else:
		# No more messages - call ends automatically
		print("No more messages, ending call")
		if hangup_text:
			hangup_text.text = "Call ending..."
		get_tree().create_timer(2.0).timeout.connect(end_call)

func _handle_ringing(delta):
	ring_timer += delta
	shake_time += delta
	
	var shake_x = sin(shake_time * shake_frequency) * shake_intensity
	var shake_z = cos(shake_time * shake_frequency * 1.3) * shake_intensity * 0.5
	var shake_rot = sin(shake_time * shake_frequency * 2.0) * shake_intensity * 2.0
	
	position = original_position + Vector3(shake_x, 0, shake_z)
	rotation = original_rotation + Vector3(0, shake_rot, 0)
	
	if ring_timer >= ring_duration:
		print("Phone call timed out")
		end_call()
	
	if player_in_range and Input.is_action_just_pressed("interact"):
		answer_phone()

func _handle_answered_state():
	if Input.is_action_just_pressed("interact"):
		if is_typing:
			# Skip current message typing
			skip_current_message()
		elif is_pausing:
			# Skip pause and go to next message
			is_pausing = false
			next_message()
		# No hanging up - removed that option

func skip_current_message():
	if is_typing:
		print("Skipping message typing for message ", current_message_index)
		is_typing = false
		char_index = target_text.length()
		displayed_text = target_text
		if call_text:
			call_text.text = "📞 " + current_caller_name + "\n\n" + displayed_text
		
		# Check if this was the last message
		if current_message_index >= current_messages.size() - 1:
			# Last message completed
			if hangup_text:
				hangup_text.text = "Call ending..."
			get_tree().create_timer(2.0).timeout.connect(end_call)
		else:
			# More messages to come, start pause
			is_pausing = true
			message_pause_timer = 0.0
			if hangup_text:
				hangup_text.text = "Press E to continue"

func _on_time_updated(time_text: String, progress: float):
	var all_calls = PhoneCalls.get_all_calls()
	for i in range(all_calls.size()):
		if not calls_received[i] and PhoneCalls.should_trigger_call(all_calls[i].trigger_time, time_text):
			print("Triggering call at ", time_text, " for caller: ", all_calls[i].caller)
			start_phone_call(all_calls[i])
			calls_received[i] = true
			break

func should_trigger_call(trigger_time: String, current_time: String) -> bool:
	return current_time == trigger_time

func start_phone_call(call_data: Dictionary):
	if current_state != PhoneState.IDLE:
		return
	
	print("Phone call incoming from: ", call_data.caller)
	
	current_state = PhoneState.RINGING
	current_caller_name = call_data.caller
	current_messages = call_data.messages
	ring_timer = 0.0
	shake_time = 0.0
	
	if audio_player:
		audio_player.stream = preload("res://audio/iphone_opening_erica.mp3")
		audio_player.play()
	
	emit_signal("phone_started_ringing")

func answer_phone():
	if current_state != PhoneState.RINGING:
		return
	
	print("Phone answered!")
	
	current_state = PhoneState.ANSWERED
	position = original_position
	rotation = original_rotation
	
	if audio_player:
		audio_player.stop()
	
	if interaction_prompt:
		interaction_prompt.visible = false
	
	start_message_sequence()
	emit_signal("phone_answered")

func start_message_sequence():
	if message_display and call_text and current_messages.size() > 0:
		current_message_index = 0
		target_text = current_messages[0]
		displayed_text = ""
		char_index = 0
		is_typing = true
		is_pausing = false
		typewriter_timer = 0.0
		
		call_text.text = "📞 " + current_caller_name + "\n\n"
		message_display.visible = true
		
		if hangup_text:
			hangup_text.text = "Press E to skip"

func end_call():
	print("Phone call ended")
	
	current_state = PhoneState.IDLE
	position = original_position
	rotation = original_rotation
	
	# Reset message system
	current_caller_name = ""
	current_messages.clear()
	current_message_index = 0
	is_typing = false
	is_pausing = false
	
	if audio_player:
		audio_player.stop()
	
	if interaction_prompt:
		interaction_prompt.visible = false
	if message_display:
		message_display.visible = false
	
	emit_signal("phone_call_ended")

func _on_player_entered_area(body):
	if body.is_in_group("player") or body.name.to_lower().contains("player"):
		player_in_range = true
		print("Player in range of phone")

func _on_player_exited_area(body):
	if body.is_in_group("player") or body.name.to_lower().contains("player"):
		player_in_range = false
		print("Player left phone area")

func is_ringing() -> bool:
	return current_state == PhoneState.RINGING

func is_call_active() -> bool:
	return current_state == PhoneState.ANSWERED

func get_current_caller() -> String:
	return current_caller_name
