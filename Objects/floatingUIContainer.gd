extends Control
@export var include_Internal : bool = false
@export var childMovementExtremity : float
@export var childRotationExtremity : float
@export var childProgressStep : float
@export var childProgressionSpeed : float = 1
func _ready() -> void:
	var i : int = 0
	for kid : Node in get_children():
		if kid.get_script() != null:
			if kid.get_script().get_global_name() == "FloatingUI" : 
				var floatingChild : FloatingUI = kid
				floatingChild.movementExtremity = childMovementExtremity
				floatingChild.rotationExtremity = childRotationExtremity
				floatingChild.progress360 = childProgressStep * i
				floatingChild.progressionSpeed = childProgressionSpeed
				i += 1
func _process(delta: float) -> void:
	for kid : Node in get_children():
		if kid.get_script() != null:
			if kid.get_script().get_global_name() == "FloatingUI" : 
				var floatingChild : FloatingUI = kid
				floatingChild.movementExtremity = childMovementExtremity
				floatingChild.rotationExtremity = childRotationExtremity
				floatingChild.progressionSpeed = childProgressionSpeed
