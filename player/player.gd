extends CharacterBody3D

@export var footstep_sound: Array[AudioStream]

# --- Prompts / Interaction ---
@export var interact_distance: float = 2.5
@export var prompt_label: Label               # drag your UI label here in the Inspector
@onready var _camera: Camera3D = %Camera3D
@onready var _prompt: Label = prompt_label
var _look_hit: Node = null

# ---- Movement ----
var run_speed := 5.5
var walk_speed := 3.0
var speed := run_speed
var jump_velocity := 7.0

# ---- Footsteps ----
var distance := 0.0
var footstep_distance := 2.1

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	if not _prompt:
		push_warning("Player: 'prompt_label' is not assigned; prompt UI will be skipped.")

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var sensitivity = GlobalEvents.mouse_sensitivity
		rotation_degrees.y -= event.relative.x / 10 * sensitivity
		%Camera3D.rotation_degrees.x -= event.relative.y / 10 * sensitivity
		%Camera3D.rotation_degrees.x = clamp(%Camera3D.rotation_degrees.x, -90, 90)

func _physics_process(delta: float) -> void:
	# --- Gravity ---
	if not is_on_floor():
		velocity += get_gravity() * 2.0 * delta

	# --- Jump ---
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
		play_random_footstep_sound()

	# --- Speed toggle (walk/run) ---
	if Input.is_action_pressed("walk"):
		speed = walk_speed
	else:
		speed = run_speed

	# --- Interaction raycast (look for switch) ---
	var from: Vector3 = _camera.global_transform.origin
	var to: Vector3 = from + -_camera.global_transform.basis.z * interact_distance

	var params := PhysicsRayQueryParameters3D.create(from, to)
	params.exclude = [self]                 # ignore the player collider
	params.collide_with_bodies = true
	params.collide_with_areas = false

	var result: Dictionary = get_world_3d().direct_space_state.intersect_ray(params)

	_look_hit = null
	if result:
		# Debug: shows what the ray hits in the Output panel
		print("Ray hit: ", result.get("collider"))
		var collider: Object = result.get("collider")
		var hit: Node = collider as Node
		while hit and not hit.is_in_group("interactable"):
			hit = hit.get_parent()
		if hit and hit.is_in_group("interactable"):
			_look_hit = hit

	# --- Prompt UI ---
	if _prompt:
		if is_instance_valid(_look_hit):
			var txt := "Interact"  # default fallback
			if _look_hit.has_method("get_interact_prompt"):
				txt = _look_hit.get_interact_prompt()
			_prompt.text = "%s   [E]" % txt
			_prompt.visible = true
		else:
			_prompt.visible = false
	# If _prompt is null, skip UI update entirely

	# --- Movement ---
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	# --- Footsteps ---
	if is_on_floor():
		distance += get_real_velocity().length() * delta
		if distance >= footstep_distance:
			distance = 0.0
			if speed > walk_speed:
				play_random_footstep_sound()

	# --- Apply motion ---
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") \
	and is_instance_valid(_look_hit) \
	and _look_hit.has_method("interact"):
		_look_hit.interact(self)

func play_random_footstep_sound() -> void:
	if footstep_sound.size() > 0:
		$FootstepSound.stream = footstep_sound.pick_random()
		$FootstepSound.play()
