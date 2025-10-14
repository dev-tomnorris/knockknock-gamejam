extends Node3D

# Phone states
enum PhoneState {
	IDLE,
	RINGING,
	ANSWERED
}

enum MessageState {
	TYPING,
	PAUSING,
	DONE
}

# Configuration
@export var shake_intensity: float = 0.02
@export var shake_frequency: float = 25.0
@export var ring_duration: float = 600.0

# Phone state
var current_state: PhoneState = PhoneState.IDLE
var player_in_range: bool = false
var shake_time: float = 0.0
var ring_timer: float = 0.0
var original_position: Vector3
var original_rotation: Vector3

# Multi-message system
var current_caller_name: String = ""
var current_messages: Array = []
var current_message_index: int = 0
var message_state: MessageState = MessageState.TYPING

# Typewriter effect
var displayed_text: String = ""
var target_text: String = ""
var char_index: int = 0
var typewriter_speed: float = 0.03
var typewriter_timer: float = 0.0
var message_pause: float = 3
var message_pause_timer: float = 0.0

# UI References
@onready var interaction_prompt: Label = get_node("../PhoneUI/InteractionPrompt")
@onready var message_display: Panel = get_node("../PhoneUI/MessageDisplay")
@onready var call_text: Label = get_node("../PhoneUI/MessageDisplay/Parentbox/Textbox/CallText")
@onready var hangup_text: Label = get_node("../PhoneUI/MessageDisplay/Parent/Textbox/HangupText")

# 3D Node references
@onready var audio_player: AudioStreamPlayer3D = $AudioStreamPlayer3D
@onready var interaction_area: Area3D = $IneractionArea
@onready var call_indicator: Sprite3D = $CallIndicator

var calls_received: Array[bool] = []
var is_first_call: bool = true
var current_call_skippable: bool = true

func _ready():
	original_position = position
	original_rotation = rotation
	current_state = PhoneState.IDLE
	
	if call_indicator:
		call_indicator.visible = false
	
	# Initialize call tracking
	calls_received.resize(PhoneCalls.get_all_calls().size())
	calls_received.fill(false)
	
	if interaction_area:
		interaction_area.body_entered.connect(_on_player_entered_area)
		interaction_area.body_exited.connect(_on_player_exited_area)
	
	if GlobalTimeManager:
		GlobalTimeManager.clock_updated.connect(_on_time_updated)
	
	# Hide UI initially
	if interaction_prompt:
		interaction_prompt.visible = false
	if message_display:
		message_display.visible = false

func _process(delta):
	if GlobalEvents.is_game_paused:
		return

	match current_state:
		PhoneState.RINGING:
			_handle_ringing(delta)
			# Show prompt only while ringing and player is nearby
			if interaction_prompt:
				interaction_prompt.visible = player_in_range
				if player_in_range:
					interaction_prompt.text = "Press E to answer phone"
		PhoneState.ANSWERED:
			_handle_answered_state()
			_handle_message_display(delta)
			# Hide prompt while the player is reading/listening
			if interaction_prompt:
				interaction_prompt.visible = false
		PhoneState.IDLE:
			# Hide prompt when phone is idle or call has ended
			if interaction_prompt:
				interaction_prompt.visible = false
			if message_display:
				message_display.visible = false


func _handle_message_display(delta):
	match message_state:
		MessageState.TYPING:
			_handle_typing(delta)
		MessageState.PAUSING:
			_handle_pause(delta)
		MessageState.DONE:
			pass

func _handle_typing(delta):
	typewriter_timer += delta
	if typewriter_timer >= typewriter_speed:
		if char_index < target_text.length():
			char_index += 1
			displayed_text = target_text.substr(0, char_index)
			_update_call_text()
			typewriter_timer = 0.0
		else:
			# Finished typing current message
			_on_message_complete()

func _handle_pause(delta):
	message_pause_timer += delta
	if message_pause_timer >= message_pause:
		next_message()

func _on_message_complete():
	displayed_text = target_text
	char_index = target_text.length()
	_update_call_text()
	
	if current_message_index >= current_messages.size() - 1:
		# Last message - end call after brief pause
		message_state = MessageState.DONE
		if hangup_text:
			hangup_text.text = "Call ending..."
		get_tree().create_timer(2.0).timeout.connect(end_call)
	else:
		# More messages to come
		message_state = MessageState.PAUSING
		message_pause_timer = 0.0
		if hangup_text:
			if current_call_skippable:
				hangup_text.text = "Press E to continue"
			else:
				hangup_text.text = ""

