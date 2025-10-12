extends Node

var audio_stream = load("res://audio/knock1.ogg")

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
				"sound": audio_stream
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
				"sound": audio_stream
			}
		]
	}
]

var current_period_index: int = -1

func _ready():
	GlobalTimeManager.clock_updated.connect(_on_time_updated)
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
	
	for i in range(cue_periods.size() - 1, -1, -1):
		var start_minutes = _time_to_minutes(cue_periods[i]["time_start"])
		if current_minutes >= start_minutes:
			current_period_index = i
			return
	
	current_period_index = -1

func get_current_period() -> Dictionary:
	if current_period_index >= 0 and current_period_index < cue_periods.size():
		return cue_periods[current_period_index]
	return {}

func get_visitor_cues(is_monster: bool) -> Array:
	# Returns array of cue dictionaries for this visitor
	var period = get_current_period()
	if period.is_empty() or not period.has("cues"):
		return []
	
	var all_cues = period["cues"]
	
	if is_monster:
		# Monsters get ALL cues
		return all_cues.duplicate()
	else:
		# Normal visitors get SOME cues (not all)
		if all_cues.size() <= 1:
			return []
		
		# Give 1 to (all_cues.size() - 1) random cues
		var num_cues = randi_range(1, all_cues.size() - 1)
		var shuffled = all_cues.duplicate()
		shuffled.shuffle()
		return shuffled.slice(0, num_cues)
