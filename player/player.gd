extends CharacterBody3D

@export var footstep_sound: Array[AudioStream]

# Movement
var run_speed = 5.5
var walk_speed = 3.0
var speed = run_speed
var jump_velocity = 7.0

# Footsteps
var distance = 0.0
var footstep_distance = 2.1

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var sensitivity = GlobalEvents.mouse_sensitivity
		rotation_degrees.y -= event.relative.x / 10 * sensitivity
		%Camera3D.rotation_degrees.x -= event.relative.y / 10 * sensitivity
		%Camera3D.rotation_degrees.x = clamp(%Camera3D.rotation_degrees.x, -90, 90)

func _physics_process(delta: float) -> void:
	# Gravity
	if not is_on_floor():
		velocity += get_gravity() * 2 * delta
	
	# Jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
		play_random_footstep_sound()
	
	# Speed
	if Input.is_action_pressed("walk"):
		speed = walk_speed
	else:
		speed = run_speed
	
	# Movement
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
	
	# Footsteps
	if is_on_floor():
		distance += get_real_velocity().length() * delta
		if distance >= footstep_distance:
			distance = 0
			if speed > walk_speed:
				play_random_footstep_sound()
	
	move_and_slide()

func play_random_footstep_sound() -> void:
	if footstep_sound.size() > 0:
		$FootstepSound.stream = footstep_sound.pick_random()
		$FootstepSound.play()
