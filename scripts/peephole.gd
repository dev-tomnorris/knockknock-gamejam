extends Node3D

@onready var peephole_camera: Camera3D = $PeepholeCamera
@onready var player: CharacterBody3D = get_node("../Player")
@onready var interaction_area: Area3D = $InteractionArea  
@onready var crosshair = player.get_node("Crosshair")
@onready var knock_label = get_node("KnockLabel")
@onready var peep_label = get_node("UI/PeepholePrompts/BoxContainer/PeepholePrompt")
var vignette_overlay: ColorRect = null
var is_viewing_peephole: bool = false
var player_in_range: bool = false
@onready var _flashlight_controller := get_tree().get_first_node_in_group("flashlight_controller")
@export var sanity_drain_rate: float = 0.0
@export var peephole_material: ShaderMaterial = preload("res://Shaders/peephole_vignette.tres")
@export var overlay_parent_path: NodePath = "UI"
@export var enter_prompt_text := "Press E to look through peephole"  # text shown when not looking
@export var exit_prompt_text  := "Exit Peephole [E]"                 # text shown while looking
var _flashlight_was_on: bool = false
func _ready():
	peep_label.visible = false
	peephole_camera.current = false
	if interaction_area:
		interaction_area.body_entered.connect(_on_player_entered_area)
		interaction_area.body_exited.connect(_on_player_exited_area)
	if peep_label:
		peep_label.visible = false
		peep_label.text = enter_prompt_text  # initialize prompt text


func _process(delta):
	if is_viewing_peephole and not GlobalEvents.is_game_paused:
		GlobalEvents.decrease_sanity(sanity_drain_rate * delta)

func _input(_event):
	if Input.is_action_just_pressed("interact") and player_in_range:
		if is_viewing_peephole:
			exit_peephole()
		else:
			enter_peephole()

func enter_peephole() -> void:
	is_viewing_peephole = true

	# remember & force OFF
	_flashlight_was_on = GlobalEvents.flashlight_on
	print("Enter peephole: FLASHLIGHT WAS ON?", _flashlight_was_on)
	if _flashlight_was_on:
		_force_flashlight(false)
	GlobalEvents.flashlight_on = false
	_set_flashlight_enabled(false)                   # force OFF while peeping

	# hide knock label (if any), switch camera, disable player, show mouse
	if knock_label:
		knock_label.visible = false
	peephole_camera.current = true
	player.set_physics_process(false)
	player.set_process_input(false)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	if crosshair:
		crosshair.visible = false

	create_vignette_effect()
	if _flashlight_controller:
		_flashlight_controller.set_enabled(false)   # hard off while peeping
	# update prompt to exit text while viewing
	_update_peep_prompt()


func exit_peephole() -> void:
	# leave peephole state + restore camera/UI/input
	is_viewing_peephole = false
	peephole_camera.current = false
	player.get_node("%Camera3D").current = true
	player.set_physics_process(true)
	player.set_process_input(true)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

	# put your crosshair/UI restore here if needed
	if crosshair:
		crosshair.visible = true


	await get_tree().process_frame
	print("EXIT PEEPHOLE: RESTORING FLASHLIGHT?", _flashlight_was_on)

	# restore flashlight only if it was ON before entering
	if _flashlight_was_on:
		print("CALLING _SET_FLASHLIGHT_ENABLED(TRUE)")
		_set_flashlight_enabled(true)
		print("CALLING FORCE FLASHLIGHT(TRUE)")
		_force_flashlight(true)
		print("SETTING GLOBALEVENTS>FLASHLIGHT_ON = TRUE")
		GlobalEvents.flashlight_on = true
		if _flashlight_controller:
			print("CALLING _FLASHLIGHT_CONTROLLER.SET_ENABLED(TRUE)")
			_flashlight_controller.set_enabled(true)
	else:
		print("FLASHLIGHT WAS OFF, NOT RESTORING")
		GlobalEvents.flashlight_on = false

	# clear local cache
	_flashlight_was_on = false

	# avoid an instant re-toggle from buffered input
	Input.flush_buffered_events()

	# remove peephole effect(s)
	remove_vignette_effect()

	# refresh prompt
	_update_peep_prompt()

func _on_player_entered_area(body):
	if body.is_in_group("player"):
		player_in_range = true
		_update_peep_prompt()  # show "enter" text on proximity


func _on_player_exited_area(body):
	if body.is_in_group("player"):
		player_in_range = false
		_update_peep_prompt()  # hide prompt when leaving

# centralizes prompt swapping / visibility
func _update_peep_prompt():
	if not peep_label:
		return

	if is_viewing_peephole:
		peep_label.text = exit_prompt_text
		peep_label.visible = true
	else:
		if player_in_range:
			peep_label.text = enter_prompt_text
			peep_label.visible = true
		else:
			peep_label.visible = false


func create_vignette_effect():
	vignette_overlay = ColorRect.new()
	vignette_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vignette_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vignette_overlay.z_index = 4095  # max allowed is 4095


	# Instance the exported .tres so per-use tweaks don't modify the asset on disk
	var inst_mat := (peephole_material as ShaderMaterial).duplicate() as ShaderMaterial
	vignette_overlay.material = inst_mat

	# Attach under your UI (or fallback to self if path not found)
	var parent: Node = self
	if overlay_parent_path != NodePath():
		var p = get_node_or_null(overlay_parent_path)
		if p:
			parent = p
	parent.add_child(vignette_overlay)

func remove_vignette_effect():
	if vignette_overlay:
		vignette_overlay.queue_free()
		vignette_overlay = null

#If player leaves the scene while peeping, re-enable the player so next run isn’t stuck.
func _exit_tree() -> void:
	# If the scene changes while looking through the peephole,
	# ensure the player control is back on for the next run.
	if is_viewing_peephole and player:
		player.set_physics_process(true)
		player.set_process_input(true)
		
func _set_flashlight_enabled(on: bool) -> void:
	var beams := get_tree().get_nodes_in_group("flashlight_beam")
	if beams.is_empty():
		return

	# Beam(s)
	for b in beams:
		if b is Light3D:
			b.visible = on


	var parent := beams[0].get_parent()
	if parent:
		for c in parent.get_children():
			if c is Light3D:
				c.visible = on

func _get_flashlight_root() -> Node:
	# Finds your held flashlight by locating the beam in the "flashlight_beam" group
	# Structure assumed: Flashlight(root RigidBody3D)
	#   -> FlashAsset
	#      -> Light_001 (SpotLight3D, in group "flashlight_beam")
	var beams := get_tree().get_nodes_in_group("flashlight_beam")
	if beams.size() == 0:
		return null
	var light := beams[0]
	if light.get_parent() and light.get_parent().get_parent():
		return light.get_parent().get_parent()
	return null

func _force_flashlight(on: bool) -> void:
	var fl := _get_flashlight_root()
	if fl:
		# Prefer calling the flashlight script's method if it exists
		if fl.has_method("_set_light_enabled"):
			fl._set_light_enabled(on)
		else:
			# Fallback: flip any Light3D children under the same parent
			for c in fl.get_children():
				if c is Light3D:
					c.visible = on
	else:
		# Last resort: toggle all beams + sibling lights directly
		var beams := get_tree().get_nodes_in_group("flashlight_beam")
		for b in beams:
			if b is Light3D:
				b.visible = on
			var p := b.get_parent()
			if p:
				for s in p.get_children():
					if s is Light3D:
						s.visible = on
