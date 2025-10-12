extends CanvasLayer

@onready var volume_slider: HSlider = $Panel/BoxContainer/VolumeContainer/HSlider
@onready var fullscreen_check: CheckButton = $Panel/BoxContainer/FullscreenContainer/CheckButton
@onready var brightness_slider: HSlider = $Panel/BoxContainer/BrightnessContainer/HSlider
@onready var sensitivity_slider: HSlider = $Panel/BoxContainer/SensitivityContainer/HSlider
@onready var apply_button: Button = $Panel/BoxContainer/ButtonContainer/ApplyButton
@onready var cancel_button: Button = $Panel/BoxContainer/ButtonContainer/CancelButton
@onready var reset_button: Button = $Panel/BoxContainer/ButtonContainer/ResetToDefaults

var original_volume: float
var original_fullscreen: bool
var original_brightness: float
var original_sensitivity: float
var pause_menu: CanvasLayer
var main_menu_buttons: Control

func _ready():
	visible = false
	
	apply_button.pressed.connect(_on_apply_pressed)
	cancel_button.pressed.connect(_on_cancel_pressed)
	reset_button.pressed.connect(_on_reset_pressed)
	
	load_settings()
	
func open_menu():
	original_volume = volume_slider.value
	original_fullscreen = fullscreen_check.button_pressed
	original_brightness = brightness_slider.value
	original_sensitivity = sensitivity_slider.value
	
	visible = true
	
func close_options():
	visible = false
	if pause_menu:
		pause_menu.visible = true
		
	if main_menu_buttons:
		main_menu_buttons.visible = true
	
func load_settings():
	volume_slider.value = GlobalEvents.master_volume
	fullscreen_check.button_pressed = GlobalEvents.is_fullscreen
	brightness_slider.value = GlobalEvents.brightness
	sensitivity_slider.value = GlobalEvents.mouse_sensitivity
	
func _on_apply_pressed():
	var volume_db = volume_slider.value
	GlobalEvents.mouse_sensitivity = sensitivity_slider.value
	GlobalEvents.master_volume = volume_slider.value
	GlobalEvents.brightness = brightness_slider.value
	GlobalEvents.is_fullscreen = fullscreen_check.button_pressed
	AudioServer.set_bus_volume_db(0, volume_db)
	
	if fullscreen_check.button_pressed:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		
	apply_brightness(brightness_slider.value)
	
	close_options()
	
func _on_cancel_pressed():
	volume_slider.value = original_volume
	fullscreen_check.button_pressed = original_fullscreen
	brightness_slider.value = original_brightness
	sensitivity_slider.value = original_sensitivity
	
	close_options()
	
func _on_reset_pressed():
	volume_slider.value = 0.0
	fullscreen_check.button_pressed = true 
	brightness_slider.value = 1.0
	sensitivity_slider.value = 1.0
	_on_apply_pressed()
	
func apply_brightness(value: float):
	var lighting = get_tree().get_first_node_in_group("lighting")
	if not lighting:
		var main_scene = get_tree().get_root().get_node_or_null("Node3D")
		if main_scene:
			lighting = main_scene.get_node_or_null("Lighting")
		
	if lighting:
		GlobalEvents.apply_brightness_to_lights(lighting, value)
	
