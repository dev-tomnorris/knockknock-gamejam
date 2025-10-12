# res://scripts/visitor_controller.gd
extends Node3D

signal reached_door(npc)  # Main will listen and call trigger_knock()
# (Optional) signal finished(npc)  # if you want a callback on despawn later

@onready var _anim: AnimationPlayer = $AnimationPlayer

@export var idle_anim := "IdleAnim"
@export var walk_anim := "WalkingAnim"
@export var speed := 2.2
@export var arrive_dist := 0.35

var is_monster: bool = false
var _spawn_t: Node3D
var _door_t: Node3D
var _exit_t: Node3D
var _door_yaw_deg := 90.0
var _state := "idle"
var _leave_yaw_deg := 180.0

#tracks what cue is active when spawned
var assigned_cues: Array = []

func configure(
	spawn_t: Node3D,
	door_t: Node3D,
	exit_t: Node3D,
	spawn_yaw_deg: float,
	door_yaw_deg: float,
	leave_yaw_deg: float
) -> void:

	_spawn_t = spawn_t
	_door_t = door_t
	_exit_t = exit_t
	_door_yaw_deg = door_yaw_deg
	_leave_yaw_deg = leave_yaw_deg


	# spawn position + facing
	global_position = _spawn_t.global_position
	rotation_degrees.y = spawn_yaw_deg

	# start walking right away
	_state = "approach"
	_play_any(walk_anim)
	
	#if is monster, get current cue

func _physics_process(delta: float) -> void:
	match _state:
		"approach":
			if _move_towards(_door_t.global_position, delta):
				# arrived at door: face it, idle, and notify Main
				rotation_degrees.y = _door_yaw_deg
				_play_any(idle_anim)
				_state = "waiting"
				reached_door.emit(self)
		"leave":
			if _move_towards(_exit_t.global_position, delta):
				queue_free()  # done (despawn)

func _move_towards(target: Vector3, dt: float) -> bool:
	var to := target - global_position
	to.y = 0.0
	if to.length() <= arrive_dist:
		return true
	global_position += to.normalized() * speed * dt
	return false

# called by Main after knock timer finishes or candy is given later
func leave_now() -> void:
	rotation_degrees.y = _leave_yaw_deg
	_state = "leave"
	_play_any(walk_anim)

func _play_any(anim_name: String, blend := 0.2) -> void:
	if _anim == null: 
		return
	if _anim.has_animation(anim_name):
		_anim.play(anim_name, blend)
		return
	for lib in _anim.get_animation_library_list():
		var full := "%s/%s" % [lib, anim_name]
		if _anim.has_animation(full):
			_anim.play(full, blend)
			return
