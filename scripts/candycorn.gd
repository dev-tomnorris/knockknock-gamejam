extends Area2D

signal collected

@onready var sprite: Sprite2D = $Sprite2D
var speed = 200.0

func _ready():
	sprite.texture = load("res://icons/candycorn.png")
	body_entered.connect(_on_body_entered)

func _process(delta):
	position.x -= speed * delta
	
	# Remove if off screen
	if position.x < -100:
		queue_free()

func _on_body_entered(body):
	if body.is_in_group("flappy_player"):  # Use group instead of name
		collected.emit()
		queue_free()
