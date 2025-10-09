# GlobalTimeManager.gd - Add this as an Autoload in Project Settings
extends Node

@export var start_hour_24: int = 18  # 6 PM in 24-hour format
@export var real_seconds_duration: float = 600.0  # 10 minutes in real seconds 600
@export var game_hours_to_simulate: float = 6.0  # 6 PM to midnight = 6 hours

var elapsed_real_time: float = 0.0
var last_printed_minute: int = -1
var is_time_active: bool = true

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	print("Global Time Manager initialized")

func _process(delta):
	if not is_time_active:
		return
		
	elapsed_real_time += delta
	
	if elapsed_real_time >= real_seconds_duration:
		elapsed_real_time = real_seconds_duration
		is_time_active = false

func get_current_game_time() -> String:
	var game_time_progress = elapsed_real_time / real_seconds_duration
	var game_seconds_elapsed = game_time_progress * (game_hours_to_simulate * 3600.0)
	
	var base_seconds = float(start_hour_24) * 3600.0
	var current_total_seconds = int(base_seconds + game_seconds_elapsed)
	
	var hh: int = int(float(current_total_seconds) / 3600.0) % 24
	var mm: int = int(float(current_total_seconds % 3600) / 60.0)
	
	var ampm := "AM"
	if hh >= 12:
		ampm = "PM"
		
	var display_hh := hh
	if hh == 0:
		display_hh = 12
	elif hh > 12:
		display_hh = hh - 12
		
	return "%d:%02d %s" % [display_hh, mm, ampm]

func get_progress() -> float:
	return elapsed_real_time / real_seconds_duration
