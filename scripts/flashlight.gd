extends RigidBody3D

# --- Inspector ---
@export var prompt_text := "Pick up Flashlight"
@export var main_light_path: NodePath = ^"FlashAsset/Light_001"   # SpotLight3D
@export var glow_light_path: NodePath = ^"FlashAsset/Light_002"   # Inner light
@export var hold_marker_path: NodePath                            # Player/.../Camera3D/FlashlightHold

@export var drop_action := "drop"          # your existing G binding
@export var toggle_action := "toggle"      # your RMB binding

@export var auto_turn_on := true
@export var drop_impulse := 1.2

# --- internal ---
var _is_held := false
var _orig_layers := 0
var _orig_mask := 0

func get_interact_prompt() -> String:
	return prompt_text

func is_interaction_available() -> bool:
	return not _is_held

# Called by your raycast interactor (same pattern as fanswitch)
func interact(_interactor: Node) -> void:
	if _is_held: return

	var player := _resolve_player_root(_interactor)
	var hold := _resolve_hold_point(player)
	if hold == null:
		push_warning("Flashlight: set 'hold_marker_path' to Player/.../Camera3D/FlashlightHold.")
		return
	_pick_up(hold)

func _pick_up(hold: Node3D) -> void:
	_is_held = true
	set_process_unhandled_input(false)
	set_process_input(true) # listen while held

	# Freeze physics while held
	_orig_layers = collision_layer
	_orig_mask   = collision_mask
	freeze = true
	collision_layer = 0
	collision_mask  = 0
	linear_velocity  = Vector3.ZERO
	angular_velocity = Vector3.ZERO

	# Attach to hold point
	reparent(hold, true)
	transform = Transform3D.IDENTITY

	_configure_main_light()
	_set_light_enabled(auto_turn_on)

	if Engine.has_singleton("GlobalEvents"):
		GlobalEvents.flashlight_owned = true
		GlobalEvents.flashlight_on = auto_turn_on

func _input(event: InputEvent) -> void:
	if Engine.has_singleton("GlobalEvents") and GlobalEvents.is_game_paused:
		return
	if not _is_held:
		return

	if event.is_action_pressed(drop_action):
		_drop_from_hand()
	elif event.is_action_pressed(toggle_action):
		_toggle_light()

func _drop_from_hand() -> void:
	var world_root := get_tree().current_scene
	if world_root == null: return

	reparent(world_root, true)
	freeze = false
	collision_layer = _orig_layers
	collision_mask  = _orig_mask

	# Small forward nudge
	var f := -global_transform.basis.z
	apply_impulse(f * drop_impulse)

	_is_held = false
	set_process_input(false)
	set_process_unhandled_input(false)

func _toggle_light() -> void:
	var enabled := not _is_light_enabled()
	_set_light_enabled(enabled)
	if Engine.has_singleton("GlobalEvents"):
		GlobalEvents.flashlight_on = enabled

# --- helpers ---
func _resolve_player_root(n: Node) -> Node:
	var cur := n
	while cur:
		if hold_marker_path != NodePath() and cur.get_node_or_null(hold_marker_path):
			return cur
		if cur.get_node_or_null("%Camera3D") or cur.get_node_or_null("Camera3D"):
			return cur
		cur = cur.get_parent()
	return n

func _resolve_hold_point(player: Node) -> Node3D:
	if hold_marker_path != NodePath():
		var via := player.get_node_or_null(hold_marker_path) as Node3D
		if via: return via

	var cam: Camera3D = null
	if player.has_node("%Camera3D"):
		cam = player.get_node("%Camera3D")
	if cam == null:
		cam = player.get_node_or_null("Camera3D") as Camera3D
	if cam:
		return cam.get_node_or_null("FlashlightHold") as Node3D
	return null

func _configure_main_light() -> void:
	var spot := get_node_or_null(main_light_path) as SpotLight3D
	if spot:
		spot.shadow_enabled = true
		spot.shadow_bias = 0.05
		spot.light_energy = 2.6
		spot.spot_range = 12.0
		spot.spot_angle = 36.0
		spot.light_cull_mask = 1 | 2   # reveal layer 2 content
		spot.add_to_group("flashlight_beam")  # allow revealers to find the active beam

func _set_light_enabled(enabled: bool) -> void:
	var main := get_node_or_null(main_light_path) as Light3D
	if main: main.visible = enabled
	var glow := get_node_or_null(glow_light_path) as Light3D
	if glow: glow.visible = enabled

func _is_light_enabled() -> bool:
	var main := get_node_or_null(main_light_path) as Light3D
	return main and main.visible
