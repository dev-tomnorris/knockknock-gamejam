extends Area2D

var speed = 200.0

func _ready():
	body_entered.connect(_on_body_entered)

func _process(delta):
	position.x -= speed * delta
	
	# Remove if off screen
	if position.x < -100:
		queue_free()

func _on_body_entered(body):
	if body.name == "Player":
		# Hit obstacle - game over
		get_parent().game_over()
