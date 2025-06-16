extends Control
class_name FloatingUI
@export var progress360 : float = 0
@export var progressionSpeed :float = 1
@export var movementExtremity : float = 1
@export var rotationExtremity : float = 1
@onready var originalPosition : Vector2 = position

func _process(delta: float) -> void:
	progress360 += delta * progressionSpeed
	var progressRAD = rad_to_deg(progress360)
	progress360 = fmod(progress360,360)
	position =  originalPosition + Vector2.from_angle(progressRAD) * movementExtremity
	rotation = cos(progressRAD) * rotationExtremity
