# calls.gd - Phone call data and management
class_name PhoneCalls
extends RefCounted

# All phone call data organized by time
static var phone_calls: Array[Dictionary] = [
	{
		"caller": "Unknown Caller",
		"messages": [
			"Hello? Is anyone there?",
			"I've been trying to reach you...",
			"Something strange is happening in the neighborhood.",
			"You need to be careful tonight.",
			"There's monsters pretending to be kids trick-or-treating out there.",
			"Don't let them in...make sure you get rid of all your candy tonight."
		],
		"trigger_time": "6:00 PM"
	},
	{
		"caller": "Mom",
		"messages": [
			"Honey, are you okay?",
			"I saw the news about your area.",
			"Please call me back when you get this.",
			"I'm worried about you.",
			"I heard that the monsters knock a lot harder than the kids do..."
		],
		"trigger_time": "6:30 PM"
	},
	{
		"caller": "911 Emergency",
		"messages": [
			"This is an automated emergency alert.",
			"Please remain indoors.",
			"Look out for deeper voices from trick-or-treater imposters.",
			"Do not go outside under any circumstances."
		],
		"trigger_time": "7:00 PM"
	},
	{
		"caller": "News Alert",
		"messages": [
			"This is Channel 7 News with an emergency broadcast.",
			"Multiple reports of strange creatures in residential areas.",
			"They appear to be mimicking children asking for candy.",
			"Police advise extreme caution.",
			"If you hear knocking, check carefully before opening doors."
		],
		"trigger_time": "7:30 PM"
	},
	{
		"caller": "Neighbor Janet",
		"messages": [
			"Hey, it's Janet from next door.",
			"I saw something weird outside your house earlier.",
			"It looked like a kid but... something was off.",
			"The way it moved wasn't right.",
			"Just wanted to give you a heads up."
		],
		"trigger_time": "8:00 PM"
	},
	{
		"caller": "Unknown Caller",
		"messages": [
			"You're still there... good.",
			"The situation is getting worse.",
			"They're learning to mimic voices better now.",
			"Some of them sound almost human.",
			"Trust no one tonight."
		],
		"trigger_time": "8:30 PM"
	},
	{
		"caller": "Emergency Services",
		"messages": [
			"All emergency services are currently overwhelmed.",
			"Do not call 911 unless life-threatening emergency.",
			"Stay indoors and barricade entrances.",
			"Help may not be available until morning.",
			"Conserve food and water if possible."
		],
		"trigger_time": "9:00 PM"
	},
	{
		"caller": "Mom",
		"messages": [
			"I'm trying to get to you but the roads are blocked.",
			"There's... things everywhere out here.",
			"Promise me you'll stay inside no matter what.",
			"Even if someone sounds like me at the door.",
			"I love you honey."
		],
		"trigger_time": "9:30 PM"
	},
	{
		"caller": "Radio Broadcast",
		"messages": [
			"This is KQED emergency broadcast.",
			"Military has been deployed to affected areas.",
			"Creatures show heightened aggression after 10 PM.",
			"Absolute shelter-in-place order now in effect.",
			"This message will repeat."
		],
		"trigger_time": "10:00 PM"
	},
	{
		"caller": "Unknown",
		"messages": [
			"We know you're in there.",
			"We can smell the candy.",
			"Just open the door...",
			"We promise we'll be quick.",
			"..."
		],
		"trigger_time": "10:30 PM"
	},
	{
		"caller": "Final Warning",
		"messages": [
			"Last chance to get rid of all your candy.",
			"They can sense it from outside.",
			"The more you have, the more they'll come.",
			"Once midnight hits, they'll get more persistent.",
			"Good luck."
		],
		"trigger_time": "11:30 PM"
	}
]

# Helper function to get all calls (optional, for easy access)
static func get_all_calls() -> Array[Dictionary]:
	return phone_calls

# Time matching function moved from phone.gd
static func should_trigger_call(trigger_time: String, current_time: String) -> bool:
	return current_time == trigger_time

# Helper function to get calls by time range (for future features)
static func get_calls_between_times(start_time: String, end_time: String) -> Array[Dictionary]:
	var filtered_calls: Array[Dictionary] = []
	for call in phone_calls:
		# Simple string comparison - could be enhanced with proper time parsing
		if call.trigger_time >= start_time and call.trigger_time <= end_time:
			filtered_calls.append(call)
	return filtered_calls

# Helper function to get call by caller name (for scripted events)
static func get_call_by_caller(caller_name: String) -> Dictionary:
	for call in phone_calls:
		if call.caller == caller_name:
			return call
	return {}  # Empty dictionary if not found
