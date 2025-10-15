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
			"The state over did theirs yesterday and those folks weren't so lucky..",
			"Oh, I just heard something on my homemade police scanner",
			"Apparently they spotted a guy being dragged away by a trick or treater with red eyes."
		],
		"trigger_time": "6:01 PM"
	},
	{
		"caller": "Unknown Caller",
		"skippable": false,
		"messages": [
			"New hour, new signs to watch for.",
			"The creatures can’t always disguise their hunger… sometimes you’ll hear them drooling, like they can’t contain it.",
			"And the way they knock sometimes… it’s not playful anymore. It’s heavy, like they want the whole door to fall in.",
			"Don’t confuse them with kids. A knock that makes the frame shudder is never safe.",
			"Also I noticed you might not have enough candy to get through the night...",
			"Try looking around the house for any you misplaced.",
			"Also for some reason the minigame on the tv gives candy",
			"Who am I to look a gift horse in the mouth and question it"
		],
		"trigger_time": "7:00 PM"
	},
	{
		"caller": "Unknown Caller",
		"skippable": false,
		"messages": [
			"I picked up more patterns on the scanner.",
			"Some of them whisper under the door, soft, like they’re coaxing you to open up.",
			"Others growl — low, wrong, too deep to belong to a child.",
			"If you hear either one, you know what’s waiting isn’t human."
		],
		"trigger_time": "8:00 PM"
	},
	{
		"caller": "Unknown Caller",
		"skippable": false,
		"messages": [
			"The patterns are changing again.",
			"Some people report the street going dead silent before a knock… no wind, no voices, not even leaves moving.",
			"Others describe a smell — rot seeping in through the cracks before the visitor makes a sound.",
			"When the night itself goes quiet or your stomach turns from the stench, you’re not dealing with a child anymore."
		],
		"trigger_time": "9:00 PM"
	},
	{
		"caller": "Unknown Caller",
		"skippable": false,
		"messages": [
			"You still there? Good. It’s almost worse now.",
			"They’re heavier… some drag themselves across the porch. You’ll hear it, a scrape that doesn’t match shoes.",
			"Listen for the creak too — boards straining under weight no child could carry.",
			"Those sounds mean danger is inches away from your door."
		],
		"trigger_time": "10:00 PM"
	},
	{
		"caller": "Unknown Caller",
		"skippable": false,
		"messages": [
			"You’ve made it this far, but the last stretch is the worst.",
			"They’re perfecting their mimicry now… voices that almost sound human, whispers that feel real but don’t belong to anyone.",
			"Some bring something else with them… a sound out of place, like a broken music box playing where no child would carry one.",
			"When you hear that, you’re face to face with the endgame."
		],
		"trigger_time": "11:00 PM"
	}
]

# Helper function to get all calls (optional, for easy access)
static func get_all_calls() -> Array[Dictionary]:
	return phone_calls

# Time matching function moved from phone.gd
static func should_trigger_call(trigger_time: String, current_time: String) -> bool:
	return current_time == trigger_time
