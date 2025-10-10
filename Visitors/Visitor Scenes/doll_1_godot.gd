extends Node3D
# This script handles simple automatic animation switching for the NPC.
# It alternates between IdleAnim and WalkingAnim every few seconds.
# The goal here is just to test animation playback and blending — no AI or pathfinding yet.

@onready var anim_player: AnimationPlayer = $AnimationPlayer
# Grab a reference to the AnimationPlayer directly under this node when the scene starts.
# I’m assuming my doll scene structure always has an AnimationPlayer as a child of the root.

# These constants store the exact animation names in the AnimationPlayer.
# If you rename the clips in the editor, make sure to update these too.
const IDLE := "IdleAnim"
const WALK := "WalkingAnim"

# These are exposed variables (via @export) so I can tweak the timings in the editor.
@export var walk_duration := 2.0  # How long to stay in the walking animation
@export var idle_duration := 1.5  # How long to stay in the idle animation

# Internal state variables
var _state := "walk"  # Tracks which animation is currently playing
var _t := 0.0         # Timer used to count how long we’ve been in this state

func _ready() -> void:
	# This runs when the node enters the scene.
	# I’m doing a few quick sanity checks here so I know right away if something is misconfigured.

	if anim_player == null:
		# If this error prints, it means my AnimationPlayer path is wrong.
		push_error("No AnimationPlayer found as a direct child of this node.")
		return

	# Just verifying that both animations exist — it’s easy to forget to assign them in the editor.
	if not anim_player.has_animation(IDLE):
		push_error("AnimationPlayer is missing an animation named '%s'." % IDLE)
	if not anim_player.has_animation(WALK):
		push_error("AnimationPlayer is missing an animation named '%s'." % WALK)

	# I want the NPC to start walking by default.
	# If WalkingAnim exists, I play it and set the initial state to “walk”.
	# The 0.2 value is the blend time between animations — it smooths out transitions.
	if anim_player.has_animation(WALK):
		anim_player.play(WALK, 0.2)
		_state = "walk"
	else:
		# Fallback: if WalkingAnim doesn’t exist, I’ll start with IdleAnim instead
		# so I don’t end up with a T-pose.
		if anim_player.has_animation(IDLE):
			anim_player.play(IDLE)
			_state = "idle"

func _process(delta: float) -> void:
	# _process runs every frame.
	# I’m using this to track how long each animation has been playing
	# and decide when to switch to the next one.

	if anim_player == null:
		# If something went wrong and there’s no AnimationPlayer, bail early.
		return

	# Increment the timer by however much time has passed since the last frame.
	_t += delta

	# Simple state machine logic:
	# If we’re walking and the timer exceeds walk_duration, switch to idle.
	# If we’re idling and the timer exceeds idle_duration, switch back to walking.
	# Each time we switch, reset the timer to 0.

	if _state == "walk" and _t >= walk_duration:
		_state = "idle"
		_t = 0.0
		if anim_player.has_animation(IDLE):
			anim_player.play(IDLE, 0.2)  # small blend for smoothness
	elif _state == "idle" and _t >= idle_duration:
		_state = "walk"
		_t = 0.0
		if anim_player.has_animation(WALK):
			anim_player.play(WALK, 0.2)

	# That’s really all this script does — it loops forever,
	# alternating between walking and idle animations automatically.
