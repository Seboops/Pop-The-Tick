extends Button
@export var objectManager : ObjectManager
@export var objectToSelect : PackedScene
@export var isObstacle : bool
func _ready() -> void:
	connect("pressed",on_pressed)
func on_pressed():
	objectManager.selectedObject = objectToSelect
	objectManager.isObstacle = isObstacle
	objectManager.setPlace()
