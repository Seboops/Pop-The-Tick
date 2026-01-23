extends Sprite2D
class_name MissileTrackingIndicator
@export var target : Node2D

var visibility : float = 0
var remove : bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	modulate.a = 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if target:
		global_position = target.global_position
	
	if !remove:
		visibility += delta*10
	else:
		visibility -= delta*10
		if visibility < 0:
			queue_free()
	visibility = clamp(visibility,0,1)
	
	scale = Vector2.ONE * (2 - visibility)
	modulate.a = visibility
	
	
	rotation += delta
