extends Node

var light_knock = load("res://audio/knock1.ogg")
var heavy_knock = load("res://audio/heavierknock.mp3")


# Multiple cues per time period - monsters get ALL, normal visitors get SOME
var cue_periods: Array[Dictionary] = [
	{
		"time_start": "6:00 PM",
		"time_end": "7:00 PM",
		"cues": [
			{
				"type": "text",
				"cueName": "Red Eyes",
				"messages": ["The visitor's eyes glow red in the darkness"]
			},
			{
				"type": "text",
				"cueName": "Sharp Teeth",
				"messages": ["You notice sharp, pointed teeth when they smile"]
			},
			{
				"type": "audio",
				"cueName": "Growling",
				"sound": heavy_knock
			}
		]
	},
	{
		"time_start": "7:00 PM",
		"time_end": "8:00 PM",
		"cues": [
			{
				"type": "text",
				"cueName": "Glowing Skin",
				"messages": ["Their skin has an unnatural glow"]
			},
			{
				"type": "text",
				"cueName": "No Shadow",
				"messages": ["They cast no shadow on the ground"]
			},
			{
				"type": "audio",
				"cueName": "Whispers",
				"sound": heavy_knock
			}
		]
	}
]

var current_period_index: int = -1

func _ready():
	print("GlobalCues: Connecting to clock_updated signal")
	if GlobalTimeManager:
		GlobalTimeManager.clock_updated.connect(_on_time_updated)
		print("GlobalCues: Connected! Forcing initial update...")
		_on_time_updated()  # Force it to run immediately
	else:
		print("GlobalCues: ERROR - GlobalTimeManager not found!")
	cue_periods.sort_custom(_sort_by_time)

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

func _on_time_updated() -> void:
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
	# Returns array of cue dictionaries for this visitor
	var period = get_current_period()
	print("DEBUG: Getting cues | current_period_index: ", current_period_index)
	print("DEBUG: Period data: ", period)
	if period.is_empty() or not period.has("cues"):
		print("DEBUG: Period is empty or has no cues!")
		return []
	
	var all_cues = period["cues"]
	print("DEBUG: All cues in period: ", all_cues.size())
	
	if is_monster:
		# Monsters get ALL cues
		print("DEBUG: Monster gets ALL ", all_cues.size(), " cues")
		return all_cues.duplicate()
	else:
		# Normal visitors get SOME cues (not all)
		if all_cues.size() <= 1:
			print("DEBUG: Not enough cues for normal visitor")
			return []
		
		# Give 1 to (all_cues.size() - 1) random cues
		var num_cues = randi_range(1, all_cues.size() - 1)
		print("DEBUG: Normal visitor gets ", num_cues, " cues")
		var shuffled = all_cues.duplicate()
		shuffled.shuffle()
		return shuffled.slice(0, num_cues)
