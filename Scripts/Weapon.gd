extends Node2D
class_name Weapon
@onready var mouseDown = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) 
# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func _unhandled_input(event):
	if(event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT): 
		if(event.is_pressed()):
			mouseDown = true
		if(event.is_released()):
			mouseDown = false
		print(mouseDown)
