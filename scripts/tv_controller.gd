extends Node3D

@export var minigame_scene: PackedScene = preload("res://scenes/FlappyGame.tscn")
@export var prompt_text := "Candy MiniGame"
@export var screen_texture: Texture2D = preload("res://icons/tvpic.png")
@export var screen_mesh_path: NodePath
var minigame_instance: CanvasLayer = null

func _ready():
	if screen_mesh_path:
		var screen_mesh = get_node(screen_mesh_path) as MeshInstance3D
		if screen_mesh:
			apply_screen_texture(screen_mesh)
			
func _process(_delta):
	if minigame_instance and GlobalEvents.phone_call_active:
		close_minigame()
			
func apply_screen_texture(mesh: MeshInstance3D):
	var mat = StandardMaterial3D.new()
	mat.albedo_texture = screen_texture
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.emission_enabled = true
	mat.emission_texture = screen_texture
	mat.emission_energy = 1.5
	
	mesh.set_surface_override_material(1, mat)

func interact(_interactor: Node) -> void:
	if GlobalEvents.phone_call_active:
		return
	if minigame_instance:
		close_minigame()
	else:
		open_minigame()

func open_minigame():
	if minigame_instance:
		return
	
	minigame_instance = minigame_scene.instantiate()
	get_tree().root.add_child(minigame_instance)
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	
	if minigame_instance.has_signal("game_closed"):
		minigame_instance.game_closed.connect(close_minigame)

func close_minigame():
	if not minigame_instance:
		return
	
	minigame_instance.queue_free()
	minigame_instance = null
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func get_interact_prompt() -> String:
	if GlobalEvents.phone_call_active:
		return "I should answer the phone first!"
	return "Play TV Game"
