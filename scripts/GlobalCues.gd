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
	var accumulated_safe = []
	var accumulated_monster = []
	var current_minutes = _time_to_minutes(GlobalTimeManager.get_current_game_time())
	
	# Loop through all periods that have started
	for period in cue_periods:
		var start_minutes = _time_to_minutes(period["time_start"])
		
		if current_minutes >= start_minutes:
			if period.has("safe_cues"):
				accumulated_safe.append_array(period["safe_cues"])
			if period.has("monster_cues"):
				accumulated_monster.append_array(period["monster_cues"])
	
	var final_cues = []
	
	if is_monster:
		# Monsters: 2 safe cues + 1 random monster cue = 3 total
		var max_cues = 3
		var monster_cue_count = 1  # Always just 1 monster cue
		var safe_cue_slots = max_cues - monster_cue_count  # = 2
		
		# Take 2 random safe cues
		if accumulated_safe.size() > 0:
			accumulated_safe.shuffle()
			for i in range(min(safe_cue_slots, accumulated_safe.size())):
				final_cues.append(accumulated_safe[i])
		
		# Add 1 random monster cue
		if accumulated_monster.size() > 0:
			accumulated_monster.shuffle()
			final_cues.append(accumulated_monster[0])  # Just take the first one after shuffle
		
		print("DEBUG: Monster gets 2 safe + 1 monster = ", final_cues.size(), " total")
	else:
		# Normal visitors: Get 3 safe cues
		final_cues = accumulated_safe
		print("DEBUG: Normal visitor gets ", final_cues.size(), " safe cues")
	
	return final_cues
