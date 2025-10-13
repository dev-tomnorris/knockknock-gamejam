# calls.gd - Phone call data and management
class_name PhoneCalls
extends RefCounted

# All phone call data organized by time
static var phone_calls: Array[Dictionary] = [
	{
		"caller": "Unknown Caller",
		"skippable": false,
		"messages": [
			"Listen carefully… you don’t have long.",
			"The only way to survive until midnight is to keep the monsters out…",
			"or give away all your candy before they get to you.",
			"They’re pretending to be children, trick-or-treaters, but don’t be fooled — if they get inside, it’s over.",
			"I’ll try to call back if I uncover more cues that can help you spot them.",
			"Watch your sanity — refusing to share candy will eat away at it, but giving candy can steady your mind.",
			"The peephole can help, but beware: the longer you look, the more it drains you.",
			"Remember this… the monsters are always bald.",
			"Use the cues I give you when you’re not sure. Survive… or lose yourself before the night is done.",
			"Trick or Treating is allowed in your town tonight from 6 to Midnight...",
			"The state over did theirs yesterday and those folks weren't so lucky.."
		],
		"trigger_time": "5:05 PM"
	},
	{
		"caller": "Unkown Caller",
		"skippable": true,
		"messages": [
			"Hey I got some info off a police scanner",
			"Apparently they spotted a guy being dragged away by a trick or treater with red eyes.",
			"Watch yourself, and stay safe."
		],
		"trigger_time": "5:55 PM"
	},
	{
		"caller": "Mom",
		"skippable": true,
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
		"skippable": true,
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
		"skippable": true,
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
		"skippable": true,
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
		"skippable": true,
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
		"skippable": true,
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
		"skippable": true,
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
		"skippable": true,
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
		"skippable": true,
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
		"skippable": true,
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
