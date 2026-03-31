extends Sprite2D

const max_distance : float = 16

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	global_rotation = 0
	global_position = get_global_mouse_position()
	if position.length() > max_distance:
		position = position.normalized() * max_distance
