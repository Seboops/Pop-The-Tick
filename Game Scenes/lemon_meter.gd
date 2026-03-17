extends Control
class_name LemonMeter
var juice = 5:
	set(value):
		if value > juice:
			$LemonMeter/LemonSplatB.play("splat")
			$LemonMeter/LemonSplatF.play("splat")
		juice = value
		
		if $AnimationPlayer.current_animation != "increase":
			$AnimationPlayer.play("increase")
var max_juice = 5

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func animation_lemons_update():
	$LemonMeter.frame = juice
