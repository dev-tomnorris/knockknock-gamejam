extends Decal

@export var require_flashlight_on := true
@export var max_distance := 6.0          # extra clamp so you must be somewhat close
@export var fade_in_speed := 6.0          # alpha / second
@export var fade_out_speed := 3.0
@export var start_hidden := true

var _spot: SpotLight3D = null
var _alpha: float = 0.0

func _ready() -> void:
	if start_hidden:
		_alpha = 0.0
		modulate.a = 0.0
	else:
		_alpha = modulate.a
	add_to_group("flashlight_revealables")
	set_physics_process(true)

func _physics_process(dt: float) -> void:
	if get_tree().paused:
		return
	_cache_spot()
	if _spot == null:
		_fade_to(0.0, fade_out_speed * dt)
		return

	if require_flashlight_on and not _spot.visible:
		_fade_to(0.0, fade_out_speed * dt)
		return

	# cone + distance test from flashlight spot
	var origin: Vector3 = _spot.global_transform.origin
	var to_me: Vector3 = global_transform.origin - origin
	var dist: float = to_me.length()
	var in_range: bool = dist <= min(max_distance, _spot.spot_range)

	var forward: Vector3 = -_spot.global_transform.basis.z.normalized()
	var dir: Vector3 = to_me.normalized()
	var cos_limit: float = cos(deg_to_rad(_spot.spot_angle * 0.5))
	var lit: bool = in_range and (forward.dot(dir) >= cos_limit)

	_fade_to(1.0 if lit else 0.0, (fade_in_speed if lit else fade_out_speed) * dt)

func _fade_to(target: float, step: float) -> void:
	var new_a := move_toward(_alpha, target, step)
	if absf(new_a - _alpha) > 0.0001:
		_alpha = new_a
		modulate.a = _alpha

func _cache_spot() -> void:
	if _spot: return
	var beams := get_tree().get_nodes_in_group("flashlight_beam")
	if beams.size() > 0:
		_spot = beams[0] as SpotLight3D

# Called by your global reset paths if you want to hard-hide all decals immediately.
func _force_hidden() -> void:
	_alpha = 0.0
	modulate.a = 0.0
