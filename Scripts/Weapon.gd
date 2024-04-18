extends Node2D
class_name Weapon
@onready var mouseDown = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) 
@onready var GameManager = get_tree().current_scene.get_node("GameManager")
# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

func _kill_ticks_in_area(area :Area2D, sound : AudioStreamPlayer):
	for tick in area.get_overlapping_areas():
		if(tick != null):
			if(tick.get_parent().dead == false):
				tick.get_parent()._onPop()
				if(sound):
					sound.play()

func _unhandled_input(event):
	if(event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT): 
		if(event.is_pressed()):
			mouseDown = true
		if(event.is_released()):
			mouseDown = false
		print(mouseDown)
