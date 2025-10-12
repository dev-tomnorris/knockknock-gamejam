extends Node

var cue_time
var audio_stream = load("res://audio/knock1.ogg")

var cues: Array[Dictionary] = [
	{
		"type": "text",
		"cueName": "Unknown Caller",
		"messages": [
			"Hello? Is anyone there?",
			"I've been trying to reach you...",
			"Something strange is happening in the neighborhood.",
			"You need to be careful tonight.",
			"There's monsters pretending to be kids trick-or-treating out there.",
			"Don't let them in...make sure you get rid of all your candy tonight."
		],
		"time_applied": "6:05 PM"
	},
	{
		"type": "audio",
		"cueName": "Unknown Caller",
		"sound": [audio_stream],
		"time_applied": "6:05 PM"
	},
]

func _ready():
	GlobalTimeManager.clock_updated.connect(_on_time_updated)
	
func _process(_delta: float) -> void:
	_on_time_updated()

func _on_time_updated() -> void:
	var current_minutes = GlobalTimeManager.get_current_game_time()
	
	for cue in cues:
		if cue["time_applied"] == current_minutes:
			apply_cue(cue)
			
func apply_cue(cue: Dictionary) -> void:
	match cue["type"]:
		"text":
			_show_text_cue(cue)
		"audio":
			_play_audio_cue(cue)

func _show_text_cue(cue: Dictionary) -> void:
	for msg in cue["messages"]:
		print("[TEXT CUE:", cue["cue_name"], "]", msg)
		
func _play_audio_cue(cue: Dictionary) -> void:
	var player := AudioStreamPlayer.new()
	add_child(player)
	player.stream = cue["sound"]
	player.play()
	player.finished.connect(func(): player.queue_free())
	
