extends Camera2D
var lastMousePosition : Vector2
var mouseDown = false
@export var moveCamera = false
func _process(delta):
	var mousePosition = get_local_mouse_position()
	if mouseDown and moveCamera:
		position -= mousePosition - lastMousePosition
	lastMousePosition = mousePosition
func _unhandled_input(event):
	if(event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT): 
		if event.is_pressed():
			lastMousePosition = get_local_mouse_position()
			mouseDown = true
		if event.is_released():
			mouseDown = false
