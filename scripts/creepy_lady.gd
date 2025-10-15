extends Node3D

# --- inspector ---
@export var mesh_root: NodePath
@export var anim_player_path: NodePath = ^"MotherSutureRigged/AnimationPlayer"
@export var reveal_audio_path: NodePath = ^"AudioStreamPlayer3D"
@export var blackout_sfx_2d_path: NodePath
@export var collider_path: NodePath = ^"StaticBody3D"
@export var prompt_text := "Talk [E]"

@export var require_flashlight_on := true
@export_range(0.0, 1.0, 0.01) var angle_margin := 0.05
@export var detection_max_distance := 4.0
@export var fade_in_speed := 4.0
@export var fade_out_speed := 2.0
@export var lights_return_delay := 2.0

@export var drop_candy_scene: PackedScene = preload("res://scenes/oopieceofcandy.tscn")

# --- internals ---
const OVERLAY_NAME := "BlackoutOverlay"

var _tree: SceneTree
var _mesh: Node3D
var _anim: AnimationPlayer
var _reveal_audio: AudioStreamPlayer3D
var _blackout_2d: AudioStreamPlayer2D
var _col: CollisionObject3D
var _spot: SpotLight3D = null

var _alpha := 0.0
var _revealed := false
var _is_lit_now := false
var _orig_layer := 0
var _orig_mask := 0

var _saved_lights: Array[Light3D] = []
var _saved_light_vis: Dictionary = {}
var _overlay_layer: CanvasLayer = null
var _overlay_rect: ColorRect = null

var _drop_origin: Vector3 = Vector3.ZERO

func _ready() -> void:
	add_to_group("creepy_lady")
	_tree = get_tree()

	_mesh  = get_node_or_null(mesh_root) as Node3D
	_anim  = get_node_or_null(anim_player_path) as AnimationPlayer
	_reveal_audio = get_node_or_null(reveal_audio_path) as AudioStreamPlayer3D
	_blackout_2d  = get_node_or_null(blackout_sfx_2d_path) as AudioStreamPlayer2D
	_col   = get_node_or_null(collider_path) as CollisionObject3D

	_set_mesh_alpha(0.0)
	if _reveal_audio: _reveal_audio.stop()
	if _col:
		_orig_layer = _col.collision_layer
		_orig_mask  = _col.collision_mask
		_col.set_deferred("collision_layer", 0)
		_col.set_deferred("collision_mask", 0)

	if _anim and not _anim.is_playing():
		_anim.play("Terrified")

	set_physics_process(true)

# --- Interactor API ---
func get_interact_prompt() -> String:
	return prompt_text if is_interaction_available() else ""

func is_interaction_available() -> bool:
	return _revealed and _is_lit_now and _alpha > 0.95

func interact(_interactor: Node) -> void:
	if not is_interaction_available(): return
	await _begin_scare()

# --- reveal/fade ---
func _physics_process(dt: float) -> void:
	if _tree.paused: return
	_cache_spotlight()
	_is_lit_now = _in_flashlight_cone()

	var target_alpha := 1.0 if _is_lit_now else 0.0
	var speed := fade_in_speed if target_alpha > _alpha else fade_out_speed
	_alpha = move_toward(_alpha, target_alpha, speed * dt)
	_set_mesh_alpha(_alpha)

	if _is_lit_now and not _revealed:
		_revealed = true
		if _reveal_audio and not _reveal_audio.playing:
			_reveal_audio.play()

	if _col:
		if _alpha > 0.95 and (_col.collision_layer == 0 and _col.collision_mask == 0):
			_col.collision_layer = _orig_layer
			_col.collision_mask  = _orig_mask
		elif _alpha < 0.05 and (_col.collision_layer != 0 or _col.collision_mask != 0):
			_col.collision_layer = 0
			_col.collision_mask  = 0

# --- scare sequence ---
func _begin_scare() -> void:
	set_physics_process(false)
	_drop_origin = global_transform.origin
	_set_mesh_alpha(1.0)
	if _col:
		_col.collision_layer = _orig_layer
		_col.collision_mask  = _orig_mask

	var hold := 1.2
	if _anim:
		_anim.play("Scream")
		if _anim.has_animation("Scream"):
			var a: Animation = _anim.get_animation("Scream")
			if a:
				hold = max(hold, float(a.length))

	_enable_overlay_black(true)
	_hide_all_lights(true)
	if _blackout_2d: _blackout_2d.play()

	await _tree.create_timer(hold).timeout

	_set_mesh_alpha(0.0)
	if _col:
		_col.collision_layer = 0
		_col.collision_mask  = 0

	await _tree.create_timer(lights_return_delay).timeout
	await _flicker_overlay_with_light_pulses()
	_hide_all_lights(false)
	_enable_overlay_black(false)

	_spawn_candy_below()

	queue_free()

