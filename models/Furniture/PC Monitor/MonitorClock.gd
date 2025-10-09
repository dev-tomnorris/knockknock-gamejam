extends Node3D
##
## MonitorClock.gd (Godot 4.x)
##
## PURPOSE
## -------
## This script renders a simple digital clock into an off-screen SubViewport.
## The SubViewport’s texture is then used as a material on ONE surface
## of a MeshInstance3D (for example: a monitor’s screen), so only that
## part of the mesh shows the clock UI.
##
## HOW TO USE
## ----------
## 2) In the Inspector:
##    - screen_mesh_path: drag the MeshInstance3D that contains your screen surface.
##    - screen_surface_index: set which mesh surface is the “screen” (0-based index).
##    - digital_font (optional): drag a FontFile (.ttf/.otf) for the clock style.
##    - viewport_size: resolution of the off-screen texture (higher = sharper, but costs more).
##    - text_color / background_color / font_size / align_center: visual options.
##    - time_prefix / time_suffix: strings to add around the time (e.g., "UTC " or " hrs").
## 3) (Optional) If you have an autoload called GameManager that emits `clock_updated(String, float)`,
##    the label will update whenever that signal fires. Otherwise you’ll just see the initial text.
##
## NOTE ON SURFACES
## ----------------
## A single Mesh resource can be split into multiple “surfaces” (material slots).
## This script applies a material override to exactly ONE surface so you don’t
## affect bezels, frames, etc.
##

# MonitorClock.gd — renders a digital clock to a SubViewport and shows it on one mesh surface

@export var screen_mesh_path: NodePath          # MeshInstance3D with the screen
@export var screen_surface_index: int = 1       # Which surface shows the clock
@export var digital_font: FontFile              # Optional font
@export var viewport_size: Vector2i = Vector2i(1024, 512)  # Off-screen texture size
@export var text_color: Color = Color(0.1, 1.0, 0.15, 1.0) # Green text
@export var background_color: Color = Color.BLACK          # Black bg
@export var font_size: int = 140                           # Font size
@export var align_center: bool = true                      # Center text or top-left

# runtime refs
var _subvp: SubViewport
var _ui_root: Control
var _bg: ColorRect
var _label: Label
var _view_tex: ViewportTexture
var _screen_mesh: MeshInstance3D

func _ready() -> void:
	# find target mesh
	_screen_mesh = get_node_or_null(screen_mesh_path) as MeshInstance3D
	if _screen_mesh == null:
		push_error("[MonitorClock] mesh_path invalid")
		return

	# make viewport + ui
	_build_subviewport()
	_build_ui()

	# grab viewport texture and assign it to surface
	_view_tex = _subvp.get_texture()
	_apply_material_to_surface(_view_tex, screen_surface_index)

	# hook into GameManager
	var gm := get_tree().root.get_node_or_null("/root/GameManager")
	if gm:
		gm.connect("clock_updated", Callable(self, "_on_clock_updated"))
	else:
		push_warning("[MonitorClock] no GameManager found, clock won't update")

func _build_subviewport() -> void:
	# off-screen viewport for UI
	_subvp = SubViewport.new()
	_subvp.size = viewport_size
	_subvp.disable_3d = true
	_subvp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_subvp.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	add_child(_subvp)

func _build_ui() -> void:
	# root container
	_ui_root = Control.new()
	_ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_subvp.add_child(_ui_root)

	# bg color
	_bg = ColorRect.new()
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg.color = background_color
	_ui_root.add_child(_bg)

	# label
	_label = Label.new()
	_label.text = "6:00 PM"  # default text
	_label.add_theme_color_override("font_color", text_color)

	if digital_font:
		_label.add_theme_font_override("font", digital_font)
		_label.add_theme_font_size_override("font_size", font_size)

	if align_center:
		_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	else:
		_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_label.offset_left = 24
		_label.offset_top = 24

	_ui_root.add_child(_label)

func _apply_material_to_surface(tex: Texture2D, surface_idx: int) -> void:
	# safety checks
	if _screen_mesh.mesh == null:
		return
	var sc := _screen_mesh.mesh.get_surface_count()
	if surface_idx < 0 or surface_idx >= sc:
		return

	# make unshaded mat with emission
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = tex
	mat.emission_enabled = true
	mat.emission = Color(1, 1, 1, 1)
	mat.emission_texture = tex
	mat.roughness = 0.05
	_screen_mesh.set_surface_override_material(surface_idx, mat)

func _on_clock_updated(clock_text: String, _progress: float) -> void:
	# update label text when GameManager sends new time
	_label.text = clock_text
