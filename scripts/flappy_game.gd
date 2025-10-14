extends CanvasLayer

signal game_closed

@onready var player: CharacterBody2D = $Player
@onready var obstacle_spawner: Timer = $ObstacleSpawner
@onready var candycorn_spawner: Timer = $CandyCornSpawner
@onready var candy_counter: Label = $UI/CandyCounter
@onready var close_button: Button = $UI/CloseButton
@onready var close_label: Label = $UI/CloseLabel
@export var obstacle_scene: PackedScene = preload("res://scenes/Obstacle.tscn")
@export var candycorn_scene: PackedScene = preload("res://scenes/CandyCorn.tscn")

var gravity = 980.0
var jump_velocity = -400.0
var score = 0
var candycorns_collected = 0
var candycorns_per_candy = 3
var recent_obstacle_positions: Array = []

func _ready():
	player.position = Vector2(300, 300)
	obstacle_spawner.timeout.connect(_spawn_obstacle)
	candycorn_spawner.timeout.connect(_spawn_candycorn)
	close_button.pressed.connect(_on_close_pressed)
	
	obstacle_spawner.start()
	candycorn_spawner.start()
	
	update_ui()

func _process(delta):
	# Player gravity
	if not player.is_on_floor():
		player.velocity.y += gravity * delta
	
	# Jump on space or click
	if Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("interact"):
		player.velocity.y = jump_velocity
	
	player.move_and_slide()
	
	# Check if player fell off screen or hit ceiling
	if player.position.y < 0 or player.position.y > get_viewport().size.y:
		game_over()

func _spawn_obstacle():
	var obstacle = obstacle_scene.instantiate()
	add_child(obstacle)
	var viewport_height = get_viewport().size.y
	
	var spawn_at_top = randf() > 0.5
	var y_pos = 0.0
	
	if spawn_at_top:
		y_pos = randf_range(50, 200)
	else:
		y_pos = randf_range(viewport_height - 200, viewport_height - 50)
	
	obstacle.position = Vector2(get_viewport().size.x + 50, y_pos)
	
	# Track this obstacle position
	recent_obstacle_positions.append(y_pos)
	if recent_obstacle_positions.size() > 3:
		recent_obstacle_positions.pop_front()

func _spawn_candycorn():
	var candy = candycorn_scene.instantiate()
	add_child(candy)
	var viewport_height = get_viewport().size.y
	
	# Spawn in safe middle zone to avoid obstacles
	var y_pos = randf_range(viewport_height * 0.3, viewport_height * 0.7)
	
	candy.position = Vector2(get_viewport().size.x + 50, y_pos)
	candy.collected.connect(_on_candycorn_collected)

func _on_candycorn_collected():
	candycorns_collected += 1
	update_ui()
	
	# Award real candy every 3 candy corns
	if candycorns_collected >= candycorns_per_candy:
		candycorns_collected = 0
		GlobalEvents.give_candy(-1)  # Add 1 candy (negative because give_candy subtracts)
		print("Earned 1 candy!")

func update_ui():
	candy_counter.text = "3 Candy for 1 real Candy: " + str(candycorns_collected) + "/" + str(candycorns_per_candy)
	close_label.text = "Press 'E' again to exit"

func game_over():
	print("Game Over! Score: ", score)
	_on_close_pressed()

func _on_close_pressed():
	game_closed.emit()