func _update_call_text():
	if call_text:
		call_text.text = current_caller_name + "\n\n" + displayed_text
		await get_tree().process_frame
		if message_display:
			var text_size = call_text.size
			message_display.custom_minimum_size = text_size + Vector2(40, 40)

func next_message():
	current_message_index += 1
	print("Advancing to message ", current_message_index, " of ", current_messages.size())
	
	if current_message_index < current_messages.size():
		target_text = current_messages[current_message_index]
		displayed_text = ""
		char_index = 0
		message_state = MessageState.TYPING
		typewriter_timer = 0.0
		message_pause_timer = 0.0
		print("Starting message: ", target_text)
	else:
		print("No more messages, ending call")
		message_state = MessageState.DONE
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
	if current_call_skippable and Input.is_action_just_pressed("interact"):
		if message_state == MessageState.TYPING:
			# Skip to end of current message
			_on_message_complete()
		elif message_state == MessageState.PAUSING:
			# Skip pause and go to next message
			next_message()

func _on_time_updated(time_text: String, _progress: float):
	var all_calls = PhoneCalls.get_all_calls()
	for i in range(all_calls.size()):
		if not calls_received[i] and PhoneCalls.should_trigger_call(all_calls[i].trigger_time, time_text):
			print("Triggering call at ", time_text, " for caller: ", all_calls[i].caller)
			start_phone_call(all_calls[i])
			calls_received[i] = true
			break

func start_phone_call(call_data: Dictionary):
	if current_state != PhoneState.IDLE:
		return
	
	print("Phone call incoming from: ", call_data.caller)
	
	current_state = PhoneState.RINGING
	current_caller_name = call_data.caller
	# duplicate so clearing local state doesn't mutate PhoneCalls.phone_calls
	current_messages = call_data.messages.duplicate(true)

	ring_timer = 0.0
	shake_time = 0.0
	
	if call_indicator:
		call_indicator.visible = true
	current_call_skippable = call_data.get("skippable", true)
	
	if audio_player:
		audio_player.stream = preload("res://audio/ringtone.mp3")
		audio_player.play()
		
	GlobalTimeManager.pause()

func answer_phone():
	if current_state != PhoneState.RINGING:
		return
	
	print("Phone answered!")
	
	if call_indicator:
		call_indicator.visible = false
	current_state = PhoneState.ANSWERED
	position = original_position
	rotation = original_rotation
	
	if audio_player:
		audio_player.stop()
	
	if interaction_prompt:
		interaction_prompt.visible = false
	
	start_message_sequence()

func start_message_sequence():
	# Validate UI references
	if not (message_display and call_text):
		push_warning("Phone: UI refs missing; cannot show call text.")
		return
	
	# Validate message data
	if current_messages.is_empty():
		push_warning("Phone: current_messages is empty; was the source array mutated in a prior run?")
		return

	# Initialize typewriter/message system
	current_message_index = 0
	target_text = current_messages[0]
	displayed_text = ""
	char_index = 0
	message_state = MessageState.TYPING
	typewriter_timer = 0.0

	# Update UI
	call_text.text = current_caller_name + "\n\n"
	message_display.visible = true

	# Setup hangup/continue prompt
	if hangup_text:
		if current_call_skippable:
			hangup_text.text = "Press E to continue"
		else:
			hangup_text.text = ""


func end_call():
	print("Phone call ended")
	
	current_state = PhoneState.IDLE
	position = original_position
	rotation = original_rotation
	
	# Reset message system
	current_caller_name = ""
	current_messages.clear()
	current_message_index = 0
	message_state = MessageState.TYPING
	
	if call_indicator:
		call_indicator.visible = false
	
	if audio_player:
		audio_player.stop()
	
	if interaction_prompt:
		interaction_prompt.visible = false
	if message_display:
		message_display.visible = false
		
	var main = get_tree().get_first_node_in_group("main")
	if not main:
		main = get_node("/root/Node3D")
	if main and main.has_method("on_phone_call_completed"):
		main.on_phone_call_completed()
		
	GlobalTimeManager.unpause()

func _on_player_entered_area(body):
	if body.name.to_lower().contains("player"):
		player_in_range = true
		print("Player in range of phone")

func _on_player_exited_area(body):
	if body.name.to_lower().contains("player"):
		player_in_range = false
		print("Player left phone area")
