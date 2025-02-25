extends SiONDriver

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var file = FileAccess.open("res://Songs/THIS IS POP THE TICK.txt", FileAccess.READ)
	var content = file.get_as_text()
	play(content)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
