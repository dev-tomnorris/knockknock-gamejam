extends Node3D

@onready var peephole_camera: Camera3D = $PeepholeCamera
@onready var player: CharacterBody3D = get_node("../Player")
@onready var interaction_area: Area3D = $InteractionArea  
@onready var crosshair = player.get_node("Crosshair")
@onready var knock_label = get_node("../KnockUI/KnockLabel")
@onready var peep_label = get_node("UI/PeepholePrompts/BoxContainer/PeepholePrompt")
var vignette_overlay: ColorRect = null
var is_viewing_peephole: bool = false
var player_in_range: bool = false
@export var sanity_drain_rate: float = 0.0


func _ready():
	peep_label.visible = false
	peephole_camera.current = false
	if interaction_area:
		interaction_area.body_entered.connect(_on_player_entered_area)
		interaction_area.body_exited.connect(_on_player_exited_area)
		
func _process(delta):
	if is_viewing_peephole and not GlobalEvents.is_game_paused:
		GlobalEvents.decrease_sanity(sanity_drain_rate * delta)

func _input(_event):
	if Input.is_action_just_pressed("interact") and player_in_range:
		if is_viewing_peephole:
			exit_peephole()
		else:
			enter_peephole()

func enter_peephole():
	is_viewing_peephole = true
	#hide knock label
	if knock_label:
		knock_label.visible = false
	# Switch camera
	peephole_camera.current = true
	# Disable player movement
	player.set_physics_process(false)
	player.set_process_input(false)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if crosshair:
		crosshair.visible =	false
	create_vignette_effect()

func exit_peephole():
	is_viewing_peephole = false
	# Switch back to player camera
	peephole_camera.current = false
	player.get_node("%Camera3D").current = true 
	# Re-enable player
	player.set_physics_process(true)
	player.set_process_input(true)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	crosshair.visible = true
	remove_vignette_effect()

func _on_player_entered_area(body):
	if body.is_in_group("player"):
		player_in_range = true
		peep_label.visible = true

func _on_player_exited_area(body):
	if body.is_in_group("player"):
		player_in_range = false
		peep_label.visible = false

func create_vignette_effect():
	# Create ColorRect for vignette
	vignette_overlay = ColorRect.new()
	vignette_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vignette_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	# Create shader material
	var material = ShaderMaterial.new()
	var shader = Shader.new()
	
	shader.code = "shader_type canvas_item;
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;
uniform float alpha = 1.0;
uniform float inner_radius = 0.2;
uniform float outer_radius = 1.0;
uniform float effect_amount : hint_range(-2.5, 2.5) = 2.3;

void fragment() {
	// FISHEYE EFFECT
	vec2 iResolution = 1.0 / SCREEN_PIXEL_SIZE;
	vec4 fragCoord = FRAGCOORD;
	vec2 p = fragCoord.xy / iResolution.x;
	float prop = iResolution.x / iResolution.y;
	vec2 m = vec2(0.5, 0.5 / prop);
	vec2 d = p - m;
	float r = sqrt(dot(d, d)); 
	float power = effect_amount;
	float bind;
	
	if (power > 0.0) 
		bind = sqrt(dot(m, m));
	else {
		if (prop < 1.0) 
			bind = m.x; 
		else 
			bind = m.y;
	}
	vec2 uv;
	if (power > 0.0)
		uv = m + normalize(d) * tan(r * power) * bind / tan( bind * power);
	else if (power < 0.0)
		uv = m + normalize(d) * atan(r * -power * 10.0) * bind / atan(-power * bind * 10.0);
	else
		uv = p;
	uv.y *= prop;
	vec3 fisheye_col = texture(SCREEN_TEXTURE, uv).rgb;
	
	// VIGNETTE EFFECT
	vec2 centered_uv = UV - 0.5;
	centered_uv.x *= prop;
	float dist = length(centered_uv);
	float q = 1.0-(1.0-dist/outer_radius)/(1.0-inner_radius);
	
	// COMBINE: Apply vignette to fisheye result
	vec4 final_color = vec4(fisheye_col, 1.0);
	vec4 vignette_color = vec4(0, 0, 0, q*alpha);
	COLOR = mix(final_color, vignette_color, vignette_color.a);
}"
	# Apply shader
	material.shader = shader
	vignette_overlay.material = material
	# Add to scene
	add_child(vignette_overlay)
	
func remove_vignette_effect():
	if vignette_overlay:
		vignette_overlay.queue_free()
		vignette_overlay = null
