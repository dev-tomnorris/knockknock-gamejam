extends Node

signal clock_updated(time_text: String, progress: float)

var start_hour_24: int = 18  # 6 PM in 24-hour format
var real_seconds_duration: float = 600.0  # 10 minutes in real seconds 600 is 10 minutes
var game_hours_to_simulate: float = 6.0  # 6 PM to midnight = 6 hours

var elapsed_real_time: float = 0.0
var is_time_active: bool = false
var last_emitted_minute: int = -1 #track when last emitted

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
		get_tree().change_scene_to_file("res://scenes/WinScreen.tscn")
		
	var current_time = get_current_game_time()
	var current_minute = _get_minute_from_time(current_time)
	if current_minute != last_emitted_minute:
		last_emitted_minute = current_minute
		emit_signal("clock_updated", current_time, get_progress())

func _get_minute_from_time(time_str: String) -> int:
	#get minute from the hh:mm format
	var parts = time_str.split(":")
	if parts.size() >= 2:
		var minute_part = parts[1].split(" ")[0]
		return int(minute_part)
	return -1

func get_current_game_time() -> String:
	if real_seconds_duration <= 0:
		return "6:00 PM"  # Fallback
	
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
	if real_seconds_duration <= 0:
		return 0.0
	return elapsed_real_time / real_seconds_duration
	
func start_timer():
	elapsed_real_time = 0.0
	last_emitted_minute = -1
	is_time_active = true
	
func unpause():
	is_time_active = true
	
func pause():
	is_time_active = false