# --- reset hook ---
func _reset_and_free() -> void:
	if _reveal_audio and _reveal_audio.playing: _reveal_audio.stop()
	_hide_all_lights(false)
	_enable_overlay_black(false)
	if _overlay_layer and is_instance_valid(_overlay_layer):
		_overlay_layer.queue_free()
	if is_inside_tree():
		queue_free()

# --- helpers: mesh alpha ---
func _set_mesh_alpha(a: float) -> void:
	if _mesh == null: return
	a = clamp(a, 0.0, 1.0)
	_apply_alpha_recursive(_mesh, a)

func _apply_alpha_recursive(n: Node, a: float) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		mi.transparency = 1.0 - a
		mi.visible = a > 0.01
	for c in n.get_children():
		_apply_alpha_recursive(c, a)

# --- flashlight cone ---
func _cache_spotlight() -> void:
	if _spot: return
	var beams := _tree.get_nodes_in_group("flashlight_beam")
	if beams.size() > 0:
		_spot = beams[0] as SpotLight3D

func _in_flashlight_cone() -> bool:
	if _spot == null: return false
	if require_flashlight_on and not _spot.visible: return false
	var origin := _spot.global_transform.origin
	var to_me := global_transform.origin - origin
	var dist := to_me.length()
	if dist > detection_max_distance: return false
	if dist > _spot.spot_range: return false
	var forward := -_spot.global_transform.basis.z.normalized()
	var dir := to_me.normalized()
	var cos_limit := cos(deg_to_rad(_spot.spot_angle * 0.5))
	return forward.dot(dir) + angle_margin >= cos_limit

# --- overlay + light toggles ---
func _ensure_overlay() -> void:
	if _overlay_layer: return
	_overlay_layer = CanvasLayer.new()
	_overlay_layer.name = OVERLAY_NAME
	_overlay_layer.layer = 1000
	_overlay_rect = ColorRect.new()
	_overlay_rect.color = Color(0, 0, 0, 1)
	_overlay_rect.anchor_left = 0.0
	_overlay_rect.anchor_top = 0.0
	_overlay_rect.anchor_right = 1.0
	_overlay_rect.anchor_bottom = 1.0
	_overlay_rect.offset_left = 0
	_overlay_rect.offset_top = 0
	_overlay_rect.offset_right = 0
	_overlay_rect.offset_bottom = 0
	_overlay_layer.add_child(_overlay_rect)
	var root := _tree.current_scene
	if root:
		root.add_child(_overlay_layer)

func _enable_overlay_black(on: bool) -> void:
	_ensure_overlay()
	if _overlay_layer:
		_overlay_layer.visible = on
	if _overlay_rect:
		_overlay_rect.color.a = 1.0 if on else 0.0

func _hide_all_lights(do_hide: bool) -> void:
	var root := _tree.current_scene
	if do_hide:
		_saved_lights.clear()
		_saved_light_vis.clear()
	if root:
		_collect_and_toggle_lights(root, do_hide)

func _collect_and_toggle_lights(n: Node, do_hide: bool) -> void:
	if n is Light3D:
		var l := n as Light3D
		if do_hide:
			_saved_lights.append(l)
			_saved_light_vis[l] = l.visible
			l.visible = false
		else:
			var was_on: bool = bool(_saved_light_vis.get(l, true))
			l.visible = was_on
	for c in n.get_children():
		_collect_and_toggle_lights(c, do_hide)

func _flicker_overlay_with_light_pulses() -> void:
	var pulses: Array[float] = [0.06, 0.05, 0.08, 0.04]
	for t in pulses:
		_hide_all_lights(false)
		if _overlay_rect: _overlay_rect.color.a = 0.0
		await _tree.create_timer(t).timeout
		if _overlay_rect: _overlay_rect.color.a = 1.0
		_hide_all_lights(true)
		await _tree.create_timer(0.045).timeout
	_hide_all_lights(false)
	if _overlay_rect: _overlay_rect.color.a = 0.0

# --- candy spawn (add child FIRST, then set global position) ---
func _spawn_candy_below() -> void:
	if drop_candy_scene == null:
		return
	var world := _tree.current_scene
	if world == null:
		return

	var base_pos := _drop_origin
	var spawn_pos := base_pos

	# If still in-tree, raycast to floor for nicer placement
	if is_inside_tree():
		var from := base_pos + Vector3(0, 0.5, 0)
		var to := from + Vector3(0, -3.0, 0)
		var params := PhysicsRayQueryParameters3D.create(from, to)
		params.collide_with_areas = false
		params.collide_with_bodies = true
		if _col: params.exclude = [_col.get_rid()]
		var hit := get_world_3d().direct_space_state.intersect_ray(params)
		if hit.has("position"):
			spawn_pos = (hit["position"] as Vector3) + Vector3(0, 0.02, 0)

	var candy := drop_candy_scene.instantiate() as Node3D
	world.add_child(candy)                 # add first
	candy.global_position = spawn_pos      # then set global_* safely
	candy.rotate_y(randf() * TAU)
