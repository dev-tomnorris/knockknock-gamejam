extends Node3D
## Accelerating / decelerating ceiling fan for Godot 4.3/4.4

@export var max_rpm: float = 120.0
@export var accel_rpm_per_sec: float = 80.0
@export var decel_rpm_per_sec: float = 100.0
@export var blades_path: NodePath = ^"Ceiling_Fan_Blades"

var _target_rpm: float = 0.0
var _rpm: float = 0.0

@onready var _blades: Node3D = get_node(blades_path)

func turn_on() -> void:
	_target_rpm = max_rpm

func turn_off() -> void:
	_target_rpm = 0.0

func toggle() -> void:
	_target_rpm = 0.0 if _target_rpm > 0.0 else max_rpm

func is_on() -> bool:
	return _target_rpm > 0.0

func _physics_process(delta: float) -> void:
	var rate := accel_rpm_per_sec if _target_rpm > _rpm else decel_rpm_per_sec
	_rpm = move_toward(_rpm, _target_rpm, rate * delta)

	# convert rpm → degrees/sec → radians this frame
	var deg_per_sec := (_rpm / 60.0) * 360.0
	var angle := deg_to_rad(deg_per_sec * delta)

	# spin around LOCAL Z
	_blades.rotate_z(angle)
