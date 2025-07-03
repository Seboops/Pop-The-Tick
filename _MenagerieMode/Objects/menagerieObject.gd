extends Node2D
class_name MenagerieObject
@export var CollisionBody : StaticBody2D
var isInvalid : bool = true

func _physics_process(delta: float) -> void:
	var kinematicTestData = CollisionBody.move_and_collide(Vector2.ZERO,true)
	if kinematicTestData != null:
		modulate = Color.RED
		CollisionBody.remove_from_group("MenagerieErodeNavigation")
		CollisionBody.set_collision_layer_value(1,false)
	else:
		modulate = Color.WHITE
		CollisionBody.add_to_group("MenagerieErodeNavigation")
		CollisionBody.set_collision_layer_value(1,true)
