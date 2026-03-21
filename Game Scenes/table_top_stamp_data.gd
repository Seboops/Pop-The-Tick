extends Resource
class_name TableTopStampData
@export var image : Image
@export var position : Vector2
@export var rotation : float
@export var scale : Vector2
@export var should_rotate : bool

func _init(input_image: Image,input_position : Vector2,input_rotation: float,input_scale : Vector2,should_it_rotate : bool):
	image =input_image
	position = input_position
	rotation = input_rotation
	scale = input_scale
	should_rotate = should_it_rotate
