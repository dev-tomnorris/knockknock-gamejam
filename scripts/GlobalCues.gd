extends Node

var light_knock = load("res://audio/knock1.ogg")
var heavy_knock = load("res://audio/heavierknock.mp3")


# Multiple cues per time period - monsters get ALL, normal visitors get SOME
var cue_periods: Array[Dictionary] = [
	{
		"time_start": "6:00 PM",
		"time_end": "6:30 PM",
		"safe_cues": [  # Normal visitors get these
			{
				"type": "text",
				"cueName": "Footsteps",
				"messages": ["Their footsteps were fast"]
			},
			{
				"type": "text",
				"cueName": "Candy Bag",
				"messages": ["You hear Candy rustle in their bag"]
			},
			{
				"type": "text",
				"cueName": "Laughter",
				"messages": ["You hear laughter from outside"]
			},
		],
		"monster_cues": [  # ONLY monsters get these
			{
				"type": "text",
				"cueName": "Red Eyes",
				"messages": ["Eyes glow red in the darkness"]
			}
		]
	},
	{
		"time_start": "6:31 PM",
		"time_end": "7:00 PM",
		"safe_cues": [  # Normal visitors get these
			{
				"type": "text",
				"cueName": "Costume",
				"messages": ["Wearing a spooky Halloween costume"]
			},
			{
				"type": "text",
				"cueName": "Candy Bag",
				"messages": ["Carrying a pillow case"]
			}
		],
		"monster_cues": [  # ONLY monsters get these
			{
				"type": "text",
				"cueName": "Drooling",
				"messages": ["They're...drooling"]
			},
			{
				"type": "audio",
				"cueName": "Heavy Knock",
				"sound": heavy_knock #TODO replace
			}
		]
	}
]

var current_period_index: int = -1

#func _ready():
	#print("GlobalCues: Connecting to clock_updated signal")
	#
	#cue_periods.sort_custom(_sort_by_time)
	#
	#if GlobalTimeManager:
		#GlobalTimeManager.clock_updated.connect(_on_time_updated)
		#print("GlobalCues: Connected! Forcing initial update...")
		#_on_time_updated()  # Force it to run immediately
	#else:
		#print("GlobalCues: ERROR - GlobalTimeManager not found!")
	#cue_periods.sort_custom(_sort_by_time)
	
	#** we were calling sort_custom twice and unconditionally connecting to the signal.
	#** If this Autoload ever reloads, we can end up with duplicate callbacks.
#Ryan - New Ready Function - 
func _ready():
	print("GlobalCues: Connecting to clock_updated signal")
	cue_periods.sort_custom(_sort_by_time)  # sort once

	if GlobalTimeManager:
		# Avoid duplicate connections across reloads
		if not GlobalTimeManager.clock_updated.is_connected(_on_time_updated):
			GlobalTimeManager.clock_updated.connect(_on_time_updated)
		print("GlobalCues: Connected! Forcing initial update...")
		_on_time_updated()  # run once to set current_period_index
	else:
		print("GlobalCues: ERROR - GlobalTimeManager not found!")
		
func reset() -> void:
	current_period_index = -1
	# Force recompute on next tick if time manager is running
	if GlobalTimeManager and GlobalTimeManager.is_time_active:
		_on_time_updated()

#-------------End Ryan Change
func _sort_by_time(a: Dictionary, b: Dictionary) -> bool:
	return _time_to_minutes(a["time_start"]) < _time_to_minutes(b["time_start"])

func _time_to_minutes(time_str: String) -> int:
	var parts = time_str.split(":")
	var hour = int(parts[0])
	var minute_part = parts[1].split(" ")[0]
	var minute = int(minute_part)
	var am_pm = parts[1].split(" ")[1]
	
	if am_pm == "PM" and hour != 12:
		hour += 12
	elif am_pm == "AM" and hour == 12:
		hour = 0
	
	return (hour * 60 + minute) - (18 * 60)

func _on_time_updated(_time_text: String = "", _progress: float = 0.0) -> void:
	var current_time = GlobalTimeManager.get_current_game_time()
	var current_minutes = _time_to_minutes(current_time)
	
	print("DEBUG TIME: Current game time: ", current_time, " = ", current_minutes, " minutes")
	
	for i in range(cue_periods.size() - 1, -1, -1):
		var start_minutes = _time_to_minutes(cue_periods[i]["time_start"])
		print("DEBUG TIME: Checking period ", i, " starts at ", start_minutes, " minutes")
		if current_minutes >= start_minutes:
			current_period_index = i
			print("DEBUG TIME: Set current_period_index to ", i)
			return
	
	current_period_index = -1
	print("DEBUG TIME: No period active yet")

func get_current_period() -> Dictionary:
	if current_period_index >= 0 and current_period_index < cue_periods.size():
		return cue_periods[current_period_index]
	return {}

func get_visitor_cues(is_monster: bool) -> Array:
	# Get ALL cues from ALL periods that have started
	var accumulated_cues = []
	var current_minutes = _time_to_minutes(GlobalTimeManager.get_current_game_time())
	
	# Loop through all periods that have started
	for period in cue_periods:
		var start_minutes = _time_to_minutes(period["time_start"])
		
		if current_minutes >= start_minutes:
			# This period has started, add its cues
			if is_monster:
				# Monsters accumulate ALL cues (safe + monster)
				if period.has("safe_cues"):
					accumulated_cues.append_array(period["safe_cues"])
				if period.has("monster_cues"):
					accumulated_cues.append_array(period["monster_cues"])
			else:
				# Normal visitors only accumulate safe cues
				if period.has("safe_cues"):
					accumulated_cues.append_array(period["safe_cues"])
	
	print("DEBUG: Accumulated ", accumulated_cues.size(), " cues from ", current_period_index + 1, " periods")
	return accumulated_cues
