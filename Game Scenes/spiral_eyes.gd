extends Node2D

var crawl : bool = true
var when_crawling_follow_mouse : bool = true
var target_object : Node2D
@export var left_eye : SpiralEyesEyeball
@export var right_eye : SpiralEyesEyeball

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !target_object:
		var possible_targets = get_tree().get_nodes_in_group("Boss Target")
		possible_targets.filter(func (x) -> bool: return x is Node2D)
		target_object = possible_targets.pick_random()
	var target_position = target_object.global_position
	
	
	
	rotation = rotate_toward(rotation, (target_position - global_position).angle() - (PI/2), delta*2)
	position += Vector2.from_angle(rotation + (PI/2))*delta*100
