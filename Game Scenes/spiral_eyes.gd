extends Node2D

var crawl : bool = true
var when_crawling_follow_mouse : bool = true
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	rotation = rotate_toward(rotation, (get_global_mouse_position() - global_position).angle() - (PI/2), delta*2)
	position += Vector2.from_angle(rotation + (PI/2))*delta*100
