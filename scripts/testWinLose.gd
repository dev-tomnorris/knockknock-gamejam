extends Node3D

@onready var win_area: Area3D = $win/WinArea
@onready var death_area: Area3D = $death/DeathArea

var player_in_win_area: bool = false
var player_in_death_area: bool = false

func _ready():
	# Connect signals for WinArea
	if win_area:
		win_area.body_entered.connect(_on_win_area_entered)
		win_area.body_exited.connect(_on_win_area_exited)
	
	# Connect signals for DeathArea
	if death_area:
		death_area.body_entered.connect(_on_death_area_entered)
		death_area.body_exited.connect(_on_death_area_exited)

func _input(_event):
	if Input.is_action_just_pressed("interact"):
		if player_in_win_area:
			print("Going to win screen!")
			get_tree().change_scene_to_file("res://scenes/WinScreen.tscn")
		elif player_in_death_area:
			print("Going to lose screen!")
			get_tree().change_scene_to_file("res://scenes/Gameover.tscn")

func _on_win_area_entered(body):
	if body.is_in_group("player"):
		player_in_win_area = true
		print("Player in win area - press E to win")

func _on_win_area_exited(body):
	if body.is_in_group("player"):
		player_in_win_area = false

func _on_death_area_entered(body):
	if body.is_in_group("player"):
		player_in_death_area = true
		print("Player in death area - press E to lose")

func _on_death_area_exited(body):
	if body.is_in_group("player"):
		player_in_death_area = false
