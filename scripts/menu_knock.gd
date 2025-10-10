extends Timer

@onready var knock_sound = $KnockingSound

func _ready():
	wait_time = randf_range(2.0, 9.0)
	timeout.connect(_on_timeout)
	start()

func _on_timeout():
	knock_sound.play()
	wait_time = randf_range(2.0, 9.0)  # Random next interval
